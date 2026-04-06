#!/usr/bin/env bash

# Generic CI entrypoint for running Cloud Custodian across accounts
# Expected env vars: ACCOUNT_CONFIG_BUCKET_NAME, ACCOUNT_CONFIG_PATH,
# S3_OUTPUT_BUCKET_NAME, ENVIRONMENT, TARGET_ENVIRONMENT, and optionally
# MAILER_CONFIG_PATH, MAILER_PROD_CONFIG_PATH, EXTERNAL_POLICIES,
# PIPELINE_START_TIME (ms epoch), PIPELINE_EXTERNAL_POLICIES_DIR.

set -euo pipefail

export PATH="${HOME}/.local/bin:${PATH}"

echo "Using the following tools:" >&2
which custodian >&2
which c7n-org >&2
which c7n-mailer >&2
which aws >&2

if [[ "${EXTERNAL_POLICIES:-}" == "true" && -n "${PIPELINE_EXTERNAL_POLICIES_DIR:-}" ]]; then
  policy_path="${PIPELINE_EXTERNAL_POLICIES_DIR}/policies/aws"
else
  policy_path="aws/modules/custodian/c7n/policies"
fi

echo "policy_path: ${policy_path}"

templates_path="./templates"
output_dir="/tmp/output"

if [[ ! -d "${output_dir}" ]]; then
  echo "Creating folder for c7n outputs" >&2
  mkdir "${output_dir}"
fi

if [[ -z "${TARGET_ENVIRONMENT}" ]]; then
  echo "Please specify the target environment." >&2
  exit 1
fi

# Build timestamp (e.g., 20190716-132441) based on pipeline clock
# PIPELINE_START_TIME is ms since epoch; date expects seconds
build_timestamp=""
build_timestamp="$(date -u -d "@$((PIPELINE_START_TIME / 1000))" '+%Y%m%d-%H%M%S')"

# --- Functions ---

