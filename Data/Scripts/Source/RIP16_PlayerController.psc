Scriptname RIP16_PlayerController extends Quest

; Player-only recovery coordinator. The native bridge resolves only
; Game.GetPlayer() and verifies ActorBase.GetSex() == 1. No NPC or follower
; actor can be passed into this script or become a RIP receiver.

RIP16_Settings Property Settings Auto
Int Property STATE_NORMAL = 0 AutoReadOnly
Int Property STATE_DOWNED = 1 AutoReadOnly
Int Property STATE_EXTERNAL_SCENE = 2 AutoReadOnly
Int Property STATE_RECOVERY_PENDING = 3 AutoReadOnly
Int Property STATE_RECOVERING = 4 AutoReadOnly
Int Property STATE_UNKNOWN = 5 AutoReadOnly

Bool _recoveryRequested = False
Bool _bridgeReady = False

Function StartPolling(Float afDelay = 1.0)
    If afDelay < 0.25
        afDelay = 0.25
    ElseIf afDelay > 5.0
        afDelay = 5.0
    EndIf
    RegisterForSingleUpdate(afDelay)
EndFunction

Function ValidateAndNotifyNative()
    _bridgeReady = False
    RIP17_NativeBridge.NotifyPlayerLoad()
    _bridgeReady = True
    If Settings != None
        Settings.PushAllToNative()
    EndIf
EndFunction

Event OnInit()
    ValidateAndNotifyNative()
    StartPolling(0.5)
EndEvent

Event OnPlayerLoadGame()
    _recoveryRequested = False
    ValidateAndNotifyNative()
    StartPolling(0.5)
EndEvent

Event OnUpdate()
    Int state = STATE_UNKNOWN
    If !_bridgeReady || Settings == None || !Settings.bModEnabled
        _recoveryRequested = False
        StartPolling(1.0)
        Return
    EndIf

    state = RIP17_NativeBridge.GetPlayerState()
    If state < STATE_NORMAL || state > STATE_UNKNOWN
        state = STATE_UNKNOWN
    EndIf

    If state == STATE_DOWNED || state == STATE_EXTERNAL_SCENE
        If Settings.bEnableRecovery && Settings.bAutomaticGetUp && !_recoveryRequested
            ; Native code waits for the configured delay and for any detected
            ; external scene/killmove ownership to be released.
            If RIP17_NativeBridge.IsSafeRecoveryReady()
                _recoveryRequested = RIP17_NativeBridge.RequestSafeRecovery()
                If _recoveryRequested
                    StartPolling(0.25)
                    Return
                EndIf
            EndIf
        EndIf
        StartPolling(0.25)
    ElseIf state == STATE_RECOVERY_PENDING || state == STATE_RECOVERING
        StartPolling(0.25)
    Else
        _recoveryRequested = False
        StartPolling(1.0)
    EndIf

    If Settings.bDebugLogging
        Debug.Trace("[RIP17] native state=" + state + " recoveryRequested=" + _recoveryRequested)
    EndIf
EndEvent
