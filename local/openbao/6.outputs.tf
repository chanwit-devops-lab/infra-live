output "secret_names" {
  description = "Stored secrets, without their values."
  value       = module.openbao_config.secret_names
}
