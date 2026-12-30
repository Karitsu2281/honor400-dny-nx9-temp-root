# Compatibility

## Required (exact)

- Kernel: `5.15.180-android13-8-00018-g9b2308ac0ad6-ab14563692` (`uname -r`).
  The PRIV1 profile and the LSPrivilege offsets are tied to this exact kernel.
- Page size: 4 KiB (`CONFIG_ARM64_4K_PAGES`).

## Tested

| Build | Region | Result |
|---|---|---|
| `10.0.0.211C430E5R2P3` (Android 16 / MagicOS 10, SPL 2026-09-01) | EEA `C430` | Temporary root, 2 of 5 clean-boot attempts (this guide) |

## Known related reports (different configurations)

- LSPrivilege PR #994 (same kernel `5.15.180-…-g9b2308ac0ad6`, Android 16, firmware `C185E4R2P2`):
  reported as a successful test of the rooting process on HONOR 400 (DNY-NX9) —
  https://github.com/LSPosed/LSPrivilege/pull/994
- HONOR 400 on Android 17 / MagicOS 11, kernel `5.15.194-android13-8-00038-g853eb7b6b965-ab15936612`:
  temporary root achieved with Sesame — https://github.com/Haoyu-UT/sesame-root/issues/7
  (different loader; do **not** use this guide on that build).

## Not covered

- Bootloader unlock (this method does not unlock; bootloader stays locked/green).
- Persistent root / Magisk / custom kernel / ROM.
- Other Honor models or other kernels (do not try the profile on them).
- OTA updates: a newer build changes the kernel; this guide applies only to the build above.