# Generate accounts.yml from pipeline variables
function generate_accounts_from_vars() {
  # Split comma-separated values into arrays
  IFS=',' read -ra ACCOUNT_IDS <<< "${CUSTODIAN_ACCOUNT_IDS}"
  IFS=',' read -ra ACCOUNT_NAMES <<< "${CUSTODIAN_ACCOUNT_NAMES}"
  IFS=',' read -ra ACCOUNT_ENVIRONMENTS <<< "${CUSTODIAN_ACCOUNT_ENVIRONMENTS}"
  
  # Validate arrays have same length
  if [[ ${#ACCOUNT_IDS[@]} -ne ${#ACCOUNT_NAMES[@]} || ${#ACCOUNT_IDS[@]} -ne ${#ACCOUNT_ENVIRONMENTS[@]} ]]; then
    echo "[ERROR] CUSTODIAN_ACCOUNT_IDS, CUSTODIAN_ACCOUNT_NAMES, and CUSTODIAN_ACCOUNT_ENVIRONMENTS must have the same number of comma-separated values" >&2
    exit 1
  fi
  
  # Generate accounts.yml
  cat > ./accounts.yml << EOF
accounts:
EOF
  
  for i in "${!ACCOUNT_IDS[@]}"; do
    cat >> ./accounts.yml << EOF
  - account_id: "${ACCOUNT_IDS[$i]}"
    name: "${ACCOUNT_NAMES[$i]}"
    role: "arn:aws:iam::${ACCOUNT_IDS[$i]}:role/cloud-custodian"
    tags:
      - "environment:${ACCOUNT_ENVIRONMENTS[$i]}"
EOF
  done
  
  echo "[INFO] Generated accounts.yml with ${#ACCOUNT_IDS[@]} accounts" >&2
}

# Download org/account config (and optional mailer configs) from S3
function download_account_config() {
  # Generate accounts.yml from pipeline variables if provided
  if [[ -n "${CUSTODIAN_ACCOUNT_IDS:-}" && -n "${CUSTODIAN_ACCOUNT_NAMES:-}" && -n "${CUSTODIAN_ACCOUNT_ENVIRONMENTS:-}" ]]; then
    echo "[INFO] Generating accounts.yml from pipeline variables" >&2
    generate_accounts_from_vars
  # Prefer a local accounts.yml if present (repo or working dir)
  elif [[ -f "./accounts.yml" ]]; then
    echo "[INFO] Using local ./accounts.yml" >&2
    :
  elif [[ -f "aws/modules/custodian/c7n/accounts.yml" ]]; then
    echo "[INFO] Using local aws/modules/custodian/c7n/accounts.yml" >&2
    cp aws/modules/custodian/c7n/accounts.yml ./accounts.yml
  elif [[ -n "${ACCOUNT_CONFIG_BUCKET_NAME:-}" && -n "${ACCOUNT_CONFIG_PATH:-}" ]]; then
    # Fallback to S3 when configured
    local exitcode=0
    echo "Attempting to get the file s3://${ACCOUNT_CONFIG_BUCKET_NAME}/${ACCOUNT_CONFIG_PATH}" >&2
    aws s3 ls "s3://${ACCOUNT_CONFIG_BUCKET_NAME}/${ACCOUNT_CONFIG_PATH}" &> /dev/null || exitcode=$?

    if [[ ${exitcode} -eq 255 ]]; then
      echo "[ERROR] S3 bucket ${ACCOUNT_CONFIG_BUCKET_NAME} does not exist." >&2
      exit "${exitcode}"
    elif [[ ${exitcode} -eq 1 ]]; then
      echo "[ERROR] Could not copy the file accounts.yml, which is needed to run c7n-org. Please check the following:" >&2
      echo "- S3 bucket ${ACCOUNT_CONFIG_BUCKET_NAME} exists;" >&2
      echo "- S3 object ${ACCOUNT_CONFIG_PATH} exists inside the S3 bucket;" >&2
      echo "- The CI role has permissions to access S3 bucket, S3 object, and the associated KMS key." >&2
      exit "${exitcode}"
    elif [[ ${exitcode} -eq 0 ]]; then
      echo "[INFO] Downloading accounts.yml" >&2
      aws s3 cp "s3://${ACCOUNT_CONFIG_BUCKET_NAME}/${ACCOUNT_CONFIG_PATH}" ./accounts.yml
      if [[ -n "${MAILER_CONFIG_PATH:-}" ]]; then
        aws s3 cp "s3://${ACCOUNT_CONFIG_BUCKET_NAME}/${MAILER_CONFIG_PATH}" ./mailer.yml
      fi
      if [[ -n "${MAILER_PROD_CONFIG_PATH:-}" ]]; then
        aws s3 cp "s3://${ACCOUNT_CONFIG_BUCKET_NAME}/${MAILER_PROD_CONFIG_PATH}" ./mailer-prod.yml
      fi
    else
      echo "[ERROR] Unknown exit code ${exitcode}" >&2
      exit "${exitcode}"
    fi
  else
    echo "[ERROR] accounts.yml not found locally and S3 not configured. Provide ./accounts.yml or set ACCOUNT_CONFIG_BUCKET_NAME and ACCOUNT_CONFIG_PATH." >&2
    exit 1
  fi
}

# Validate policies before any deployment
function c7n_validate() {
  echo "Validating custodian policies" >&2
  custodian validate --strict "${policy_path}"/*.yml
}

# Configure c7n-mailer (optional)
function c7n_mailer() {
  if [[ -n "${MAILER_CONFIG_PATH:-}" ]]; then
    echo "Configure non prod c7n-mailer with custom templates" >&2
    c7n-mailer --templates "${templates_path}" --config mailer.yml --update-lambda
  fi
  if [[ -n "${MAILER_PROD_CONFIG_PATH:-}" ]]; then
    echo "Configure prod c7n-mailer with custom templates" >&2
    c7n-mailer --templates "${templates_path}" --config mailer-prod.yml --update-lambda
  fi
}

# Deploy each policy across accounts with c7n-org
function c7n_deploy() {
  for filename in "${policy_path}"/*.yml; do
    if [[ ${filename} =~ ${policy_path}/iam_* ]]; then
      # IAM policies must be deployed in us-east-1
      echo "deploying IAM policy ${filename}" >&2
      if [[ "${TARGET_ENVIRONMENT}" == "all" ]]; then
        c7n-org run -c accounts.yml -u "${filename}" -s "${output_dir}" --region us-east-1
      else
        c7n-org run -c accounts.yml -t "environment:${TARGET_ENVIRONMENT}" -u "${filename}" -s "${output_dir}" --region us-east-1
      fi
    else
      echo "deploying policy ${filename}" >&2
      if [[ "${TARGET_ENVIRONMENT}" == "all" ]]; then
        c7n-org run -c accounts.yml -u "${filename}" -s "${output_dir}"
      else
        c7n-org run -c accounts.yml -t "environment:${TARGET_ENVIRONMENT}" -u "${filename}" -s "${output_dir}"
      fi
    fi
  done
}

# Upload collected outputs to S3 (kms-encrypted buckets are handled here)
function c7n_outputs() {
  # Azure artifacts are the primary distribution; S3 upload is disabled by default
  if [[ "${UPLOAD_TO_S3:-false}" == "true" ]]; then
    echo "S3 upload requested but not configured (UPLOAD_TO_S3=true but no S3 variables set)." >&2
  else
    echo "Using Azure artifacts for output distribution (S3 upload disabled)." >&2
  fi
}

# Main function

function main() {

  # download accounts.yml file
  download_account_config

  # validate policies
  c7n_validate

  # configure mailer
  c7n_mailer

  # deploy policy
  c7n_deploy

  # upload outputs to s3
  c7n_outputs
}

main
