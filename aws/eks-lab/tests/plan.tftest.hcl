# Runs against a pretend AWS: it needs no login and creates nothing.
mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = { json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}" }
  }
  mock_data "aws_partition" {
    defaults = { partition = "aws", dns_suffix = "amazonaws.com" }
  }
  mock_data "aws_caller_identity" {
    defaults = { account_id = "111122223333", arn = "arn:aws:iam::111122223333:user/test" }
  }
  mock_data "aws_iam_session_context" {
    defaults = { issuer_arn = "arn:aws:iam::111122223333:user/test" }
  }
  mock_data "aws_region" {
    defaults = { region = "ap-southeast-1" }
  }
}
mock_provider "helm" {}
mock_provider "tls" {}
mock_provider "time" {}
mock_provider "cloudinit" {}
mock_provider "null" {}

variables {
  api_allowed_cidrs = ["203.0.113.10/32"]
}

run "plans_with_the_committed_values" {
  command = plan

  assert {
    condition     = helm_release.node_pool.wait && helm_release.node_pool.timeout >= 1200
    error_message = "Destroy must wait for Karpenter's nodes, or they keep running and keep costing money."
  }

  # Listed by AWS as free tier eligible; the free plan starts no other types.
  assert {
    condition     = length(setsubtract(concat(var.system_nodes.instance_types, var.karpenter_nodes.instance_types), ["c7i-flex.large", "m7i-flex.large"])) == 0
    error_message = "The AWS free plan does not start these instance types."
  }
}
