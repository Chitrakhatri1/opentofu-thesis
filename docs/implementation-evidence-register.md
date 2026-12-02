# Implementation Evidence Register

This register maps the final thesis claims to committed implementation and
sanitized evidence. Raw logs, state, credentials, plans, account identifiers,
and machine-specific paths remain excluded from version control.

## 1. AWS baseline and state handoff

| Claim | Verified result | Repository evidence |
|---|---|---|
| Common source | Terraform and OpenTofu used the same AWS root configuration and modules. | `environments/aws-baseline/`, `modules/` |
| Baseline lifecycle | Three successful supporting trials per tool completed apply, verification, idempotence, destroy, and cleanup. | `experiments/results/processed/comparison.csv`, `analysis.md` |
| Direct state handoff | Terraform created 19 managed resources; OpenTofu read the same state and outputs and returned a no-change plan. | `docs/migration-log.md` |
| Cross-tool lifecycle control | OpenTofu destroyed the resources created by Terraform and the final state was empty. | `docs/migration-log.md` |
| Migration consideration | OpenTofu translated provider-registry lock metadata while preserving AWS provider 5.100.0. | `docs/migration-log.md` |

The three-trial baseline is retained as supporting development and migration
evidence. It must not be confused with the final ten-trial enterprise result.

## 2. Enterprise-lite AWS comparison

| Evidence | Terraform | OpenTofu |
|---|---:|---:|
| Included successful complete trials | 10 | 10 |
| Successful live verifications | 10 | 10 |
| No-change idempotence plans | 10 | 10 |
| Successful destroys | 10 | 10 |
| Successful cleanup checks | 10 | 10 |

The same source created 29 managed runtime resource instances per trial. The
verification covered private addressing, workload identity, load-balancer
target health, HTTP behavior, S3 public-access controls, and versioning.

| Phase | Terraform median, s | OpenTofu median, s |
|---|---:|---:|
| Initialize | 1.086 | 11.492 |
| Validate | 2.042 | 1.538 |
| Plan | 3.926 | 2.956 |
| Apply | 162.366 | 166.749 |
| Live verification | 27.807 | 27.648 |
| Idempotence plan | 6.661 | 5.444 |
| Destroy | 364.308 | 362.233 |
| Cleanup verification | 2.048 | 2.063 |
| Complete lifecycle | 571.063 | 580.087 |

The complete-lifecycle median was 1.58% higher for OpenTofu in the combined
dataset. A same-commit sensitivity check over the seven new trials per tool
reduced that difference to 0.17%. The supported conclusion is functional
equivalence for the tested case, not general speed superiority.

Evidence:

- `enterprise-lite/RESULTS.md`
- `experiments/results/processed/enterprise-comparison.csv`
- `experiments/results/processed/enterprise-10-trial-summary.md`
- `enterprise-lite/aws/`

## 3. Multi-cloud extensibility

| Claim | Verified result | Repository evidence |
|---|---|---|
| GCP baseline deployment | Terraform and OpenTofu both completed validation, deployment, verification, idempotence, destroy, and cleanup. | `gcp-provider/implementation-log.md` |
| Enterprise GCP extension | One later Terraform run and one later OpenTofu run each created six network, firewall, identity/IAM, and storage instances, passed the corrected live property verifier, produced a no-change plan, destroyed the instances, and passed cleanup. Optional compute was disabled. | `enterprise-lite/RESULTS.md`, `enterprise-lite/gcp/` |
| Common tool source | No Terraform-specific or OpenTofu-specific GCP resource copy was required. | `enterprise-lite/gcp/` |
| Reused conventions | Module boundaries, typed interfaces, naming, metadata intent, lifecycle, CI, verification, and cleanup patterns were reused. | `enterprise-lite/CROSS_PROVIDER_REUSE.md` |

AWS and GCP resource blocks remain provider-specific. The result supports
standardized engineering conventions and workflows across providers, not
literal provider-neutral resource definitions. The GCP lifecycles are bounded
pilots, not a second ten-trial performance comparison or an application test.

## 4. Hybrid-lite simulation

| Claim | Verified result | Repository evidence |
|---|---|---|
| Local hybrid topology | OpenTofu manages separate private-side and cloud-side Docker networks with a dual-connected gateway. | `hybrid-lite/environments/hybrid-lite/` |
| Controlled path | Automated verification confirms that the private client reaches the cloud-side service through the gateway. | `hybrid-lite/scripts/verify-deployment.sh` |
| Isolation | Direct cross-zone access remains unavailable. | `hybrid-lite/RESULTS.md` |
| Cleanup | Automated cleanup verification confirms that managed containers and networks are absent. | `hybrid-lite/scripts/verify-cleanup.sh` |

This is a supplementary local simulation. It is not presented as a production
VPN, private data center, or fully deployed hybrid-cloud platform.

## 5. Reproducibility and continuous validation

- `.github/workflows/validate.yml` validates the final AWS baseline,
  enterprise-lite AWS/GCP, GCP baseline, and hybrid-lite configurations with
  Terraform and OpenTofu as applicable.
- `experiments/scripts/` and `enterprise-lite/aws/scripts/` contain the trial
  automation and independent deployment/cleanup checks.
- `docs/experiment-protocol.md` defines the inclusion and lifecycle rules.
- `docs/metric-definitions.md` defines timing, success, idempotence, and cleanup
  measures.
- `experiments/results/processed/` contains the sanitized trial datasets and
  analysis. Raw private evidence remains local under the ignored `raw/` path.

## 6. Scope boundary

An Azure deployment was attempted during provider selection but was blocked by
Free Trial subscription restrictions. Azure code is not part of the final
evaluated artifact. The final empirical implementation consists of AWS, GCP,
and the supplementary Docker hybrid-lite simulation.
