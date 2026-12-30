# Troubleshooting

## The phone reboots / adb disconnects during the attempt

That is the known failure mode of the LSPrivilege primitive on this kernel.

- On the next boot `/proc/cmdline` showed:
  `normal_reset_type=AP_S_PANIC`, `reboot_reason=AP_S_PANIC`, `sreason=read-only`,
  `reset_type=WARM` (see `evidence/reboot-reason-evidence.txt`).
- Resolved against the exact kernel, the panics were in the rt_mutex priority-inheritance chain:
  - `rt_mutex_adjust_prio_chain+0x1b0` — `waiter->lock == NULL`
  - `rt_mutex_adjust_prio_chain+0x984` — refcount write on a corrupted `lock->owner` pointing
    to read-only memory
  → race inside the exploit primitive, not the KernelSU handoff.
- What to do: let the phone boot, reconnect USB, `adb wait-for-device`, unlock the screen and run
  the same command again from a fresh boot.
- Observed: 5 attempts with the same command → 2 successes (attempts 1 and 5), 3 panics
  (attempts 2–4). No lasting damage was observed.

## While the exploit is running

- Do not launch other adb commands or poll the device during the attempt — let the process run
  without interference (the successful runs had no adb activity while the exploit was working).
- The run either ends with `[+] KernelSU ready` or the phone panics/reboots; wait up to a couple
  of minutes before concluding it hung.

## How long to wait

- The exploit itself completes in ~20 s after launch (`exploit complete` at T+19.7 s in the
  successful run). `boot_ms` at attempt time was ~71 s and ~174 s (no fixed delay needed).
- Give it up to ~2 minutes; if the phone has not rebooted and nothing happens, check the console
  output.

## It printed an error about the profile / kernel

- Check `adb shell uname -r` is exactly
  `5.15.180-android13-8-00018-g9b2308ac0ad6-ab14563692`. The profile is bound to it.
- Make sure the argument is `--load-prebuilt-profile` with the path to `profile.bin` and that
  `profile.bin` is the `.bin` extracted from `LSPrivilege-kernel-profiles.zip` for this kernel
  (sha256 `037da687…29e1`).
- The `pre-release` assets may have been refreshed: verify the sha256 of `lsprivilege` and the
  profile (see README table).

## `su` is not found / permission denied after "KernelSU ready"

- The `LSPRIVILEGE_KSUD` must point to the wrapper (`/data/local/tmp/ksud`) that appends
  `--allow-shell`, not directly to the `ksud.real` binary.
- Check `ksu.log` for `late-load exit=0` and `[+] KernelSU module loaded`.
- Confirm the manager app is KernelSU-Next v3.4.2 and that the module KMI is
  `android13-5.15` (`aarch64_android13-5.15_kernelsu.ko`).

## After reboot

Root is gone by design (RAM-only). Run the procedure again from a clean boot.

## Things to avoid

- Do not run the profile on another kernel/build.
- Do not install system/OTA updates if you want to reproduce this exact build.
- Do not treat this as a bootloader unlock — it is not one.
