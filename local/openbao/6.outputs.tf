output "secret_names" {
  description = "Generated secrets, without their values."
  value       = module.openbao_config.secret_names
}
