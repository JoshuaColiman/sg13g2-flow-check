#!/usr/bin/env bash
# Record or check the exact tool versions of the environment.
#   versions.sh           print current versions
#   versions.sh --write   save them to versions.lock (after a tested change)
#   versions.sh --check   fail if the environment differs from versions.lock
set -u
cd "$(dirname "$0")/.."
source versions.env

current() {
  echo "image=${IMAGE}:${IMAGE_TAG}"
  echo "digest=${IMAGE_DIGEST}"
  echo "pdk=${PDK}"
  echo "ngspice=$(ngspice --version 2>/dev/null | grep -o -m1 'ngspice-[0-9]*')"
  echo "openvaf=$(openvaf --version 2>/dev/null | head -n1)"
  echo "xschem=$(xschem --version 2>/dev/null | head -n1)"
  echo "klayout=$(klayout -v 2>/dev/null)"
  echo "magic=$(magic --version 2>/dev/null)"
  echo "librelane=$(librelane --version 2>/dev/null | head -n1)"
  echo "python=$(python3 --version 2>/dev/null)"
}

case "${1:-}" in
  --write) current > versions.lock; echo "versions.lock written"; cat versions.lock ;;
  --check)
    if diff <(current) versions.lock; then echo "OK: environment matches versions.lock"
    else echo "ERROR: environment differs from versions.lock" >&2; exit 1; fi ;;
  *) current ;;
esac
