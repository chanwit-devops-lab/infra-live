# infra-live

Configuration of each lab cluster. The logic lives in `terraform-modules`; a
cluster here is mostly its `terraform.tfvars`.

| Directory | Cluster |
|---|---|
| `local/gitops` | Argo CD |
| `local/app-nonprod` | Vote app, nonprod |

CI only checks the code. Apply runs on the machine that hosts the clusters:

```bash
export TF_VAR_ca_certificate_path="$HOME/.config/devops-lab/corporate-ca.pem"  # only behind a TLS-inspecting proxy
cd local/gitops
terraform init
terraform plan -out=.tfplan
terraform apply .tfplan
```

State is written to `../.state` next to this repo, because it holds cluster
admin keys. Kubeconfigs go to `~/.kube/devops-lab/<cluster>.yaml`.
