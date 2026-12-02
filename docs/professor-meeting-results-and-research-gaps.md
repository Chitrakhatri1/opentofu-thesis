# Professor Meeting: Implementation and Results Summary

## Thesis title

**Development and Evaluation of an Infrastructure-as-Code Strategy with
OpenTofu for Multi-Cloud and Hybrid Environment Management**

## Research focus

The thesis evaluates a company migration scenario: an organization already has
Terraform-compatible infrastructure definitions and wants to determine whether
OpenTofu can use the same source and state while preserving a repeatable
deployment workflow. The empirical artifact covers AWS and GCP, with a small
Docker-based hybrid simulation used only as supplementary evidence.

The implementation addresses three questions:

1. What compatibility issues and configuration changes arise when existing
   Terraform configuration and Terraform-created state are used with OpenTofu?
2. Under controlled conditions, how do Terraform and OpenTofu compare in
   deployment success, execution time, live verification, idempotence, and
   cleanup?
3. What provider-specific effort and duplication are required to extend the
   solution from AWS to GCP while retaining standardized interfaces and
   lifecycle workflows?

## Development sequence

### 1. AWS baseline

The first artifact implemented a modular AWS environment containing a VPC, two
public subnets, routing, one EC2 web instance, an Application Load Balancer,
security groups, and a protected S3 bucket. Terraform and OpenTofu executed the
same root configuration and modules.

The baseline established the experiment lifecycle and produced three
supporting successful trials per tool. Those measurements remain in
`experiments/results/processed/analysis.md`; they are not the final enterprise
performance sample.

### 2. Direct Terraform-to-OpenTofu state handoff

Terraform created the baseline infrastructure and state. OpenTofu then selected
the same workspace, read the same 20 state addresses and outputs, and returned
detailed plan exit code `0` with no proposed changes. OpenTofu subsequently
destroyed the 19 Terraform-created managed resources. No infrastructure source
rewrite was required. OpenTofu translated provider-registry lock metadata while
preserving AWS provider 5.100.0.

### 3. Enterprise-lite AWS artifact

The principal artifact extends the baseline with:

- two public and two private subnets;
- a private workload without a public IP address;
- a launch template and one-instance Auto Scaling Group;
- an IAM role and instance profile;
- least-privilege S3 access and an S3 gateway endpoint;
- a protected, encrypted, versioned bucket with lifecycle governance;
- a public Application Load Balancer and health-checked private target; and
- live deployment and independent cleanup verification.

Each deployment creates 29 managed runtime resource instances from five
modules. The Auto Scaling Group is fixed at one instance to test replaceability
and lifecycle control rather than load-based scaling.

### 4. Enterprise-lite GCP extension

The bounded GCP extension applies the same engineering intent using custom
networking, a private-access subnet, firewall control, a keyless service
account, bucket-level IAM, protected versioned Cloud Storage, lifecycle rules,
and optional private compute. Concrete resource blocks are provider-specific,
but repository organization, module boundaries, typed inputs and outputs,
naming intent, verification, idempotence, cleanup, and CI conventions are
reused.

In the later credentialed enterprise-lite GCP pilots, Terraform and OpenTofu
each created and destroyed the same six-resource, compute-disabled
configuration. Each passed live checks of selected network, identity, IAM,
and storage properties, produced a no-change plan, and passed cleanup. These
are one lifecycle per engine, not repeated GCP timing trials or a tested VM.

### 5. Docker hybrid-lite simulation

OpenTofu creates a private-side Docker network, a cloud-side network, isolated
workloads, and a dual-connected gateway. Automated verification demonstrates
the controlled gateway path and direct-network isolation. This is explicitly a
local simulation and not evidence of a production VPN or private data center.

## Final enterprise-lite experiment

The final AWS dataset contains **10 successful complete lifecycle trials per
tool**. The original three successful enterprise trials were combined with
seven additional successful trials executed on 10 November 2026.

Controls:

| Control | Value |
|---|---|
| Terraform | 1.5.7 |
| OpenTofu | 1.10.7 |
| AWS provider | 5.100.0 |
| Region | `eu-central-1` |
| Cache condition | Warm |
| Included successful trials | 10 per tool |
| Managed resource instances | 29 per deployment |
| Tool-specific infrastructure copies | 0 |

The measured lifecycle was:

