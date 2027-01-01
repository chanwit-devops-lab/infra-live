# infra-live

Configuration of the lab's infrastructure. The logic lives in
`terraform-modules`; a directory here is mostly its `terraform.tfvars`.

**One directory is one state.** It holds what is created and destroyed together,
and its name says what that is.

**In `local`, one folder is one cluster with the same name.** `cluster/` creates
it, and the folders next to it are what Terraform puts inside. Argo CD installs
everything else: the list is in `clusters/<cluster>/` of the `gitops` repo, or of
`gitops-platform` for `platform-dev`.

| Directory | Creates |
|---|---|
| `local/gitops/cluster` | Cluster that runs Argo CD and OpenBao |
| `local/gitops/argocd` | Argo CD, and its access to the other clusters |
| `local/gitops/openbao-bootstrap` | Namespace, unseal key and admin account for OpenBao |
| `local/gitops/openbao-config` | Logins and secrets in the running OpenBao |
| `local/app-prod/cluster` | Cluster for apps, prod: three workers, so it survives losing one |
| `local/observability/cluster` | Cluster for logs, metrics and traces |
| `local/devsecops/cluster` | Cluster for DefectDojo. Start it only when needed |
| `local/platform-dev/cluster` | Cluster where the platform team tries tools and new versions first |
| `local/platform-dev/secrets` | Grafana password on that cluster, which has no secret store |
| `global/budget` | AWS budget with email alerts |
| `dev/network` | AWS network that clusters join |
| `dev/app-clusters/eks-lab` | EKS cluster that exists only while in use |

On a new machine, apply `local` in this order:

1. Every cluster, in any order, then `local/platform-dev/secrets`
2. `local/gitops/openbao-bootstrap`
3. `local/gitops/argocd`, then wait until Argo CD has started OpenBao
4. `local/gitops/openbao-config`

The AWS lab has its own guide: [docs/aws-lab.md](docs/aws-lab.md).

CI only checks the code. Apply runs on the machine that hosts the clusters:

```bash
export TF_VAR_ca_certificate_path="$HOME/.config/devops-lab/corporate-ca.pem"  # only behind a TLS-inspecting proxy
export TF_VAR_ca_bundle_path="$HOME/.config/devops-lab/ca-bundle.pem"          # public roots plus that CA
cd local/gitops/cluster
terraform init
terraform plan -out=.tfplan
terraform apply .tfplan
```

State is written to `.state`, next to this repo, because it holds cluster
admin keys. Kubeconfigs go to `~/.kube/devops-lab/<cluster>.yaml`.

`local/gitops/openbao-config` talks to OpenBao through a port-forward, so keep
this running while you plan or apply it:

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
`local/gitops/openbao-config/terraform.tfvars` and apply.

The unseal key is only in `../.state/openbao-bootstrap.tfstate` and in the
cluster. Without it the stored secrets cannot be read.
