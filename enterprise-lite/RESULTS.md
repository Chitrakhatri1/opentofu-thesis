# Enterprise-Lite Results

## Purpose

The enterprise-lite case tests whether the Terraform-to-OpenTofu compatibility
observed in the original baseline continues across a more company-relevant AWS
architecture. The artifact adds public/private network separation, replaceable
private compute, workload identity, least-privilege storage access, storage
lifecycle governance, load balancing, and independent live verification.

The AWS case is the principal repeated operational experiment. The GCP case is
a bounded multi-cloud extension, and the Docker hybrid-lite case is a
supplementary local connectivity simulation.

## Final AWS experiment

The final descriptive dataset contains **10 successful complete lifecycle
trials for Terraform and 10 for OpenTofu**. It combines the original three
successful trials per tool with seven additional successful trials per tool
executed on 10 November 2026.

All included trials used:

- the same enterprise-lite `.tf` configuration;
- AWS region `eu-central-1`;
- a warm dependency-cache condition;
- Terraform 1.5.7 or OpenTofu 1.10.7; and
- AWS provider 5.100.0.

Every included trial measured eight stages:

```text
init -> validate -> plan -> apply -> live verification
     -> idempotence plan -> destroy -> cleanup verification
```

A trial was included only when every required stage returned exit code zero.
Complete lifecycle duration was calculated for each trial by adding the eight
measured stages, after which the median of the 10 per-trial totals was reported.

## Combined ten-trial durations

| Phase | Terraform median (range), s | OpenTofu median (range), s | Difference based on medians |
|---|---:|---:|---|
| Initialize | 1.086 (0.999-1.375) | 11.492 (8.864-13.530) | OpenTofu 958.20% higher |
| Validate | 2.042 (1.920-2.337) | 1.538 (1.471-7.173) | OpenTofu 24.68% lower |
| Plan | 3.926 (3.483-4.715) | 2.956 (2.603-4.100) | OpenTofu 24.70% lower |
| Apply | 162.366 (157.743-172.399) | 166.749 (158.194-179.440) | OpenTofu 2.70% higher |
| Live verification | 27.807 (16.521-28.233) | 27.648 (16.748-28.053) | OpenTofu 0.57% lower |
| Idempotence plan | 6.661 (6.171-9.043) | 5.444 (5.188-6.773) | OpenTofu 18.26% lower |
| Destroy | 364.308 (343.997-385.068) | 362.233 (351.417-377.799) | OpenTofu 0.57% lower |
| Cleanup verification | 2.048 (1.892-2.262) | 2.063 (1.940-3.234) | OpenTofu 0.76% higher |
| Complete lifecycle | 571.063 (536.007-601.090) | 580.087 (554.613-602.004) | OpenTofu 1.58% higher |

The percentage was calculated as:

```text
(Terraform median - OpenTofu median) / Terraform median * 100
```

A positive result from this formula means that the OpenTofu median was lower;
a negative result means that it was higher. The table states the direction in
words to avoid ambiguity.

## Reliability and correctness

| Reliability measure | Terraform | OpenTofu |
|---|---:|---:|
| Included successful complete trials | 10 | 10 |
| Successful live deployment verifications | 10 | 10 |
| No-change idempotence plans (exit code `0`) | 10 | 10 |
| Successful destroys | 10 | 10 |
| Successful final cleanup checks | 10 | 10 |

Every included deployment passed checks for:

- a private Auto Scaling workload instance with no public IP address;
- an attached IAM instance profile;
- a healthy load-balancer target and expected HTTP response;
- all four S3 public-access-block settings; and
- enabled S3 versioning.

Every included post-apply plan returned detailed exit code `0`. Every included
trial destroyed all 29 managed runtime resource instances and passed the
independent cleanup verifier. After the final trials, both tool workspaces
contained zero managed instances.

## Excluded attempts

Three Terraform attempts are retained in the processed audit dataset but are
excluded from the 10 complete observations:

- Trial 01 was an early verifier pilot before HTTP-readiness retry behavior was
  established.
- Trial 04 stopped during planning after the AWS SSO credential expired; no
  infrastructure was applied.
