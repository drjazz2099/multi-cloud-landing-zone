# multi-cloud-landing-zone

[![OpenTofu CI](https://github.com/drjazz2099/multi-cloud-landing-zone/actions/workflows/ci.yml/badge.svg)](https://github.com/drjazz2099/multi-cloud-landing-zone/actions/workflows/ci.yml)

Opinionated **OpenTofu / Terraform** baseline for deploying one containerised service cleanly across **AWS**, **Azure**, and **GCP**, with Swiss data-residency defaults (Zurich), keyless GitHub Actions OIDC + remote state bootstrap templates, `tflint` / `trivy` CI, and mocked `tofu test` guardrails requiring zero cloud credentials.

![multi-cloud-landing-zone architecture overview](docs/architecture.svg)

## Why Separate Modules (Not One Giant Abstraction)?

Trying to force AWS VPCs, Azure VNets, and GCP Cloud Run behind a single mega-module always ends up leaking or dropping the cloud-native features teams actually need.

This repo shares **one operational contract** ([`docs/contract.md`](docs/contract.md)) for inputs, outputs, tagging, secrets, and security defaults, while keeping **three clean, provider-idiomatic modules**:

| Module | Compute | Secrets | Identity | Default Region |
| --- | --- | --- | --- | --- |
| [`modules/aws-service`](modules/aws-service) | ECS Fargate (private subnets, CPU autoscaling, circuit breaker rollback) | Secrets Manager shells | Dedicated execution + task IAM roles | `eu-central-2` (Zurich) |
| [`modules/azure-service`](modules/azure-service) | Container Apps (delegated VNet subnet, internal ingress) | Key Vault (RBAC + purge protection in `prod`) | User-Assigned Managed Identity | `switzerlandnorth` (Zurich) |
| [`modules/gcp-service`](modules/gcp-service) | Cloud Run v2 (internal LB ingress, VPC access) | Secret Manager (region-pinned replication) | Dedicated Service Account (per-secret IAM) | `europe-west6` (Zurich) |

## Shared Security Guardrails
- **No secret values in HCL or state:** only secret shells are created; values are populated out-of-band.
- **Least-privilege workload identities:** secret read access is scoped strictly to declared secrets.
- **Private-first networking:** no public task IPs on ECS, internal ingress defaults on Container Apps and Cloud Run, Private Google Access enabled on GCP.
- **Environment-aware safety:** 90-day log retention in `prod`, Key Vault purge protection in `prod`, deployment circuit breaker rollback enabled on AWS.

## Quick Start (Zero Cloud Credentials Needed)

Requires [OpenTofu](https://opentofu.org/) `>= 1.6` (or Terraform `>= 1.6`).

```bash
tofu fmt -check -recursive

for m in aws-service azure-service gcp-service; do
  (cd "modules/$m" && tofu init -backend=false && tofu validate && tofu test)
done
```

## Remote State & Keyless CI/CD Bootstrap
Starter templates in [`bootstrap/`](bootstrap) provision encrypted, versioned state storage and keyless GitHub Actions OIDC/WIF identities (zero long-lived cloud keys):
- [`bootstrap/aws`](bootstrap/aws): S3 state bucket + GitHub OIDC role scoped to `refs/heads/main`.
- [`bootstrap/azure`](bootstrap/azure): Storage Account (TLS 1.2+, versioned, private) + Federated Identity Credential.
- [`bootstrap/gcp`](bootstrap/gcp): GCS state bucket (`europe-west6`, uniform access, public access prevention) + Workload Identity Pool.

## Examples
- [`examples/aws`](examples/aws)
- [`examples/azure`](examples/azure)
- [`examples/gcp`](examples/gcp)

## Licence

MIT, Jazz Kang.
