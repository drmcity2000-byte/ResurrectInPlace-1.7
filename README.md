# Resurrect in Place 1.7

**Target:** Skyrim Special Edition 1.5.97.0 (SKSE runtime-specific build).  
**Delivery target:** Vortex-ready Data-root ZIP.

## Scope
- Modern Default, Legacy 1.5 – No Blue Aura and persistent Custom profile.
- Player-only receiver; native code resolves the player singleton and rejects non-female player characters.
- Original 1.5 ESP records and vanilla IDLE overrides are retained where compatible.
- No global Essential/Protected/Immortal flags, global console toggles, camera takeover, teleport or blue aura.
- Recovery pauses while the current scene or an explicit compatibility adapter owns the player.

## Safety limitation
The native build currently targets the PlayerCharacter ActorValueOwner modifier-based Health write before the original function mutates Health. This is a candidate for the damage paths that use that exact method, not proof of universal protection. Direct script kills, some environmental damage, killmoves and third-party damage paths remain unverified. No unverified KillImpl hook is installed.

## Release status
A generated ZIP will be called Vortex-installable only after its ESP, four PEX scripts, and native DLL are present and its archive passes integrity checks. It will remain a **development/test build** until tested in Skyrim SE 1.5.97 with real damage paths and external defeat mods.

See [BUILD_STATUS.md](BUILD_STATUS.md) and [NativeBridge/HOOK_RESEARCH.md](NativeBridge/HOOK_RESEARCH.md).
