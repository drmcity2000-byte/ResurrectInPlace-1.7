Scriptname Form Hidden

; Compile-time signatures of SKSE's Form-level mod-event natives.
Function RegisterForModEvent(String asEventName, String asCallbackName) native
Function UnregisterForModEvent(String asEventName) native
Function UnregisterForAllModEvents() native
Function SendModEvent(String asEventName, String asStringArg = "", Float afNumArg = 0.0) native

Event OnPlayerLoadGame()
EndEvent
