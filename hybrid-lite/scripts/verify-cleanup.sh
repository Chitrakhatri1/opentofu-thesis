#!/usr/bin/env bash
set -euo pipefail

project_name=${1:-opentofu-thesis-hybrid-lite}

containers="$(docker ps -aq --filter "label=thesis.project=${project_name}")"
networks="$(docker network ls -q --filter "label=thesis.project=${project_name}")"

test -z "${containers}"
test -z "${networks}"

printf 'Hybrid-lite cleanup verification passed.\n'
printf 'No labeled containers or networks remain.\n'

