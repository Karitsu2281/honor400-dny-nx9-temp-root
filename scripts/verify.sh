#!/usr/bin/env sh
# Verify temporary root after a successful run (PC side).
set -eu

adb wait-for-device
echo "== su -c id"
adb shell su -c id || true
echo "== getenforce"
adb shell getenforce || true
echo "== kernelsu module"
adb shell 'cat /proc/modules 2>/dev/null | grep kernelsu' || true
echo "== ksu.log (tail)"
adb shell 'tail -n 12 /data/local/tmp/lspriv/ksu.log 2>/dev/null' || true
echo
echo "Expected: uid=0(root) ... context=u:r:ksu:s0 ; Enforcing ; kernelsu ... Live"
