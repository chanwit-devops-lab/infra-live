#!/usr/bin/env bash
# Lists what still costs money in the region after a destroy. Reads only.
set -uo pipefail
: "${AWS_REGION:?run: source scripts/aws/env.sh}"

found=0
failed=0
list() {
  local name=$1 out
  shift
  if ! out=$(aws "$@" --output text); then
    echo "FAIL  $name: could not check"
    failed=1
  elif [ -n "$out" ] && [ "$out" != None ]; then
    echo "LEFT  $name:"
    while IFS= read -r line; do echo "        $line"; done <<<"$out"
    found=1
  else
    echo "none  $name"
  fi
}

list "EKS clusters" eks list-clusters --query 'clusters[]'
list "EC2 instances" ec2 describe-instances \
  --filters Name=instance-state-name,Values=pending,running,stopping,stopped \
  --query 'Reservations[].Instances[].[InstanceId,InstanceType,State.Name]'
list "NAT gateways" ec2 describe-nat-gateways --filter Name=state,Values=pending,available,deleting \
  --query 'NatGateways[].[NatGatewayId,State]'
list "Elastic IPs" ec2 describe-addresses --query 'Addresses[].[AllocationId,PublicIp]'
list "Disks" ec2 describe-volumes --query 'Volumes[].[VolumeId,Size,State]'
list "Load balancers" elbv2 describe-load-balancers --query 'LoadBalancers[].LoadBalancerName'
list "Log groups" logs describe-log-groups --query 'logGroups[].logGroupName'

echo
if [ "$failed" = 1 ]; then echo "Some checks failed, so this list is not complete."; exit 1
elif [ "$found" = 1 ]; then echo "Something is left in $AWS_REGION. Other regions were not checked."; exit 1
else echo "Nothing left in $AWS_REGION. Other regions were not checked."; fi
