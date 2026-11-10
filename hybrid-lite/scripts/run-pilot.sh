#!/usr/bin/env bash
set -euo pipefail

tool=${1:-tofu}
script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
hybrid_root=$(cd "${script_dir}/.." && pwd)
environment_dir="${hybrid_root}/environments/hybrid-lite"
results_dir="${hybrid_root}/results/${tool}-pilot"

case "${tool}" in
  terraform) export TF_DATA_DIR="${environment_dir}/.terraform-data" ;;
  tofu) export TF_DATA_DIR="${environment_dir}/.tofu-data" ;;
  *) printf 'ERROR: tool must be terraform or tofu.\n' >&2; exit 1 ;;
esac

command -v docker >/dev/null
command -v "${tool}" >/dev/null
docker info >/dev/null

mkdir -p "${results_dir}"
"${script_dir}/verify-cleanup.sh" | tee "${results_dir}/preflight-cleanup.log"

cd "${environment_dir}"
"${tool}" init -no-color | tee "${results_dir}/init.log"
"${tool}" validate -no-color | tee "${results_dir}/validate.log"
"${tool}" plan -no-color -out=hybrid-lite.tfplan | tee "${results_dir}/plan.log"
"${tool}" apply -no-color -auto-approve hybrid-lite.tfplan | tee "${results_dir}/apply.log"
"${script_dir}/verify-deployment.sh" "${tool}" | tee "${results_dir}/verification.log"

set +e
"${tool}" plan -detailed-exitcode -no-color >"${results_dir}/idempotence.log" 2>&1
idempotence_exit=$?
set -e
printf '%s\n' "${idempotence_exit}" | tee "${results_dir}/idempotence-exit-code.txt"
test "${idempotence_exit}" = "0"

"${tool}" destroy -no-color -auto-approve | tee "${results_dir}/destroy.log"
"${script_dir}/verify-cleanup.sh" | tee "${results_dir}/cleanup.log"

printf 'Hybrid-lite %s pilot completed successfully.\n' "${tool}"

