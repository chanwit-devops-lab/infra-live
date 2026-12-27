output "kubeconfig_command" {
  description = "Writes a kubeconfig for the cluster."
  value       = "aws eks update-kubeconfig --region ${var.region} --name ${module.cluster.name} --kubeconfig ~/.kube/devops-lab/${module.cluster.name}.yaml"
}
