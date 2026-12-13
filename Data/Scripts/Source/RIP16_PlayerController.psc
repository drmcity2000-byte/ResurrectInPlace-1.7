Scriptname RIP16_PlayerController extends Quest

; Player-only registration coordinator. Attach to Resurrect_Quest and link
; PlayerRefAlias to a single alias filled by Game.GetPlayer().
; The native plugin owns incoming damage, ragdoll, external scene ownership,
; recovery timing and the actual recovery transition.

RIP16_Settings Property Settings Auto
ReferenceAlias Property PlayerRefAlias Auto

Bool _bridgeReady = False

Bool Function IsPlayerReceiver()
    Actor player = Game.GetPlayer()
    If player == None || PlayerRefAlias == None
        Return False
    EndIf
    If PlayerRefAlias.GetActorReference() != player
        Return False
    EndIf
    ActorBase playerBase = player.GetActorBase()
    If playerBase == None
        Return False
    EndIf
    Return playerBase.GetSex() == 1
EndFunction

Function ValidateAndNotifyNative()
    _bridgeReady = False
    If !IsPlayerReceiver()
        Debug.Trace("[RIP17] PlayerRef alias validation failed; native protection remains inactive.")
        Return
    EndIf
    RIP17_NativeBridge.NotifyPlayerLoad()
    _bridgeReady = True
    If Settings != None
        Settings.PushAllToNative()
    EndIf
    If Settings != None && Settings.bDebugLogging
        Debug.Trace("[RIP17] PlayerRef alias validated as the female player. Native bridge notified.")
    EndIf
EndFunction

Event OnInit()
    ValidateAndNotifyNative()
EndEvent

Event OnPlayerLoadGame()
    ValidateAndNotifyNative()
EndEvent
