Scriptname Actor extends ObjectReference Hidden

; Vanilla Papyrus wrapper used to retrieve an actor's base record.
ActorBase Function GetActorBase()
    return GetBaseObject() as ActorBase
EndFunction
