# Shared Module Contract

Every cloud module in this repository implements the same operational contract **without** hiding cloud-native concepts behind a leaky abstraction.

## Inputs

| Variable | Type | Default | Notes |
| --- | --- | --- | --- |
| `name_prefix` | `string` | required | DNS-safe lowercase prefix (`^[a-z][a-z0-9-]{1,28}[a-z0-9]$`) |
| `environment` | `string` | required | One of `dev`, `staging`, `prod` |
| `region` | `string` | Swiss region | AWS `eu-central-2`, Azure `switzerlandnorth`, GCP `europe-west6` |
| `container_image` | `string` | required | Container image URI (pinned digest recommended for `prod`) |
| `container_port` | `number` | `8080` | Exposed application port |
| `cpu` | `number` | `256` / `0.5` / `"1"` | Provider-native unit (clearly typed per module) |
| `memory_mb` | `number` | `512` | Memory allocation in MiB (converted per provider) |
| `min_instances` | `number` | `1` (`0` in `dev` OK) | Minimum running instances / replicas |
| `max_instances` | `number` | `4` | Maximum scaling ceiling (`>= min_instances`) |
| `secret_names` | `list(string)` | `[]` | Secret shell names created with least-privilege read access (no secret values in state!) |
| `log_retention_days` | `number` | `14` (`dev`/`staging`), `90` (`prod`) | Managed log retention |
| `tags` | `map(string)` | `{}` | Merged with mandatory `managed_by`, `environment`, and `service` tags/labels |

## Outputs

| Output | Description |
| --- | --- |
| `region` | Target deployment region |
| `network_id` | Provider network ID (VPC / VNet) |
| `identity_id` | Dedicated workload identity ARN / resource ID / email |
| `secret_ids` | Map of `secret_name => provider secret ID/ARN` |
| `service_id` | Managed compute service ID (ECS Service / Container App / Cloud Run v2) |
| `effective_tags` | Final merged tags/labels applied to resources |

## Guardrails Baked Into Every Module
1. **No secret values in HCL or state:** only empty secret shells are provisioned; populate values out-of-band via CI/OIDC or operator vault.
2. **Swiss data residency defaults:** Zurich regions out of the box across all three clouds.
3. **Least-privilege workload identities:** secret read permissions are scoped strictly to the declared secrets, never broad account/project roles.
4. **Environment-aware safety:** longer log retention in `prod`, Key Vault purge protection in `prod`, deployment rollback/circuit breakers enabled where supported.
