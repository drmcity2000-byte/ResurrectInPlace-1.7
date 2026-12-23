Scriptname RIP16_MCM extends SKI_ConfigBase

RIP16_Settings Property Settings Auto

Int _oidProfile
Int _oidSaveCustom
Int _oidResetPreset
Int _oidEnabled
Int _oidFallProtection
Int _oidSkipForms
Int _oidPreventLethal
Int _oidRestoreHealth
Int _oidRecoveryHealthPercent
Int _oidRagdollEnabled
Int _oidRecoveryEnabled
Int _oidRagdollMode
Int _oidRagdollThreshold
Int _oidRecoveryDelay
Int _oidAutoGetUp
Int _oidThreshold
Int _oidKillmoveFlow
Int _oidPreserveEligibility
Int _oidSubsequentKillmoves
Int _oidRespectScenes
Int _oidPauseScenes
Int _oidResumeScenes
Int _oidCompatEvents
Int _oidDebug
Int _oidLegacyScream
Int _oidLegacyOutEffect
Int _oidLegacyInEffect
Int _oidLegacyFixedHealth
Int _oidLegacyGrace
Int _oidLegacyHealthAmount
Int _oidLegacyGraceDuration
Int _oidLegacyInitialWait

String[] _ragdollModes
String[] _presetNames

Event OnConfigInit()
    ModName = "Resurrect in Place 1.7"
    Pages = new String[8]
    Pages[0] = "Profiles"
    Pages[1] = "General"
    Pages[2] = "Health"
    Pages[3] = "Ragdoll & Recovery"
    Pages[4] = "Killmoves"
    Pages[5] = "Compatibility"
    Pages[6] = "Legacy Options"
    Pages[7] = "Debug"
    _ragdollModes = new String[2]
    _ragdollModes[0] = "Only when damage would reach 0 HP"
    _ragdollModes[1] = "At selected Health %"
    _presetNames = new String[3]
    _presetNames[0] = "Modern Default"
    _presetNames[1] = "Legacy 1.5 - No Blue Aura"
    _presetNames[2] = "Custom"
    If Settings != None
        Settings.InitializeProfileSystem()
        Settings.PushAllToNative()
    EndIf
EndEvent

