module "budget" {
  source = "git::https://github.com/chanwit-devops-lab/terraform-modules.git//budget?ref=2.0.0"

  name              = "devops-lab-monthly"
  monthly_usd       = var.monthly_budget_usd
  alert_percentages = var.alert_percentages
  alert_email       = var.alert_email
}
