# Enterprise-Lite Terraform and OpenTofu Evaluation for Professor Meeting

## 1. Thesis focus

### Proposed title

**Applied Evaluation of Terraform-to-OpenTofu Migration Using an Enterprise-Lite Multi-Cloud Infrastructure**

### Practical problem

The thesis studies a realistic company scenario. A company already manages modular infrastructure with Terraform and wants to evaluate OpenTofu as an alternative Infrastructure-as-Code (IaC) solution without rewriting its existing definitions or losing compatibility with established workflows. The main evaluated artifact is now the **enterprise-lite architecture**, which transfers professional patterns from the professor-provided Azure reference into bounded AWS and GCP implementations.

The implementation evaluates whether:

- existing Terraform configuration and state can be used by OpenTofu;
- both tools can deploy the same enterprise-style AWS infrastructure reliably;
- the same engineering approach can be extended from AWS to GCP; and
- common module interfaces and operational processes can be standardized even when cloud resources remain provider-specific.

The original baseline established the technical foundation of the study. In AWS, it implemented a modular VPC with two public subnets, one EC2 web server, an Application Load Balancer, and a protected S3 bucket. It was used to develop the repeatable deployment workflow, compare Terraform and OpenTofu, and complete the direct state-handoff experiment in which OpenTofu adopted infrastructure and state created by Terraform. A smaller GCP baseline then demonstrated that the same modular workflow could be extended to a second cloud provider.

The enterprise-lite implementation was developed separately so that the validated baseline and its evidence remained unchanged. It extends the AWS architecture with two private workload subnets, an EC2 IAM role and instance profile, least-privilege S3 permissions, an S3 gateway endpoint, a launch template, a one-instance Auto Scaling Group, storage lifecycle management, and stronger live deployment checks. The EC2 workload has no public IP and is reached only through the load balancer. A corresponding bounded GCP enterprise-lite implementation adds custom networking, private access, a keyless service account, bucket-level IAM, firewall controls, protected versioned storage, lifecycle management, and optional private compute. The AWS enterprise-lite case is the primary operational experiment, while the GCP case provides supporting evidence of multi-cloud extensibility.

This structure keeps the company migration scenario central and gives each research question measurable evidence: the baseline supports Terraform-to-OpenTofu migration and state compatibility, the AWS enterprise-lite trials support the operational comparison, and the GCP implementations support the multi-cloud extension analysis. The scope remains deliberately focused; it does not attempt a separate policy-as-code or broad security evaluation. The study evaluates multi-cloud infrastructure across AWS and GCP, but it does not claim hybrid-cloud validation because no private or on-premises environment was connected to either public cloud.

## 2. Research questions

### Main research question

> How does OpenTofu compare with Terraform when migrating, deploying, and extending a representative Infrastructure-as-Code solution across AWS and GCP?

### RQ1 - Migration and compatibility

> What compatibility issues and configuration changes arise when an existing Terraform configuration and Terraform-created state are used with OpenTofu?

This evaluates whether a company can move an existing Terraform codebase and state to OpenTofu. It measures required source-code changes, state readability, provider compatibility, dependency-lock changes, warnings, and the result of an OpenTofu plan against Terraform-created infrastructure.

### RQ2 - Operational comparison

> Under controlled conditions, how do Terraform and OpenTofu compare in deployment success, execution time, verification, idempotence, and cleanup?

This compares the same AWS configuration, provider version, region, computer, cache condition, commands, and verification rules. The aim is to establish bounded functional equivalence and describe observed timing differences, not to claim that either tool is universally faster.

### RQ3 - Multi-cloud extensibility

> What provider-specific effort and duplication are required to extend the solution from AWS to GCP while retaining standardized module interfaces and deployment workflows?

This separates what can be standardized across providers from what must be rewritten. AWS and GCP use different resource schemas, but the study evaluates whether repository organization, module boundaries, typed variables, outputs, naming, metadata, lifecycle steps, and verification patterns can remain consistent.

