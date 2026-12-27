module "karpenter" {
  source = "git::https://github.com/chanwit-devops-lab/terraform-modules.git//karpenter?ref=2.0.0"

  cluster_name  = module.cluster.name
  subnet_ids    = data.aws_subnets.private.ids
  chart_version = var.karpenter_version
  nodes         = var.karpenter_nodes
  tags          = local.tags
}