Event OnPageReset(String asPage)
    _oidProfile = -1
    _oidSaveCustom = -1
    _oidResetPreset = -1
    _oidEnabled = -1
    _oidFallProtection = -1
    _oidSkipForms = -1
    _oidPreventLethal = -1
    _oidRestoreHealth = -1
    _oidRecoveryHealthPercent = -1
    _oidRagdollEnabled = -1
    _oidRecoveryEnabled = -1
    _oidRagdollMode = -1
    _oidRagdollThreshold = -1
    _oidRecoveryDelay = -1
    _oidAutoGetUp = -1
    _oidThreshold = -1
    _oidKillmoveFlow = -1
    _oidPreserveEligibility = -1
    _oidSubsequentKillmoves = -1
    _oidRespectScenes = -1
    _oidPauseScenes = -1
    _oidResumeScenes = -1
    _oidCompatEvents = -1
    _oidDebug = -1
    _oidLegacyScream = -1
    _oidLegacyOutEffect = -1
    _oidLegacyInEffect = -1
    _oidLegacyFixedHealth = -1
    _oidLegacyGrace = -1
    _oidLegacyHealthAmount = -1
    _oidLegacyGraceDuration = -1
    _oidLegacyInitialWait = -1

    If Settings == None
        AddTextOption("Settings quest missing", "Check plugin setup", OPTION_FLAG_DISABLED)
        Return
    EndIf

    If asPage == "Profiles"
        _oidProfile = AddMenuOption("Active profile", _presetNames[Settings.iActivePreset])
        _oidSaveCustom = AddTextOption("Save current settings as Custom", "Save", OPTION_FLAG_NONE)
        _oidResetPreset = AddTextOption("Reset active profile", "Apply", OPTION_FLAG_NONE)
        If Settings.iActivePreset == 0
            AddTextOption("Profile details", "New 1.7 safe defaults", OPTION_FLAG_DISABLED)
        ElseIf Settings.iActivePreset == 1
            AddTextOption("Profile details", "Legacy pacing with safe 1.7 core", OPTION_FLAG_DISABLED)
        Else
            AddTextOption("Profile details", "Your saved custom configuration", OPTION_FLAG_DISABLED)
        EndIf
        AddTextOption("Custom profile", "Auto-saved after each edit", OPTION_FLAG_DISABLED)
    ElseIf asPage == "General"
        _oidEnabled = AddToggleOption("Enable Resurrect in Place", Settings.bModEnabled)
        AddTextOption("Scope", "PlayerCharacter only; no sex restriction", OPTION_FLAG_DISABLED)
    ElseIf asPage == "Health"
        _oidPreventLethal = AddToggleOption("Prevent lethal Health writes (coverage unverified)", Settings.bPreventLethalDamage)
        _oidFallProtection = AddToggleOption("Prevent fall-related death (not verified)", Settings.bProtectAgainstFallDeath, OPTION_FLAG_DISABLED)
        _oidSkipForms = AddToggleOption("Skip Werewolf / Vampire Lord forms", Settings.bSkipWerewolfAndVampireLordForms)
        _oidRestoreHealth = AddToggleOption("Restore Health after recovery", Settings.bRestoreHealthAfterRecovery)
        _oidRecoveryHealthPercent = AddSliderOption("Recovery Health target", Settings.fRecoveryHealthPercent, "{0}%")
        _oidThreshold = AddSliderOption("NPC killmove eligibility threshold (not implemented)", Settings.fKillmoveThresholdPercent, "{0}%", OPTION_FLAG_DISABLED)
    ElseIf asPage == "Ragdoll & Recovery"
        _oidRagdollEnabled = AddToggleOption("Enable downed pose / optional physical ragdoll", Settings.bEnableRagdoll)
        _oidRagdollMode = AddMenuOption("Ragdoll activation", _ragdollModes[Settings.iRagdollMode])
        _oidRagdollThreshold = AddSliderOption("Ragdoll Health threshold", Settings.fRagdollThresholdPercent, "{0}%")
        _oidRecoveryEnabled = AddToggleOption("Enable automatic recovery", Settings.bEnableRecovery)
        _oidRecoveryDelay = AddSliderOption("Time on ground", Settings.fRecoveryDelaySeconds, "{0} seconds")
        _oidAutoGetUp = AddToggleOption("Automatic get-up", Settings.bAutomaticGetUp)
        AddTextOption("Physics ragdoll", "Uses optional More Ragdoll API v1 when detected", OPTION_FLAG_DISABLED)
        AddTextOption("More Ragdoll requirements", "Behavior Data Injector + Pandora Behaviour Engine Plus", OPTION_FLAG_DISABLED)
        AddTextOption("Blue aura", "Removed in 1.6+", OPTION_FLAG_DISABLED)
    ElseIf asPage == "Killmoves"
        _oidKillmoveFlow = AddToggleOption("Enable non-lethal killmove flow (not implemented)", Settings.bEnableNonLethalKillmoveFlow, OPTION_FLAG_DISABLED)
        _oidPreserveEligibility = AddToggleOption("Preserve vanilla killmove eligibility (not altered by RIP)", Settings.bPreserveVanillaKillmoveEligibility, OPTION_FLAG_DISABLED)
        _oidSubsequentKillmoves = AddToggleOption("Allow subsequent NPC killmoves (not hooked)", Settings.bAllowSubsequentKillmoves, OPTION_FLAG_DISABLED)
    ElseIf asPage == "Compatibility"
        _oidRespectScenes = AddToggleOption("Respect external scenes", Settings.bRespectExternalScenes)
        _oidPauseScenes = AddToggleOption("Pause recovery during external scenes", Settings.bPauseRecoveryForExternalScenes)
        _oidResumeScenes = AddToggleOption("Resume after scene completion", Settings.bResumeAfterExternalScenes)
        _oidCompatEvents = AddToggleOption("Enable compatibility events (adapters not implemented)", Settings.bEnableCompatibilityEvents, OPTION_FLAG_DISABLED)
        AddTextOption("Adapters", "No third-party adapters are bundled yet", OPTION_FLAG_DISABLED)
    ElseIf asPage == "Legacy Options"
        _oidLegacyScream = AddToggleOption("Play legacy defeat scream (not implemented)", Settings.bLegacyPlayScream, OPTION_FLAG_DISABLED)
        _oidLegacyOutEffect = AddToggleOption("Legacy outgoing visual (locked pending aura audit)", Settings.bLegacyOutEffectEnabled, OPTION_FLAG_DISABLED)
        _oidLegacyInEffect = AddToggleOption("Legacy incoming visual (locked pending aura audit)", Settings.bLegacyInEffectEnabled, OPTION_FLAG_DISABLED)
        _oidLegacyFixedHealth = AddToggleOption("Use legacy fixed Health restore (not implemented)", Settings.bLegacyUseFixedHealthRestore, OPTION_FLAG_DISABLED)
        _oidLegacyHealthAmount = AddSliderOption("Legacy Health restore amount (not applied)", Settings.fLegacyHealthRestoreAmount, "{0} HP", OPTION_FLAG_DISABLED)
        _oidLegacyGrace = AddToggleOption("Legacy post-recovery protection (not implemented)", Settings.bLegacyPostRecoveryGraceEnabled, OPTION_FLAG_DISABLED)
        _oidLegacyGraceDuration = AddSliderOption("Legacy protection duration (not applied)", Settings.fLegacyPostRecoveryGraceSeconds, "{0} seconds", OPTION_FLAG_DISABLED)
        _oidLegacyInitialWait = AddSliderOption("Legacy initial wait (only recovery delay is applied)", Settings.fLegacyInitialWaitSeconds, "{0} seconds", OPTION_FLAG_DISABLED)
        AddTextOption("Visual safety", "Legacy shaders require a blue-aura audit", OPTION_FLAG_DISABLED)
        AddTextOption("Combat safety", "Global Immortal/AI workarounds are not restored", OPTION_FLAG_DISABLED)
    ElseIf asPage == "Debug"
        _oidDebug = AddToggleOption("Enable diagnostic logging", Settings.bDebugLogging)
        AddTextOption("Native bridge", "Required for lethal-damage interception", OPTION_FLAG_DISABLED)
    EndIf
