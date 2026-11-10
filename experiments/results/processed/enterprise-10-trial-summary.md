# Enterprise-lite 10-trial results

## Experiment scope

The final descriptive dataset contains 10 successful complete lifecycle trials
for Terraform and 10 for OpenTofu. It combines the three previously completed
trials per tool with seven additional trials per tool executed on 10 November
2026. Every included trial used AWS `eu-central-1`, the warm-cache condition,
the same enterprise-lite configuration, Terraform 1.5.7 or OpenTofu 1.10.7,
and AWS provider 5.100.0.

Each complete trial measured initialization, validation, creation planning,
application, live deployment verification, a second idempotence plan,
destruction, and final cleanup verification. Complete lifecycle duration is
calculated for each trial by adding these eight measured phases; the reported
lifecycle value is the median of the 10 per-trial totals.

The percentage is calculated as:

`(Terraform median - OpenTofu median) / Terraform median * 100`

A positive value means that the OpenTofu median was lower. A negative value
means that the OpenTofu median was higher. These are descriptive results for
this experiment, not evidence of universal tool superiority.

## Combined 10-trial results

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

The OpenTofu initialization result includes its repeated translation of the
committed Terraform-form provider lock metadata. It should therefore be
reported as an observed workflow cost under this experimental design, not as a
general claim that OpenTofu initialization is always slower.

Apply and complete-lifecycle differences were small compared with the time
spent waiting for AWS. In particular, load-balancer readiness, Auto Scaling
health, target draining, and deletion dominated both tools. The experiment
therefore supports functional equivalence more strongly than a claim that one
tool is universally faster.

## Reliability and correctness evidence

| Reliability measure | Terraform | OpenTofu |
|---|---:|---:|
| Included successful complete trials | 10 | 10 |
| Successful live deployment verifications | 10 | 10 |
| No-change idempotence plans (exit code 0) | 10 | 10 |
| Successful destroys | 10 | 10 |
| Successful final cleanup checks | 10 | 10 |

Every included deployment passed checks for a private workload instance,
attached workload identity, healthy load-balancer target, HTTP response,
blocked public S3 access, and enabled bucket versioning. Every included second
plan returned exit code 0, meaning that neither tool proposed a change after
its successful apply. Every included trial destroyed all 29 managed runtime
resource instances and passed the AWS cleanup verifier.

After the last trial, the Terraform and OpenTofu workspace state files each
contained zero managed instances, and the independent AWS cleanup check passed.

## Execution audit and exclusions

The raw audit trail also retains three Terraform attempts that are not included
in the 10 complete-duration observations:

- Trial 01 was an early verification-pilot failure before the HTTP readiness
  retry behavior was established.
- Trial 04 failed during planning because the AWS SSO credential had expired;
  no infrastructure was applied.
- The first trial 06 attempt was stopped after apply when the local HTTP
  allowlist still contained an old public IP. Its 29 temporary resources were
  destroyed and cleanup was verified before `06-repeat` was run successfully.

These attempts are preserved rather than silently deleted. They represent
experiment-harness or credential failures, not evidence that Terraform could
not express or manage the tested architecture. The reliability table above is
therefore explicitly a result for the 10 included complete trials, not a claim
that every recorded attempt succeeded.

## Same-commit sensitivity check

The seven new successful trials per tool were all executed from Git commit
`7e375fbb579067bb6eb53ab4769ed22b2adb204e`. Their medians provide a useful
check because the earlier three observations came from earlier experiment
commits.

| Phase | Terraform median, s | OpenTofu median, s | Difference based on medians |
|---|---:|---:|---|
| Initialize | 1.082 | 11.671 | OpenTofu 978.65% higher |
| Validate | 2.115 | 1.550 | OpenTofu 26.71% lower |
| Plan | 3.994 | 2.963 | OpenTofu 25.81% lower |
| Apply | 167.770 | 169.350 | OpenTofu 0.94% higher |
| Live verification | 27.820 | 27.845 | OpenTofu 0.09% higher |
| Idempotence plan | 6.647 | 5.448 | OpenTofu 18.04% lower |
| Destroy | 373.692 | 364.049 | OpenTofu 2.58% lower |
| Cleanup verification | 2.075 | 2.116 | OpenTofu 1.98% higher |
| Complete lifecycle | 574.518 | 575.466 | OpenTofu 0.17% higher |

The same-commit complete-lifecycle medians differ by only 0.948 seconds
(0.17%). This reinforces the interpretation that, for this AWS case, cloud
service timing dominated and the two IaC tools had practically similar total
lifecycle duration.

