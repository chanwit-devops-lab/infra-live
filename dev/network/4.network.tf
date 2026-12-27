module "network" {
  source = "git::https://github.com/chanwit-devops-lab/terraform-modules.git//network?ref=2.0.0"

  name               = var.name
  cidr               = var.cidr
  availability_zones = var.availability_zones
}
