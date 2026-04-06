# shellcheck shell=bash

compute_terraform_version() {
  local -r terraformVersionRegex='[0-9]+\.[0-9]+\.[0-9]+'
  if [[ $(terraform --version | head -1) =~ ^.*v(${terraformVersionRegex}).*$ ]]; then
    export terraformVersion=${BASH_REMATCH[1]}
    echo "${terraformVersion}"
  else
    echo Terraform version cannot be parsed using \"terraform --version\"
    exit 1
  fi
}

ensure_module_version_file() {
  local file="version.txt"
  local default_version="0.0.1"

  if [[ ! -f $file ]]; then
    echo "Creating $file with default version: $default_version"
    echo "$default_version" > "$file"
  else
    echo "$file already exists with version: $(cat "$file")"
  fi
}
