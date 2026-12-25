variable "name" {
  description = "Cluster name."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes minor version."
  type        = string
}

variable "workers" {
  description = "Worker nodes and their labels."
  type = list(object({
    labels = optional(map(string), {})
  }))
  default = []
}

variable "port_mappings" {
  description = "NodePorts published on 127.0.0.1."
  type = list(object({
    host_port = number
    node_port = number
  }))
  default = []
}

variable "ca_certificate_path" {
  description = "Extra CA the nodes must trust. Machine-specific, so set it with TF_VAR_ca_certificate_path."
  type        = string
  default     = null
}
