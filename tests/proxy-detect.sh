#!/usr/bin/env bash
# Proxy auto-config must follow Oracle network reachability, not the mere presence of VPN-like routes.

set -euo pipefail

functions_sh="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/dot_config/shell/functions.sh"
work="http://www-proxy-wdc.oraclecorp.com:80"

# run <nc exit status> <inherited http_proxy>: prints http_proxy after sourcing on a stubbed macOS
run() {
  env -u HTTP_PROXY -u HTTPS_PROXY -u https_proxy http_proxy="$2" NC_STATUS="$1" bash -c '
    uname() { echo Darwin; }
    scutil() { echo "  search domain[0] : home.lan"; }
    netstat() { echo "default fe80::%utun0 UGcIg utun0"; }
    nc() { return "$NC_STATUS"; }
    source "$1"
    echo "${http_proxy:-unset}"
  ' _ "$functions_sh"
}

check() {
  [[ "$2" == "$3" ]] || { printf 'FAIL %s: expected %s, got %s\n' "$1" "$3" "$2" >&2; exit 1; }
}

check "off network, utun route present" "$(run 1 '')" unset
check "off network, inherited work proxy cleared" "$(run 1 "$work")" unset
check "off network, foreign proxy kept" "$(run 1 http://other:3128)" http://other:3128
check "on network" "$(run 0 '')" "$work"
echo ok
