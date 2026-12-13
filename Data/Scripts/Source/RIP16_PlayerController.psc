Scriptname RIP16_PlayerController extends Quest

; Player-only registration coordinator. Attach to Resurrect_Quest.
; The native plugin owns all actor resolution, incoming damage interception,
; ragdoll, external scene ownership, recovery timing and recovery transition.
; It accepts only Game.GetPlayer() when the player's ActorBase.GetSex() == 1.

RIP16_Settings Property Settings Auto

Function ValidateAndNotifyNative()
    ; Native code resolves the one and only player receiver and checks sex.
    ; No NPC/follower reference or arbitrary actor is accepted from Papyrus.
    RIP17_NativeBridge.NotifyPlayerLoad()
    If Settings != None
        Settings.PushAllToNative()
    EndIf
    If Settings != None && Settings.bDebugLogging
        Debug.Trace("[RIP17] Native bridge asked to validate the female player receiver.")
    EndIf
EndFunction

Event OnInit()
    ValidateAndNotifyNative()
EndEvent

Event OnPlayerLoadGame()
    ValidateAndNotifyNative()
EndEvent