```text
init -> validate -> plan -> apply -> verify
     -> idempotence -> destroy -> cleanup
```

| Phase | Terraform median (range), s | OpenTofu median (range), s | Observation |
|---|---:|---:|---|
| Initialize | 1.086 (0.999-1.375) | 11.492 (8.864-13.530) | OpenTofu translated Terraform-form lock metadata |
| Validate | 2.042 (1.920-2.337) | 1.538 (1.471-7.173) | OpenTofu median 24.68% lower |
| Plan | 3.926 (3.483-4.715) | 2.956 (2.603-4.100) | OpenTofu median 24.70% lower |
| Apply | 162.366 (157.743-172.399) | 166.749 (158.194-179.440) | OpenTofu median 2.70% higher |
| Live verification | 27.807 (16.521-28.233) | 27.648 (16.748-28.053) | Practically similar |
| Idempotence | 6.661 (6.171-9.043) | 5.444 (5.188-6.773) | OpenTofu median 18.26% lower |
| Destroy | 364.308 (343.997-385.068) | 362.233 (351.417-377.799) | OpenTofu median 0.57% lower |
| Cleanup | 2.048 (1.892-2.262) | 2.063 (1.940-3.234) | Practically similar |
| Complete lifecycle | 571.063 (536.007-601.090) | 580.087 (554.613-602.004) | OpenTofu median 1.58% higher |

| Reliability measure | Terraform | OpenTofu |
|---|---:|---:|
| Included successful complete trials | 10 | 10 |
| Successful live verifications | 10 | 10 |
| No-change idempotence plans | 10 | 10 |
| Successful destroys | 10 | 10 |
| Successful cleanup checks | 10 | 10 |

The same-commit sensitivity check over the seven new trials per tool produced a
complete-lifecycle median difference of only 0.948 seconds (0.17%). AWS service
readiness and deletion dominated the long stages. The defensible conclusion is
bounded functional equivalence, not universal performance superiority.

## Results by research question

### Migration and compatibility

OpenTofu used the Terraform configuration and Terraform-created local state
without rewriting provider resources. The no-change handoff plan and
cross-tool destruction demonstrate compatibility for the tested artifact and
versions. Dependency-lock translation remains a migration step that must be
reviewed and committed deliberately.

### Operational comparison

Both tools achieved 100% success, idempotence, destruction, and cleanup within
the 10 included trials. The complete-lifecycle medians differed by 1.58% in the
combined dataset and 0.17% in the same-commit subset. This supports practical
equivalence for the bounded AWS case.

### Multi-cloud extensibility

AWS and GCP resource blocks cannot be shared literally because the providers
expose different resource models. OpenTofu nevertheless supports one
Terraform-compatible engineering approach across both: common module intent,
typed interfaces, naming, metadata, lifecycle stages, verification, cleanup,
and CI validation.

## Important limitations

- Results come from one AWS region, one execution environment, warm caches, and
  the tested versions.
- The AWS workload contains one Auto Scaling instance and is not a production
  scale test.
- GCP is supporting extensibility evidence, not a second ten-trial benchmark.
- Docker hybrid-lite is a simulation, not production hybrid connectivity.
- Cloud control-plane timing prevents a universal speed conclusion.
- Security controls are verified operationally, but security superiority and
  policy-as-code are not separate empirical comparisons.

## Evidence locations

| Evidence | Location |
|---|---|
| AWS baseline and state-handoff source | `environments/aws-baseline/`, `modules/` |
| Enterprise-lite AWS/GCP source | `enterprise-lite/` |
| Final enterprise results | `enterprise-lite/RESULTS.md` |
| Trial-level enterprise dataset | `experiments/results/processed/enterprise-comparison.csv` |
| Ten-trial analysis | `experiments/results/processed/enterprise-10-trial-summary.md` |
| Supporting baseline analysis | `experiments/results/processed/analysis.md` |
| Cross-provider reuse | `enterprise-lite/CROSS_PROVIDER_REUSE.md` |
| Hybrid-lite implementation and results | `hybrid-lite/` |
| Migration record | `docs/migration-log.md` |
| Metric definitions | `docs/metric-definitions.md` |
| Evidence register | `docs/implementation-evidence-register.md` |
| Continuous validation | `.github/workflows/validate.yml` |
