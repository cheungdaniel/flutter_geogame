#!/usr/bin/env bash
set -euo pipefail
[ ! -d '/agent/repos/flutter_geogame' ] || cd '/agent/repos/flutter_geogame' || exit $?
if [ -e /dev/kvm ]; then
  sudo chmod 666 /dev/kvm || true
fi
