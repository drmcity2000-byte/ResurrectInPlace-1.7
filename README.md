# Resurrect in Place 1.7

**Target:** Skyrim Special Edition 1.5.97.0 (SKSE runtime-specific build).  
**Delivery:** Vortex-importable Data-root ZIP; current artifact is labelled development/test.

## Scope

- Receiver is the exact `PlayerCharacter` singleton. No player-sex restriction is applied; NPCs and followers are not RIP receivers.
- Modern Default uses the selected Health-threshold mode (50%), a 5-second recovery delay, and 100% Health restoration.
- Legacy 1.5 is retained as a separate preset with lethal-boundary mode and 10-second recovery pacing. Legacy blue/aura visuals remain disabled.
- The original 1.5 ESP is reconstructed and retained with its original records and compatible vanilla IDLE overrides.
- No global Essential/Protected/Immortal flags, global console toggles, camera takeover, teleport or blue aura.
- Recovery pauses while the current scene or an explicit compatibility adapter owns the player. The current build does not bundle universal third-party adapters.

## Current package

The GitHub Actions Vortex package run `50013554895` (17 December 2026, source commit `9a5c42d81ef04d98816139c21c8b688588a4ca0a`) completed its Papyrus, ESP, native DLL and package jobs successfully. Its output contains the ESP, four PEX scripts, Papyrus source files and x64 `SKSE/Plugins/ResurrectInPlace.dll`. The inner ZIP passed archive integrity and SHA-256 verification.

The ZIP is suitable for Vortex import as a **development/test build**. It is not a release-ready mod: Skyrim SE 1.5.97 runtime testing, damage-path coverage, camera/get-up tests, physical ragdoll validation and third-party compatibility testing remain outstanding.

## Safety and implementation limits

The native bridge targets the PlayerCharacter ActorValueOwner modifier-based Health write (vtable group 5, slot 0x06). This is a candidate interception for damage paths that call through that exact method, not proof of universal protection. Direct script writes, some fall/environmental damage, poison/DOT, traps, vanilla killmoves and third-party damage paths remain unverified. No universal guarantee is made that Health can never reach zero.

The current downed state uses actor knock-state handling and `PotentiallyFixRagdollState`; it is not proof of physical ragdoll physics or a final animation. A non-lethal enemy killmove-like animation flow is not yet implemented. MCM controls without a verified native implementation remain disabled.

See [BUILD_STATUS.md](BUILD_STATUS.md) and [NativeBridge/HOOK_RESEARCH.md](NativeBridge/HOOK_RESEARCH.md) for detailed verification boundaries.
