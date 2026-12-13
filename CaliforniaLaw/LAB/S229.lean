/-!
# Labor Code § 229

Status: **passed**

## The law

Stats. 1959, Ch. 1939. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Actions to enforce the provisions of this article for the collection of due and unpaid wages claimed by an individual may be maintained without regard to the existence of any private agreement to arbitrate.

**P02** This section shall not apply to claims involving any dispute concerning the interpretation or application of any collective bargaining agreement containing such an arbitration agreement.
-/

/-!
## Choices made where the text is open

- P01 says "this article" and P02 says "this section"; the CBA carve-out is applied to the whole rule. Confirm.
- "Such an arbitration agreement" in P02 is read as an arbitration agreement in the CBA; the header fact already says so.
- Whether a claim "involves" a CBA dispute is left to a court; taken as a given yes/no.
- Wage action where no private arbitration agreement exists: P01 is about maintaining the action "without regard to" an agreement, so whether the function should say true when there is no agreement at all is not clear.
- involvesCbaArbitrationDispute = true while hasPrivateArbitrationAgreement = false: these facts contradict each other (the CBA contains an arbitration agreement), so the expected result is not clear.
-/

namespace CaliforniaLaw.LAB.S229

/-- Facts for LAB 229 (P01-P02): wage actions despite arbitration agreements. -/
structure Case where
  /-- The action is to enforce the provisions of this article for collection of due and unpaid wages claimed by an individual (P01). -/
  isIndividualUnpaidWageAction : Bool := true
  /-- A private agreement to arbitrate exists (P01). -/
  hasPrivateArbitrationAgreement : Bool := false
  /-- The claim involves a dispute about interpreting or applying a collective bargaining agreement that contains such an arbitration agreement (P02). -/
  involvesCbaArbitrationDispute : Bool := false
  deriving DecidableEq, Repr

/-- True if the action may be maintained without regard to a private arbitration agreement (P01, subject to P02).
Does NOT cover whether the wages are actually owed or any other defense. -/
-- P01: "Actions to enforce the provisions of this article for the collection of due and unpaid
-- wages claimed by an individual may be maintained without regard to the existence of any
-- private agreement to arbitrate."
-- P02: "This section shall not apply to claims involving any dispute concerning the
-- interpretation or application of any collective bargaining agreement containing such an
-- arbitration agreement."
-- The arbitration agreement's existence is deliberately ignored ("without regard to").
def mayMaintainDespiteArbitration (c : Case) : Bool :=
  c.isIndividualUnpaidWageAction && !c.involvesCbaArbitrationDispute

#guard mayMaintainDespiteArbitration {} = true
#guard mayMaintainDespiteArbitration { hasPrivateArbitrationAgreement := true } = true
#guard mayMaintainDespiteArbitration { involvesCbaArbitrationDispute := true } = false
#guard mayMaintainDespiteArbitration { hasPrivateArbitrationAgreement := true, involvesCbaArbitrationDispute := true } = false
#guard mayMaintainDespiteArbitration { isIndividualUnpaidWageAction := false } = false
#guard mayMaintainDespiteArbitration { isIndividualUnpaidWageAction := false, hasPrivateArbitrationAgreement := true } = false
#guard mayMaintainDespiteArbitration { isIndividualUnpaidWageAction := true, hasPrivateArbitrationAgreement := false } = true
#guard mayMaintainDespiteArbitration { isIndividualUnpaidWageAction := false, involvesCbaArbitrationDispute := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- wage action with private arbitration agreement (P01): may be maintained without regard to private arbitration agreement
#guard (mayMaintainDespiteArbitration {hasPrivateArbitrationAgreement := true} == true)

-- wage action, explicit, agreement, no CBA dispute (P01 P02): P01 applies, P02 not triggered
#guard (mayMaintainDespiteArbitration {isIndividualUnpaidWageAction := true, hasPrivateArbitrationAgreement := true, involvesCbaArbitrationDispute := false} == true)

-- wage action, CBA arbitration dispute (P01 P02): section does not apply to CBA interpretation disputes
#guard (mayMaintainDespiteArbitration {hasPrivateArbitrationAgreement := true, involvesCbaArbitrationDispute := true} == false)

-- wage action, CBA dispute explicit (P02): P02 exclusion
#guard (mayMaintainDespiteArbitration {isIndividualUnpaidWageAction := true, hasPrivateArbitrationAgreement := true, involvesCbaArbitrationDispute := true} == false)

-- not a wage action, with agreement (P01): P01 covers only actions to collect due and unpaid wages
#guard (mayMaintainDespiteArbitration {isIndividualUnpaidWageAction := false, hasPrivateArbitrationAgreement := true} == false)

-- not a wage action, CBA dispute (P01 P02): neither condition met
#guard (mayMaintainDespiteArbitration {isIndividualUnpaidWageAction := false, hasPrivateArbitrationAgreement := true, involvesCbaArbitrationDispute := true} == false)

-- not a wage action, nothing else (P01): not covered by P01
#guard (mayMaintainDespiteArbitration {isIndividualUnpaidWageAction := false} == false)

-- wage action via decide (P01): P01 applies
#guard (decide (mayMaintainDespiteArbitration {hasPrivateArbitrationAgreement := true, involvesCbaArbitrationDispute := false} = true))

-- CBA dispute via decide (P02): P02 exclusion
#guard (decide (mayMaintainDespiteArbitration {hasPrivateArbitrationAgreement := true, involvesCbaArbitrationDispute := true} = false))

-- not wage action, explicit no CBA (P01): not a wage collection action
#guard (mayMaintainDespiteArbitration {isIndividualUnpaidWageAction := false, hasPrivateArbitrationAgreement := true, involvesCbaArbitrationDispute := false} == false)

-- wage action, CBA dispute, default agreement field set true (P02): P02 exclusion
#guard (mayMaintainDespiteArbitration {involvesCbaArbitrationDispute := true, hasPrivateArbitrationAgreement := true, isIndividualUnpaidWageAction := true} == false)

-- wage action, agreement, fields reordered (P01): P01 applies
#guard (mayMaintainDespiteArbitration {involvesCbaArbitrationDispute := false, isIndividualUnpaidWageAction := true, hasPrivateArbitrationAgreement := true} == true)

end CaliforniaLaw.LAB.S229
