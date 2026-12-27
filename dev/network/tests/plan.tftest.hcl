# Runs against a pretend AWS: it needs no login and creates nothing.
mock_provider "aws" {}

run "plans_with_the_committed_values" {
  command = plan
}
