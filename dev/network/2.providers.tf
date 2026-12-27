terraform {
  backend "local" {
    path = "../../../.state/aws-dev-network.tfstate"
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = { project = "devops-lab" }
  }
}
