#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 LibreCode coop and contributors
# SPDX-License-Identifier: AGPL-3.0-or-later
# Run the unmodified vendor installer; record only fixed stage names/statuses.
set -euo pipefail
if [[ ${ECIDADE_ERP_DISPOSABLE_CI:-} != 1 || ${DB_HOST:-} != erp-db \
    || ${DB_DATABASE:-} != ecidade || ! -f /.dockerenv ]]; then
  echo 'Refusing to run outside the disposable ERP environment' >&2
  exit 2
fi
composer() {
  local rc=0
  command composer "$@" || rc=$?
  case "${1:-}" in
    install|configure-desktop)
      printf 'vendor-ci-stage: composer-%s exit=%s\n' "$1" "$rc" >&2 ;;
  esac
  return "$rc"
}
php() {
  local rc=0
  command php "$@" || rc=$?
  if [[ ${1:-} == artisan ]]; then
    case "${2:-}" in
      cache:clear|key:generate|passport:keys|passport:install)
        printf 'vendor-ci-stage: artisan-%s exit=%s\n' "${2/:/-}" "$rc" >&2 ;;
    esac
  fi
  return "$rc"
}
export -f composer php
cd /var/www/html
bash docker/install.sh
