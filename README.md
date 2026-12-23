# Resurrect in Place 1.7

**Target:** Skyrim Special Edition 1.5.97.0 (SKSE runtime-specific build).  
**Delivery:** Vortex-importable Data-root ZIP; current package designation is development/test.

## Scope

- Receiver is the exact `PlayerCharacter` singleton. No player-sex restriction is applied; NPCs and followers are not RIP receivers.
- Modern Default uses the selected Health-threshold mode (50%), a 5-second recovery delay, and 100% Health restoration.
- Legacy 1.5 is retained as a separate preset with lethal-boundary mode and 10-second recovery pacing. Legacy blue/aura visuals remain disabled.
- Original 1.5 plugin data and compatible vanilla IDLE overrides are retained through the ESP reconstruction pipeline.
- No global Essential/Protected/Immortal flags, global console toggles, camera takeover, teleport or blue aura.
- Recovery pauses for detected scenes or explicitly registered adapters when the corresponding MCM compatibility switches are enabled.

## Optional physical ragdoll

The native bridge can use **More Ragdoll Control API v1** when `MoreRagdoll.dll` is already loaded. RIP uses the public v1 interface to start a timed ragdoll, then releases only the ragdoll hold that RIP itself acquired. If the framework is absent, its API version is incompatible, or the request is refused, RIP falls back to its experimental engine downed-state pose.

More Ragdoll is **not bundled** and is not required to load RIP. Its published requirements include Behavior Data Injector and Pandora Behaviour Engine Plus. Install and behavior-generate those separately before expecting physical ragdoll behavior. A successful DLL build does not prove that the external framework's behavior patch is installed or working.

## Build status

The previous full Vortex development/test ZIP was successfully built and verified in GitHub Actions run `50013554895`. The current source adds native fail-closed guards, deterministic Health-policy tests, MCM-controlled external-scene ownership and optional More Ragdoll integration.

- Latest static source validation: [run 51300295468](https://github.com/drmcity2000-byte/ResurrectInPlace-1.7/actions/runs/51300295468) — success.
- Current Vortex rebuild: [run 51300193836](https://github.com/drmcity2000-byte/ResurrectInPlace-1.7/actions/runs/51300193836) — Papyrus, ESP and Health-policy tests have passed; the Windows native job is still installing CommonLibSSE-NG at last review. The new ZIP is not yet verified.

See [BUILD_STATUS.md](BUILD_STATUS.md) and [NativeBridge/HOOK_RESEARCH.md](NativeBridge/HOOK_RESEARCH.md) for precise verification boundaries.

## Safety and implementation limits

The native bridge targets the PlayerCharacter ActorValueOwner modifier-based Health write (vtable group 5, slot 0x06). This is a candidate interception for damage paths that call through that exact method, not proof of universal protection. Direct script writes, some fall/environmental damage, poison/DOT, traps, vanilla killmoves and third-party damage paths remain unverified. No universal guarantee is made that Health can never reach zero.

The current downed state uses actor knock-state handling when More Ragdoll is unavailable; this is not proof of physical ragdoll physics or a final animation. More Ragdoll integration is optional and not yet tested inside Skyrim SE 1.5.97. A non-lethal enemy killmove-like animation flow is not yet implemented. Killmove MCM controls without a verified native implementation remain disabled.

No Skyrim SE 1.5.97 in-game, Vortex installation, camera, physics ragdoll, save/load, repeated NPC killmove or third-party compatibility test has been completed. The package must remain a **development/test build** until those tests pass.

See [BUILD_STATUS.md](BUILD_STATUS.md) and [NativeBridge/HOOK_RESEARCH.md](NativeBridge/HOOK_RESEARCH.md) for detailed verification boundaries.
