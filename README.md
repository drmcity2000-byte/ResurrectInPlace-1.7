# Resurrect in Place 1.7

**Target:** Skyrim Special Edition 1.5.97 (runtime-specific build).  
**Delivery target:** a Vortex-installable archive with the actual ESP and compiled PEX scripts; an SKSE plugin is included only after its runtime hook is proven and built.

## Current repository stage

This repository is the build workspace for the 1.7 rewrite. It is not currently an installable mod. Do not copy the 1.5 ESP/PEX into a 1.7 package and do not treat source-only archives as releases.

The 1.7 design includes:
- Modern Default, Legacy 1.5 – No Blue Aura, and a separately persisted Custom profile.
- PlayerCharacter-only protection and state management.
- No global console toggles, permanent Essential/Protected state, camera takeover, forced teleport, or blue aura.
- Recovery is deferred while an external scene/animation owns the player.
- Vanilla killmove eligibility must remain available after recovery.

## Safety and implementation gates

A Papyrus `OnDying` handler is not a pre-lethal damage guard. The native interception point must be demonstrated to run before lethal Health mutation/death finalization on **Skyrim SE 1.5.97**, and tested across melee, ranged, magic, poison/DOT, traps, fall/environmental and scripted damage. No placeholder DLL is acceptable.

The ESP must be rebuilt with a settings quest, PlayerRef alias, correct script properties and MCM integration. The original 1.5 plugin must be audited before any forms/effects are reused. The blue aura is excluded.

## Build status

- Papyrus source: in development; not yet compiled to PEX.
- ESP: not yet rebuilt or validated.
- Native SKSE bridge: hook research required; no DLL is shipped.
- Skyrim runtime/Vortex testing: not yet performed.

See [BUILD_STATUS.md](BUILD_STATUS.md) for the live gate list.