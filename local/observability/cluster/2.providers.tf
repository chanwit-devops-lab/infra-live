terraform {
  # Local state, kept outside the repo because it holds cluster admin keys.
  backend "local" {
    path = "../../../../.state/observability.tfstate"
  }
}

provider "kind" {}