EndEvent

Function CommitUserEdit()
    Settings.Normalize()
    Settings.MarkCurrentAsCustom()
    Settings.PushAllToNative()
    ForcePageReset()
EndFunction

Event OnOptionSelect(Int aiOption)
    If Settings == None
        Return
    EndIf
    If aiOption == _oidProfile
        Return
    ElseIf aiOption == _oidSaveCustom
        Settings.MarkCurrentAsCustom()
        Settings.PushAllToNative()
        ForcePageReset()
        Return
    ElseIf aiOption == _oidResetPreset
        Settings.ResetActivePreset()
        ForcePageReset()
        Return
    ElseIf aiOption == _oidEnabled
        Settings.bModEnabled = !Settings.bModEnabled
        SetToggleOptionValue(aiOption, Settings.bModEnabled)
    ElseIf aiOption == _oidPreventLethal
        Settings.bPreventLethalDamage = !Settings.bPreventLethalDamage
        SetToggleOptionValue(aiOption, Settings.bPreventLethalDamage)
    ElseIf aiOption == _oidFallProtection
        Settings.bProtectAgainstFallDeath = !Settings.bProtectAgainstFallDeath
        SetToggleOptionValue(aiOption, Settings.bProtectAgainstFallDeath)
    ElseIf aiOption == _oidSkipForms
        Settings.bSkipWerewolfAndVampireLordForms = !Settings.bSkipWerewolfAndVampireLordForms
        SetToggleOptionValue(aiOption, Settings.bSkipWerewolfAndVampireLordForms)
    ElseIf aiOption == _oidRestoreHealth
        Settings.bRestoreHealthAfterRecovery = !Settings.bRestoreHealthAfterRecovery
        SetToggleOptionValue(aiOption, Settings.bRestoreHealthAfterRecovery)
    ElseIf aiOption == _oidRagdollEnabled
        Settings.bEnableRagdoll = !Settings.bEnableRagdoll
        SetToggleOptionValue(aiOption, Settings.bEnableRagdoll)
    ElseIf aiOption == _oidRecoveryEnabled
        Settings.bEnableRecovery = !Settings.bEnableRecovery
        SetToggleOptionValue(aiOption, Settings.bEnableRecovery)
    ElseIf aiOption == _oidAutoGetUp
        Settings.bAutomaticGetUp = !Settings.bAutomaticGetUp
        SetToggleOptionValue(aiOption, Settings.bAutomaticGetUp)
    ElseIf aiOption == _oidKillmoveFlow
        Settings.bEnableNonLethalKillmoveFlow = !Settings.bEnableNonLethalKillmoveFlow
        SetToggleOptionValue(aiOption, Settings.bEnableNonLethalKillmoveFlow)
    ElseIf aiOption == _oidPreserveEligibility
        Settings.bPreserveVanillaKillmoveEligibility = !Settings.bPreserveVanillaKillmoveEligibility
        SetToggleOptionValue(aiOption, Settings.bPreserveVanillaKillmoveEligibility)
    ElseIf aiOption == _oidSubsequentKillmoves
        Settings.bAllowSubsequentKillmoves = !Settings.bAllowSubsequentKillmoves
        SetToggleOptionValue(aiOption, Settings.bAllowSubsequentKillmoves)
    ElseIf aiOption == _oidRespectScenes
        Settings.bRespectExternalScenes = !Settings.bRespectExternalScenes
        SetToggleOptionValue(aiOption, Settings.bRespectExternalScenes)
    ElseIf aiOption == _oidPauseScenes
        Settings.bPauseRecoveryForExternalScenes = !Settings.bPauseRecoveryForExternalScenes
        SetToggleOptionValue(aiOption, Settings.bPauseRecoveryForExternalScenes)
    ElseIf aiOption == _oidResumeScenes
        Settings.bResumeAfterExternalScenes = !Settings.bResumeAfterExternalScenes
        SetToggleOptionValue(aiOption, Settings.bResumeAfterExternalScenes)
    ElseIf aiOption == _oidCompatEvents
        Settings.bEnableCompatibilityEvents = !Settings.bEnableCompatibilityEvents
        SetToggleOptionValue(aiOption, Settings.bEnableCompatibilityEvents)
    ElseIf aiOption == _oidDebug
        Settings.bDebugLogging = !Settings.bDebugLogging
        SetToggleOptionValue(aiOption, Settings.bDebugLogging)
    ElseIf aiOption == _oidLegacyScream
        Settings.bLegacyPlayScream = !Settings.bLegacyPlayScream
        SetToggleOptionValue(aiOption, Settings.bLegacyPlayScream)
    ElseIf aiOption == _oidLegacyFixedHealth
        Settings.bLegacyUseFixedHealthRestore = !Settings.bLegacyUseFixedHealthRestore
        SetToggleOptionValue(aiOption, Settings.bLegacyUseFixedHealthRestore)
    ElseIf aiOption == _oidLegacyGrace
        Settings.bLegacyPostRecoveryGraceEnabled = !Settings.bLegacyPostRecoveryGraceEnabled
        SetToggleOptionValue(aiOption, Settings.bLegacyPostRecoveryGraceEnabled)
    Else
        Return
    EndIf
    CommitUserEdit()
