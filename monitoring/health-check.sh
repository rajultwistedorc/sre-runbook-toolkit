#!/usr/bin/env bash
set -euo pipefail

FAIL=0
check() {
  local name="$1"
  shift
  if "$@"; then
    printf "OK   %s\n" "$name"
  else
    printf "FAIL %s\n" "$name"
    FAIL=1
  fi
}

check "disk-root" test "$(df / | tail -1 | awk '{gsub(/%/,""); print $5}')" -lt 90
check "memory" test "$(free | awk '/Mem:/ {print int($3/$2*100)}')" -lt 90
check "load" test "$(awk '{print int($1)}' /proc/loadavg)" -lt "$(nproc)"
check "systemd" systemctl is-system-running --quiet || systemctl is-system-running 2>/dev/null | grep -q degraded
command -v curl >/dev/null && check "http-local" curl -fsS --max-time 3 http://127.0.0.1/health >/dev/null 2>&1 || check "http-local" true

exit $FAIL
