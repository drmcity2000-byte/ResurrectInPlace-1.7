# RIP 1.7 build status

## Completed and verified
- Original 1.5 ESP preserved byte-for-byte in the repository (8,188 bytes; SHA-256 recorded in CI).
- Original plugin successfully serialized and rebuilt through Spriggit; 20 original vanilla IDLE overrides and original ESL/master settings are retained.
- New Quest VMAD connects RIP16_Settings, RIP16_PlayerController and RIP16_MCM; old tracker MGEF attachment is detached.
- Papyrus source and SkyUI MCM source are in the repository.
- An earlier Papyrus compile and dependency-closure run passed for the previous controller revision. The current controller revision is awaiting a fresh compile result.
- Static source checks passed on prior commits.

## In progress / not yet verified
- Current Papyrus PEX compilation after moving state storage to script scope.
- Windows x64 CommonLibSSE-NG native DLL compilation.
- The Vortex package workflow, which requires successful PEX, ESP and DLL jobs.
- Native hook correctness and coverage under Skyrim SE 1.5.97.0.

## Important limits
- The current DLL source installs only the PlayerCharacter ActorValueOwner modifier-based Health write hook. It does not install an unverified KillImpl hook.
- That hook is a pre-mutation candidate for calls that use this exact method; complete coverage of fall, direct scripted kills, all DOT/trap paths and third-party mods is not proven.
- No in-game Skyrim testing has been completed. An installable ZIP, once built, must be labelled a development/test build until those paths are verified.
- Several MCM options are still data-only and not fully implemented in the native bridge.

**No fully tested release-ready 1.7 package is claimed.**
