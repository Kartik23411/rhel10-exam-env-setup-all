#!/usr/bin/env bash
# Bootstrap installer for the RHEL 10 exam checker.
# Intended usage:
#   curl -fsSL "https://raw.githubusercontent.com/codexchangee/rhel10-exam-env-setup-all/refs/heads/main/paper-check.sh" | sudo bash
# The checker itself is downloaded from the same repository's main branch.
set -Eeuo pipefail

#######################################
# Configuration
#######################################
CHECK_URL="${CHECK_URL:-https://raw.githubusercontent.com/kartik23411/rhel10-exam-env-setup-all/refs/heads/main/check.sh}"
INSTALL_PATH="${INSTALL_PATH:-/usr/bin/paper-check}"

#######################################
# Prechecks
#######################################
if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
    echo "ERROR: Run this installer as root." >&2
    echo 'Usage: curl -fsSL "<paper-check-raw-url>" | sudo bash' >&2
    exit 1
fi

if ! command -v curl >/dev/null 2>&1; then
    echo "ERROR: curl is required to download the checker." >&2
    exit 1
fi

if ! command -v install >/dev/null 2>&1 || ! command -v mktemp >/dev/null 2>&1; then
    echo "ERROR: install and mktemp are required." >&2
    exit 1
fi

if [[ -z "$CHECK_URL" || -z "$INSTALL_PATH" ]]; then
    echo "ERROR: CHECK_URL and INSTALL_PATH must not be empty." >&2
    exit 1
fi

#######################################
# Download and validate
#######################################
echo "[paper-check] Downloading checker from: $CHECK_URL"
TMP_DIR=$(mktemp -d)