## 3. Research methodology

The work is an applied **Design Science Research** study supported by a controlled comparative experiment and a systematic literature review.

The designed artifact consists of:

- a modular AWS baseline and direct Terraform-to-OpenTofu migration case;
- a 29-resource-instance AWS enterprise-lite implementation derived from industry patterns;
- a bounded GCP enterprise-lite extension for network, identity, IAM, firewall, and protected storage;
- scripts for repeatable deployment, verification, idempotence, destruction, and cleanup;
- a CI workflow for non-credentialed validation;
- a Terraform-to-OpenTofu state-handoff procedure; and
- processed results and traceable evidence logs.

The evaluation uses observable measures instead of the broad term “effectiveness.”

| Criterion | Measurement |
|---|---|
| Configuration compatibility | Required source-code changes and observed warnings |
| State compatibility | Whether OpenTofu reads Terraform-created state, addresses, and outputs |
| Deployment success | Successful complete trials divided by included trials |
| Execution time | Wall-clock seconds for each lifecycle phase |
| Verification | Expected web response, healthy load-balancer target, and storage controls |
| Idempotence | A second plan proposes no infrastructure changes |
| Cleanup | Destroy succeeds and managed state/resources are absent |
| Extensibility | Reusable conventions versus provider-specific code and issues |
| Reproducibility | Fixed versions, commands, commit identifiers, scripts, and saved results |

Security controls are present in the artifact, but security superiority and policy-as-code are not separate empirical research questions. The manual-provisioning baseline is also removed because the original plan did not define a controlled, repeatable measurement procedure and the professor advised focusing the study.

## 4. Implementation and evaluation phases

### Phase 1 - AWS reference infrastructure

The first phase created a representative AWS environment in `eu-central-1`. It contains:

- one VPC;
- two public subnets in separate availability zones;
- an internet gateway, route table, and route associations;
- one EC2 instance running an Apache demonstration page;
- EC2 and load-balancer security groups;
- one Application Load Balancer, HTTP listener, target group, and target attachment; and
- one S3 bucket with ownership controls, public-access blocking, AES-256 encryption, and versioning.

The configuration is divided into `network`, `compute`, `storage`, and `load-balancer` modules. The root environment connects the modules and exposes outputs such as the VPC ID, instance URL, load-balancer URL, and bucket name.

This phase established the artifact used for both the operational comparison and migration experiment.

### Phase 2 - Modularization and reproducibility

Typed variables, outputs, version constraints, a dependency lock file, consistent resource tags, separate workspaces, and separate tool data directories were added. Terraform and OpenTofu therefore executed the same `.tf` source files without maintaining an OpenTofu-specific copy.

The controlled lifecycle was:

```text
init -> validate -> plan -> apply -> verify -> idempotence plan -> destroy -> cleanup verification
```

Each phase saved its duration and exit code. A trial was included as successful only when all required phases completed successfully.

### Phase 3 - Automated AWS comparison

The experiment runner executed three complete warm-cache trials with Terraform and three with OpenTofu. The important commands represented in the runner were:

```bash
terraform init
terraform validate
terraform plan -out=terraform.tfplan
terraform apply terraform.tfplan
terraform plan -detailed-exitcode
terraform destroy
```

The same lifecycle was executed with the `tofu` command for OpenTofu.

| Command | Purpose | Expected result |
|---|---|---|
| `init` | Initialize providers and modules | Exit code `0` |
| `validate` | Check syntax and internal validity | Exit code `0` |
| `plan` | Calculate intended infrastructure changes | Expected creation plan |
| `apply` | Create the saved plan | All resources created |
| verification script | Test the infrastructure and storage controls | All checks pass |
| `plan -detailed-exitcode` | Test idempotence after apply | Exit code `0`, meaning no changes |
| `destroy` | Remove managed infrastructure | All managed resources destroyed |
| cleanup script | Check state and cloud inventory | No experiment resources remain |

