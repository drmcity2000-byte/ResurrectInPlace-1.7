Scriptname RIP16_Settings extends Quest

; Resurrect in Place 1.7.0 - persistent settings and profile presets.
; Profile 0 = Modern Default, 1 = Legacy 1.5 (No Blue Aura), 2 = Custom.
; The legacy profile reuses the safe 1.7 runtime core. It does NOT re-enable
; global Immortal/Detection toggles or unsafe AI/unconscious workarounds.

Int Property iActivePreset = 0 Auto
Int Property iProfileSchemaVersion = 0 Auto
Bool Property bCustomProfileValid = False Auto

Bool Property bModEnabled = True Auto
Bool Property bPreventLethalDamage = True Auto
Bool Property bProtectAgainstFallDeath = True Auto
Bool Property bSkipWerewolfAndVampireLordForms = True Auto
Bool Property bRestoreHealthAfterRecovery = True Auto
Float Property fRecoveryHealthPercent = 100.0 Auto

; 0 = only when incoming damage would be lethal; 1 = selected Health threshold.
Int Property iRagdollMode = 0 Auto
Float Property fKillmoveThresholdPercent = 50.0 Auto
Bool Property bEnableRagdoll = True Auto
Float Property fRagdollThresholdPercent = 50.0 Auto
Bool Property bEnableRecovery = True Auto
Float Property fRecoveryDelaySeconds = 5.0 Auto
Bool Property bAutomaticGetUp = True Auto

Bool Property bPreserveVanillaKillmoveEligibility = True Auto
Bool Property bAllowSubsequentKillmoves = True Auto
Bool Property bEnableNonLethalKillmoveFlow = True Auto

Bool Property bRespectExternalScenes = True Auto
Bool Property bPauseRecoveryForExternalScenes = True Auto
Bool Property bResumeAfterExternalScenes = True Auto
Bool Property bEnableCompatibilityEvents = True Auto
Bool Property bDebugLogging = False Auto

; Legacy 1.5 behaviour options. All are data-only until the native bridge is built.
Bool Property bLegacyPlayScream = True Auto
Bool Property bLegacyOutEffectEnabled = False Auto
Bool Property bLegacyInEffectEnabled = False Auto
Bool Property bLegacyUseFixedHealthRestore = True Auto
Float Property fLegacyHealthRestoreAmount = 3000.0 Auto
Bool Property bLegacyPostRecoveryGraceEnabled = False Auto
Float Property fLegacyPostRecoveryGraceSeconds = 10.0 Auto
Float Property fLegacyInitialWaitSeconds = 10.0 Auto
Float Property fLegacyOutEffectDuration = 7.0 Auto
Float Property fLegacyOutTransitionWaitSeconds = 4.0 Auto
Float Property fLegacyInEffectDuration = 5.0 Auto
Float Property fLegacyInTransitionWaitSeconds = 1.0 Auto

; Persistent Custom-profile snapshot. Preset changes never overwrite this snapshot.
Bool Property cModEnabled = True Auto
Bool Property cPreventLethalDamage = True Auto
Bool Property cProtectAgainstFallDeath = True Auto
Bool Property cSkipWerewolfAndVampireLordForms = True Auto
Bool Property cRestoreHealthAfterRecovery = True Auto
Float Property cRecoveryHealthPercent = 100.0 Auto
Int Property cRagdollMode = 0 Auto
Float Property cKillmoveThresholdPercent = 50.0 Auto
Bool Property cEnableRagdoll = True Auto
Float Property cRagdollThresholdPercent = 50.0 Auto
Bool Property cEnableRecovery = True Auto
Float Property cRecoveryDelaySeconds = 5.0 Auto
Bool Property cAutomaticGetUp = True Auto
Bool Property cPreserveVanillaKillmoveEligibility = True Auto
Bool Property cAllowSubsequentKillmoves = True Auto
Bool Property cEnableNonLethalKillmoveFlow = True Auto
Bool Property cRespectExternalScenes = True Auto
Bool Property cPauseRecoveryForExternalScenes = True Auto
Bool Property cResumeAfterExternalScenes = True Auto
Bool Property cEnableCompatibilityEvents = True Auto
Bool Property cDebugLogging = False Auto
Bool Property cLegacyPlayScream = True Auto
Bool Property cLegacyOutEffectEnabled = False Auto
Bool Property cLegacyInEffectEnabled = False Auto
Bool Property cLegacyUseFixedHealthRestore = True Auto
Float Property cLegacyHealthRestoreAmount = 3000.0 Auto
Bool Property cLegacyPostRecoveryGraceEnabled = False Auto
Float Property cLegacyPostRecoveryGraceSeconds = 10.0 Auto
Float Property cLegacyInitialWaitSeconds = 10.0 Auto
Float Property cLegacyOutEffectDuration = 7.0 Auto
Float Property cLegacyOutTransitionWaitSeconds = 4.0 Auto
Float Property cLegacyInEffectDuration = 5.0 Auto
Float Property cLegacyInTransitionWaitSeconds = 1.0 Auto

