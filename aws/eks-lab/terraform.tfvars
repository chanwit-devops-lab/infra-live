name               = "eks-lab"
region             = "ap-southeast-1"
availability_zones = ["ap-southeast-1a", "ap-southeast-1b"]
kubernetes_version = "1.35"

# The AWS free plan starts only instance types marked free tier eligible.
system_nodes = {
  instance_types = ["m7i-flex.large"]
  size           = 2
}

karpenter_version = "1.16.0"
karpenter_nodes = {
  instance_types = ["c7i-flex.large", "m7i-flex.large"]
  max_cpu        = 4
}
