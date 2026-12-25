output "registered_clusters" {
  description = "Destination names Argo CD can deploy to."
  value       = module.argocd.registered_clusters
}
