#!/usr/bin/env sh
# Run the LSPrivilege temporary-root attempt from the PC (adb/shell flow, uid 2000).
# Start from a clean boot with the screen unlocked and awake.
#
# If the phone reboots abruptly, that is the known panic failure of the primitive:
# wait for boot, reconnect USB, run this script again.
set -eu

adb wait-for-device
adb shell svc power stayon usb || true

adb shell 'cd /data/local/tmp/lspriv && \
LSPRIVILEGE_HOME=/data/local/tmp/lspriv \
LSPRIVILEGE_KSUD=/data/local/tmp/ksud \
LSPRIVILEGE_KSU_LOG=/data/local/tmp/lspriv/ksu.log \
./lsprivilege --load-prebuilt-profile /data/local/tmp/lspriv/profile.bin'

echo
echo "If it printed '[+] KernelSU ready', verify with:  sh scripts/verify.sh"
echo "If the phone rebooted or adb disconnected, reconnect and run this script again."
