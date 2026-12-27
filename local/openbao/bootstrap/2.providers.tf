terraform {
  # Local state, kept outside the repo because it holds the unseal key.
  backend "local" {
    path = "../../../../.state/openbao-bootstrap.tfstate"
  }
}

provider "kubernetes" {
  config_path = data.terraform_remote_state.gitops.outputs.kubeconfig_path
}
