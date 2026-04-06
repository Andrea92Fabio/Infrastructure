#!/usr/bin/env bash

set -euo pipefail

declare -r namespace='decyda'
declare -r tenant='networking'
declare -r environment='dev'
declare -r stage=''
declare -r region='eu-south-1'
declare -r state_name='network'

# shellcheck source=../../utils/.functions.sh
source "$(dirname "$0")/../../utils/.functions.sh"

if [[ $# -eq 0 ]]; then
  print_terraform_wrapper_usage "$(basename "$0")" "${environment}"
  exit
fi

# shellcheck disable=SC2155
declare -r basedir="$(canonicalize_path "$(dirname "$0")")"
# shellcheck disable=SC2164
cd "${basedir}"

terraform_exec_with_checks "${basedir}" "${namespace}" "${tenant}" "${environment}" "${stage}" "${region}" "${state_name}" "$@"