Float Function BoolAsFloat(Bool abValue)
    If abValue
        Return 1.0
    EndIf
    Return 0.0
EndFunction

Function PushSetting(String asKey, Float afValue)
    Int handle = ModEvent.Create("RIP17_SettingChanged")
    If handle
        ModEvent.PushString(handle, asKey)
        ModEvent.PushFloat(handle, afValue)
        ModEvent.Send(handle)
    EndIf
EndFunction

Function PushAllToNative()
    PushSetting("ActivePreset", iActivePreset as Float)
    PushSetting("ModEnabled", BoolAsFloat(bModEnabled))
    PushSetting("PreventLethalDamage", BoolAsFloat(bPreventLethalDamage))
    PushSetting("ProtectAgainstFallDeath", BoolAsFloat(bProtectAgainstFallDeath))
    PushSetting("SkipWerewolfAndVampireLordForms", BoolAsFloat(bSkipWerewolfAndVampireLordForms))
    PushSetting("RestoreHealthAfterRecovery", BoolAsFloat(bRestoreHealthAfterRecovery))
    PushSetting("RecoveryHealthPercent", fRecoveryHealthPercent)
    PushSetting("RagdollMode", iRagdollMode as Float)
    PushSetting("KillmoveThresholdPercent", fKillmoveThresholdPercent)
    PushSetting("EnableRagdoll", BoolAsFloat(bEnableRagdoll))
    PushSetting("RagdollThresholdPercent", fRagdollThresholdPercent)
    PushSetting("EnableRecovery", BoolAsFloat(bEnableRecovery))
    PushSetting("RecoveryDelaySeconds", fRecoveryDelaySeconds)
    PushSetting("AutomaticGetUp", BoolAsFloat(bAutomaticGetUp))
    PushSetting("PreserveVanillaKillmoveEligibility", BoolAsFloat(bPreserveVanillaKillmoveEligibility))
    PushSetting("AllowSubsequentKillmoves", BoolAsFloat(bAllowSubsequentKillmoves))
    PushSetting("EnableNonLethalKillmoveFlow", BoolAsFloat(bEnableNonLethalKillmoveFlow))
    PushSetting("RespectExternalScenes", BoolAsFloat(bRespectExternalScenes))
    PushSetting("PauseRecoveryForExternalScenes", BoolAsFloat(bPauseRecoveryForExternalScenes))
    PushSetting("ResumeAfterExternalScenes", BoolAsFloat(bResumeAfterExternalScenes))
    PushSetting("EnableCompatibilityEvents", BoolAsFloat(bEnableCompatibilityEvents))
    PushSetting("DebugLogging", BoolAsFloat(bDebugLogging))
    PushSetting("LegacyPlayScream", BoolAsFloat(bLegacyPlayScream))
    PushSetting("LegacyOutEffectEnabled", BoolAsFloat(bLegacyOutEffectEnabled))
    PushSetting("LegacyInEffectEnabled", BoolAsFloat(bLegacyInEffectEnabled))
    PushSetting("LegacyUseFixedHealthRestore", BoolAsFloat(bLegacyUseFixedHealthRestore))
    PushSetting("LegacyHealthRestoreAmount", fLegacyHealthRestoreAmount)
    PushSetting("LegacyPostRecoveryGraceEnabled", BoolAsFloat(bLegacyPostRecoveryGraceEnabled))
    PushSetting("LegacyPostRecoveryGraceSeconds", fLegacyPostRecoveryGraceSeconds)
    PushSetting("LegacyInitialWaitSeconds", fLegacyInitialWaitSeconds)
    PushSetting("LegacyOutEffectDuration", fLegacyOutEffectDuration)
    PushSetting("LegacyOutTransitionWaitSeconds", fLegacyOutTransitionWaitSeconds)
    PushSetting("LegacyInEffectDuration", fLegacyInEffectDuration)
    PushSetting("LegacyInTransitionWaitSeconds", fLegacyInTransitionWaitSeconds)
