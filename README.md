# Resurrect in Place 1.7

**Target:** Skyrim Special Edition 1.5.97.0 (SKSE runtime-specific build).  
**Delivery:** Vortex-importable Data-root ZIP; current package designation is development/test.

## Scope

- Receiver is the exact `PlayerCharacter` singleton. No player-sex restriction is applied; NPCs and followers are not RIP receivers.
- Modern Default uses the selected Health-threshold mode (50%), a 5-second recovery delay, and 100% Health restoration.
- Legacy 1.5 is retained as a separate preset with lethal-boundary mode and 10-second recovery pacing. Legacy blue/aura visuals remain disabled.
- Original 1.5 plugin data and compatible vanilla IDLE overrides are retained through the ESP reconstruction pipeline.
- No global Essential/Protected/Immortal flags, global console toggles, camera takeover, teleport or blue aura.
- Recovery pauses while the current scene or an explicit compatibility adapter owns the player. The current build does not bundle universal third-party adapters.

## Build status

A previous full Vortex development/test ZIP was successfully built and verified in GitHub Actions run `50013554895`. The source has since received additional native safety hardening. The current source validation passes in run `51298058876`; the updated Vortex rebuild is in progress in run `51298052823`. See [BUILD_STATUS.md](BUILD_STATUS.md) for precise status and artifact verification.

## Safety and implementation limits

The native bridge targets the PlayerCharacter ActorValueOwner modifier-based Health write (vtable group 5, slot 0x06). This is a candidate interception for damage paths that call through that exact method, not proof of universal protection. Direct script writes, some fall/environmental damage, poison/DOT, traps, vanilla killmoves and third-party damage paths remain unverified. No universal guarantee is made that Health can never reach zero.

The current downed state uses actor knock-state handling and `PotentiallyFixRagdollState`; it is not proof of physical ragdoll physics or a final animation. A non-lethal enemy killmove-like animation flow is not yet implemented. MCM controls without a verified native implementation remain disabled.

See [BUILD_STATUS.md](BUILD_STATUS.md) and [NativeBridge/HOOK_RESEARCH.md](NativeBridge/HOOK_RESEARCH.md) for detailed verification boundaries.
