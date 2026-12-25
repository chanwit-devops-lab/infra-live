module "argocd" {
  source = "git::https://github.com/chanwit-devops-lab/terraform-modules.git//argocd-bootstrap?ref=1.1.0"

  chart_version      = var.chart_version
  apps_chart_version = var.apps_chart_version
  node_port          = var.node_port
  gitops_repo_url    = var.gitops_repo_url
  ca_bundle          = var.ca_bundle_path == null ? null : file(var.ca_bundle_path)

  clusters = merge(
    { gitops = { labels = { env = "platform" } } },
    { for name, c in var.remote_clusters : name => {
      server = data.terraform_remote_state.remote[name].outputs.internal_endpoint
      labels = c.labels
    } }
  )

  cluster_credentials = { for name, c in var.remote_clusters : name => {
    ca_certificate     = data.terraform_remote_state.remote[name].outputs.cluster_ca_certificate
    client_certificate = data.terraform_remote_state.remote[name].outputs.client_certificate
    client_key         = data.terraform_remote_state.remote[name].outputs.client_key
  } }
}