- The first trial 06 attempt was stopped after apply because the local HTTP
  allowlist contained an old public IP. Its resources were destroyed and
  cleanup was verified before `06-repeat` was executed successfully.

These are harness or credential events, not failures of Terraform to represent
the architecture. They remain visible rather than being silently deleted.

## Interpretation

OpenTofu initialization includes repeated translation of the committed
Terraform-form dependency-lock metadata. The higher initialization median is
therefore an observed cost of this migration-oriented workflow, not a general
claim that OpenTofu always initializes more slowly.

Apply, verification, destruction, and complete-lifecycle medians were close.
AWS load-balancer readiness, Auto Scaling health, target draining, and resource
deletion dominated the longer stages. A same-commit sensitivity check over the
seven new trials per tool produced complete-lifecycle medians that differed by
only 0.948 seconds (0.17%). The strongest result is therefore functional
equivalence for the tested architecture, rather than universal speed
superiority by either tool.

## Supporting multi-cloud evidence

The original GCP enterprise-lite OpenTofu pilot created six network, firewall,
identity, IAM, and storage resource instances with compute disabled. On
2 December 2026, the same infrastructure source was run again in isolated
local workspaces with **Terraform 1.5.7** and **OpenTofu 1.10.7**, using Google
provider **7.46.1**, project `opentofu-thesis`, and region `us-central1`.
Each tool independently planned and created six resources, passed the live
deployment verifier, produced a no-change plan with detailed exit code `0`,
destroyed six resources, and left empty state. A separate GCP API-based
cleanup check confirmed that the named network, subnet, firewall, bucket, and
service account were absent after each run. No VM was deployed.

| GCP enterprise-lite repeat, 2 December 2026 | Terraform | OpenTofu |
|---|---:|---:|
| Resources planned and created | 6 | 6 |
| Live deployment verification | Passed | Passed |
| No-change plan exit code | 0 | 0 |
| Resources destroyed | 6 | 6 |
| Final state addresses | 0 | 0 |
| Independent cleanup verification | Passed | Passed |

The verifier was corrected during the Terraform pilot after its first run
looked for bucket fields under the wrong `gcloud` output names. The corrected
check tests the VPC, private-access subnet, firewall, service account, bucket
uniform access, public-access prevention, versioning, and bucket IAM grant.
The first verifier failure was a test-script defect, not a deployment failure;
the corrected live check passed for both tools. The cleanup check was also
changed to use list APIs so an authentication or API error cannot be mistaken
for successful resource deletion.

The live verifier checks that the named firewall rule exists; it does not
inspect its allowed port or source range, send traffic through it, or test a
storage operation as the service account. The no-change plan output was saved,
but its shell exit code was observed during execution rather than written to
a separate exit-code file. On 2 December 2026, the preserved local Terraform
and OpenTofu workspaces were rechecked with `terraform state list` and
`tofu state list`, respectively. Both commands exited successfully and listed
no state addresses. This recheck concerns local state; the separate cleanup
verifier checks selected resources through GCP APIs.

This adds a credentialed Terraform GCP lifecycle and independently repeated
OpenTofu live verification to the earlier static CI checks. It is still a
bounded second-provider test, **not** a ten-trial GCP performance benchmark
or evidence that GCP compute and application serving were tested. The raw
plans and lifecycle logs are stored locally under
`experiments/results/raw/gcp-enterprise-lite-terraform-pilot-2026-12-02/`
and `experiments/results/raw/gcp-enterprise-lite-tofu-repeat-2026-12-02/`;
these directories are intentionally excluded from Git because raw logs can
contain account and resource identifiers.

The detailed trial inventory, ranges, exclusion rules, and same-commit check
are recorded in
`experiments/results/processed/enterprise-10-trial-summary.md`. Trial-level
data are stored in `experiments/results/processed/enterprise-comparison.csv`.

## Scope boundary

The enterprise-lite artifact is company-inspired but bounded. It does not
reproduce managed firewalls, Virtual WAN, production VPN, virtual desktops,
premium profile storage, monitoring platforms, or a Windows-domain estate.
The Docker case simulates a private and cloud-side network locally and is not
claimed as production hybrid-cloud validation.
