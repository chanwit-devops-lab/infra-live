# Runs against a pretend AWS: it needs no login and creates nothing.
mock_provider "aws" {}

variables {
  alert_email = "someone@example.com"
}

run "counts_usage_before_credits" {
  command = plan

  assert {
    condition     = !aws_budgets_budget.monthly.cost_types[0].include_credit
    error_message = "With credits included the cost stays at zero, and no alert is sent."
  }

  assert {
    condition     = length(aws_budgets_budget.monthly.notification) == length(var.alert_percentages)
    error_message = "Expected one alert per percentage."
  }
}

run "rejects_a_bad_email" {
  command         = plan
  expect_failures = [var.alert_email]
  variables {
    alert_email = "not-an-address"
  }
}
