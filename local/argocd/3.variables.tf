variable "chart_version" {
  description = "argo-cd chart version for the first install. Keep it equal to clusters/gitops/addons.yaml in the gitops repo."
  type        = string
}

variable "apps_chart_version" {
  description = "argocd-apps chart version."
  type        = string
}

variable "node_port" {
  description = "NodePort of the Argo CD UI, published on the host by the gitops cluster."
  type        = number
}

variable "gitops_repo_url" {
  description = "Repository with the desired state."
  type        = string
}

variable "remote_clusters" {
  description = "Clusters to register besides gitops, keyed by their directory name in local/."
  type = map(object({
    labels = optional(map(string), {})
  }))
  default = {}
}

variable "ca_bundle_path" {
  description = "Full CA bundle for outgoing TLS. Machine-specific, so set it with TF_VAR_ca_bundle_path."
  type        = string
  default     = null
}