EndFunction

Function InitializeProfileSystem()
    ; Migration from an existing 1.6 save: preserve user-edited values as Custom.
    If iProfileSchemaVersion < 1
        If IsModernDefaultConfiguration()
            iActivePreset = 0
        Else
            iActivePreset = 2
        EndIf
        SaveCurrentAsCustom()
        iProfileSchemaVersion = 1
    EndIf
    If iActivePreset < 0 || iActivePreset > 2
        iActivePreset = 0
    EndIf
    If iActivePreset == 2 && !bCustomProfileValid
        SaveCurrentAsCustom()
    EndIf
    Normalize()
EndFunction

Bool Function IsModernDefaultConfiguration()
    If !bModEnabled || !bPreventLethalDamage || !bProtectAgainstFallDeath || !bSkipWerewolfAndVampireLordForms || !bRestoreHealthAfterRecovery
        Return False
    EndIf
    If fRecoveryHealthPercent != 100.0 || iRagdollMode != 0 || fKillmoveThresholdPercent != 50.0
        Return False
    EndIf
    If !bEnableRagdoll || fRagdollThresholdPercent != 50.0 || !bEnableRecovery || fRecoveryDelaySeconds != 5.0 || !bAutomaticGetUp
        Return False
    EndIf
    If !bPreserveVanillaKillmoveEligibility || !bAllowSubsequentKillmoves || !bEnableNonLethalKillmoveFlow
        Return False
    EndIf
    If !bRespectExternalScenes || !bPauseRecoveryForExternalScenes || !bResumeAfterExternalScenes || !bEnableCompatibilityEvents || bDebugLogging
        Return False
    EndIf
    Return True
EndFunction

Function ApplyPreset(Int aiPreset)
    If aiPreset == 0
        ApplyModernPreset()
    ElseIf aiPreset == 1
        ApplyLegacy15Preset()
    Else
        iActivePreset = 2
        If !bCustomProfileValid
            SaveCurrentAsCustom()
        EndIf
        LoadCustomProfile()
    EndIf
    Normalize()
    PushAllToNative()
EndFunction

Function ApplyModernPreset()
    iActivePreset = 0
    bModEnabled = True
    bPreventLethalDamage = True
    bProtectAgainstFallDeath = True
    bSkipWerewolfAndVampireLordForms = True
    bRestoreHealthAfterRecovery = True
    fRecoveryHealthPercent = 100.0
    iRagdollMode = 0
    fKillmoveThresholdPercent = 50.0
    bEnableRagdoll = True
    fRagdollThresholdPercent = 50.0
    bEnableRecovery = True
    fRecoveryDelaySeconds = 5.0
    bAutomaticGetUp = True
    bPreserveVanillaKillmoveEligibility = True
    bAllowSubsequentKillmoves = True
    bEnableNonLethalKillmoveFlow = True
    bRespectExternalScenes = True
    bPauseRecoveryForExternalScenes = True
    bResumeAfterExternalScenes = True
    bEnableCompatibilityEvents = True
    bDebugLogging = False
    SetLegacyOptionDefaults()
EndFunction

Function ApplyLegacy15Preset()
    ; Recreates the old pacing/options while retaining the safe 1.7 ownership core.
    iActivePreset = 1
    bModEnabled = True
    bPreventLethalDamage = True
    bProtectAgainstFallDeath = True
    bSkipWerewolfAndVampireLordForms = True
    bRestoreHealthAfterRecovery = True
    fRecoveryHealthPercent = 100.0
    iRagdollMode = 0
    fKillmoveThresholdPercent = 50.0
    bEnableRagdoll = True
    fRagdollThresholdPercent = 50.0
    bEnableRecovery = True
    fRecoveryDelaySeconds = 10.0
    bAutomaticGetUp = True
    bPreserveVanillaKillmoveEligibility = True
    bAllowSubsequentKillmoves = True
    bEnableNonLethalKillmoveFlow = True
    bRespectExternalScenes = True
    bPauseRecoveryForExternalScenes = True
    bResumeAfterExternalScenes = True
    bEnableCompatibilityEvents = True
    bDebugLogging = False
    bLegacyPlayScream = True
    ; Effect shaders remain OFF until the ESP is audited to prove they are not the blue aura.
    bLegacyOutEffectEnabled = False
    bLegacyInEffectEnabled = False
    bLegacyUseFixedHealthRestore = True
    fLegacyHealthRestoreAmount = 3000.0
    ; Do not re-enable the old global Immortal-mode grace by default; it can conflict with
    ; repeated vanilla killmoves. Keep the old 10-second value as an optional setting.
    bLegacyPostRecoveryGraceEnabled = False
    fLegacyPostRecoveryGraceSeconds = 10.0
    fLegacyInitialWaitSeconds = 10.0
    fLegacyOutEffectDuration = 7.0
    fLegacyOutTransitionWaitSeconds = 4.0
    fLegacyInEffectDuration = 5.0
    fLegacyInTransitionWaitSeconds = 1.0
