# Source this in every terminal that works on AWS: source aws/env.sh
export AWS_PROFILE=devops-lab
export AWS_REGION=ap-southeast-1

# The AWS CLI does not use the macOS keychain, so it needs the proxy's CA.
if [ -f "$HOME/.config/devops-lab/ca-bundle.pem" ]; then
  export AWS_CA_BUNDLE="$HOME/.config/devops-lab/ca-bundle.pem"
fi

# Only this address may reach the Kubernetes API. Source again after changing networks.
_lab_ip="$(curl -fsS -m 15 https://api.ipify.org)"
if printf '%s' "$_lab_ip" | grep -Eq '^[0-9]{1,3}(\.[0-9]{1,3}){3}$'; then
  export TF_VAR_api_allowed_cidrs="[\"$_lab_ip/32\"]"
  echo "profile $AWS_PROFILE, region $AWS_REGION, API open to $_lab_ip only"
else
  unset TF_VAR_api_allowed_cidrs
  echo "Could not find this machine's public address. Set TF_VAR_api_allowed_cidrs by hand." >&2
fi
unset _lab_ip
