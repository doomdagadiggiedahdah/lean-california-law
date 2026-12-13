/-!
# Code of Civil Procedure § 431.70

Status: **passed**

## The law

Stats. 1982, Ch. 497, Sec. 32. In force from 1983-07-01.

**P01** Where cross-demands for money have existed between persons at any point in time when neither demand was barred by the statute of limitations, and an action is thereafter commenced by one such person, the other person may assert in the answer the defense of payment in that the two demands are compensated so far as they equal each other, notwithstanding that an independent action asserting the person’s claim would at the time of filing the answer be barred by the statute of limitations.

**P02** If the cross-demand would otherwise be barred by the statute of limitations, the relief accorded under this section shall not exceed the value of the relief granted to
the other party.

**P03** The defense provided by this section is not available if the cross-demand is barred for failure to assert it in a prior action under Section 426.30.

**P04** Neither person can be deprived of the benefits of this section by the assignment or death of the other.

**P05** For the purposes of this section, a money judgment is a “demand for money” and, as applied to a money judgment, the demand is barred by the statute of limitations when enforcement of the judgment is barred under Chapter 3 (commencing with Section 683.010) of Division 1 of Title 9.
-/

/-!
## Choices made where the text is open

- P02 caps relief only "if the cross-demand would otherwise be barred". P01 says the demands are compensated "so far as they equal each other". I use the smaller of the two amounts in every case, as the header says. Please confirm.
- The text says "at any point in time when neither demand was barred" and the other person "may assert in the answer". I rely on the header facts for both and do not check timing myself.
-/

/-!
## Points a checker marked as unclear or missing

- P05 (a money judgment is a demand for money, barred when enforcement is barred under 683.010 et seq.) only appears in field documentation and is not computed.
-/

namespace CaliforniaLaw.CCP.S431_70

/-- Facts about a setoff defense of cross-demands for money (CCP 431.70). -/
structure Case where
  /-- Cross-demands for money existed between the two persons at some point when neither demand was barred by the statute of limitations (P01). -/
  crossDemandsExistedWhenNeitherBarred : Bool := false
  /-- An action was thereafter commenced by one of the persons, and the other person asserts the setoff in the answer (P01). -/
  assertedInAnswerToLaterAction : Bool := false
  /-- Amount, in cents, of the defendant's cross-demand (P01). -/
  crossDemandCents : Nat := 0
  /-- Amount, in cents, of the relief granted to the other party (the plaintiff) (P02). -/
  reliefGrantedToOtherPartyCents : Nat := 0
  /-- The cross-demand is now barred by the statute of limitations; for a money judgment this means enforcement is barred under Chapter 3 (Section 683.010 and following) (P01, P02, P05). -/
  crossDemandNowBarred : Bool := false
  /-- The cross-demand is barred for failure to assert it in a prior action under Section 426.30 (P03). -/
  barredUnder426_30 : Bool := false
  /-- The other person assigned the demand or died (P04). It never removes the benefit. -/
  otherPersonAssignedOrDied : Bool := false
  deriving DecidableEq, Repr

/-- "Where cross-demands for money have existed between persons at any point in time when neither demand was barred by the statute of limitations, and an action is thereafter commenced by one such person, the other person may assert in the answer the defense of payment ..."
"The defense provided by this section is not available if the cross-demand is barred for failure to assert it in a prior action under Section 426.30."
"Neither person can be deprived of the benefits of this section by the assignment or death of the other." (so otherPersonAssignedOrDied is deliberately ignored) -/
def setoffAvailable (c : Case) : Bool :=
  c.crossDemandsExistedWhenNeitherBarred && c.assertedInAnswerToLaterAction && !c.barredUnder426_30

/- "the two demands are compensated so far as they equal each other"
"the relief accorded under this section shall not exceed the value of the relief granted to the other party." -/
/-- The amount, in cents, by which the two demands are compensated (offset) as a defense of payment: zero if the defense is unavailable, otherwise the smaller of the cross-demand and the relief granted to the other party (P01, P02). Does NOT cover the net judgment or any other defense. -/
def setoffCents (c : Case) : Nat :=
  if setoffAvailable c then Nat.min c.crossDemandCents c.reliefGrantedToOtherPartyCents else 0

