Scriptname RIP17_NativeBridge Hidden

; Papyrus ABI implemented by ResurrectInPlace.dll.
; Every actor-sensitive operation resolves the player singleton internally.

Function SetSetting(String asKey, Float afValue) Global Native
Function NotifyPlayerLoad() Global Native

; Runtime state:
; 0=normal, 1=downed, 2=external scene/killmove, 3=recovery pending,
; 4=recovering, 5=unknown or bridge unavailable.
Int Function GetPlayerState() Global Native
Bool Function IsSafeRecoveryReady() Global Native
Bool Function RequestSafeRecovery() Global Native

; Optional compatibility adapter calls for mods with externally owned scenes.
Function BeginExternalScene() Global Native
Function EndExternalScene() Global Native
