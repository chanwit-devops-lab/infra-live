# Source this in every terminal that works on AWS: source scripts/aws/env.sh
export AWS_PROFILE=devops-lab
export AWS_REGION=ap-southeast-1

# The AWS CLI does not use the macOS keychain, so it needs the proxy's CA.
if [ -f "$HOME/.config/devops-lab/ca-bundle.pem" ]; then
  export AWS_CA_BUNDLE="$HOME/.config/devops-lab/ca-bundle.pem"
fi

# Only these addresses may reach the Kubernetes API. A company proxy switches
# between several, so ask more than once. Source this again after changing
# networks.
_lab_ips="$(
  {
    curl -fsS -m 15 https://api.ipify.org; echo
    for _ in 1 2 3 4 5 6 7 8; do
      curl -fsS -m 5 https://ifconfig.me/ip; echo
      curl -fsS -m 5 https://icanhazip.com
    done
  } 2>/dev/null | grep -E '^[0-9]{1,3}(\.[0-9]{1,3}){3}$' | sort -u
)"
if [ -n "$_lab_ips" ]; then
  TF_VAR_api_allowed_cidrs="[$(printf '%s\n' "$_lab_ips" | sed 's|.*|"&/32"|' | paste -sd, -)]"
  export TF_VAR_api_allowed_cidrs
  echo "profile $AWS_PROFILE, region $AWS_REGION, API open to $TF_VAR_api_allowed_cidrs"
else
  unset TF_VAR_api_allowed_cidrs
  echo "Could not find this machine's public address. Set TF_VAR_api_allowed_cidrs by hand." >&2
fi
unset _lab_ips
