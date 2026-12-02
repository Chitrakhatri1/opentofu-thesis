#!/usr/bin/env bash
set -euo pipefail

project_id="${1:?project ID required}"
network_name="${2:?network name required}"
bucket_name="${3:?bucket name required}"
service_account="${4:?service-account email required}"

subnet_name="${network_name%-vpc}-workload"
firewall_name="${network_name%-vpc}-internal-http"

gcloud compute networks list --project "${project_id}" --format=json \
  | jq -e --arg name "${network_name}" 'all(.[]; .name != $name)' >/dev/null
gcloud compute networks subnets list --project "${project_id}" --format=json \
  | jq -e --arg name "${subnet_name}" 'all(.[]; .name != $name)' >/dev/null
gcloud compute firewall-rules list --project "${project_id}" --format=json \
  | jq -e --arg name "${firewall_name}" 'all(.[]; .name != $name)' >/dev/null
gcloud storage buckets list --project "${project_id}" --format=json \
  | jq -e --arg name "${bucket_name}" 'all(.[]; .name != $name)' >/dev/null
gcloud iam service-accounts list --project "${project_id}" --format=json \
  | jq -e --arg email "${service_account}" 'all(.[]; .email != $email)' >/dev/null

echo "GCP enterprise-lite cleanup verification passed."