### Phase 4 - CI/CD integration

GitHub Actions was added to run formatting, initialization, and validation without cloud credentials or billable deployment. The original AWS, GCP, and Azure configurations plus the AWS and GCP enterprise-lite environments are checked with Terraform and OpenTofu. Shell syntax is also checked for the experiment and verification scripts. The final pushed workflow completed successfully with all 11 jobs passing, including Enterprise AWS Terraform/OpenTofu and Enterprise GCP Terraform/OpenTofu validation.

Credentialed cloud apply and destroy operations remain controlled local experiments because they depend on cloud accounts, can incur cost, and require immediate cleanup.

### Phase 5 - Multi-cloud extension

Azure was attempted first. Authentication and static validation worked, but the free-trial subscription rejected basic resource creation in the tested regions with `RequestDisallowedByAzure`. This is an external subscription constraint and is not counted as a Terraform or OpenTofu failure.

GCP was then used as the deployable second provider. The bounded GCP artifact contains:

- one custom VPC network;
- one regional subnet with Private Google Access; and
- one private, versioned Cloud Storage bucket with uniform bucket-level access and public-access prevention.

Terraform and OpenTofu both completed validation, apply, deployment verification, idempotence, destroy, and cleanup. Both idempotence plans returned exit code `0`, and cleanup verification reported that the network and bucket were absent.

The GCP extension contains 13 `.tf` files and approximately 261 lines. It demonstrates that the engineering method can be standardized across providers, but it does not claim that AWS resource blocks are directly reusable for GCP.

### Phase 6 - Direct Terraform-to-OpenTofu state handoff

This experiment directly tests the company migration scenario in RQ1.

#### Objective

Terraform first creates the AWS infrastructure and state. OpenTofu then uses the same configuration, workspace, and Terraform-created state. A successful handoff requires OpenTofu to recognize the existing resources and produce a no-change plan rather than proposing replacement infrastructure.

#### Procedure and commands

Terraform created the infrastructure in the `state-handoff-2` workspace:

```bash
terraform workspace select state-handoff-2
terraform plan -out=state-handoff-2-terraform.tfplan
terraform apply state-handoff-2-terraform.tfplan
terraform state list
terraform output
```

Purpose: create the reference AWS environment, confirm the state inventory, and record the outputs. Terraform state contained 20 addresses: 19 managed resources and one AMI data source.

The state was protected before changing tools:

```bash
cp terraform.tfstate.d/state-handoff-2/terraform.tfstate \
  ../../experiments/results/raw/state-handoff-2/terraform-before-opentofu.tfstate

shasum -a 256 terraform.tfstate.d/state-handoff-2/terraform.tfstate
```

Purpose: preserve the exact pre-migration state and record a checksum for evidence integrity. The recorded SHA-256 checksum was:

```text
c5714be6ab43666eb655d5c39e06cc799b3a3aac0c5402170c6da73b4706f1ae
```

OpenTofu was then initialized and pointed to the same workspace and state:

```bash
tofu init
tofu workspace select state-handoff-2
tofu state list
tofu output
```

Purpose: test whether OpenTofu could initialize the provider and understand the state written by Terraform. OpenTofu listed the same 20 addresses and returned the same VPC, subnet, EC2, ALB, and S3 outputs.

The decisive compatibility test was:

```bash
tofu plan -detailed-exitcode -no-color \
  > ../../experiments/results/raw/state-handoff-2/opentofu-handoff-plan.txt 2>&1
echo $?
```

Purpose: compare the Terraform-created state and live AWS infrastructure with the unchanged configuration. With `-detailed-exitcode`, exit code `0` means no changes, `1` means an error, and `2` means that changes are proposed.

#### Result

OpenTofu returned exit code `0` and reported:

```text
No changes. Your infrastructure matches the configuration.
```

This is the strongest direct migration result in the thesis. It shows that, for the tested AWS artifact and tool/provider versions, OpenTofu could read Terraform-created state and manage the same live resources without changing the infrastructure source code.

