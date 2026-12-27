module "openbao_config" {
  source = "git::https://github.com/chanwit-devops-lab/terraform-modules.git//openbao-config?ref=1.4.0"

  clusters = { for name in var.clusters : name => {
    kubernetes_host = data.terraform_remote_state.cluster[name].outputs.internal_endpoint
    ca_certificate  = data.terraform_remote_state.cluster[name].outputs.cluster_ca_certificate
  } }

  generated_secrets = var.generated_secrets

  supplied_secrets = { for name in var.registry_login.clusters : "${name}/ghcr" => {
    revision = var.registry_login.revision
  } }
  supplied_values = { for name in var.registry_login.clusters : "${name}/ghcr" => {
    username = var.registry_login.username
    token    = var.registry_token
  } }
}
