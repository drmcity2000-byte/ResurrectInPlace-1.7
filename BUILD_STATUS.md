# RIP 1.7 build status

Last reviewed: 2026-12-15
Main branch head at review: b5341dd3cd0ea1ad6a2d8b1495673b53782353cf

## Completed and verified
- Original 1.5 ESP is preserved byte-for-byte in the repository (8,188 bytes; its SHA-256 is checked by CI).
- The original plugin has been serialized and rebuilt through Spriggit; 20 original vanilla IDLE overrides and original ESL/master settings are retained.
- Papyrus sources compile and the PEX dependency-closure check passes in workflow run 49489300362 (source commit d7bebfd2653d51c9e5b2dbf3fdd0c18002909c1f).
- The rebuilt ESP succeeds in the same workflow run.
- Source validation passes on main commit b5341dd3cd0ea1ad6a2d8b1495673b53782353cf.
- Player receiver scope is the exact PlayerCharacter singleton, with no sex restriction. A static guard now rejects accidental sex-based filters.
- MCM controls without working native behavior are visibly disabled; only settings with an implemented native path are pushed to the bridge.
- Native dependency manifest targets commonlibsse-ng-se for pre-AE Skyrim SE 1.5.x.

## In progress / not yet verified
- Workflow run 49489300362: Papyrus and ESP jobs succeeded; native job was still in "Install CommonLibSSE-NG" at the last status check.
- Native DLL compilation and PE verification have not yet completed.
- The Vortex package job has not started because it requires the native artifact.

## Important limits
- The native code has one PlayerCharacter ActorValueOwner modifier-based Health-write hook candidate (vtable group 5, slot 0x06). It is only a pre-mutation candidate for calls using that exact virtual method.
- Complete coverage of falls, direct scripted kills, all DOT/trap paths, killmoves and third-party mods is not proven. No universal "Health can never reach zero" guarantee is made.
- The speculative KillImpl hook remains deliberately absent because the exact 1.5.97 ABI/call ordering was not proven.
- The downed pose currently manipulates engine knock-state and calls PotentiallyFixRagdollState; this is not yet proof of a physical ragdoll animation/physics transition.
- External mod compatibility requires per-mod adapters; no universal third-party scene adapter is bundled.
- No Skyrim SE 1.5.97 in-game testing has been completed.

**No Vortex-installable ZIP or release-ready 1.7 package is currently claimed. Any first assembled ZIP will be labelled a development/test build pending in-game acceptance tests.**