EndFunction

Function SetLegacyOptionDefaults()
    bLegacyPlayScream = True
    bLegacyOutEffectEnabled = False
    bLegacyInEffectEnabled = False
    bLegacyUseFixedHealthRestore = True
    fLegacyHealthRestoreAmount = 3000.0
    bLegacyPostRecoveryGraceEnabled = False
    fLegacyPostRecoveryGraceSeconds = 10.0
    fLegacyInitialWaitSeconds = 10.0
    fLegacyOutEffectDuration = 7.0
    fLegacyOutTransitionWaitSeconds = 4.0
    fLegacyInEffectDuration = 5.0
    fLegacyInTransitionWaitSeconds = 1.0
EndFunction

Function MarkCurrentAsCustom()
    iActivePreset = 2
    SaveCurrentAsCustom()
EndFunction

Function SaveCurrentAsCustom()
    cModEnabled = bModEnabled
    cPreventLethalDamage = bPreventLethalDamage
    cProtectAgainstFallDeath = bProtectAgainstFallDeath
    cSkipWerewolfAndVampireLordForms = bSkipWerewolfAndVampireLordForms
    cRestoreHealthAfterRecovery = bRestoreHealthAfterRecovery
    cRecoveryHealthPercent = fRecoveryHealthPercent
    cRagdollMode = iRagdollMode
    cKillmoveThresholdPercent = fKillmoveThresholdPercent
    cEnableRagdoll = bEnableRagdoll
    cRagdollThresholdPercent = fRagdollThresholdPercent
    cEnableRecovery = bEnableRecovery
    cRecoveryDelaySeconds = fRecoveryDelaySeconds
    cAutomaticGetUp = bAutomaticGetUp
    cPreserveVanillaKillmoveEligibility = bPreserveVanillaKillmoveEligibility
    cAllowSubsequentKillmoves = bAllowSubsequentKillmoves
    cEnableNonLethalKillmoveFlow = bEnableNonLethalKillmoveFlow
    cRespectExternalScenes = bRespectExternalScenes
    cPauseRecoveryForExternalScenes = bPauseRecoveryForExternalScenes
    cResumeAfterExternalScenes = bResumeAfterExternalScenes
    cEnableCompatibilityEvents = bEnableCompatibilityEvents
    cDebugLogging = bDebugLogging
    cLegacyPlayScream = bLegacyPlayScream
    cLegacyOutEffectEnabled = bLegacyOutEffectEnabled
    cLegacyInEffectEnabled = bLegacyInEffectEnabled
    cLegacyUseFixedHealthRestore = bLegacyUseFixedHealthRestore
    cLegacyHealthRestoreAmount = fLegacyHealthRestoreAmount
    cLegacyPostRecoveryGraceEnabled = bLegacyPostRecoveryGraceEnabled
    cLegacyPostRecoveryGraceSeconds = fLegacyPostRecoveryGraceSeconds
    cLegacyInitialWaitSeconds = fLegacyInitialWaitSeconds
    cLegacyOutEffectDuration = fLegacyOutEffectDuration
    cLegacyOutTransitionWaitSeconds = fLegacyOutTransitionWaitSeconds
    cLegacyInEffectDuration = fLegacyInEffectDuration
    cLegacyInTransitionWaitSeconds = fLegacyInTransitionWaitSeconds
    bCustomProfileValid = True
EndFunction

