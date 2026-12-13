Scriptname RIP17_NativeBridge extends Quest Hidden

; Papyrus ABI for the RIP 1.7 SKSE plugin.
; These globals are implemented by ResurrectInPlace.dll.
; They deliberately expose a narrow player-only interface to Papyrus.

; 0 = normal, 1 = downed, 2 = external scene, 3 = recovery pending,
; 4 = recovering, 5 = unknown / bridge not ready.
Int Function GetPlayerState() Global Native

; True only after native recovery delay has elapsed and external ownership ended.
Bool Function IsSafeRecoveryReady() Global Native

; Requests the already-authorized recovery transition. Returns false if
; the native state changed, another mod owns the scene, or recovery is disabled.
Bool Function RequestSafeRecovery() Global Native

; Rebuilds transient player references and revalidates the current player alias
; after Papyrus quest initialization or a loaded save.
Function NotifyPlayerLoad() Global Native
