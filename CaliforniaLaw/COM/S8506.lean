/-!
# Commercial Code § 8506

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** A securities intermediary shall exercise rights with respect to a financial asset if directed to do so by an entitlement holder.

**P02** A securities intermediary satisfies the duty if it does either of the following:

**P03** (1) The securities intermediary acts with respect to the duty as agreed upon by the entitlement holder and the securities intermediary.

**P04** (2) In the absence of agreement, the securities intermediary either places the entitlement holder in a position to exercise the rights directly or exercises due care in accordance with reasonable commercial standards to follow the direction of the entitlement holder.
-/

/-!
## Choices made where the text is open

- If an agreement exists but the intermediary did not act as agreed, I treat the duty as unsatisfied even if it exercised due care; P04 applies only "in the absence of agreement". Is that right?
-/

/-!
## Points a checker marked as unclear or missing

- With no direction (P01) there is no duty, and satisfiesDuty returns false. Read as 'no duty triggered, so nothing to satisfy', that is a fair encoding. It must not be read as 'breached'.
-/

namespace CaliforniaLaw.COM.S8506

/-- Facts about an entitlement holder's direction to a securities intermediary to exercise rights regarding a financial asset (COM 8506). -/
structure Case where
  /-- The entitlement holder directed the intermediary to exercise rights with respect to the financial asset (P01). -/
  directed : Bool := false
  /-- The entitlement holder and the intermediary have an agreement about this duty (P03, P04). -/
  hasAgreement : Bool := false
  /-- The intermediary acted with respect to the duty as agreed upon (P03). -/
  actedAsAgreed : Bool := false
  /-- The intermediary placed the entitlement holder in a position to exercise the rights directly (P04). -/
  placedHolderInPosition : Bool := false
  /-- The intermediary exercised due care in accordance with reasonable commercial standards to follow the holder's direction (P04). -/
  exercisedDueCare : Bool := false
  deriving DecidableEq, Repr

/-- Whether the securities intermediary satisfied its duty to exercise rights as directed: true if it acted as agreed (P03), or absent agreement either placed the holder in a position to exercise the rights directly or exercised due care (P04). If there was no direction, there is no duty and this is false. Does NOT cover other remedies. -/
/- "A securities intermediary shall exercise rights with respect to a financial asset if directed to do so by an entitlement holder."
   "(1) The securities intermediary acts with respect to the duty as agreed upon by the entitlement holder and the securities intermediary."
   "(2) In the absence of agreement, the securities intermediary either places the entitlement holder in a position to exercise the rights directly or exercises due care ..."
   Plainest reading: (1) needs an agreement; (2) applies only when there is none. -/
def satisfiesDuty (c : Case) : Bool :=
  c.directed &&
    ((c.hasAgreement && c.actedAsAgreed) ||
     (!c.hasAgreement && (c.placedHolderInPosition || c.exercisedDueCare)))

#guard satisfiesDuty { } == false
#guard satisfiesDuty { hasAgreement := true, actedAsAgreed := true } == false
#guard satisfiesDuty { directed := true, hasAgreement := true, actedAsAgreed := true } == true
#guard satisfiesDuty { directed := true, hasAgreement := true, exercisedDueCare := true } == false
#guard satisfiesDuty { directed := true, placedHolderInPosition := true } == true
#guard satisfiesDuty { directed := true, exercisedDueCare := true } == true
#guard satisfiesDuty { directed := true } == false
#guard satisfiesDuty { directed := true, actedAsAgreed := true } == false
#guard satisfiesDuty { directed := true, placedHolderInPosition := true, exercisedDueCare := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- directed, agreement, acted as agreed (P01 P02 P03): acting as agreed satisfies the duty
#guard (satisfiesDuty {directed := true, hasAgreement := true, actedAsAgreed := true} == true)

-- directed, agreement, not acted as agreed (P01 P02 P03): neither branch met
#guard (satisfiesDuty {directed := true, hasAgreement := true} == false)

-- agreement exists, not followed, but holder placed in position (P03 P04): P04 applies only in the absence of agreement
#guard (satisfiesDuty {directed := true, hasAgreement := true, placedHolderInPosition := true} == false)

-- agreement exists, not followed, but due care (P03 P04): P04 applies only in the absence of agreement
#guard (satisfiesDuty {directed := true, hasAgreement := true, exercisedDueCare := true} == false)

-- no agreement, holder placed in position (P04): first P04 option
#guard (satisfiesDuty {directed := true, placedHolderInPosition := true} == true)

-- no agreement, due care (P04): second P04 option
#guard (satisfiesDuty {directed := true, exercisedDueCare := true} == true)

-- no agreement, both P04 options (P04): either suffices
#guard (satisfiesDuty {directed := true, placedHolderInPosition := true, exercisedDueCare := true} == true)

-- no agreement, nothing done (P01 P04): neither P04 option
#guard (satisfiesDuty {directed := true} == false)

-- no agreement, actedAsAgreed flag only (P03 P04): P03 needs an agreement; P04 options not met
#guard (satisfiesDuty {directed := true, actedAsAgreed := true} == false)

-- agreement, acted as agreed plus placed (P03): acted as agreed
#guard (satisfiesDuty {directed := true, hasAgreement := true, actedAsAgreed := true, placedHolderInPosition := true} == true)

-- not directed, acted as agreed (P01): no direction, no duty (per header)
#guard (satisfiesDuty {hasAgreement := true, actedAsAgreed := true} == false)

-- not directed, due care (P01): no direction, no duty (per header)
#guard (satisfiesDuty {exercisedDueCare := true} == false)

-- all false (P01): no direction
#guard (satisfiesDuty {} == false)

end CaliforniaLaw.COM.S8506
