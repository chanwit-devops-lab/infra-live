terraform {
  # Local state, kept outside the repo because it holds cluster admin keys.
  backend "local" {
    path = "../../../../.state/argocd.tfstate"
  }
}

provider "kubernetes" {
  config_path = data.terraform_remote_state.gitops.outputs.kubeconfig_path
}

provider "helm" {
  kubernetes = {
    config_path = data.terraform_remote_state.gitops.outputs.kubeconfig_path
  }
}
