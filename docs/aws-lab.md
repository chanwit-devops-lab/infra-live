# AWS lab

An EKS cluster that exists only while you use it. Nothing here has been applied
yet.

| Directory | Creates | Lifetime |
|---|---|---|
| `global/budget` | A monthly budget that sends email alerts | Keep |
| `dev/network` | VPC, subnets and a NAT gateway | Destroy after every session |
| `dev/app-clusters/eks-lab` | EKS, 2 fixed nodes, Karpenter and its node pool | Destroy after every session, before the network |

The cluster looks the network up by name, so the network must exist first.

## Cost

List prices in Singapore, checked on 26 December 2026, before tax:

| Item | USD per hour |
|---|---|
| EKS control plane | 0.100 |
| 2 x `m7i-flex.large` | 0.239 |
| NAT gateway and its address, from `dev/network` | 0.064 |
| **Always, while both exist** | **0.403** |
| Each node Karpenter adds (at most 2) | 0.098 to 0.120 |

Disks, logs and data transfer add a little. A forgotten cluster costs about $10 a
day, so $100 of credits lasts about 10 days. When the credits of a free plan
run out, AWS closes the account.

## Before the first apply

1. Sign in to the console as root. Turn on MFA for root, and activate IAM access
   to billing under **Account**.
2. Create an IAM user with console access, MFA and the managed policies
   `AdministratorAccess` and `SignInLocalDevelopmentAccess`. Create no access
   keys. Do not enable AWS Organizations or Control Tower: either one turns the
   free plan into a paid one.
3. Sign in as that user. `aws login` opens the browser and keeps only temporary
   credentials on this machine:

   ```bash
   cd infra-live
   source scripts/aws/env.sh
   aws login --profile devops-lab
   scripts/aws/preflight.sh
   ```

`env.sh` opens the Kubernetes API to every public address it finds for this
machine. Behind a company proxy some of them are shared with other people, who
still need AWS credentials to get in. The preflight check compares them with the
address AWS recorded, which can take 15 minutes to appear after the first sign-in.
The proxy can still switch to an address that was not seen, and `kubectl` then
times out now and then.

AWS does not say whether the free plan may create an EKS cluster. The preflight
check cannot tell either; the first apply will.

## Budget

```bash
cd global/budget
export TF_VAR_alert_email="you@example.com"
terraform init
terraform plan -out=.tfplan
terraform apply .tfplan
```

The budget only sends email. It does not stop anything, and its figures can be
12 hours old or more.

## A lab session

```bash
source scripts/aws/env.sh
cd dev/network
terraform init
terraform plan -out=.tfplan
terraform apply .tfplan

cd ../app-clusters/eks-lab
terraform init
terraform plan -out=.tfplan
terraform apply .tfplan
terraform output -raw kubeconfig_command | sh
export KUBECONFIG=~/.kube/devops-lab/eks-lab.yaml
kubectl get nodes
```

See Karpenter add a node, then remove it again:

```bash
kubectl apply -f examples/scale-test.yaml
kubectl scale deployment scale-test --replicas=2
kubectl get nodeclaims,nodes --watch
kubectl scale deployment scale-test --replicas=0
```

Destroy the cluster, then the network, then check:

```bash
terraform destroy
cd ../../network
terraform destroy
cd ../..
scripts/aws/leftovers.sh
```

Destroying the cluster first removes the node pool and waits for Karpenter to
terminate its nodes. If it stops halfway, run it again. Do not delete the cluster
in the console first: nodes from Karpenter would keep running.

## If something fails

- **`kubectl` or Helm times out:** AWS sees an address that is not allowed. Run
  `source scripts/aws/env.sh` and `scripts/aws/preflight.sh`. If AWS sees another address, add it
  to `TF_VAR_api_allowed_cidrs` by hand, then plan and apply again.
- **`kubectl` reports an unknown certificate:** the company proxy intercepts the
  connection. The EKS API uses a private CA, so this cannot be fixed with the CA
  bundle. Use a network without the proxy.
- **EKS is refused on the free plan:** stop. Upgrading to a paid plan cannot be
  undone, and usage beyond the credits is then charged to your card.
