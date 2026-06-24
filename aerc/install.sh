#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../lib/utils.sh"

log_section "aerc"

install_pkg "aerc"
install_pkg "w3m"
install_pkg "dante"

stow_package "aerc"

log_ok "aerc gotowy"
