# infra-live

Configuration of each lab cluster. The logic lives in `terraform-modules`; a
cluster here is mostly its `terraform.tfvars`.

| Directory | Cluster |
|---|---|
| `local/gitops` | Platform cluster that runs Argo CD |
| `local/app-nonprod` | Vote app, nonprod |
| `local/app-prod` | Vote app, prod: three workers, so it survives losing one |
| `local/devsecops` | DefectDojo. Start it only when needed |
| `local/observability` | Logs, metrics and traces of every cluster |
| `local/argocd` | Installs Argo CD on `gitops` and registers the other clusters. Apply it after the clusters |
| `local/openbao-bootstrap` | Namespace, unseal key and admin account for OpenBao. Apply it before Argo CD deploys OpenBao |
| `local/openbao` | Logins and generated secrets in the running OpenBao |

CI only checks the code. Apply runs on the machine that hosts the clusters:

```bash
export TF_VAR_ca_certificate_path="$HOME/.config/devops-lab/corporate-ca.pem"  # only behind a TLS-inspecting proxy
export TF_VAR_ca_bundle_path="$HOME/.config/devops-lab/ca-bundle.pem"          # public roots plus that CA
cd local/gitops
terraform init
terraform plan -out=.tfplan
terraform apply .tfplan
```

State is written to `../.state` next to this repo, because it holds cluster
admin keys. Kubeconfigs go to `~/.kube/devops-lab/<cluster>.yaml`.

`local/openbao` talks to OpenBao through a port-forward, so keep this running
while you plan or apply it:

```bash
kubectl --kubeconfig ~/.kube/devops-lab/gitops.yaml -n openbao port-forward svc/openbao 8200:8200
```

It also needs the token that lets the app clusters pull private images. Create a
classic access token on GitHub with only `read:packages`, and store it in the
macOS keychain. The first command asks for the token without showing it:

```bash
security add-generic-password -U -s devops-lab-ghcr -a ghcr.io -w
export TF_VAR_registry_token="$(security find-generic-password -s devops-lab-ghcr -w)"
```

To replace the token, store the new one, raise `registry_login.revision` in
`local/openbao/terraform.tfvars` and apply.

The unseal key is only in `../.state/openbao-bootstrap.tfstate` and in the
cluster. Without it the stored secrets cannot be read.
