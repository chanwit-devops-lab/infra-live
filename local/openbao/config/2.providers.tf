terraform {
  backend "local" {
    path = "../../../../.state/openbao.tfstate"
  }
}

provider "kubernetes" {
  config_path = data.terraform_remote_state.cluster["gitops"].outputs.kubeconfig_path
}

# A 10-minute token of the administrator service account. It is never stored.
ephemeral "kubernetes_token_request_v1" "admin" {
  metadata {
    name      = "openbao-admin"
    namespace = "openbao"
  }

  spec {
    audiences          = ["openbao"]
    expiration_seconds = 600
  }
}

provider "vault" {
  address          = var.address
  skip_child_token = true

  auth_login {
    path = "auth/kubernetes/login"
    parameters = {
      role = "terraform"
      jwt  = ephemeral.kubernetes_token_request_v1.admin.token
    }
  }
}
