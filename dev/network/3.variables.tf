variable "name" {
  description = "Network name. The directories that join the network look it up by this."
  type        = string
}

variable "region" {
  description = "Region of the network."
  type        = string
}

variable "cidr" {
  description = "Address range of the VPC."
  type        = string
}

variable "availability_zones" {
  description = "Zones to create subnets in."
  type        = list(string)
}
