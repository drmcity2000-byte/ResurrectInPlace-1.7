# Resurrect in Place 1.7 build status

Last reviewed: 2026-12-17  
Source commit reviewed: `529e570b67c261df2851d5bbba275a69868aca94`

## Verified outputs

- The original 1.5 ESP is preserved byte-for-byte in the repository (8,188 bytes; SHA-256 `6f9847b5be6068a4fa995165a5606a744955315691118166116add7f99a66e24`).
- The ESP reconstruction pipeline passes on the reviewed source commit. The resulting plugin retains the original ESL/master settings and all 20 original vanilla IDLE overrides; the player quest script set and old tracker-script detachment are checked by the transformation.
- Papyrus compilation and PEX dependency-closure validation passed in workflow run `50011403585`. The output contains four PEX files: `RIP16_Settings.pex`, `RIP16_PlayerController.pex`, `RIP16_MCM.pex`, and `RIP17_NativeBridge.pex`.
- ESP reconstruction passed in workflow run `50011403585`. The artifact `rip-esp` contains `Resurrect in Place.esp`.
- Static source validation passed on commit `529e570b67c261df2851d5bbba275a69868aca94` in workflow run `50011403623`.
- The receiver scope is the exact `PlayerCharacter` singleton; there is no sex-based receiver restriction.
- MCM controls without a working native path remain disabled, and only settings with an implemented native path are pushed to the bridge.
- Modern Default is configured for the selected Health threshold mode (50%), 5-second recovery delay, and 100% Health restoration. Legacy 1.5 remains a separate profile with 10-second pacing; the legacy visual effects remain disabled (no blue aura).

## Current build state

Workflow run `50011403585` for source commit `529e570b67c261df2851d5bbba275a69868aca94` has:
- Papyrus: success.
- ESP: success.
- Source validation (separate run `50011403623`): success.
- Native: still in `Install CommonLibSSE-NG`; C++ configure/build has not started in the last observed status.
- Vortex package: waiting on the native artifact.

The downloaded Papyrus and ESP workflow artifacts were checked with `unzip -t`. A full Vortex installer has **not** been produced or verified. Do not treat the separate Papyrus/ESP artifacts as an installable mod.

## Important implementation limits

- The current native damage hook is a candidate interception for PlayerCharacter's modifier-based `ActorValueOwner::RestoreActorValue` virtual call (vtable group 5, slot 0x06). CommonLib's `ActorValueOwner` declaration identifies `RestoreActorValue` as slot 0x06. This only describes the targeted call path; complete in-game interception coverage is not established.
- Coverage of fall/environment damage, direct scripted `SetActorValue` writes, poison/DOT, traps, vanilla killmoves, and all third-party damage paths is not proven. There is no universal guarantee that Health can never reach zero.
- The speculative `KillImpl` hook remains absent because its exact Skyrim SE 1.5.97 ABI/call order has not been independently proven.
- The current downed pose uses the actor knock-state and `PotentiallyFixRagdollState`; it is not proof of a physical ragdoll transition or a final animation.
- No enemy killmove-like animation flow is implemented or claimed. The MCM's killmove controls remain disabled; vanilla NPC killmove eligibility is not intentionally patched by RIP.
- External scene support currently consists of RIP's manual `BeginExternalScene` / `EndExternalScene` API plus scene-state checks. No SexDefeat or universal third-party adapter is bundled or tested.
- When RIP already owns a downed state and an external scene begins, the current hook is intended to let damage continue only down to 1 Health. This policy still needs gameplay compatibility testing with the specific external mod.
- No Skyrim SE 1.5.97 in-game testing, Vortex installation test, camera test, ragdoll physics test, or third-party compatibility test has been completed.

**Status:** source and component artifacts are partially verified; the native DLL and full development/test Vortex ZIP remain unverified. Any first complete installer must be labelled a development/test build pending in-game acceptance tests, not a release-ready mod.
