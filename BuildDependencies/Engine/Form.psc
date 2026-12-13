Scriptname Form Hidden

; Compile-time signatures of the vanilla Form and SKSE Form-level methods.
Function RegisterForSingleUpdate(Float afInterval) native
Function UnregisterForUpdate() native

Function RegisterForModEvent(String asEventName, String asCallbackName) native
Function UnregisterForModEvent(String asEventName) native
Function UnregisterForAllModEvents() native
Function SendModEvent(String asEventName, String asStringArg = "", Float afNumArg = 0.0) native

Event OnUpdate()
EndEvent

Event OnPlayerLoadGame()
EndEvent
