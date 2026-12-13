/-!
# Commercial Code § 2309

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) The time for shipment or delivery or any other action under a contract if not provided in this division or agreed upon shall be a reasonable time.

**P02** (2) Where the contract provides for successive performances but is indefinite in duration it is valid for a reasonable time but unless otherwise agreed may be terminated at any time by either party.

**P03** (3) Termination of a contract by one party except on the happening of an agreed event requires that reasonable notification be received by the other party and an agreement dispensing with notification is invalid if its operation would be unconscionable.
-/

/-!
## Choices made where the text is open

- What counts as a "reasonable" time or notification, and whether a dispensing agreement is "unconscionable", is for a court; the header gives one yes/no field.
- In P03 "except on the happening of an agreed event" is read as removing the notice requirement entirely, whether or not a dispensing agreement exists.
-/

/-!
## Points a checker marked as unclear or missing

- notificationRequired assumes termination by one party; there is no field for mutual termination, to which P03 does not apply.
- P01 (reasonable time by default) and the 'valid for a reasonable time' part of P02 are not modeled.
-/

namespace CaliforniaLaw.COM.S2309

/-- Facts about a contract and its termination. -/
structure Case where
  /-- The contract provides for successive performances (P02). -/
  successivePerformances : Bool := false
  /-- The contract is indefinite in duration (P02). -/
  indefiniteDuration : Bool := false
  /-- The parties agreed otherwise on termination, e.g. that it may not be terminated at any time (P02). -/
  agreedOtherwiseOnTermination : Bool := false
  /-- Termination is on the happening of an agreed event (P03). -/
  terminationOnAgreedEvent : Bool := false
  /-- The parties agreed to dispense with notification of termination (P03). -/
  agreementDispensesNotification : Bool := false
  /-- That dispensing agreement's operation would be unconscionable (P03). Left to the court; one yes/no field. -/
  dispensingUnconscionable : Bool := false
  deriving DecidableEq, Repr

/-- Whether either party may terminate the contract at any time (P02): successive performances, indefinite duration, and nothing agreed otherwise. Does NOT cover notice or the reasonable time for valid duration. -/
-- "(2) Where the contract provides for successive performances but is indefinite in duration it is valid for
-- a reasonable time but unless otherwise agreed may be terminated at any time by either party."
def canTerminateAtAnyTime (c : Case) : Bool :=
  c.successivePerformances && c.indefiniteDuration && !c.agreedOtherwiseOnTermination

/-- Whether the terminating party must ensure the other party receives reasonable notification of termination (P03): required unless termination is on an agreed event, or a dispensing agreement exists and is not unconscionable. Does NOT say what is reasonable. -/
-- "(3) Termination of a contract by one party except on the happening of an agreed event requires that
-- reasonable notification be received by the other party and an agreement dispensing with notification is
-- invalid if its operation would be unconscionable."
def notificationRequired (c : Case) : Bool :=
  !c.terminationOnAgreedEvent && !(c.agreementDispensesNotification && !c.dispensingUnconscionable)

#guard canTerminateAtAnyTime ({ successivePerformances := true, indefiniteDuration := true } : Case) == true
#guard canTerminateAtAnyTime ({ successivePerformances := true } : Case) == false
#guard canTerminateAtAnyTime ({ indefiniteDuration := true } : Case) == false
#guard canTerminateAtAnyTime ({ successivePerformances := true, indefiniteDuration := true, agreedOtherwiseOnTermination := true } : Case) == false
#guard notificationRequired ({} : Case) == true
#guard notificationRequired ({ terminationOnAgreedEvent := true } : Case) == false
#guard notificationRequired ({ agreementDispensesNotification := true } : Case) == false
#guard notificationRequired ({ agreementDispensesNotification := true, dispensingUnconscionable := true } : Case) == true
#guard notificationRequired ({ dispensingUnconscionable := true } : Case) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- successive, indefinite, no agreement (P02): may be terminated at any time
#guard (canTerminateAtAnyTime {successivePerformances := true, indefiniteDuration := true} == true)

-- agreed otherwise (P02): unless otherwise agreed
#guard (canTerminateAtAnyTime {successivePerformances := true, indefiniteDuration := true, agreedOtherwiseOnTermination := true} == false)

-- definite duration (P02): must be indefinite
#guard (canTerminateAtAnyTime {successivePerformances := true} == false)

-- single performance (P02): must be successive performances
#guard (canTerminateAtAnyTime {indefiniteDuration := true} == false)

-- default contract (P02): neither condition
#guard (canTerminateAtAnyTime ({} : Case) == false)

-- notice default (P03): termination by one party requires reasonable notification
#guard (notificationRequired ({} : Case) == true)

-- agreed event (P03): except on the happening of an agreed event
#guard (notificationRequired {terminationOnAgreedEvent := true} == false)

-- dispensing agreement, fair (P03): dispensing agreement valid
#guard (notificationRequired {agreementDispensesNotification := true} == false)

-- dispensing agreement unconscionable (P03): agreement invalid
#guard (notificationRequired {agreementDispensesNotification := true, dispensingUnconscionable := true} == true)

-- unconscionable flag without agreement (P03): no dispensing agreement
#guard (notificationRequired {dispensingUnconscionable := true} == true)

-- agreed event and unconscionable dispensing (P03): agreed-event exception
#guard (notificationRequired {terminationOnAgreedEvent := true, agreementDispensesNotification := true, dispensingUnconscionable := true} == false)

-- agreed event and valid dispensing (P03): either exception
#guard (notificationRequired {terminationOnAgreedEvent := true, agreementDispensesNotification := true} == false)

-- at-will contract still needs notice (P02 P03): P03 applies to termination under P02
#guard (notificationRequired {successivePerformances := true, indefiniteDuration := true} == true)

end CaliforniaLaw.COM.S2309
