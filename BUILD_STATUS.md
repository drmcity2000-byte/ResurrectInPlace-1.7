# Resurrect in Place 1.7 build status

Last reviewed: 2026-12-23  
Current source validated: `a3b6a5dd6e65cba319793325be961f531ad6a3ce`  
Current Vortex package source: `ac238b6e5527e753396e742b963420f9a060feb7`  
Latest static validation: [51300295468](https://github.com/drmcity2000-byte/ResurrectInPlace-1.7/actions/runs/51300295468)  
Current Vortex rebuild: [51300938060](https://github.com/drmcity2000-byte/ResurrectInPlace-1.7/actions/runs/51300938060)

## Previous verified baseline package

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

## 2026-12-23 native safety and test wave

The current native source adds:
- Atomic bridge-ready and player-validated flags.
- Fail-closed state/recovery APIs until the exact PlayerCharacter receiver and Health hook are ready.
- Publication of the original Health function before exposing the vtable thunk.
- Chaining to a compatible vfunc displaced during installation.
- Rejection of non-finite numeric Papyrus setting values.
- Rechecking of setting-gated external-scene ownership while state locks are held.
- A pure, separately unit-tested Health damage policy.
- **18 deterministic native policy tests**, run by the Windows MSVC job before native package creation. The current package run reports this test step successful.

The static source validator passed on current HEAD in run `51300295468`.

## Optional physical ragdoll integration

The native bridge includes a dynamic, optional More Ragdoll Control API v1 client:
- Looks for an already loaded `MoreRagdoll.dll` and the exported `GetMoreRagdollAPI`.
- Verifies API version 1 before making calls.
- Starts a timed ragdoll for the player and records whether RIP acquired the hold.
- Releases the hold only when RIP itself acquired it; it does not disable a ragdoll owned by another mod.
- Does not start its own ragdoll pose while an external scene already owns the player.
- Falls back to the existing experimental engine downed-state pose when the framework is missing, incompatible or refuses the request.

More Ragdoll is not bundled and is not required for RIP to load. Its published requirements include Behavior Data Injector and Pandora Behaviour Engine Plus. The More Ragdoll API has been inspected against its public v1 header, but this integration has not been tested inside Skyrim SE 1.5.97. A physical ragdoll is only expected when the framework and its behavior requirements are separately installed and working.

## Current updated package build state

Workflow run `51300193836` is building the integrated source at commit `ac238b6e5527e753396e742b963420f9a060feb7`.

At the last status review:
- Papyrus compile + PEX dependency closure: **PASS**.
- ESP reconstruction: **PASS**.
- Deterministic Health-policy tests on Windows MSVC (18 cases): **PASS**.
- Native CommonLibSSE-NG installation: **IN PROGRESS**.
- Native DLL configure/build and package assembly: **PENDING**.

Do not treat the rebuild as complete until the native build and package jobs pass, the artifact is downloaded, and its inner ZIP, DLL architecture, contents and checksum are inspected.

## Configuration and MCM boundaries

- Modern Default: Health threshold mode at 50%, 5-second recovery delay and 100% Health restoration.
- Legacy 1.5: lethal-boundary mode and 10-second recovery pacing; blue/aura visuals remain disabled.
- Persistent Custom profile remains available.
- Receiver is the exact `PlayerCharacter` singleton; there is no sex filter.
- MCM controls without a verified native implementation remain disabled.
- More Ragdoll support is optional; the base RIP package does not include that framework or its behavior dependencies.

## Release blockers

1. The Health hook remains a candidate interception of PlayerCharacter's modifier-based `ActorValueOwner::RestoreActorValue` virtual call (vtable group 5, slot 0x06). Its exact ABI/call coverage against Skyrim SE 1.5.97.0 has not been independently proven in-game.
2. Fall/environmental damage, direct scripted `SetActorValue` writes, poison/DOT, traps, vanilla killmoves, one-shot attacks and all third-party damage paths do not have a universal prevention guarantee.
3. No `KillImpl` hook is installed; its exact 1.5.97 ABI and call order remain unverified. The non-lethal enemy killmove-like animation flow is not implemented.
4. The fallback downed pose uses actor knock-state handling and `PotentiallyFixRagdollState`; it is not demonstrated physical ragdoll physics. Optional More Ragdoll integration has not yet been tested in-game.
5. External-scene handling has scene checks and RIP's manual `BeginExternalScene` / `EndExternalScene` API. No universal or specific third-party adapter is bundled or tested.
6. No Skyrim SE 1.5.97 runtime test, camera test, actual ragdoll test, save/load test, repeated vanilla NPC killmove test or third-party conflict test has been completed.

**Status:** source hardening and static validation are complete; the updated Vortex build is in progress. The previous known-good package is a development/test build. No artifact should be called release-ready until the new package passes archive verification and the in-game acceptance suite is completed.