During `tofu init`, OpenTofu translated the provider registry lock entry from `registry.terraform.io/hashicorp/aws` to `registry.opentofu.org/hashicorp/aws`. The AWS provider version remained `5.100.0`, but hashes were rewritten because the provider distributions were not byte-for-byte identical. This is a migration consideration, not an infrastructure compatibility failure.

Finally, OpenTofu destroyed the infrastructure created by Terraform:

```bash
tofu destroy
tofu state list
```

OpenTofu reported `Destroy complete! Resources: 19 destroyed.` The local handoff state was empty afterward. This demonstrates lifecycle control across the tool boundary: Terraform created the resources, OpenTofu adopted the state without changes, and OpenTofu removed the resources.

An earlier handoff attempt was interrupted when the live AWS resources disappeared before the final plan. Its cause was not established, so it is retained as an excluded pilot and is not used as successful migration evidence. Repeating the experiment with explicit workspaces, an immediate state backup, checksum, saved outputs, and a fixed command order produced the valid result above.

### Phase 7 - Enterprise-lite multi-cloud case

![Enterprise-lite AWS/GCP architecture, controlled lifecycle, and median-duration results](images/enterprise-lite-architecture-lifecycle-results.png)

The professor-provided Azure project was treated as an industry reference rather than copied feature for feature. Its principal patterns were separated networking, private workloads, workload identity, least-privilege access, replaceable compute, protected storage, lifecycle governance, and post-deployment automation. Expensive Azure Firewall, Virtual WAN, VPN, virtual desktop, premium profile-storage, monitoring, and Windows-domain services were deliberately excluded. A separate `enterprise-lite/` directory preserves the earlier baseline and makes the extension independently reproducible.

#### AWS enterprise-lite architecture

The AWS case is the primary enterprise experiment. It creates 29 managed resource instances from 25 source resource blocks and one AMI data source. The root configuration composes five modules:

| Module | Implemented capability | Enterprise purpose |
|---|---|---|
| Network | VPC, two public subnets, two private subnets, separate route tables, Internet Gateway, S3 gateway endpoint | Separate public entry points from private workloads and avoid a paid NAT Gateway |
| Identity | EC2 IAM role, restricted S3 policy, instance profile | Use workload identity instead of embedded cloud credentials |
| Storage | Private S3 bucket, ownership enforcement, public-access block, AES-256 encryption, versioning, seven-day non-current-version expiry | Protect data and demonstrate lifecycle governance |
| Load balancer | Restricted security group, public ALB, listener, target group, HTTP health check | Provide one controlled public entry point and route only to healthy targets |
| Compute | Workload security group, launch template, encrypted disk, one-instance Auto Scaling Group | Represent private and replaceable compute rather than a manually maintained server |

The EC2 workload has no public IP address. Its security group accepts port 80 only from the load balancer security group. The Auto Scaling Group is deliberately fixed at one `t3.micro`; this tests template-based replacement and lifecycle management, not load-based scaling. The launch template starts a small deterministic web service used only for infrastructure verification.

#### What the AWS verification proves

The deployment verifier does not accept a successful `apply` as sufficient evidence. It waits for an Auto Scaling instance and a healthy load-balancer target, confirms that the instance has no public IP, confirms that an IAM instance profile is attached, checks all four S3 public-access-block flags, checks bucket versioning, and requests the load-balancer URL for the expected page text. The second plan must return detailed exit code `0`, meaning no changes are required. Destroy must succeed, after which independent AWS queries must find zero tagged enterprise VPCs, zero active enterprise instances, and zero enterprise load balancers.

The experiment does not claim to have tested load-based scaling or application-level S3 transfer from the instance. The S3 endpoint and IAM policy were created and inspected, while the live verification covered the attached identity, storage controls, target health, private addressing, and end-to-end HTTP path.

#### Controlled Terraform/OpenTofu experiment

The formal runner performs the same eight measured stages for both tools:

