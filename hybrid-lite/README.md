# Hybrid-Lite Docker Pilot

This isolated pilot demonstrates a small, zero-cloud-cost **simulated hybrid**
topology managed with Terraform-compatible configuration. It does not claim to
reproduce a physical data centre, a public-cloud control plane, or a production
VPN.

## Research purpose

The pilot adds a private/on-premises-like component to the thesis without
changing the completed AWS, GCP, migration, or enterprise-lite experiments. It
evaluates whether one OpenTofu workflow can:

- create two distinct infrastructure zones;
- keep the private client and cloud-side service directly isolated;
- create a controlled gateway between them;
- verify cross-boundary application connectivity;
- converge to a no-change plan; and
- destroy and independently verify cleanup.

## Architecture

```text
Simulated private/on-premises zone       Simulated cloud-side zone

private-client ---- private-network ---- hybrid-gateway ---- cloud-network ---- cloud-service
                         direct private-to-cloud access is not available
```

The private client is attached only to the private network. The cloud-side
service is attached only to the cloud network. The gateway is the only
container attached to both networks and proxies the `/cloud/` path to the
cloud-side service.

## Scope boundary

This is evidence of a connected hybrid **simulation**, not evidence of a
production hybrid cloud. Docker provides the private and cloud-side zones on
one local computer. A stronger future implementation would replace the
cloud-side container with an AWS or GCP service and use authenticated,
encrypted private connectivity such as a site-to-site VPN or a managed tunnel.

## Prerequisites

- Docker Desktop running;
- OpenTofu 1.10 or Terraform 1.5 or later; and
- permission to pull the pinned Alpine and NGINX images.

## Run the OpenTofu pilot

From `Aws/`:

```bash
cd hybrid-lite/environments/hybrid-lite
export TF_DATA_DIR=.tofu-data
tofu init
tofu validate
tofu plan -out=hybrid-lite.tfplan
tofu apply hybrid-lite.tfplan
../../scripts/verify-deployment.sh tofu

tofu plan -detailed-exitcode
echo $?  # expected: 0

tofu destroy -auto-approve
../../scripts/verify-cleanup.sh
```

Run the lifecycle automatically with:

```bash
cd /path/to/Aws
./hybrid-lite/scripts/run-pilot.sh tofu
```

The same source can be validated or piloted with Terraform by replacing `tofu`
with `terraform`.

## Expected evidence

- private client network count: one;
- cloud service network count: one;
- gateway network count: two;
- direct private-client to cloud-service request: blocked;
- private-client to gateway to cloud-service request: successful;
- second plan exit code: zero;
- destroy: successful; and
- final labeled container and network counts: zero.

