/-!
# Code of Civil Procedure § 384.5

Status: **passed**

## The law

Stats. 2018, Ch. 45, Sec. 3 (SB 847, 2017-18 session). In force from 2018-06-27.

**P01** If a judgment in a class action established pursuant to Section 382, including a consent judgment, decree, or settlement agreement that has been approved by a court, provides for a distribution of money or any other thing of value to a person or entity that is not a party to the action, the court shall transmit a copy of the order, judgment, or decree to the Judicial Council.

**P02** The order, judgment, or decree shall contain, at a minimum, the information necessary for the California Research Bureau to
complete the report required by Section 68520 of the Government Code.
-/

/-!
## Choices made where the text is open

- "that has been approved by a court" could attach only to the consent judgment, decree or settlement agreement, or to every kind of judgment. I used the header's courtApproved fact, which is true for an ordinary judgment, so both readings give the same answer.
- The time limit for transmitting the copy is not stated, so it is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P02 (the minimum content the order must include for the California Research Bureau) is not modelled.
-/

namespace CaliforniaLaw.CCP.S384_5

/-- One judgment, decree, or settlement in a class action (P01). -/
structure Case where
  /-- The judgment is in a class action established under Section 382, including a consent judgment, decree, or settlement agreement (P01). -/
  isClassActionUnder382 : Bool := true
  /-- If a consent judgment, decree, or settlement agreement, a court has approved it. Set true for an ordinary judgment (P01). -/
  courtApproved : Bool := true
  /-- The judgment provides for distribution of money or any other thing of value to a person or entity that is not a party to the action (P01). -/
  distributesToNonParty : Bool := false
  deriving DecidableEq, Repr

/-- True if the court must transmit a copy of the order, judgment, or decree to the Judicial Council (P01). Does not cover the required content of the order (P02) or timing. -/
/- "If a judgment in a class action established pursuant to Section 382, including a consent
   judgment, decree, or settlement agreement that has been approved by a court, provides for a
   distribution of money or any other thing of value to a person or entity that is not a party to
   the action, the court shall transmit a copy of the order, judgment, or decree to the Judicial
   Council."
   Reading: "that has been approved by a court" qualifies the consent judgment, decree or
   settlement; an ordinary judgment is a court's own act (header sets courtApproved true). -/
def mustTransmitToJudicialCouncil (c : Case) : Bool :=
  c.isClassActionUnder382 && c.courtApproved && c.distributesToNonParty

#guard mustTransmitToJudicialCouncil { distributesToNonParty := true } == true
#guard mustTransmitToJudicialCouncil {} == false
#guard mustTransmitToJudicialCouncil { distributesToNonParty := true, isClassActionUnder382 := false } == false
#guard mustTransmitToJudicialCouncil { distributesToNonParty := true, courtApproved := false } == false
#guard mustTransmitToJudicialCouncil { distributesToNonParty := false, courtApproved := true, isClassActionUnder382 := true } == false
#guard mustTransmitToJudicialCouncil { distributesToNonParty := true, courtApproved := true, isClassActionUnder382 := true } == true
#guard mustTransmitToJudicialCouncil { isClassActionUnder382 := false } == false
#guard mustTransmitToJudicialCouncil { courtApproved := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- distributes to non-party (P01): class action judgment distributing to non-party
#guard (mustTransmitToJudicialCouncil {distributesToNonParty := true} == true)

-- no non-party distribution (P01): condition not met
#guard (mustTransmitToJudicialCouncil {distributesToNonParty := false} == false)

-- not class action (P01): only class actions under Section 382
#guard (mustTransmitToJudicialCouncil {isClassActionUnder382 := false, distributesToNonParty := true} == false)

-- settlement not approved (P01): settlement must be approved by a court
#guard (mustTransmitToJudicialCouncil {courtApproved := false, distributesToNonParty := true} == false)

-- default (P01): no non-party distribution
#guard (mustTransmitToJudicialCouncil {} == false)

-- not class action and not approved (P01): two conditions fail
#guard (mustTransmitToJudicialCouncil {isClassActionUnder382 := false, courtApproved := false, distributesToNonParty := true} == false)

-- approved explicitly (P01): all conditions
#guard (mustTransmitToJudicialCouncil {isClassActionUnder382 := true, courtApproved := true, distributesToNonParty := true} == true)

-- not class action, no distribution (P01): nothing applies
#guard (mustTransmitToJudicialCouncil {isClassActionUnder382 := false} == false)

-- not approved, no distribution (P01): nothing applies
#guard (mustTransmitToJudicialCouncil {courtApproved := false} == false)

-- all false (P01): nothing applies
#guard (mustTransmitToJudicialCouncil {isClassActionUnder382 := false, courtApproved := false, distributesToNonParty := false} == false)

-- approved no distribution (P01): distribution to non-party required
#guard (mustTransmitToJudicialCouncil {isClassActionUnder382 := true, courtApproved := true, distributesToNonParty := false} == false)

-- class action not approved, no distribution (P01): fails two conditions
#guard (mustTransmitToJudicialCouncil {isClassActionUnder382 := true, courtApproved := false, distributesToNonParty := false} == false)

end CaliforniaLaw.CCP.S384_5
