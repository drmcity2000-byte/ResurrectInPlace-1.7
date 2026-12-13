Scriptname RIP16_PlayerController extends Quest

; Player-only polling coordinator. Attach to the RIP quest.
; PlayerRefAlias must be filled with Game.GetPlayer() only.
; The native bridge owns lethal-damage interception, ragdoll timing,
; external-scene ownership and the actual safe recovery transition.

RIP16_Settings Property Settings Auto
ReferenceAlias Property PlayerRefAlias Auto

Int Property STATE_NORMAL = 0 AutoReadOnly
Int Property STATE_DOWNED = 1 AutoReadOnly
Int Property STATE_EXTERNAL_SCENE = 2 AutoReadOnly
Int Property STATE_RECOVERY_PENDING = 3 AutoReadOnly
Int Property STATE_RECOVERING = 4 AutoReadOnly
Int Property STATE_UNKNOWN = 5 AutoReadOnly

Int _state = 0
Bool _recoveryRequested = False
Bool _readyToPoll = False

Bool Function IsPlayerReceiver()
    Actor player = Game.GetPlayer()
    If player == None || PlayerRefAlias == None
        Return False
    EndIf
    Actor aliasActor = PlayerRefAlias.GetActorReference()
    If aliasActor != player
        Return False
    EndIf
    ActorBase playerBase = player.GetActorBase()
    If playerBase == None
        Return False
    EndIf
    Return playerBase.GetSex() == 1
EndFunction

Function QueueNextPoll(Float afSeconds)
    If afSeconds < 0.25
        afSeconds = 0.25
    ElseIf afSeconds > 5.0
        afSeconds = 5.0
    EndIf
    RegisterForSingleUpdate(afSeconds)
EndFunction

Event OnInit()
    If IsPlayerReceiver()
        RIP17_NativeBridge.NotifyPlayerLoad()
        _readyToPoll = True
    EndIf
    QueueNextPoll(1.0)
EndEvent

Event OnPlayerLoadGame()
    _state = STATE_UNKNOWN
    _recoveryRequested = False
    _readyToPoll = IsPlayerReceiver()
    If _readyToPoll
        RIP17_NativeBridge.NotifyPlayerLoad()
    EndIf
    QueueNextPoll(1.0)
EndEvent

Event OnUpdate()
    If !_readyToPoll || !IsPlayerReceiver()
        _state = STATE_UNKNOWN
        _recoveryRequested = False
        _readyToPoll = IsPlayerReceiver()
        QueueNextPoll(2.0)
        Return
    EndIf

    If Settings == None || !Settings.bModEnabled
        _state = STATE_NORMAL
        _recoveryRequested = False
        QueueNextPoll(2.0)
        Return
    EndIf

    Int nativeState = RIP17_NativeBridge.GetPlayerState()
    If nativeState < STATE_NORMAL || nativeState > STATE_UNKNOWN
        nativeState = STATE_UNKNOWN
    EndIf
    _state = nativeState

    If _state == STATE_DOWNED || _state == STATE_EXTERNAL_SCENE
        If Settings.bEnableRecovery && Settings.bAutomaticGetUp && !_recoveryRequested
            ; Native code returns ready only after the configured ground delay
            ; and after any external mod releases scene/animation ownership.
            If RIP17_NativeBridge.IsSafeRecoveryReady()
                _recoveryRequested = RIP17_NativeBridge.RequestSafeRecovery()
                If _recoveryRequested
                    _state = STATE_RECOVERY_PENDING
                EndIf
            EndIf
        EndIf
        QueueNextPoll(0.25)
    ElseIf _state == STATE_RECOVERY_PENDING || _state == STATE_RECOVERING
        QueueNextPoll(0.25)
    Else
        _recoveryRequested = False
        QueueNextPoll(1.0)
    EndIf

    If Settings.bDebugLogging
        Debug.Trace("[RIP17] Native player state=" + _state + ", recoveryRequested=" + _recoveryRequested)
    EndIf
EndEvent