EndEvent

Event OnOptionSliderOpen(Int aiOption)
    If aiOption == _oidRecoveryDelay
        SetSliderDialogStartValue(Settings.fRecoveryDelaySeconds)
        SetSliderDialogDefaultValue(5.0)
        SetSliderDialogRange(1.0, 30.0)
        SetSliderDialogInterval(1.0)
    ElseIf aiOption == _oidRagdollThreshold
        SetSliderDialogStartValue(Settings.fRagdollThresholdPercent)
        SetSliderDialogDefaultValue(50.0)
        SetSliderDialogRange(10.0, 90.0)
        SetSliderDialogInterval(5.0)
    ElseIf aiOption == _oidRecoveryHealthPercent
        SetSliderDialogStartValue(Settings.fRecoveryHealthPercent)
        SetSliderDialogDefaultValue(100.0)
        SetSliderDialogRange(1.0, 100.0)
        SetSliderDialogInterval(5.0)
    ElseIf aiOption == _oidThreshold
        SetSliderDialogStartValue(Settings.fKillmoveThresholdPercent)
        SetSliderDialogDefaultValue(50.0)
        SetSliderDialogRange(10.0, 90.0)
        SetSliderDialogInterval(5.0)
    ElseIf aiOption == _oidLegacyHealthAmount
        SetSliderDialogStartValue(Settings.fLegacyHealthRestoreAmount)
        SetSliderDialogDefaultValue(3000.0)
        SetSliderDialogRange(1.0, 10000.0)
        SetSliderDialogInterval(100.0)
    ElseIf aiOption == _oidLegacyGraceDuration
        SetSliderDialogStartValue(Settings.fLegacyPostRecoveryGraceSeconds)
        SetSliderDialogDefaultValue(10.0)
        SetSliderDialogRange(0.0, 30.0)
        SetSliderDialogInterval(1.0)
    ElseIf aiOption == _oidLegacyInitialWait
        SetSliderDialogStartValue(Settings.fLegacyInitialWaitSeconds)
        SetSliderDialogDefaultValue(10.0)
        SetSliderDialogRange(1.0, 30.0)
        SetSliderDialogInterval(1.0)
    EndIf
