data "terraform_remote_state" "cluster" {
  for_each = setunion(var.clusters, ["gitops"])

  backend = "local"
  config = {
    path = "${path.module}/../../../../.state/${each.key}.tfstate"
  }
}
