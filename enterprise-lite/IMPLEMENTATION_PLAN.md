# Enterprise-Lite Implementation Plan

## Already completed in the original baselines

- AWS network, EC2, S3, ALB, security controls, verification, idempotence, cleanup, timing trials, and direct Terraform-to-OpenTofu state handoff.
- GCP network, subnet, private versioned storage, verification, idempotence, and cleanup with both tools.

## New implementation in this isolated directory

### AWS

- Public/private subnet separation.
- No-NAT private application tier.
- S3 gateway endpoint.
- Workload IAM role and instance profile.
- Least-privilege bucket access.
- Launch template and one-instance Auto Scaling Group.
- Storage lifecycle policy.
- Enterprise-specific deployment and cleanup verification.

### GCP

- Separate Free Tier eligible regional environment.
- Keyless service account.
- Least-privilege bucket role.
- Storage lifecycle policy.
- Internal-only firewall rule.
- Optional private `e2-micro`, disabled by default.
- Enterprise-specific deployment and cleanup verification.

## Completion status

- Formatting, initialization, and static validation are implemented for both
  tools in CI.
- The AWS OpenTofu pilot and GCP OpenTofu pilot completed successfully.
- The formal AWS comparison contains 10 successful complete trials per tool.
- Every included trial passed deployment verification, idempotence, destroy,
  and cleanup checks.
- The processed trial dataset and ten-trial summary are committed under
  `experiments/results/processed/`.
- Plans, state, credentials, raw logs, and real variable files remain excluded
  from version control.

## Thesis comparison

Keep the original three-trial baseline dataset as supporting development and
state-handoff evidence. Report the ten-trial enterprise-lite AWS case as the
principal operational result because it tests compatibility across identity,
private networking, replaceable compute, and lifecycle governance.
