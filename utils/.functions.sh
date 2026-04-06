# shellcheck shell=bash

# OS specific support (must be 'true' or 'false').
declare cygwin=false
declare msys=false
declare darwin=false
case "$(uname)" in
  CYGWIN*)
    cygwin=true
    ;;
  Darwin*)
    darwin=true
    ;;
  MINGW*)
    msys=true
    ;;
esac

function canonicalize_path() {
  if ${darwin}; then
    # MacOS is "special" with its collection of antiquated unix utilities
    if [[ -d "$1" ]]; then
      (cd "$1" 2> /dev/null && pwd -P)
    else
      printf '%s/%s\n' "$(canonicalize_path "$(dirname -- "$1")")" "$(basename -- "$1")"
    fi
  else
    readlink -f "$1"
  fi
}

declare terraform='terraform'
if ${cygwin} || ${msys}; then
  terraform='terraform.exe'
fi

function print_terraform_wrapper_usage() {

  if [[ $# -lt 2 ]]; then
    echo "Usage: ${FUNCNAME[0]} [BASENAME] [ENVIRONMENT]" >&2
    exit 1
  fi

  local -r _basename="$1"
  local -r _environment="$2"

  cat << EOF >&2
Runs terraform command in the context of ${_environment^^} environment.
Ensures that the AWS permissions are valid and that the correct terraform state is initialised.
Then delegates processing to terraform command, passing the environment-specific variables.

Usage:
  ${_basename} COMMAND [PARAMS]

  COMMAND:
    any command accepted by terraform
  PARAMS:
    any parameters accepted by the COMMAND

Examples:
  ${_basename} plan
  ${_basename} show -no-color
EOF
}

function ensure_aws_cli_available() {
  echo "Checking that AWS CLI is installed..." >&2
  if ! aws --version &> /dev/null; then
    echo "AWS CLI is not installed or is not in the \$PATH" >&2
    return 1
  fi

  return 0
}

function ensure_terraform_available() {
  echo "Checking that Terraform is installed..." >&2
  if ! ${terraform} --version 1>&2 2> /dev/null; then
    echo "Terraform is not installed or is not in the \$PATH" >&2
    return 1
  fi

  return 0
}

function environment_to_aws_account() {

  if [[ $# -lt 3 ]]; then
    echo "Usage: ${FUNCNAME[0]} [NAMESPACE] [TENANT] [ENVIRONMENT]" >&2
    exit 1
  fi

  local -r _namespace="$1"
  local -r _tenant="$2"
  local -r _environment="$3"

  # We do not use AWS profiles in this project, therefore the mapping is hardcoded
  local -A _aws_accounts
  _aws_accounts['decyda-dev']='089648475292'

  local -r _key="${_namespace}${_tenant:+-${_tenant}}${_environment:+-${_environment}}"
  local -r _aws_account="${_aws_accounts["${_key}"]}"

  if [[ -z "${_aws_account}" ]]; then
    echo "AWS account unknown for ${_key}. Please check the account mapping." >&2
    exit 1
  fi

  echo "${_aws_account}"
  return 0
}

function ensure_authenticated() {

  if [[ $# -lt 3 ]]; then
    echo "Usage: ${FUNCNAME[0]} [NAMESPACE] [TENANT] [ENVIRONMENT]" >&2
    exit 1
  fi

  local -r _namespace="$1"
  local -r _tenant="$2"
  local -r _environment="$3"

  local -r _key="${_namespace}${_tenant:+-${_tenant}}${_environment:+-${_environment}}"

  echo "Checking AWS credentials ..." >&2
  if _account=$(aws sts get-caller-identity --query='Account' --output=text 2> /dev/null); then
    local -r _expected_account=$(environment_to_aws_account "${_namespace}" "${_tenant}" "${_environment}")
    if [[ "${_expected_account}" != "${_account}" ]]; then
      echo "Current AWS credentials are for account: ${_account}." >&2
      echo "Expected credentials for account: ${_expected_account}." >&2
      echo "Please log in into account ${_expected_account} (${_key}) and paste the credentials into current session." >&2
      return 1
    fi
  else
    echo "AWS credentials are missing or stale." >&2
    echo "Please log in into ${_key} account and paste the credentials into current session." >&2
    return 1
  fi

  return 0
}

compute_terraform_version() {
  local -r terraform_version_regex='[0-9]+\.[0-9]+\.[0-9]+'

  if [[ $(${terraform} --version | head -1) =~ ^.*v(${terraform_version_regex}).*$ ]]; then
    echo "${BASH_REMATCH[1]}"
  else
    echo 'Terraform version cannot be parsed using "terraform --version"' >&2
    exit 1
  fi

  return 0
}

function check_terraform_init_needed() {

  if [[ $# -lt 6 ]]; then
    echo "Usage: ${FUNCNAME[0]} [BASEDIR] [NAMESPACE] [TENANT] [ENVIRONMENT] [STAGE] [STATE_NAME]" >&2
    exit 1
  fi

  local -r _basedir="$1"
  local -r _namespace="$2"
  local -r _tenant="$3"
  local -r _environment="$4"
  local -r _stage="$5"
  local -r _state_name="$6"

  # State name also contains stage if specified
  local -r _prefix="${_namespace}${_tenant:+-${_tenant}}${_environment:+-${_environment}}"
  local -r _bucket="${_prefix}-terraform-state"
  local -r _key="${_state_name}${_stage:+-${_stage}}.tfstate"

  echo "Checking terraform state..." >&2
  if [[ -d "${_basedir}/.terraform" ]]; then
    local _state_path
    _state_path="${_basedir}/.terraform/terraform.tfstate"
    if [[ ! -f "${_state_path}" ]]; then
      _state_path="${_basedir}/terraform.tfstate"
      if [[ ! -f "${_state_path}" ]]; then
        return 0
      fi
      echo "WARNING: local Terraform state is being used!" >&2
    fi
    local _state_bucket
    _state_bucket="$(grep '"bucket":' "${_state_path}" | head -1 | cut -f 4 -d '"')"
    if [[ "${_state_bucket}" != "${_bucket}" ]]; then
      return 0
    fi
    local _state_key
    _state_key="$(grep '"key":' "${_state_path}" | head -1 | cut -f 4 -d '"')"
    if [[ "${_state_key}" != "${_key}" ]]; then
      return 0
    fi
  else
    return 0
  fi
  return 1
}

function terraform_init() {

  if [[ $# -lt 7 ]]; then
    echo "Usage: ${FUNCNAME[0]} [BASEDIR] [NAMESPACE] [TENANT] [ENVIRONMENT] [STAGE] [REGION] [STATE_NAME]" >&2
    exit 1
  fi

  local -r _basedir="$1"
  local -r _namespace="$2"
  local -r _tenant="$3"
  local -r _environment="$4"
  local -r _stage="$5"
  local -r _region="$6"
  local -r _state_name="$7"
  shift 7

  echo "Initialising terraform state..." >&2
  rm -f ".terraform/terraform.tfstate"
  local -r _prefix="${_namespace}${_tenant:+-${_tenant}}${_environment:+-${_environment}}"
  ${terraform} init \
    -backend=true \
    -backend-config="bucket=${_prefix}-terraform-state" \
    -backend-config="key=${_state_name}${_stage:+-${_stage}}.tfstate" \
    -backend-config="encrypt=true" \
    -backend-config="kms_key_id=alias/${_prefix}-terraform-state" \
    -backend-config="dynamodb_table=${_prefix}-terraform-lock" \
    -backend-config="region=${_region}" \
    || exit 1
  echo "State initialised" >&2
}

function terraform_exec() {

  if [[ $# -lt 5 ]]; then
    echo "Usage: ${FUNCNAME[0]} [NAMESPACE] [TENANT] [ENVIRONMENT] [STAGE] [ARGUMENTS...]" >&2
    exit 1
  fi

  local -r _namespace="$1"
  local -r _tenant="$2"
  local -r _environment="$3"
  local -r _stage="$4"
  local -r _command="$5"
  shift 5

  # Values to be used in tagging all resources
  TF_VAR_terraform_version=$(compute_terraform_version)
  TF_VAR_terraform_module_version=$(cat "$(git rev-parse --show-toplevel)/infrastructure/version.txt")
  export TF_VAR_terraform_version
  export TF_VAR_terraform_module_version

  if [[ "${_command}" =~ ^(plan|apply|destroy|console|import|refresh)$ ]]; then
    # The command supports -var-file argument, pass environment-specific variables
    local -r _prefix="${_namespace}${_tenant:+-${_tenant}}${_environment:+-${_environment}}${_stage:+-${_stage}}"
    local -r _var_file="${_prefix}.tfvars"
    ${terraform} "${_command}" -var-file="${_var_file}" "$@"
  else
    # Run the command as is
    ${terraform} "${_command}" "$@"
  fi
}

function terraform_exec_with_checks() {

  if [[ $# -lt 7 ]]; then
    echo "Usage: ${FUNCNAME[0]} [BASEDIR] [NAMESPACE] [TENANT] [ENVIRONMENT] [STAGE] [REGION] [STATE_NAME] [ARGUMENTS...]" >&2
    exit 1
  fi

  local -r _basedir="$1"
  local -r _namespace="$2"
  local -r _tenant="$3"
  local -r _environment="$4"
  local -r _stage="$5"
  local -r _region="$6"
  local -r _state_name="$7"
  shift 7

  # Check prerequisites
  ensure_aws_cli_available || exit 1
  ensure_terraform_available || exit 1
  ensure_authenticated "${_namespace}" "${_tenant}" "${_environment}" || exit 1

  if check_terraform_init_needed "${_basedir}" "${_namespace}" "${_tenant}" "${_environment}" "${_stage}" "${_state_name}"; then
    terraform_init "${_basedir}" "${_namespace}" "${_tenant}" "${_environment}" "${_stage}" "${_region}" "${_state_name}"
  fi

  echo "Running Terraform..." >&2

  terraform_exec "${_namespace}" "${_tenant}" "${_environment}" "${_stage}" "$@"
}

function has_valid_version_pattern() {
  local pattern_match="^[0-9]+\.[0-9]+\.[0-9]+$" #Valid pattern example: 0.0.1
  local s=$1
  if [[ ${s} =~ ${pattern_match} ]]; then
    return 0
  fi
  echo "ERROR: The specified version is not in a valid format. An example of a valid format is 0.0.1"
  return 1
}