EndEvent

Event OnOptionSliderAccept(Int aiOption, Float afValue)
    If aiOption == _oidRecoveryDelay
        Settings.fRecoveryDelaySeconds = afValue
        SetSliderOptionValue(aiOption, afValue, "{0} seconds")
    ElseIf aiOption == _oidRecoveryHealthPercent
        Settings.fRecoveryHealthPercent = afValue
        SetSliderOptionValue(aiOption, afValue, "{0}%")
    ElseIf aiOption == _oidThreshold
        Settings.fKillmoveThresholdPercent = afValue
        SetSliderOptionValue(aiOption, afValue, "{0}%")
    ElseIf aiOption == _oidRagdollThreshold
        Settings.fRagdollThresholdPercent = afValue
        SetSliderOptionValue(aiOption, afValue, "{0}%")
    ElseIf aiOption == _oidLegacyHealthAmount
        Settings.fLegacyHealthRestoreAmount = afValue
        SetSliderOptionValue(aiOption, afValue, "{0} HP")
    ElseIf aiOption == _oidLegacyGraceDuration
        Settings.fLegacyPostRecoveryGraceSeconds = afValue
        SetSliderOptionValue(aiOption, afValue, "{0} seconds")
    ElseIf aiOption == _oidLegacyInitialWait
        Settings.fLegacyInitialWaitSeconds = afValue
        SetSliderOptionValue(aiOption, afValue, "{0} seconds")
    Else
        Return
    EndIf
    CommitUserEdit()
