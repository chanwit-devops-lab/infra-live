data "terraform_remote_state" "gitops" {
  backend = "local"
  config = {
    path = "${path.module}/../../../../.state/gitops.tfstate"
  }
}

data "terraform_remote_state" "remote" {
  for_each = var.remote_clusters

  backend = "local"
  config = {
    path = "${path.module}/../../../../.state/${each.key}.tfstate"
  }
}
