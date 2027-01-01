data "terraform_remote_state" "gitops" {
  backend = "local"
  config = {
    path = "${path.module}/../../../../.state/gitops.tfstate"
  }
}
