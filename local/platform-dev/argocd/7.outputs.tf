output "registered_clusters" {
  description = "Destination names this Argo CD can deploy to."
  value       = module.argocd.registered_clusters
}
