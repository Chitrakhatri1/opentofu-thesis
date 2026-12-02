#!/usr/bin/env bash
set -euo pipefail

tool="${1:-tofu}"
environment_dir="${2:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../environments/gcp-enterprise-lite" && pwd)}"

cd "${environment_dir}"
project_id="$(${tool} output -raw project_id)"
region="$(${tool} output -raw region)"
network_name="$(${tool} output -raw network_name)"
subnet_name="$(${tool} output -raw subnet_name)"
bucket_name="$(${tool} output -raw bucket_name)"
service_account="$(${tool} output -raw service_account_email)"
firewall_name="${network_name%-vpc}-internal-http"

test "$(gcloud compute networks describe "${network_name}" --project "${project_id}" --format='value(name)')" = "${network_name}"
test "$(gcloud compute networks subnets describe "${subnet_name}" --project "${project_id}" --region "${region}" --format='value(privateIpGoogleAccess)')" = "True"
test "$(gcloud compute firewall-rules describe "${firewall_name}" --project "${project_id}" --format='value(name)')" = "${firewall_name}"
test "$(gcloud iam service-accounts describe "${service_account}" --project "${project_id}" --format='value(email)')" = "${service_account}"
gcloud storage buckets describe "gs://${bucket_name}" --format=json \
  | jq -e --arg bucket "${bucket_name}" \
    '.name == $bucket and .uniform_bucket_level_access == true and .public_access_prevention == "enforced" and .versioning_enabled == true' >/dev/null
gcloud storage buckets get-iam-policy "gs://${bucket_name}" --format=json \
  | jq -e --arg member "serviceAccount:${service_account}" \
    'any(.bindings[]?; .role == "roles/storage.objectUser" and (.members // [] | index($member) != null))' >/dev/null

if [ "$(${tool} output -raw compute_enabled)" = "true" ]; then
  instance_name="$(${tool} output -raw instance_name)"
  external_ip="$(gcloud compute instances describe "${instance_name}" --project "${project_id}" --zone "${TF_VAR_zone:-us-central1-a}" --format='value(networkInterfaces[0].accessConfigs[0].natIP)')"
  test -z "${external_ip}"
fi

echo "GCP enterprise-lite deployment verification passed."
