module "karpenter" {
  source = "git::https://github.com/chanwit-devops-lab/terraform-modules.git//karpenter?ref=1.4.0"

  cluster_name = module.cluster.name
}

# Terraform installs these two, not Argo CD, so that `terraform destroy` removes
# the nodes Karpenter created before it removes the cluster and its network.
resource "helm_release" "karpenter" {
  name       = "karpenter"
  namespace  = "kube-system"
  repository = "oci://public.ecr.aws/karpenter"
  chart      = "karpenter"
  version    = var.karpenter_version
  timeout    = 600

  values = [yamlencode({
    settings = {
      clusterName       = module.cluster.name
      interruptionQueue = module.karpenter.queue_name
    }
    controller = {
      resources = {
        requests = { cpu = "250m", memory = "512Mi" }
        limits   = { memory = "1Gi" }
      }
    }
  })]

  depends_on = [module.cluster, module.karpenter]
}

resource "helm_release" "node_pool" {
  name      = "node-pool"
  namespace = "kube-system"
  chart     = "${path.module}/charts/node-pool"

  # On destroy, Helm waits until the EC2NodeClass is gone, and Karpenter keeps
  # that until its last node has been terminated.
  wait    = true
  timeout = 1200

  values = [yamlencode({
    clusterName   = module.cluster.name
    nodeRole      = module.karpenter.node_iam_role_name
    instanceTypes = var.karpenter_nodes.instance_types
    maxCpu        = var.karpenter_nodes.max_cpu
    tags          = local.tags
  })]

  depends_on = [helm_release.karpenter]
}
