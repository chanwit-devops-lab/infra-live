terraform {
  # Local state, kept outside the repo because it holds the password.
  backend "local" {
    path = "../../../../.state/platform-dev-secrets.tfstate"
  }
}

provider "kubernetes" {
  config_path = data.terraform_remote_state.cluster.outputs.kubeconfig_path
}
