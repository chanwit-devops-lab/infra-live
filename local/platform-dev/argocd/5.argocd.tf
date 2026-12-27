module "argocd" {
  source = "git::https://github.com/chanwit-devops-lab/terraform-modules.git//argocd-bootstrap?ref=2.0.0"

  chart_version      = var.chart_version
  apps_chart_version = var.apps_chart_version
  node_port          = var.node_port
  gitops_repo_url    = var.gitops_repo_url
  gitops_path        = var.gitops_path
  gitops_revision    = var.gitops_revision
  ca_bundle          = var.ca_bundle_path == null ? null : file(var.ca_bundle_path)

  # Only this cluster, so nothing tried here can reach the others.
  clusters = { platform-dev = { labels = { env = "dev" } } }
}
