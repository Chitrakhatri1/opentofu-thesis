# Hybrid-Lite Architecture and Thesis Interpretation

## Components

| Component | Docker realization | Thesis role |
|---|---|---|
| Private site | Internal Docker network and Alpine client | Simulated on-premises/private workload |
| Cloud side | Separate internal Docker network and NGINX service | Simulated public-cloud application endpoint |
| Connectivity boundary | NGINX gateway attached to both networks | Controlled path between the two zones |
| IaC control | OpenTofu Docker provider | Common provisioning and lifecycle workflow |
| Verification | Bash plus Docker inspection and in-container request | Connectivity, isolation, idempotence, and cleanup evidence |

## Evaluated claims

The pilot can support the following bounded statement:

> OpenTofu provisioned and managed a connected Docker-based simulation with
> separate private and cloud-side zones. Automated checks confirmed that the
> private workload reached the cloud-side service through the designated
> gateway, while direct access between the isolated zones was unavailable.

It cannot support claims about production hybrid-cloud networking, physical
on-premises infrastructure, public-cloud availability, VPN performance,
encryption in transit, failover, or organizational security governance.

## Future production-oriented extension

1. Replace the simulated cloud service with an AWS or GCP endpoint.
2. Establish authenticated and encrypted site-to-site connectivity.
3. Store state in a secured remote backend with locking.
4. Add certificate and secret management.
5. Measure latency, availability, recovery, and connectivity failure behavior.
6. Evaluate policy, logging, monitoring, and credential rotation.

