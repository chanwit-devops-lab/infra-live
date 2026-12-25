module "cluster" {
  source = "git::https://github.com/chanwit-devops-lab/terraform-modules.git//kind-cluster?ref=1.0.0"

  name                = var.name
  kubernetes_version  = var.kubernetes_version
  workers             = var.workers
  port_mappings       = var.port_mappings
  ca_certificate_path = var.ca_certificate_path
  kubeconfig_path     = pathexpand("~/.kube/devops-lab/${var.name}.yaml")
}