```text
init -> validate -> plan -> apply -> verify -> idempotence -> destroy -> cleanup
```

A run is included only when every stage returns exit code zero. Three Terraform trials and three OpenTofu trials met that rule. An early verifier pilot and an expired-SSO attempt are retained as excluded evidence rather than mixed into the successful timing sample.

#### GCP enterprise-lite extension

The GCP case implements the same architectural intent through four modules: custom networking, protected Cloud Storage, a keyless service account with bucket-level IAM, and optional private compute. The completed OpenTofu pilot deployed six network, subnet, firewall, identity/IAM, and storage resource instances with compute disabled, produced a no-change idempotence result, destroyed all six resources, and passed cleanup verification. Terraform and OpenTofu both pass enterprise GCP initialization and validation in GitHub Actions.

GCP is therefore a bounded second-provider extension, not a feature-for-feature copy of AWS. It does not have formal three-run timing groups, a deployed VM, or a load balancer. The stronger operational comparison belongs to AWS; the GCP evidence supports extensibility of structure, security intent, and workflow.

#### Reuse and provider-specific effort

Cross-provider analysis counted 25 Terraform-language files and 571 lines in AWS, compared with 21 files and 303 lines in GCP. AWS contains 25 provider resource blocks and GCP seven. There are zero Terraform-specific versus OpenTofu-specific resource-code forks: Terraform and OpenTofu consume the same AWS files and the same GCP files. Concrete resource blocks remain provider-specific, but module composition, naming, typed inputs and outputs, workload-identity intent, storage protection, lifecycle workflow, idempotence, and cleanup conventions are reused.

## 5. Results

### 5.1 Primary result: AWS enterprise-lite comparison

| Experimental control | Value |
|---|---|
| Terraform version | `1.5.7` |
| OpenTofu version | `1.10.7` |
| AWS provider | `5.100.0` |
| Region | `eu-central-1` |
| Cache condition | Warm |
| Included trials | 3 per tool |
| Managed resource instances per deployment | 29 |
| Tool-specific infrastructure copies | 0 |

Each duration is wall-clock time from immediately before the command began until it ended, including local processing, network communication, AWS API work, and AWS-managed waiting. The three successful values were sorted and the middle value was reported as the median. The range shows the lowest and highest successful measurement.

| Phase | Terraform median (range), s | OpenTofu median (range), s | Observation |
|---|---:|---:|---|
| Initialize | 1.090 (1.011–1.121) | 9.579 (8.864–13.530) | OpenTofu included translation from the committed Terraform-form lock metadata |
| Validate | 2.023 (1.920–2.035) | 1.517 (1.497–1.552) | Both validated successfully in all included trials |
| Plan | 3.857 (3.483–4.381) | 2.949 (2.603–3.021) | Both produced the expected creation plan |
| Apply | 161.087 (160.726–163.646) | 164.148 (158.194–179.440) | Median difference was 3.061 seconds; AWS creation time dominated |
| Live verification | 27.794 (27.281–28.233) | 27.528 (17.305–27.768) | Both passed private-instance, identity, target-health, S3-control, and HTTP checks |
| Idempotence plan | 7.091 (6.171–9.043) | 5.328 (5.188–6.773) | Every included second plan returned exit code `0` |
| Destroy | 354.925 (352.056–385.068) | 360.418 (352.264–377.799) | ALB/Auto Scaling draining and AWS deletion dominated |
| Cleanup verification | 1.898 (1.892–1.939) | 1.973 (1.940–2.012) | Every included cleanup check passed |
| Complete lifecycle | 560.914 (558.529–590.328) | 588.386 (555.812–588.992) | Descriptive result only; not evidence of universal speed superiority |

| Reliability result | Terraform | OpenTofu |
|---|---:|---:|
| Included complete trials | 3 | 3 |
| Successful complete trials | 3 | 3 |
| Success rate within included trials | 100% | 100% |
| Successful live verifications | 3 | 3 |
| No-change idempotence plans | 3 | 3 |
| Successful destroys | 3 | 3 |
| Successful final cleanup checks | 3 | 3 |

