#!/usr/bin/env bash

set -euo pipefail

echo ">>> Showing the latest commit"
git log -1

cd "${HOME}"
export PATH="${HOME}/.local/bin:${PATH}"

echo
echo ">>> Installing pipx in ${HOME}/.local/bin"
echo

pip install --disable-pip-version-check --user pipx
echo
echo "pipx version: $(pipx --version)"
echo

echo
echo ">>> Installing c7n, c7n-mailer, c7n-org in ${HOME}/.local/bin"
echo

pipx install 'c7n>=0.9.41'
pip install async-timeout
pipx inject --include-apps c7n 'c7n-org>=0.6.40'
pipx inject --include-apps c7n 'c7n-mailer>=0.6.40'
pipx inject c7n setuptools

echo
echo ">>> Installation complete"
echo "c7n    version: $(custodian version)"
echo "awscli version: $(aws --version)"
echo
echo ">>> Please update your PATH as follows:"
# shellcheck disable=SC2016
echo 'export PATH="${HOME}/.local/bin:${PATH}"'
echo
