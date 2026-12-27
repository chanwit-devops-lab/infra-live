variable "region" {
  description = "Region of the lab."
  type        = string
}

variable "monthly_budget_usd" {
  description = "Usage per month, before credits, that the lab should stay under."
  type        = number
}

variable "alert_percentages" {
  description = "Shares of the budget that send an email."
  type        = set(number)
}

variable "alert_email" {
  description = "Who gets the alerts. Personal, so set it with TF_VAR_alert_email."
  type        = string

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.alert_email))
    error_message = "alert_email must be an email address."
  }
}
