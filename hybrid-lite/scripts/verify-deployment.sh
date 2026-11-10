#!/usr/bin/env bash
set -euo pipefail

tool=${1:-tofu}
script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
environment_dir=$(cd "${script_dir}/../environments/hybrid-lite" && pwd)

case "${tool}" in
  terraform|tofu) ;;
  *) printf 'ERROR: tool must be terraform or tofu.\n' >&2; exit 1 ;;
esac

cd "${environment_dir}"

private_client="$(${tool} output -raw private_client_name)"
cloud_service="$(${tool} output -raw cloud_service_name)"
gateway="$(${tool} output -raw gateway_name)"

test "$(docker inspect --format '{{len .NetworkSettings.Networks}}' "${private_client}")" = "1"
test "$(docker inspect --format '{{len .NetworkSettings.Networks}}' "${cloud_service}")" = "1"
test "$(docker inspect --format '{{len .NetworkSettings.Networks}}' "${gateway}")" = "2"

gateway_response="$(docker exec "${private_client}" wget -qO- "http://hybrid-gateway:8080/cloud/status.txt")"
test "${gateway_response}" = "simulated-cloud-service-ok"

if docker exec "${private_client}" wget -T 2 -qO- "http://cloud-service/status.txt" >/dev/null 2>&1; then
  printf 'ERROR: private client unexpectedly reached the cloud service directly.\n' >&2
  exit 1
fi

printf 'Hybrid-lite deployment verification passed.\n'
printf 'Private client reached the cloud-side service only through the gateway.\n'

