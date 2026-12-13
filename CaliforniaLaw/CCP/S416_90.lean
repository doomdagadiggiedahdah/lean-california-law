/-!
# Code of Civil Procedure § 416.90

Status: **passed**

## The law

Stats. 1969, Ch. 1610. In force from between 1969-01-01 and 1971-01-01 (exact day not in files).

**P01** A summons may be served on a person not otherwise specified in this article by delivering a copy of the summons and of the complaint to such person or to a person authorized by him to receive service of process.
-/

namespace CaliforniaLaw.CCP.S416_90

/-- Who received the papers. -/
inductive Recipient where
  /-- The person to be served (P01). -/
  | thePerson
  /-- A person authorized by the defendant to receive service of process (P01). -/
  | authorizedAgent
  /-- Anyone else. -/
  | someoneElse
  deriving DecidableEq, Repr

/-- Facts about an attempt to serve a summons (CCP 416.90). -/
structure Case where
  /-- The defendant is a person not otherwise specified in the article (P01). -/
  notOtherwiseSpecified : Bool := true
  /-- A copy of the summons was delivered (P01). -/
  summonsDelivered : Bool := false
  /-- A copy of the complaint was delivered (P01). -/
  complaintDelivered : Bool := false
  /-- Who the copies were delivered to (P01). -/
  deliveredTo : Recipient := Recipient.someoneElse
  deriving DecidableEq, Repr

/-- Whether service is valid under this section. Does NOT cover persons specified elsewhere in the article. -/
-- "A summons may be served on a person not otherwise specified in this article by delivering a copy
-- of the summons and of the complaint to such person or to a person authorized by him to receive
-- service of process."
-- "and" = both copies; "or" = either recipient.
def serviceValid (c : Case) : Bool :=
  c.notOtherwiseSpecified && c.summonsDelivered && c.complaintDelivered
    && (match c.deliveredTo with
        | Recipient.thePerson => true
        | Recipient.authorizedAgent => true
        | Recipient.someoneElse => false)

#guard serviceValid { summonsDelivered := true, complaintDelivered := true, deliveredTo := Recipient.thePerson } == true
#guard serviceValid { summonsDelivered := true, complaintDelivered := true, deliveredTo := Recipient.authorizedAgent } == true
#guard serviceValid { summonsDelivered := true, complaintDelivered := true, deliveredTo := Recipient.someoneElse } == false
#guard serviceValid { summonsDelivered := true, complaintDelivered := false, deliveredTo := Recipient.thePerson } == false
#guard serviceValid { summonsDelivered := false, complaintDelivered := true, deliveredTo := Recipient.thePerson } == false
#guard serviceValid { summonsDelivered := true, complaintDelivered := true, deliveredTo := Recipient.thePerson, notOtherwiseSpecified := false } == false
#guard serviceValid {} == false
#guard serviceValid { deliveredTo := Recipient.thePerson } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- both copies to the person (P01): delivering summons and complaint to such person
#guard (serviceValid {summonsDelivered := true, complaintDelivered := true, deliveredTo := Recipient.thePerson} == true)

-- both copies to authorized agent (P01): or to a person authorized by him to receive service
#guard (serviceValid {summonsDelivered := true, complaintDelivered := true, deliveredTo := Recipient.authorizedAgent} == true)

-- both copies to someone else (P01): only the person or an authorized person qualify
#guard (serviceValid {summonsDelivered := true, complaintDelivered := true, deliveredTo := Recipient.someoneElse} == false)

-- summons only to person (P01): copy of the complaint also required
#guard (serviceValid {summonsDelivered := true, complaintDelivered := false, deliveredTo := Recipient.thePerson} == false)

-- complaint only to person (P01): copy of the summons also required
#guard (serviceValid {summonsDelivered := false, complaintDelivered := true, deliveredTo := Recipient.thePerson} == false)

-- nothing delivered (P01): no delivery
#guard (serviceValid {deliveredTo := Recipient.thePerson} == false)

-- summons only to agent (P01): complaint missing
#guard (serviceValid {summonsDelivered := true, deliveredTo := Recipient.authorizedAgent} == false)

-- complaint only to agent (P01): summons missing
#guard (serviceValid {complaintDelivered := true, deliveredTo := Recipient.authorizedAgent} == false)

-- otherwise-specified person, full delivery (P01): this section only covers persons not otherwise specified
#guard (serviceValid {notOtherwiseSpecified := false, summonsDelivered := true, complaintDelivered := true, deliveredTo := Recipient.thePerson} == false)

-- otherwise-specified, agent (P01): section does not apply
#guard (serviceValid {notOtherwiseSpecified := false, summonsDelivered := true, complaintDelivered := true, deliveredTo := Recipient.authorizedAgent} == false)

-- someone else, summons only (P01): wrong recipient and missing complaint
#guard (serviceValid {summonsDelivered := true, deliveredTo := Recipient.someoneElse} == false)

-- default case (P01): nothing delivered
#guard (serviceValid {} == false)

end CaliforniaLaw.CCP.S416_90
