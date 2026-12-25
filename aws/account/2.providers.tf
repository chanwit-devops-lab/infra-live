terraform {
  backend "local" {
    path = "../../../.state/aws-account.tfstate"
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = { project = "devops-lab" }
  }
}
