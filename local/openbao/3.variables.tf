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

variable "registry_login" {
  description = "Read-only ghcr.io login for private images. Raise revision after changing the token."
  type = object({
    clusters = set(string)
    username = string
    revision = optional(number, 1)
  })
}

variable "registry_token" {
  description = "Classic access token with only read:packages, from the macOS keychain."
  type        = string
  ephemeral   = true
  sensitive   = true
}
