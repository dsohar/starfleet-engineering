# 🖖 Starfleet Engineering

Terraform infrastructure for the [Star Trek Quiz](https://github.com/dsohar/star-trek-quiz) course project.

This project creates an AWS EC2 instance running K3s and bootstraps Argo CD. Argo CD deploys the quiz, Podinfo, Prometheus, Grafana and cert-manager using the [GitOps repository](https://github.com/dsohar/GitOps).

## Architecture

- A dedicated VPC and public subnet in `us-east-1`
- An ARM-based Ubuntu EC2 instance with an encrypted root volume
- An Elastic IP and a security group restricting SSH, HTTP and HTTPS to the configured IP range
- Cloudflare DNS records for the quiz and Grafana
- K3s, Helm and Argo CD installed automatically at instance startup
- The quiz and Podinfo deployed through the same Argo CD ApplicationSet
- Prometheus and Grafana deployed through Argo CD
- cert-manager and Let's Encrypt for Grafana HTTPS

Jenkins runs separately from the target cluster. It builds the quiz image, pushes it to Docker Hub and updates the GitOps repository. Argo CD then deploys the resulting manifest to K3s.

## Prerequisites

- Terraform and the AWS CLI
- AWS credentials with permissions for the configured resources
- A Cloudflare zone and DNS API token
- A separate Cloudflare token for cert-manager, with DNS edit and zone read permissions for the domain
- An SSH key pair at `~/.ssh/starfleet-builder` and `~/.ssh/starfleet-builder.pub`
- Python 3 and SSH on the machine running Terraform

The cert-manager token is read from the `CERT_MANAGER_CLOUDFLARE_TOKEN` environment variable and sent over SSH to a Kubernetes Secret. The Cloudflare provider reads its token from `CLOUDFLARE_API_TOKEN`. Do not commit either token.

## Configuration

Set the required values in a local `terraform.tfvars` file:

```hcl
allowed_ip        = "your-ip/32"
cloudflare_zone_id = "your-cloudflare-zone-id"
```

Replace both examples with your own values. `allowed_ip` must be an IPv4 CIDR range; `/32` restricts access to one IPv4 address. The local `terraform.tfvars` file is ignored by Git.

The instance type, Ubuntu AMI name pattern and Availability Zone have defaults in `variables.tf` and can be overridden in `terraform.tfvars`.
The domain names in `dns.tf` and the GitOps configuration are specific to this project and must be adjusted for another domain.

## Deploy

Make both Cloudflare tokens available in the terminal running Terraform. If the SSH key has a passphrase, load it into the SSH agent:

```bash
ssh-add ~/.ssh/starfleet-builder
```

Then initialize, review and apply:

```bash
terraform init
terraform plan
terraform apply
```

Review the plan before confirming. AWS resources incur charges while they exist. The token delivery helper connects to the instance over SSH after startup. Its first connection automatically accepts a previously unseen host key.

## Verify

Get the public IP and connect:

```bash
terraform output -raw builder_public_ip
ssh -i ~/.ssh/starfleet-builder ubuntu@$(terraform output -raw builder_public_ip)
```

On the instance:

```bash
sudo cloud-init status --wait
sudo k3s kubectl -n argocd get applications
sudo k3s kubectl -n engineering get pods,hpa
sudo k3s kubectl -n monitoring get pods
```

The quiz is served over HTTP. Grafana is served over HTTPS at its configured domain. The generated Grafana administrator password is stored in a Kubernetes Secret. It changes when the environment is recreated.

## Destroy

When finished, review and confirm:

```bash
terraform destroy
```

Terraform removes the resources it manages, including the EC2 environment and the quiz and Grafana DNS records. The Cloudflare domain and DNS zone remain.

The quiz leaderboard uses storage local to the single K3s node. It survives a quiz Pod restart but not destruction of the EC2 environment. Grafana's generated credentials and other data stored only inside the environment are also lost on destroy.

When `bootstrap.sh` changes, `user_data_replace_on_change = true` causes Terraform to plan an EC2 instance replacement. The new instance runs the updated startup script on its first boot. Terraform does not rerun the script on the existing instance. Review the plan before applying, because instance-local data will be lost.

## Limitations

This is a course project, not a production deployment. It uses one K3s node, local node storage and IP-restricted access. The quiz's shared JSON leaderboard does not coordinate simultaneous writes. Repeatedly destroying and recreating the cluster requests new Grafana certificates and can eventually encounter Let's Encrypt issuance limits.
