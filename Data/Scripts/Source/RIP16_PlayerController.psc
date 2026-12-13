Scriptname RIP16_PlayerController extends Quest

; Player-only state coordinator. Attach to the RIP quest; link PlayerRefAlias to the sole PlayerRef alias.
; It deliberately does not call Resurrect(), SetUnconscious(), PushActorAway(),
; SetPlayerAIDriven(), or manipulate scene/camera state.
; The native bridge owns damage interception, ragdoll transitions and safe get-up.

RIP16_Settings Property Settings Auto
ReferenceAlias Property PlayerRefAlias Auto

Int Property STATE_NORMAL = 0 AutoReadOnly
Int Property STATE_DOWNED = 1 AutoReadOnly
Int Property STATE_EXTERNAL_SCENE = 2 AutoReadOnly
Int Property STATE_RECOVERY_PENDING = 3 AutoReadOnly
Int Property STATE_RECOVERING = 4 AutoReadOnly
Int Property STATE_UNKNOWN = 5 AutoReadOnly

Int _state = 0
Bool _externalSceneActive = False
Bool _ragdollSettled = False
Bool _recoveryDelayElapsed = False
Bool _recoveryRequested = False
Bool _resumeSuppressed = False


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

Event OnInit()
    RegisterForModEvent("RIP17_PlayerDowned", "OnRIP17PlayerDowned")
    RegisterForModEvent("RIP17_DownedPoseSettled", "OnRIP17DownedPoseSettled")
    RegisterForModEvent("RIP17_ExternalSceneStart", "OnRIP17ExternalSceneStart")
    RegisterForModEvent("RIP17_ExternalSceneEnd", "OnRIP17ExternalSceneEnd")
    RegisterForModEvent("RIP17_RecoveryGranted", "OnRIP17RecoveryGranted")
    RegisterForModEvent("RIP17_RecoveryDeferred", "OnRIP17RecoveryDeferred")
    RegisterForModEvent("RIP17_RecoveryComplete", "OnRIP17RecoveryComplete")
    RegisterForModEvent("RIP17_StateSync", "OnRIP17StateSync")
EndEvent

Event OnPlayerLoadGame()
    ; Re-register after load. The native bridge must also rebuild transient hooks/state.
    RegisterForModEvent("RIP17_PlayerDowned", "OnRIP17PlayerDowned")
    RegisterForModEvent("RIP17_DownedPoseSettled", "OnRIP17DownedPoseSettled")
    RegisterForModEvent("RIP17_ExternalSceneStart", "OnRIP17ExternalSceneStart")
    RegisterForModEvent("RIP17_ExternalSceneEnd", "OnRIP17ExternalSceneEnd")
    RegisterForModEvent("RIP17_RecoveryGranted", "OnRIP17RecoveryGranted")
    RegisterForModEvent("RIP17_RecoveryDeferred", "OnRIP17RecoveryDeferred")
    RegisterForModEvent("RIP17_RecoveryComplete", "OnRIP17RecoveryComplete")
    RegisterForModEvent("RIP17_StateSync", "OnRIP17StateSync")
    _state = STATE_UNKNOWN
    _externalSceneActive = False
    _ragdollSettled = False
    _recoveryDelayElapsed = False
    _recoveryRequested = False
    _resumeSuppressed = False
    Int syncHandle = ModEvent.Create("RIP17_RequestStateSync")
    If syncHandle
        ModEvent.Send(syncHandle)
    EndIf
EndEvent

Event OnRIP17StateSync(String asEventName, String asStringArg, Float afNumArg, Form akSender)
    If asStringArg == "normal"
        _state = STATE_NORMAL
        _externalSceneActive = False
        _ragdollSettled = False
        _recoveryDelayElapsed = False
        _recoveryRequested = False
    ElseIf asStringArg == "downed"
        _state = STATE_DOWNED
        _externalSceneActive = False
    ElseIf asStringArg == "external_scene"
        _state = STATE_EXTERNAL_SCENE
        _externalSceneActive = True
    ElseIf asStringArg == "recovering"
        _state = STATE_RECOVERING
    Else
        _state = STATE_UNKNOWN
    EndIf
EndEvent

Event OnRIP17PlayerDowned(String asEventName, String asStringArg, Float afNumArg, Form akSender)
    If !IsPlayerReceiver()
        Return
    EndIf
    If Settings == None || !Settings.bModEnabled
        Return
    EndIf
    If _state != STATE_NORMAL
        Return
    EndIf
    If _externalSceneActive
        _state = STATE_EXTERNAL_SCENE
    Else
        _state = STATE_DOWNED
    EndIf
    _ragdollSettled = False
    _recoveryDelayElapsed = False
    _recoveryRequested = False
    _resumeSuppressed = False
    If Settings.bDebugLogging
        Debug.Trace("[RIP16] Player entered RIP downed state. Source=" + asStringArg)
    EndIf
