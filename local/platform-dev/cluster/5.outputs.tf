output "kubeconfig_path" {
  description = "Use with: kubectl --kubeconfig <path>"
  value       = module.cluster.kubeconfig_path
}

output "internal_endpoint" {
  description = "API server URL for the other lab clusters."
  value       = module.cluster.internal_endpoint
}

output "cluster_ca_certificate" {
  description = "CA of the API server (PEM)."
  value       = module.cluster.cluster_ca_certificate
}

output "client_certificate" {
  description = "Admin client certificate (PEM)."
  value       = module.cluster.client_certificate
  sensitive   = true
}

output "client_key" {
  description = "Admin client key (PEM)."
  value       = module.cluster.client_key
  sensitive   = true
}
