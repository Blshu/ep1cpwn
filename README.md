# ep1cpwn

An experimental iOS 15 rootless semi-jailbreak and tweak-injection environment powered by **TrollStore** and **ElleKit**.

> **Disclaimer:** This project is currently an early Proof-of-Concept (PoC) intended for security research and educational purposes on personal test devices (tested on iPad Air 2, iPadOS 15.8.3).

## Current Status (v0.1.0-poc)

- [x] **TrollStore Entitlements & Packaging Pipeline:** Automated `ldid` signing and `.ipa` generation via Xcode Run Script.
- [x] **Legacy `ldid` Compatibility Workaround:** Encodes modern Swift-built `libellekit.dylib` into Base64 (`ellekit.b64`) at build time to bypass iOS 15 `ldid` Mach-O header parsing errors (`Error 175`), decoding it at runtime with root privileges.
- [x] **Rootless Bootstrap (`/var/jb`) Deployment:** Deploys `ep1cd` daemon, `libellekit.dylib`, and `TweakInject` dylibs into `/var/jb` with proper `root:wheel` (`0755`) permissions and registers the LaunchDaemon via `launchd` XPC routines.
- [x] **Runtime Dylib Injection PoC:** Verified `DYLD_INSERT_LIBRARIES` loading and constructor execution inside target processes (`tweak_loaded.txt` verified).
- [ ] **Actual Function Hooking (`EKHook` / `MSHookFunction`):** Link `libellekit.dylib` symbols and hook C/Objective-C functions.
- [ ] **System-wide & Third-party Target Expansion:** Extend injection targets beyond self-spawned processes.

## Build Requirements

- macOS with Xcode & Command Line Tools
- [`ldid`](https://github.com/ProcursusTeam/ldid) installed via Homebrew (`/opt/homebrew/bin/ldid`)
- [ElleKit](https://github.com/evelyneee/ElleKit) cloned locally (default script path: `~/Documents/ElleKit`)
- An iOS 15 device with **TrollStore** installed

## License

This project (`ep1cpwn`) is licensed under the [Apache License 2.0](LICENSE).  
Third-party components remain under their respective licenses:
- **ElleKit:** BSD 3-Clause License
- **TrollStore:** MIT License

## Credits & Acknowledgments

- **[ElleKit](https://github.com/evelyneee/ElleKit)** by **[evelyneee](https://github.com/evelyneee)** — Core rootless tweak injection and hooking framework powering `ep1cpwn`. All rights and credits for ElleKit belong to its original author.
- **[TrollStore](https://github.com/opa334/TrollStore)** by **[opa334](https://github.com/opa334)** — CoreTrust exploit and permanent app signing utility enabling root-privileged execution.
