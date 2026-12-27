variable "chart_version" {
  description = "argo-cd chart version for the first install. Keep it equal to clusters/platform-dev/argocd.yaml in the gitops-platform repo."
  type        = string
}

variable "apps_chart_version" {
  description = "argocd-apps chart version."
  type        = string
}

variable "node_port" {
  description = "NodePort of the Argo CD UI, published on the host by the cluster."
  type        = number
}

variable "gitops_repo_url" {
  description = "Repository with the desired state."
  type        = string
}

variable "gitops_path" {
  description = "Directory in that repository that this Argo CD starts from."
  type        = string
}

variable "gitops_revision" {
  description = "Branch this Argo CD follows. Change it only to try a branch before merging."
  type        = string
  default     = "main"
}

variable "ca_bundle_path" {
  description = "Full CA bundle for outgoing TLS. Machine-specific, so set it with TF_VAR_ca_bundle_path."
  type        = string
  default     = null
}