-- Tests
#guard setoffCents {} = 0
#guard setoffCents { crossDemandsExistedWhenNeitherBarred := true, assertedInAnswerToLaterAction := true, crossDemandCents := 100, reliefGrantedToOtherPartyCents := 300 } = 100
#guard setoffCents { crossDemandsExistedWhenNeitherBarred := true, assertedInAnswerToLaterAction := true, crossDemandCents := 300, reliefGrantedToOtherPartyCents := 100 } = 100
#guard setoffCents { crossDemandsExistedWhenNeitherBarred := true, assertedInAnswerToLaterAction := true, crossDemandCents := 100, reliefGrantedToOtherPartyCents := 100 } = 100
#guard setoffCents { crossDemandsExistedWhenNeitherBarred := true, assertedInAnswerToLaterAction := true, crossDemandCents := 101, reliefGrantedToOtherPartyCents := 100 } = 100
#guard setoffCents { crossDemandsExistedWhenNeitherBarred := true, assertedInAnswerToLaterAction := true, crossDemandCents := 99, reliefGrantedToOtherPartyCents := 100 } = 99
#guard setoffCents { crossDemandsExistedWhenNeitherBarred := true, assertedInAnswerToLaterAction := true, crossDemandCents := 100, reliefGrantedToOtherPartyCents := 100, barredUnder426_30 := true } = 0
#guard setoffCents { crossDemandsExistedWhenNeitherBarred := false, assertedInAnswerToLaterAction := true, crossDemandCents := 100, reliefGrantedToOtherPartyCents := 100 } = 0
#guard setoffCents { crossDemandsExistedWhenNeitherBarred := true, assertedInAnswerToLaterAction := false, crossDemandCents := 100, reliefGrantedToOtherPartyCents := 100 } = 0
#guard setoffCents { crossDemandsExistedWhenNeitherBarred := true, assertedInAnswerToLaterAction := true, crossDemandCents := 100, reliefGrantedToOtherPartyCents := 100, crossDemandNowBarred := true, otherPersonAssignedOrDied := true } = 100

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- cross larger than relief (P01): compensated so far as they equal each other
#guard (setoffCents { crossDemandsExistedWhenNeitherBarred := true, assertedInAnswerToLaterAction := true, crossDemandCents := 500, reliefGrantedToOtherPartyCents := 300 } == 300)

-- cross smaller than relief (P01): offset limited to the smaller
#guard (setoffCents { crossDemandsExistedWhenNeitherBarred := true, assertedInAnswerToLaterAction := true, crossDemandCents := 300, reliefGrantedToOtherPartyCents := 500 } == 300)

-- equal amounts (P01): fully compensated
#guard (setoffCents { crossDemandsExistedWhenNeitherBarred := true, assertedInAnswerToLaterAction := true, crossDemandCents := 400, reliefGrantedToOtherPartyCents := 400 } == 400)

-- one over relief (P01): min
#guard (setoffCents { crossDemandsExistedWhenNeitherBarred := true, assertedInAnswerToLaterAction := true, crossDemandCents := 301, reliefGrantedToOtherPartyCents := 300 } == 300)

-- one under relief (P01): min
#guard (setoffCents { crossDemandsExistedWhenNeitherBarred := true, assertedInAnswerToLaterAction := true, crossDemandCents := 299, reliefGrantedToOtherPartyCents := 300 } == 299)

-- barred cross larger (P01 P02): barred: relief not exceed relief granted to other party
#guard (setoffCents { crossDemandsExistedWhenNeitherBarred := true, assertedInAnswerToLaterAction := true, crossDemandNowBarred := true, crossDemandCents := 500, reliefGrantedToOtherPartyCents := 300 } == 300)

-- barred cross smaller (P01 P02): still only as far as they equal each other
#guard (setoffCents { crossDemandsExistedWhenNeitherBarred := true, assertedInAnswerToLaterAction := true, crossDemandNowBarred := true, crossDemandCents := 200, reliefGrantedToOtherPartyCents := 300 } == 200)

-- barred under 426.30 (P03): defense not available
#guard (setoffCents { crossDemandsExistedWhenNeitherBarred := true, assertedInAnswerToLaterAction := true, barredUnder426_30 := true, crossDemandCents := 500, reliefGrantedToOtherPartyCents := 300 } == 0)

-- never coexisted unbarred (P01): requires cross-demands existing when neither barred
#guard (setoffCents { assertedInAnswerToLaterAction := true, crossDemandCents := 500, reliefGrantedToOtherPartyCents := 300 } == 0)

-- not asserted in answer (P01): asserted in answer to later action
#guard (setoffCents { crossDemandsExistedWhenNeitherBarred := true, crossDemandCents := 500, reliefGrantedToOtherPartyCents := 300 } == 0)

-- assignment or death (P04): not deprived by assignment or death
#guard (setoffCents { crossDemandsExistedWhenNeitherBarred := true, assertedInAnswerToLaterAction := true, otherPersonAssignedOrDied := true, crossDemandCents := 500, reliefGrantedToOtherPartyCents := 300 } == 300)

-- assignment barred combo (P02 P04): both together
#guard (setoffCents { crossDemandsExistedWhenNeitherBarred := true, assertedInAnswerToLaterAction := true, otherPersonAssignedOrDied := true, crossDemandNowBarred := true, crossDemandCents := 700, reliefGrantedToOtherPartyCents := 650 } == 650)

-- zero relief (P01 P02): nothing to equal
#guard (setoffCents { crossDemandsExistedWhenNeitherBarred := true, assertedInAnswerToLaterAction := true, crossDemandCents := 500, reliefGrantedToOtherPartyCents := 0 } == 0)

-- zero cross (P01): nothing to offset
#guard (setoffCents { crossDemandsExistedWhenNeitherBarred := true, assertedInAnswerToLaterAction := true, crossDemandCents := 0, reliefGrantedToOtherPartyCents := 500 } == 0)

end CaliforniaLaw.CCP.S431_70