The principal enterprise result is functional equivalence for the tested case. The same source created the same architecture, both tools passed the same live checks, both converged to no changes, and both removed the environment. The small timing differences cannot establish a general performance winner because there were only three runs per tool and the slow phases were strongly influenced by AWS control-plane behavior.

OpenTofu initialization was intentionally measured from the committed Terraform-form dependency lock file. Its higher initialization median therefore includes registry-lock translation relevant to a migration scenario. This should not be presented as a general OpenTofu startup penalty under every workflow.

### 5.2 Supporting result: original AWS baseline comparison

| Item | Value |
|---|---|
| Terraform | `1.5.7` |
| OpenTofu | `1.10.7` |
| AWS provider | `5.100.0` |
| Region | `eu-central-1` |
| Cache condition | Warm |
| Complete trials | 3 per tool |
| Managed resources per trial | 19 |

The timings are wall-clock seconds from immediately before a phase started until the command completed. For each tool and phase, the three successful measurements were sorted and the middle value was used as the median. Medians were chosen because the sample is small and cloud API latency can produce variable observations.

| Operation | Terraform median (s) | OpenTofu median (s) | Observed difference |
|---|---:|---:|---|
| Initialize | 0.872 | 0.861 | OpenTofu lower by 0.011 s |
| Validate | 1.896 | 1.466 | OpenTofu lower by 0.430 s |
| Plan | 6.298 | 2.626 | OpenTofu lower by 3.672 s |
| Apply | 157.630 | 166.953 | Terraform lower by 9.323 s |
| Deployment verification | 26.943 | 15.290 | OpenTofu lower by 11.653 s |
| Idempotence plan | 5.928 | 4.986 | OpenTofu lower by 0.942 s |
| Destroy | 41.352 | 38.774 | OpenTofu lower by 2.578 s |
| Cleanup verification | 5.508 | 3.608 | OpenTofu lower by 1.900 s |

| Reliability measure | Terraform | OpenTofu |
|---|---:|---:|
| Included formal trials | 3 | 3 |
| Successful formal trials | 3 | 3 |
| Success rate | 100% | 100% |
| Idempotent trials | 3 | 3 |
| Successful cleanup checks | 3 | 3 |

The main result is functional equivalence for the bounded AWS use case. Both tools completed every included trial, produced no-change second plans, passed deployment verification, and cleaned up successfully. The timing results are descriptive only. Three trials in one region on one computer are not sufficient to establish general performance superiority, and apply, verification, and destroy times include AWS control-plane latency.

The baseline result is retained as supporting evidence and as the foundation for the direct state-handoff experiment. The enterprise-lite dataset above is the primary operational result because it covers more company-relevant resource categories.

### 5.3 Answers currently supported by the evidence

#### RQ1 - Migration and compatibility

- OpenTofu executed the same AWS `.tf` source without resource-code changes.
- OpenTofu read all 20 addresses and outputs from Terraform-created state.
- The direct handoff plan returned exit code `0` and proposed no infrastructure changes.
- OpenTofu destroyed all 19 resources created by Terraform.
- The provider version was preserved, while provider-registry lock metadata and hashes were translated.

Supported conclusion: for this artifact, tool versions, and local-state workflow, migration from Terraform to OpenTofu was technically feasible without rewriting the infrastructure definitions. The lock-file transition must be reviewed and version controlled as part of a real migration.

#### RQ2 - Operational comparison

- In the primary enterprise-lite case, both tools achieved 100% success and idempotence across three included trials each.
- Both passed the same checks for a private Auto Scaling workload, healthy load-balancer target, attached workload identity, protected storage, expected web response, destruction, and cleanup.
- Terraform and OpenTofu median enterprise apply times were 161.087 and 164.148 seconds; median destroy times were 354.925 and 360.418 seconds.
- Observed median phase times differed, but the small sample and cloud latency prevent a universal speed claim.

