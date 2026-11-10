# Hybrid-Lite Docker Pilot Result

## Status

The first OpenTofu pilot completed successfully on 2026-11-10.

## Environment

- OpenTofu: 1.10.7
- Docker provider: 3.9.0
- Execution environment: local Docker Desktop on macOS/ARM64
- Public-cloud resources created: none
- Cloud cost: none from this pilot

## Managed topology

OpenTofu created seven managed objects:

- two pinned Docker images;
- two internal Docker networks;
- one private-client container;
- one simulated cloud-service container; and
- one gateway container connected to both networks.

## Verification result

| Check | Expected | Result |
|---|---|---|
| Private client network memberships | 1 | Passed |
| Cloud service network memberships | 1 | Passed |
| Gateway network memberships | 2 | Passed |
| Private client to cloud service through gateway | Successful | Passed |
| Direct private client to cloud service | Blocked | Passed |
| Post-apply idempotence exit code | 0 | Passed |
| Destroyed managed objects | 7 | Passed |
| Remaining labeled containers | 0 | Passed |
| Remaining labeled networks | 0 | Passed |

The verified application response was `simulated-cloud-service-ok`. The private
client could retrieve it through `hybrid-gateway`, while a request addressed
directly to `cloud-service` failed because the two endpoint containers did not
share a network.

## Interpretation

The result demonstrates that OpenTofu can provision, verify, converge, and
clean up a connected Docker-based simulation with distinct private and
cloud-side zones. It adds a bounded hybrid-management example to the thesis at
zero public-cloud cost.

The result does **not** demonstrate a production hybrid cloud. Both zones run
on one local Docker host, the cloud side is simulated, and the connection is a
local container gateway rather than a VPN or managed private link. A future
extension should connect the private workload to a real AWS or GCP service
using authenticated and encrypted connectivity and should evaluate latency,
failure recovery, monitoring, and security governance.

## Evidence

Local raw logs were captured for initialization, validation, planning, apply,
verification, idempotence, destroy, and cleanup. They are ignored by Git
because they contain local machine paths and Docker identifiers. The important
sanitized outcomes are recorded in this file.

