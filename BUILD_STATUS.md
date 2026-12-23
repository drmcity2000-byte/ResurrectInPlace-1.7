# Resurrect in Place 1.7 build status

Last reviewed: 2026-12-23  
Current source HEAD: `dc9fc20c6ceead1c263c743b6602cafc1dee545f`  
Current package rebuild: [GitHub Actions run 51298052823](https://github.com/drmcity2000-byte/ResurrectInPlace-1.7/actions/runs/51298052823)  
Latest static validation: [run 51298058876](https://github.com/drmcity2000-byte/ResurrectInPlace-1.7/actions/runs/51298058876)

## Verified previous package

The previous known-good Vortex package was built by workflow run `50013554895` on 17 December 2026 from source commit `9a5c42d81ef04d98816139c21c8b688588a4ca0a`.

Its jobs all completed successfully:
- Papyrus compile and PEX dependency closure: PASS.
- ESP reconstruction: PASS.
- Native MSVC x64 build and DLL staging: PASS.
- Vortex archive assembly and ZIP integrity test: PASS.

The Vortex artifact was downloaded and inspected. Its inner ZIP contains:
- `Resurrect in Place.esp`
- Four PEX scripts: `RIP16_Settings.pex`, `RIP16_PlayerController.pex`, `RIP16_MCM.pex`, `RIP17_NativeBridge.pex`
- `SKSE/Plugins/ResurrectInPlace.dll` (373,760 bytes; PE32+ x86-64)
- Four matching Papyrus source files under `Scripts/Source/`

The prior inner ZIP passed `unzip -t`; its SHA-256 was `a8e2a43e043b279fcdfe3026b1e22c14f2d83f91037df49d4ae00083e3d8213d`.

## 2026-12-23 hardening wave

The current source adds the following protections:
- Native bridge readiness flags are atomic.
- `GetPlayerState`, `IsSafeRecoveryReady` and `RequestSafeRecovery` fail closed while the bridge or health hook is not ready.
- The original Health virtual-function pointer is published before the vtable thunk becomes visible, preventing a null-original window from swallowing an ActorValueOwner write.
- If a compatible vfunc was displaced during installation, the hook chains to the displaced function rather than restoring a stale pointer.
- Recovery rechecks registered external-scene ownership while holding the state lock.
- Non-finite numeric Papyrus setting values are rejected before they enter runtime configuration.
- The static validator checks these requirements.

Commits in this wave:
- `6ca9dd4b2f321b1150ac90e784f6067aaddcbfb4` — fail-closed native readiness.
- `c28189b43a3527be1ef7d0950735830177e11db8` — safe original-function publication and hook chaining.
- `a86b8dbc43936c9093b1531e226178a641abca40` and `093782421278f8498448070348f1b5930f52e7de` — static checks and matcher correction.
- `46aea63f71be4d05c37967c7370465d7e1de399d` — finite-setting and external-scene recovery guards.
- `dc9fc20c6ceead1c263c743b6602cafc1dee545f` — static tests for the final guards.

Static source validation on the current HEAD passed in run `51298058876`. The current Vortex rebuild run `51298052823` has Papyrus and ESP jobs passing; its native MSVC/CommonLib job is still running at the last status check. Do not treat the rebuild as complete until that run finishes and its artifact is downloaded and inspected.

## Configuration and MCM boundaries

- Modern Default: Health threshold mode at 50%, 5-second recovery delay and 100% Health restoration.
- Legacy 1.5: lethal-boundary mode and 10-second recovery pacing; blue/aura visuals remain disabled.
- Persistent Custom profile remains available.
- Receiver is the exact `PlayerCharacter` singleton; there is no sex filter.
- MCM controls without a verified native implementation remain disabled.

## Release blockers

1. The Health hook remains a candidate interception of PlayerCharacter's modifier-based `ActorValueOwner::RestoreActorValue` virtual call (vtable group 5, slot 0x06). Its exact ABI/call coverage against Skyrim SE 1.5.97.0 has not been independently proven in-game.
2. Fall/environmental damage, direct scripted `SetActorValue` writes, poison/DOT, traps, vanilla killmoves, one-shot attacks and all third-party damage paths are not covered by a universal guarantee.
3. No speculative `KillImpl` hook is installed; its exact 1.5.97 ABI and call order remain unverified.
4. The current downed pose uses actor knock-state handling and `PotentiallyFixRagdollState`; real physics ragdoll is not demonstrated.
5. The non-lethal enemy killmove-like animation flow is not implemented.
6. External-scene handling has scene checks and RIP's manual `BeginExternalScene` / `EndExternalScene` API. No universal or specific third-party adapters are bundled or tested.
7. No Skyrim SE 1.5.97 runtime test, camera test, actual ragdoll test, save/load test, repeated vanilla NPC killmove test or third-party conflict test has been completed.

**Status:** source hardening is committed and statically validated. A known-good development/test ZIP exists from the earlier successful run. The updated rebuild is still pending. No package is a release-ready mod until the in-game acceptance tests pass.
