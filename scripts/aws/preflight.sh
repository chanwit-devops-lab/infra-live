#!/usr/bin/env bash
# Checks an AWS account before the first apply. Reads only, creates nothing.
set -uo pipefail
: "${AWS_REGION:?run: source scripts/aws/env.sh}"

types="c7i-flex.large m7i-flex.large"
zones="ap-southeast-1a ap-southeast-1b"
version=1.35
vcpus=8 # 2 system nodes and up to 4 vCPUs from Karpenter
failed=0

ok()  { echo "ok    $*"; }
bad() { echo "FAIL  $*"; failed=1; }

if ! arn=$(aws sts get-caller-identity --query Arn --output text); then
  bad "not signed in. Run: aws login --profile ${AWS_PROFILE:-default}"
  exit 1
fi
case "$arn" in
  *:root) bad "signed in as root. Use an IAM user instead" ;;
  *) ok "signed in as $arn" ;;
esac

if plan=$(aws freetier get-account-plan-state --region us-east-1 --output text \
  --query '[accountPlanType,accountPlanStatus,accountPlanRemainingCredits.amount,accountPlanExpirationDate]'); then
  read -r type status credits expires <<<"$plan"
  echo "info  plan $type ($status), credits left \$$credits, ends $expires"
else
  bad "cannot read the account plan"
fi

eligible=$(aws ec2 describe-instance-types --filters Name=free-tier-eligible,Values=true \
  --query 'InstanceTypes[].InstanceType' --output text)
offered=$(aws ec2 describe-instance-type-offerings --location-type availability-zone \
  --query 'InstanceTypeOfferings[].[Location,InstanceType]' --output text)
for t in $types; do
  if grep -qw -- "$t" <<<"$eligible"; then ok "$t is free tier eligible"; else bad "$t is not free tier eligible"; fi
  for z in $zones; do
    if grep -q "^${z}[[:space:]]${t}\$" <<<"$offered"; then ok "$t is offered in $z"; else bad "$t is not offered in $z"; fi
  done
done

quota=$(aws service-quotas get-service-quota --service-code ec2 --quota-code L-1216C47A --query Quota.Value --output text)
if [ "${quota%.*}" -ge "$vcpus" ] 2>/dev/null; then ok "vCPU quota is ${quota%.*}, the lab needs $vcpus"
else bad "vCPU quota is ${quota:-unknown}, the lab needs $vcpus"; fi

support=$(aws eks describe-cluster-versions --cluster-versions "$version" --query 'clusterVersions[0].versionStatus' --output text)
if [ "$support" = STANDARD_SUPPORT ]; then ok "EKS answers, and $version is in standard support"
else bad "EKS $version: ${support:-no answer}"; fi

# The address AWS itself recorded for the sign-in check above, or an earlier one.
seen=$(aws cloudtrail lookup-events --max-items 1 \
  --lookup-attributes AttributeKey=EventName,AttributeValue=GetCallerIdentity \
  --query 'Events[0].CloudTrailEvent' --output text | sed -n 's/.*"sourceIPAddress": *"\([^"]*\)".*/\1/p')
if [ -z "$seen" ]; then bad "AWS has not recorded this machine's address yet. Run this again in 15 minutes"
elif grep -qF "\"$seen/32\"" <<<"${TF_VAR_api_allowed_cidrs:-}"; then ok "AWS sees $seen, which may reach the Kubernetes API"
else bad "AWS sees $seen, which is not in TF_VAR_api_allowed_cidrs"; fi

echo
if [ "$failed" = 0 ]; then echo "Ready. Only a real apply shows whether the account may create an EKS cluster."
else echo "Fix the lines marked FAIL before applying."; fi
exit "$failed"
