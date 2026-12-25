variable "name" {
  description = "Cluster name."
  type        = string
}

variable "region" {
  description = "Region of the cluster."
  type        = string
}

variable "availability_zones" {
  description = "Zones to spread the nodes over."
  type        = list(string)
}

variable "kubernetes_version" {
  description = "EKS minor version."
  type        = string
}

variable "api_allowed_cidrs" {
  description = "Public addresses that may reach the API server. Personal, so set it with TF_VAR_api_allowed_cidrs."
  type        = list(string)
}

variable "system_nodes" {
  description = "Fixed nodes that run Karpenter and the cluster add-ons."
  type = object({
    instance_types = list(string)
    size           = number
  })
}

variable "karpenter_version" {
  description = "Karpenter chart version."
  type        = string
}

variable "karpenter_nodes" {
  description = "What Karpenter may add. max_cpu caps the vCPUs of all its nodes together."
  type = object({
    instance_types = list(string)
    max_cpu        = number
  })
}
