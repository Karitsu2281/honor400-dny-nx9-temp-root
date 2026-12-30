# Temporary root on HONOR 400 (DNY-NX9) — Android 16 / MagicOS 10

RAM-only (temporary) root guide for the **HONOR 400 (DNY-NX9)** on the exact build/kernel below,
using **LSPrivilege 1.2 (632)** (CVE-2026-43499 / GhostLock `multicast_waiter`) and
**KernelSU-Next v3.4.2** late-load, from an adb shell (no Shizuku, no PC-side exploit).

> Status: **User Reported** in `awesome-temporary-root` — issue
> [#97](https://github.com/fynks/awesome-temporary-root/issues/97).
> It works on this exact kernel; success is probabilistic (2 of 5 clean-boot attempts in testing);
> failed attempts panic and warm-reboot the phone. Read the whole file before running anything.

## Target (must match exactly)

| | |
|---|---|
| Device | HONOR 400 (global), model `DNY-NX9`, codename `HNDNYX`, product `DNY-NX9EEA` |
| Region / build | EEA `C430` — build `10.0.0.211C430E5R2P3`, security patch `2026-09-01` |
| OS | Android 16 / MagicOS 10 (SDK 36) |
| Kernel (`uname -r`) | `5.15.180-android13-8-00018-g9b2308ac0ad6-ab14563692` |
| Page size | 4 KiB (4096 bytes) |
| Fingerprint | `HONOR/DNY-NX9EEA/HNDNYX:16/HONORDNY-N39/10.0.0.211C430E5R2P3:user/release-keys` |
| Boot state | locked, green, slot `_b`, `ro.boot.flash.locked=1`, SELinux Enforcing |

Check first:

```sh
adb shell getprop ro.build.version.incremental
adb shell uname -r
```

If `uname -r` is not exactly `5.15.180-android13-8-00018-g9b2308ac0ad6-ab14563692`, **stop** —
the profile is offset-matched to this kernel. See [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md).

## What this is / is not

- **Is:** root (`su`, uid 0, context `u:r:ksu:s0`) in RAM via KernelSU-Next late-load, for the
  current boot only. SELinux stays Enforcing after the handoff.
- **Is not:** bootloader unlock, persistent root, custom recovery/ROM, or a partition write.
  Everything is gone after a reboot. No persistent modification is made.

## Success rate and risk

- 5 clean-boot attempts with the same command: **2 succeeded** (attempts 1 and 5),
  **3 failed** with kernel panic + warm reboot (`reboot_reason=AP_S_PANIC`,
  `sreason=read-only`). The panic comes from the LSPrivilege race, not from the handoff.
- Failed attempts reboot the phone abruptly; no lasting damage was observed.
- Root runtime: the successful run completed at ~20 s after launch (`boot_ms` ≈ 71 s and
  ≈ 174 s from boot to attempt — no fixed delay needed).
- **Back up your data** and keep the phone charged. Do not run while the phone is doing something
  important.

## Files you need

Files are **not** redistributed here; download them and verify the sha256. The LSPrivilege
`pre-release` tag is *rolling* — its assets were refreshed after this build was tested
(2026-12-24), so make sure the files match the hashes below.

| File | Where | sha256 |
|---|---|---|
| `lsprivilege` (standalone, 322,336 B) | https://github.com/LSPosed/LSPrivilege/releases/tag/pre-release | `17d72583ac58c00fd3557930223456ee5139487912c15578c9c2d0b3811f8bf9` |
| `5.15.180-android13-8-00018-g9b2308ac0ad6-ab14563692.bin` → rename to `profile.bin` | `LSPrivilege-kernel-profiles.zip` from the same release | `037da687c58ec08bdb0787912d53b516f1368dca4711afd925a33a33bef229e1` |
| `LSPrivilege-release.apk` (1.2 (632)) | same release | `4d6a38cbf7ed29e88373a4920428972f902330687dd57efd2466bf64ee3cac35` |
| `KernelSU_Next_v3.4.2_33355-release.apk` | https://github.com/KernelSU-Next/KernelSU-Next/releases/tag/v3.4.2 | `774a5511f7034a4930e881114e202319cbdc34c5aaaa5c7c6b6d2902364e4c58` |
| `ksud-aarch64-linux-android` → `ksud.real` | same KernelSU-Next release | `2771a2ae989b522b5d70f3288ad5a2f379488962d09c1fe11e13a745eba89362` |
| `aarch64_android13-5.15_kernelsu.ko` (late-load module) | same KernelSU-Next release | `d58d71d00e1ff49998a9c6d690fa2d8aa9567959ecff399a1b9ccc20199e68f0` |

Put these five files in one folder on the PC and point `LS_FILES` at it: `lsprivilege`,
`5.15.180-android13-8-00018-g9b2308ac0ad6-ab14563692.bin` (the profile — it is pushed to the
phone as `profile.bin`), `ksud-aarch64-linux-android`, `LSPrivilege-release.apk` and
`KernelSU_Next_v3.4.2_33355-release.apk`.

## Step by step

### 1. PC side: push files and install the apps

```sh
# Linux/macOS/Git Bash; set LS_FILES to the folder with the files above
LS_FILES=/path/to/files sh scripts/setup.sh
```

`scripts/setup.sh` does:

1. `adb push lsprivilege` and `profile.bin` → `/data/local/tmp/lspriv/`
2. `adb push ksud-aarch64-linux-android` → `/data/local/tmp/ksud.real`
3. creates the wrapper `/data/local/tmp/ksud`:
   ```sh
   #!/system/bin/sh
   exec /data/local/tmp/ksud.real "$@" --allow-shell
   ```
   (`--allow-shell` lets `su` be used from the adb shell after the handoff; it is only used in the
   handoff phase)
4. `adb install -r` the KernelSU-Next manager APK and the LSPrivilege APK.

### 2. Clean reboot, screen awake

Reboot the phone (`adb reboot`), unlock the screen, keep it on:
`svc power stayon usb`. Each attempt in testing started from a clean boot.

### 3. Run the exploit from the adb shell (`uid=2000`)

```sh
cd /data/local/tmp/lspriv
LSPRIVILEGE_HOME=/data/local/tmp/lspriv \
LSPRIVILEGE_KSUD=/data/local/tmp/ksud \
LSPRIVILEGE_KSU_LOG=/data/local/tmp/lspriv/ksu.log \
./lsprivilege --load-prebuilt-profile /data/local/tmp/lspriv/profile.bin
```

Or from the PC: `sh scripts/run-root.sh`.

Do **not** run other adb commands or poll the device while the exploit is running — let the
process work without interference (same as the tested run).

Normal mode, **no Shizuku**. CPU pair is selected automatically (`main=0 consumer=1`).
In the adb/shell flow `Seccomp=0 Seccomp_filters=0`, so the W3 seccomp-bypass stage is skipped.

Expected good run (tail):

```
[*] multicast route status=0 clean=1/1 step=0 errno=0
[*] [route] route_done status=0 clean=1/1 step=0 errno=0 calls=1 success=1
[*] child uid = 0
[+] child is root!
[+] no app seccomp filter (adb/shell flow); skipping W3
[*] handoff: child=... alive=1 sent=1 errno=0
[*] enforce=1 (enforcing)
[+] KernelSU ready
```

If the phone **reboots abruptly** or adb disconnects, that is the known panic failure: wait for it
to boot, reconnect, and try again (up to a few attempts). See
[docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md).

### 4. Verify

```sh
adb shell su -c id
# uid=0(root) gid=0(root) groups=0(root) context=u:r:ksu:s0
adb shell getenforce
# Enforcing
adb shell 'cat /proc/modules | grep kernelsu'   # kernelsu ... Live
adb shell 'tail -n 12 /data/local/tmp/lspriv/ksu.log'
# [*] policy fixup rc=0
# [*] late-load --kmi android13-5.15
# [*] late-load exit=0
# [+] KernelSU module loaded
```

Or from the PC: `sh scripts/verify.sh`.

The KernelSU-Next manager app should now work for the rest of this boot. Reboot = root gone.

## Known issues

- **Panics on failed attempts** (`AP_S_PANIC`, `sreason=read-only`); resolved against the exact
  kernel to `rt_mutex_adjust_prio_chain+0x1b0` (`waiter->lock = NULL`) and `+0x984` (refcount on a
  corrupted `lock->owner` pointing to read-only memory) — the LSPrivilege primitive race. Just
  retry.
- `ksu.log` lines start with `[*]`; in Markdown text wrap them in backticks or the `*` is eaten.
- `pre-release` assets may differ from the tested hashes — check the sha256 table.

## More docs

- [docs/METHOD.md](docs/METHOD.md) — how the chain works.
- [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) — exact builds/kernels and what does not apply.
- [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) — panics, retries, timings, what to avoid.
- [evidence/](evidence/) — sanitized logs from the successful attempt (run log, handoff log,
  dmesg excerpt, reboot-reason evidence).

## Related

- LSPrivilege: https://github.com/LSPosed/LSPrivilege — kernel profile PR:
  https://github.com/LSPosed/LSPrivilege/pull/994
- KernelSU-Next: https://github.com/KernelSU-Next/KernelSU-Next
- `awesome-temporary-root` device report: https://github.com/fynks/awesome-temporary-root/issues/97
- Same device on a newer build (Android 17, kernel 5.15.194):
  https://github.com/Haoyu-UT/sesame-root/issues/7

## Disclaimer / license

Personal research on a device I own. Use at your own risk: root gives full control of the phone
and failed attempts can panic/reboot it. Not affiliated with HONOR, LSPosed or KernelSU-Next.
Code and scripts: MIT (see [LICENSE](LICENSE)); documentation and logs: CC BY 4.0 (see [LICENSE.md](LICENSE.md)).