EndEvent

Event OnRIP17DownedPoseSettled(String asEventName, String asStringArg, Float afNumArg, Form akSender)
    If !IsPlayerReceiver()
        Return
    EndIf
    If _ragdollSettled
        Return
    EndIf
    If _state != STATE_DOWNED && _state != STATE_EXTERNAL_SCENE
        Return
    EndIf
    _ragdollSettled = True
    If Settings == None || !Settings.bEnableRecovery
        Return
    EndIf
    RegisterForSingleUpdate(Settings.fRecoveryDelaySeconds)
    If Settings.bDebugLogging
        Debug.Trace("[RIP16] Downed pose settled. Recovery delay=" + Settings.fRecoveryDelaySeconds)
    EndIf
EndEvent

Event OnRIP17ExternalSceneStart(String asEventName, String asStringArg, Float afNumArg, Form akSender)
    If !IsPlayerReceiver()
        Return
    EndIf
    If Settings == None || !Settings.bEnableCompatibilityEvents || !Settings.bRespectExternalScenes || !Settings.bPauseRecoveryForExternalScenes
        Return
    EndIf
    _externalSceneActive = True
    If _state == STATE_DOWNED || _state == STATE_RECOVERY_PENDING
        _state = STATE_EXTERNAL_SCENE
    EndIf
    If Settings.bDebugLogging
        Debug.Trace("[RIP16] External scene ownership received; automatic recovery paused. " + asStringArg)
    EndIf
EndEvent

Event OnRIP17ExternalSceneEnd(String asEventName, String asStringArg, Float afNumArg, Form akSender)
    If !IsPlayerReceiver()
        Return
    EndIf
    If Settings == None
        Return
    EndIf
    _externalSceneActive = False
    If _state == STATE_EXTERNAL_SCENE
        _state = STATE_DOWNED
    EndIf
    If Settings != None && !Settings.bResumeAfterExternalScenes
        _resumeSuppressed = True
    ElseIf _recoveryDelayElapsed && _ragdollSettled
        _resumeSuppressed = False
        RequestSafeRecovery()
    EndIf
    If Settings != None && Settings.bDebugLogging
        Debug.Trace("[RIP16] External scene ended. Ownership returned only after adapter signal.")
    EndIf
EndEvent

Event OnUpdate()
    _recoveryDelayElapsed = True
    If _ragdollSettled && !_externalSceneActive
        RequestSafeRecovery()
    ElseIf Settings != None && Settings.bDebugLogging
        Debug.Trace("[RIP16] Recovery delay elapsed; waiting for external scene ownership to clear.")
    EndIf
EndEvent

Function RequestSafeRecovery()
    If !IsPlayerReceiver()
        Return
    EndIf
    If _recoveryRequested || _resumeSuppressed || !_ragdollSettled || _externalSceneActive
        Return
    EndIf
    If Settings == None || !Settings.bModEnabled || !Settings.bEnableRecovery || !Settings.bAutomaticGetUp
        Return
    EndIf
    _recoveryRequested = True
    _state = STATE_RECOVERY_PENDING
    Int handle = ModEvent.Create("RIP17_RequestSafeRecovery")
    If handle
        ModEvent.Send(handle)
    Else
        _recoveryRequested = False
        _state = STATE_DOWNED
    EndIf
EndFunction

Event OnRIP17RecoveryGranted(String asEventName, String asStringArg, Float afNumArg, Form akSender)
    If !IsPlayerReceiver()
        Return
    EndIf
    _state = STATE_RECOVERING
EndEvent

Event OnRIP17RecoveryDeferred(String asEventName, String asStringArg, Float afNumArg, Form akSender)
    If !IsPlayerReceiver()
        Return
    EndIf
    _recoveryRequested = False
    If _externalSceneActive
        _state = STATE_EXTERNAL_SCENE
    Else
        _state = STATE_DOWNED
    EndIf
    If Settings != None && Settings.bDebugLogging
        Debug.Trace("[RIP16] Native bridge deferred recovery: " + asStringArg)
    EndIf
EndEvent

Event OnRIP17RecoveryComplete(String asEventName, String asStringArg, Float afNumArg, Form akSender)
    If !IsPlayerReceiver()
        Return
    EndIf
    _state = STATE_NORMAL
    _externalSceneActive = False
    _ragdollSettled = False
    _recoveryDelayElapsed = False
    _recoveryRequested = False
    _resumeSuppressed = False
EndEvent
