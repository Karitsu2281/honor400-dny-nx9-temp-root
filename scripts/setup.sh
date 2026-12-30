#!/usr/bin/env sh
# PC-side setup for temporary root on HONOR 400 (DNY-NX9),
# kernel 5.15.180-android13-8-00018-g9b2308ac0ad6-ab14563692.
#
# Usage:
#   LS_FILES=/path/to/files sh scripts/setup.sh
#
# LS_FILES must contain (with the sha256 listed in README.md):
#   lsprivilege
#   5.15.180-android13-8-00018-g9b2308ac0ad6-ab14563692.bin   (will be pushed as profile.bin)
#   ksud-aarch64-linux-android
#   LSPrivilege-release.apk
#   KernelSU_Next_v3.4.2_33355-release.apk
set -eu

: "${LS_FILES:?Set LS_FILES to the folder containing the files listed in README.md}"

PROFILE="$LS_FILES/5.15.180-android13-8-00018-g9b2308ac0ad6-ab14563692.bin"
for f in "$LS_FILES/lsprivilege" "$PROFILE" "$LS_FILES/ksud-aarch64-linux-android" \
         "$LS_FILES/LSPrivilege-release.apk" "$LS_FILES/KernelSU_Next_v3.4.2_33355-release.apk"; do
    [ -f "$f" ] || { echo "missing: $f" >&2; exit 1; }
done

adb wait-for-device
echo "== device kernel (must be 5.15.180-android13-8-00018-g9b2308ac0ad6-ab14563692)"
adb shell uname -r

adb shell 'mkdir -p /data/local/tmp/lspriv'
adb push "$LS_FILES/lsprivilege" /data/local/tmp/lspriv/lsprivilege
adb push "$PROFILE" /data/local/tmp/lspriv/profile.bin
adb push "$LS_FILES/ksud-aarch64-linux-android" /data/local/tmp/ksud.real
adb shell 'chmod 755 /data/local/tmp/lspriv/lsprivilege /data/local/tmp/ksud.real'

TMPW="$(mktemp 2>/dev/null || echo /tmp/ksud_wrapper.$$)"
cat > "$TMPW" <<'EOF'
#!/system/bin/sh
exec /data/local/tmp/ksud.real "$@" --allow-shell
EOF
adb push "$TMPW" /data/local/tmp/ksud
rm -f "$TMPW"
adb shell 'chmod 755 /data/local/tmp/ksud'
echo "== wrapper /data/local/tmp/ksud:"
adb shell 'cat /data/local/tmp/ksud'

adb install -r "$LS_FILES/KernelSU_Next_v3.4.2_33355-release.apk"
adb install -r "$LS_FILES/LSPrivilege-release.apk"

echo
echo "Setup done. Reboot the phone, unlock the screen, keep it awake, then:"
echo "  sh scripts/run-root.sh"
