# Runs against a pretend AWS: it needs no login and creates nothing.
mock_provider "aws" {}

variables {
  alert_email = "someone@example.com"
}

run "plans_with_the_committed_values" {
  command = plan

  assert {
    condition     = var.monthly_budget_usd <= 20
    error_message = "The account has 100 USD of credits. Alerts for a larger budget come too late."
  }
}