EndEvent

Event OnOptionMenuOpen(Int aiOption)
    If aiOption == _oidRagdollMode
        SetMenuDialogStartIndex(Settings.iRagdollMode)
        SetMenuDialogDefaultIndex(1)
        SetMenuDialogOptions(_ragdollModes)
    ElseIf aiOption == _oidProfile
        SetMenuDialogStartIndex(Settings.iActivePreset)
        SetMenuDialogDefaultIndex(0)
        SetMenuDialogOptions(_presetNames)
    EndIf
EndEvent

Event OnOptionMenuAccept(Int aiOption, Int aiIndex)
    If aiOption == _oidProfile && aiIndex >= 0 && aiIndex < _presetNames.Length
        Settings.ApplyPreset(aiIndex)
        ForcePageReset()
    ElseIf aiOption == _oidRagdollMode && aiIndex >= 0 && aiIndex < _ragdollModes.Length
        Settings.iRagdollMode = aiIndex
        Settings.MarkCurrentAsCustom()
        Settings.PushAllToNative()
        ForcePageReset()
    EndIf
EndEvent

Event OnOptionDefault(Int aiOption)
    If aiOption == _oidProfile
        Settings.ApplyModernPreset()
    ElseIf aiOption == _oidEnabled
        Settings.bModEnabled = True
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidPreventLethal
        Settings.bPreventLethalDamage = True
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidFallProtection
        Settings.bProtectAgainstFallDeath = True
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidSkipForms
        Settings.bSkipWerewolfAndVampireLordForms = True
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidRestoreHealth
        Settings.bRestoreHealthAfterRecovery = True
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidRecoveryHealthPercent
        Settings.fRecoveryHealthPercent = 100.0
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidRagdollEnabled
        Settings.bEnableRagdoll = True
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidRecoveryEnabled
        Settings.bEnableRecovery = True
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidAutoGetUp
        Settings.bAutomaticGetUp = True
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidKillmoveFlow
        Settings.bEnableNonLethalKillmoveFlow = True
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidPreserveEligibility
        Settings.bPreserveVanillaKillmoveEligibility = True
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidSubsequentKillmoves
        Settings.bAllowSubsequentKillmoves = True
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidRespectScenes
        Settings.bRespectExternalScenes = True
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidPauseScenes
        Settings.bPauseRecoveryForExternalScenes = True
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidResumeScenes
        Settings.bResumeAfterExternalScenes = True
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidCompatEvents
        Settings.bEnableCompatibilityEvents = True
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidDebug
        Settings.bDebugLogging = False
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidRagdollMode
        Settings.iRagdollMode = 1
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidRecoveryDelay
        Settings.fRecoveryDelaySeconds = 5.0
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidThreshold
        Settings.fKillmoveThresholdPercent = 50.0
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidRagdollThreshold
        Settings.fRagdollThresholdPercent = 50.0
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidLegacyScream
        Settings.bLegacyPlayScream = True
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidLegacyOutEffect
        Settings.bLegacyOutEffectEnabled = False
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidLegacyInEffect
        Settings.bLegacyInEffectEnabled = False
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidLegacyFixedHealth
        Settings.bLegacyUseFixedHealthRestore = True
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidLegacyGrace
        Settings.bLegacyPostRecoveryGraceEnabled = False
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidLegacyHealthAmount
        Settings.fLegacyHealthRestoreAmount = 3000.0
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidLegacyGraceDuration
        Settings.fLegacyPostRecoveryGraceSeconds = 10.0
        Settings.MarkCurrentAsCustom()
    ElseIf aiOption == _oidLegacyInitialWait
        Settings.fLegacyInitialWaitSeconds = 10.0
        Settings.MarkCurrentAsCustom()
    Else
        Settings.ResetActivePreset()
    EndIf
    Settings.PushAllToNative()
    ForcePageReset()
EndEvent