Supported conclusion: OpenTofu was a functionally equivalent alternative to Terraform for both the original AWS baseline and the more representative enterprise-lite AWS lifecycle. The experiment does not demonstrate that either tool is universally faster, more usable, or more reliable.

#### RQ3 - Multi-cloud extensibility

- AWS and GCP resource blocks were provider-specific.
- Enterprise-lite architectures were implemented for both AWS and GCP, but AWS received the full six-trial comparison while GCP remained a bounded extension.
- Network, identity, storage, and optional compute module boundaries were retained.
- Typed inputs, outputs, naming intent, tags/labels, lifecycle steps, evidence collection, idempotence checks, and cleanup rules followed the same pattern.
- Both tools executed the same GCP configuration without a tool-specific resource-code fork.
- The enterprise GCP OpenTofu pilot created six resources, returned a no-change plan, destroyed all six, and passed cleanup; both engines passed GCP enterprise static CI validation.

Supported conclusion: OpenTofu does not make AWS and GCP resources provider-neutral. It supports a standardized Terraform-compatible engineering workflow in which interfaces and processes can be reused while provider implementations remain cloud-specific.

## 6. Scope and limitations

- The empirical work evaluates AWS and GCP, so the supported term is multi-cloud, not hybrid cloud.
- AWS enterprise-lite is the full operational case; GCP enterprise-lite is a bounded network, firewall, identity/IAM, and storage extension rather than a feature-for-feature copy of AWS.
- GCP enterprise compute remained disabled, so no GCP VM/load-balancer performance comparison was made.
- The AWS Auto Scaling Group was fixed at one instance; replacement was represented, but load-based scaling was not tested.
- The AWS S3 endpoint and least-privilege policy were provisioned, but an application-level EC2-to-S3 transfer was not tested.
- Azure deployment was blocked by the subscription and is reported only as a feasibility limitation.
- Three warm-cache trials per tool provide descriptive evidence, not statistical generalization.
- No user study was conducted, so usability and learning effort are not quantitatively measured.
- No remote-state backend comparison, secrets-manager experiment, or policy-as-code evaluation was performed.
- No manual-console baseline was performed.
- Results apply to the tested versions, providers, configurations, region, and local execution environment.

## 7. Remaining work

The implementation is complete for the proposed AWS/GCP scope. GCP and both enterprise-lite environments are included in GitHub Actions for backend-disabled Terraform/OpenTofu validation; cross-provider reuse is quantified; the successful state handoff is logged; and formal enterprise-lite comparison results are recorded.

1. **Create meeting visuals.** Prepare the enterprise AWS/GCP architecture, experiment lifecycle, and enterprise median-duration chart with a small-sample warning.
2. **Freeze scope after professor approval.** Do not add Azure, hybrid connectivity, a manual baseline, or a separate security experiment unless required.
3. **Begin thesis writing.** Complete the methodology, literature review, enterprise artifact description, results, threats to validity, and final research-question answers.

## 8. Decisions requested from the professor

1. Is the narrowed migration and operational-comparison focus appropriate for the thesis?
2. Can the AWS enterprise-lite architecture be accepted as the primary operational artifact, with the original baseline retained as supporting/migration evidence?
3. Can AWS plus the bounded GCP enterprise-lite extension be accepted as the complete multi-cloud scope, with hybrid cloud removed from the empirical claim?
4. Is the completed direct Terraform-to-OpenTofu state handoff sufficient migration evidence?
5. May security, secrets/state strategy, and policy-as-code remain background or theoretical discussion rather than separate experiments?
6. May the manual-provisioning baseline be removed?
7. Are three complete trials per tool acceptable if the small sample and other limitations are stated clearly?

## 9. Short meeting summary