Function LoadCustomProfile()
    If !bCustomProfileValid
        SaveCurrentAsCustom()
    EndIf
    bModEnabled = cModEnabled
    bPreventLethalDamage = cPreventLethalDamage
    bProtectAgainstFallDeath = cProtectAgainstFallDeath
    bSkipWerewolfAndVampireLordForms = cSkipWerewolfAndVampireLordForms
    bRestoreHealthAfterRecovery = cRestoreHealthAfterRecovery
    fRecoveryHealthPercent = cRecoveryHealthPercent
    iRagdollMode = cRagdollMode
    fKillmoveThresholdPercent = cKillmoveThresholdPercent
    bEnableRagdoll = cEnableRagdoll
    fRagdollThresholdPercent = cRagdollThresholdPercent
    bEnableRecovery = cEnableRecovery
    fRecoveryDelaySeconds = cRecoveryDelaySeconds
    bAutomaticGetUp = cAutomaticGetUp
    bPreserveVanillaKillmoveEligibility = cPreserveVanillaKillmoveEligibility
    bAllowSubsequentKillmoves = cAllowSubsequentKillmoves
    bEnableNonLethalKillmoveFlow = cEnableNonLethalKillmoveFlow
    bRespectExternalScenes = cRespectExternalScenes
    bPauseRecoveryForExternalScenes = cPauseRecoveryForExternalScenes
    bResumeAfterExternalScenes = cResumeAfterExternalScenes
    bEnableCompatibilityEvents = cEnableCompatibilityEvents
    bDebugLogging = cDebugLogging
    bLegacyPlayScream = cLegacyPlayScream
    bLegacyOutEffectEnabled = cLegacyOutEffectEnabled
    bLegacyInEffectEnabled = cLegacyInEffectEnabled
    bLegacyUseFixedHealthRestore = cLegacyUseFixedHealthRestore
    fLegacyHealthRestoreAmount = cLegacyHealthRestoreAmount
    bLegacyPostRecoveryGraceEnabled = cLegacyPostRecoveryGraceEnabled
    fLegacyPostRecoveryGraceSeconds = cLegacyPostRecoveryGraceSeconds
    fLegacyInitialWaitSeconds = cLegacyInitialWaitSeconds
    fLegacyOutEffectDuration = cLegacyOutEffectDuration
    fLegacyOutTransitionWaitSeconds = cLegacyOutTransitionWaitSeconds
    fLegacyInEffectDuration = cLegacyInEffectDuration
    fLegacyInTransitionWaitSeconds = cLegacyInTransitionWaitSeconds
    iActivePreset = 2
EndFunction

Function ResetActivePreset()
    If iActivePreset == 1
        ApplyLegacy15Preset()
    ElseIf iActivePreset == 2
        LoadCustomProfile()
    Else
        ApplyModernPreset()
    EndIf
    PushAllToNative()
EndFunction

Function Normalize()
    If iRagdollMode < 0 || iRagdollMode > 1
        iRagdollMode = 0
    EndIf
    If fKillmoveThresholdPercent < 10.0
        fKillmoveThresholdPercent = 10.0
    ElseIf fKillmoveThresholdPercent > 90.0
        fKillmoveThresholdPercent = 90.0
    EndIf
    If fRecoveryHealthPercent < 1.0
        fRecoveryHealthPercent = 1.0
    ElseIf fRecoveryHealthPercent > 100.0
        fRecoveryHealthPercent = 100.0
    EndIf
    If fRagdollThresholdPercent < 10.0
        fRagdollThresholdPercent = 10.0
    ElseIf fRagdollThresholdPercent > 90.0
        fRagdollThresholdPercent = 90.0
    EndIf
    If fRecoveryDelaySeconds < 1.0
        fRecoveryDelaySeconds = 1.0
    ElseIf fRecoveryDelaySeconds > 30.0
        fRecoveryDelaySeconds = 30.0
    EndIf
    If fLegacyHealthRestoreAmount < 1.0
        fLegacyHealthRestoreAmount = 1.0
    ElseIf fLegacyHealthRestoreAmount > 10000.0
        fLegacyHealthRestoreAmount = 10000.0
    EndIf
    If fLegacyPostRecoveryGraceSeconds < 0.0
        fLegacyPostRecoveryGraceSeconds = 0.0
    ElseIf fLegacyPostRecoveryGraceSeconds > 30.0
        fLegacyPostRecoveryGraceSeconds = 30.0
    EndIf
    If fLegacyInitialWaitSeconds < 1.0
        fLegacyInitialWaitSeconds = 1.0
    ElseIf fLegacyInitialWaitSeconds > 30.0
        fLegacyInitialWaitSeconds = 30.0
    EndIf
EndFunction

Event OnInit()
    InitializeProfileSystem()
    PushAllToNative()
EndEvent

Event OnPlayerLoadGame()
    InitializeProfileSystem()
    PushAllToNative()
EndEvent
