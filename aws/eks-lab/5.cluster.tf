module "cluster" {
  source = "git::https://github.com/chanwit-devops-lab/terraform-modules.git//eks-cluster?ref=1.4.0"

  name               = var.name
  kubernetes_version = var.kubernetes_version
  availability_zones = var.availability_zones
  api_allowed_cidrs  = var.api_allowed_cidrs
  system_nodes       = var.system_nodes
}