> I used the provided industry Azure Terraform project to identify company-relevant patterns and implemented them as an isolated, lower-cost enterprise-lite case. The AWS artifact contains public/private network separation, a private one-instance Auto Scaling workload, workload IAM identity, least-privilege S3 access, protected versioned storage with lifecycle governance, an S3 gateway endpoint, and a public Application Load Balancer with health checks. It creates 29 managed resource instances from five modules.
>
> I ran three complete enterprise-lite AWS trials with Terraform and three with OpenTofu using the same infrastructure source. All six included runs passed live verification, no-change idempotence, destruction, and final cleanup. Terraform/OpenTofu median apply times were 161.087/164.148 seconds and median destroy times were 354.925/360.418 seconds. These are descriptive results; the main finding is functional equivalence rather than a universal speed ranking.
>
> I also created a bounded GCP enterprise-lite extension using custom networking, private access, a keyless service account, least-privilege bucket IAM, firewall control, and protected versioned storage. Its OpenTofu pilot created six resources, produced a no-change plan, destroyed all six, and passed cleanup. Both Terraform and OpenTofu pass enterprise GCP CI validation. GCP is supporting extensibility evidence, while AWS is the full operational comparison.
>
> The earlier direct state-handoff experiment remains the migration evidence: Terraform created the AWS baseline, OpenTofu read the same state and returned a no-change plan, and OpenTofu destroyed the Terraform-created resources. Together, the evidence supports bounded migration compatibility, enterprise-style AWS operational equivalence, and multi-cloud extensibility across AWS and GCP. It does not support a hybrid-cloud or universal-performance claim.

## 10. Evidence locations

| Evidence | Repository location |
|---|---|
| AWS configuration | `environments/aws-baseline/` and `modules/` |
| Experiment protocol | `docs/experiment-protocol.md` |
| Metric definitions | `docs/metric-definitions.md` |
| Processed AWS comparison | `experiments/results/processed/comparison.csv` |
| AWS result interpretation | `experiments/results/processed/analysis.md` |
| Formal trial evidence | `experiments/results/raw/terraform-trial-*` and `experiments/results/raw/tofu-trial-*` |
| Successful handoff evidence | `experiments/results/raw/state-handoff-2/` |
| Handoff no-change plan | `experiments/results/raw/state-handoff-2/opentofu-handoff-plan.txt` |
| Handoff exit code | `experiments/results/raw/state-handoff-2/opentofu-handoff-exit-code.txt` |
| Terraform state checksum | `experiments/results/raw/state-handoff-2/terraform-state-before-opentofu.sha256` |
| OpenTofu cross-tool destroy | `experiments/results/raw/state-handoff-2/opentofu-destroy-after-handoff.txt` |
| GCP implementation | `gcp-provider/` |
| GCP evidence log | `gcp-provider/implementation-log.md` |
| Migration record | `docs/migration-log.md` |
| Enterprise-lite AWS/GCP implementation | `enterprise-lite/` |
| Enterprise comparison dataset | `experiments/results/processed/enterprise-comparison.csv` |
| Enterprise results | `enterprise-lite/RESULTS.md` |
| Cross-provider reuse calculation | `enterprise-lite/CROSS_PROVIDER_REUSE.md` |
| CI workflow | `.github/workflows/validate.yml` |

## 11. Current thesis position

The thesis does not attempt to prove that OpenTofu is universally better than Terraform. It provides a reproducible, applied evaluation of whether OpenTofu can serve as an alternative IaC engine for a company with an existing Terraform codebase.

Within the tested scope, OpenTofu used the same infrastructure definitions as Terraform, successfully completed the enterprise-style AWS lifecycle, read Terraform-created baseline state without proposing changes, and controlled the remaining lifecycle. The bounded GCP enterprise implementation shows how the same module boundaries, security intent, lifecycle method, and dual-tool workflow can be transferred while concrete provider resources remain different. The practical contribution is a documented migration procedure, an industry-inspired enterprise artifact, a controlled six-run comparison, a multi-cloud extension, explicit limitations, and a traceable evidence package that a similar organization can use when evaluating OpenTofu.
