data "terraform_remote_state" "cluster" {
  backend = "local"
  config = {
    path = "${path.module}/../../../../.state/platform-dev.tfstate"
  }
}
