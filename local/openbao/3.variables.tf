variable "address" {
  description = "OpenBao address, reached through kubectl port-forward."
  type        = string
}

variable "clusters" {
  description = "Clusters that read secrets, named by their directory in local/."
  type        = set(string)
}

variable "generated_secrets" {
  description = "Secrets to fill with random values, keyed by <cluster>/<name>. values maps each key to its length."
  type = map(object({
    revision = optional(number, 1)
    values   = map(number)
  }))
  default = {}
}
