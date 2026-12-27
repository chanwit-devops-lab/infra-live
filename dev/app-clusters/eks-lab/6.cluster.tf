module "cluster" {
  source = "git::https://github.com/chanwit-devops-lab/terraform-modules.git//eks-cluster?ref=2.0.0"

  name               = var.name
  kubernetes_version = var.kubernetes_version
  vpc_id             = data.aws_vpc.this.id
  subnet_ids         = data.aws_subnets.private.ids
  api_allowed_cidrs  = var.api_allowed_cidrs
  system_nodes       = var.system_nodes
}
