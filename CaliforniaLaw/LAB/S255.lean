/-!
# Labor Code § 255

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** The amount of the award of the Labor Commissioner shall, in the absence of fraud, be conclusively presumed to be the amount of the wages due and unpaid to the employee at the time of the termination of the employment but shall be subject to review by the courts in the manner provided by the Code of Civil Procedure.
-/

/-!
## Choices made where the text is open

- Where there is fraud and a court has set an amount, I return the court amount (as the header says). Whether the court amount is itself "conclusively presumed" is not stated in the text.
- "Subject to review by the courts": I treat a court amount as replacing the award entirely. The text does not say whether the court may change the amount only on certain grounds.
- "At the time of the termination of the employment": the presumption concerns the amount due then, not what is still unpaid today; this is outside the function, as the header says.
-/

/-!
## Points a checker marked as unclear or missing

- the code treats a court-reviewed amount as the 'presumed' figure even when there was fraud. The section does not say what a court sets after review, so this is a modelling choice rather than a conflict.
-/

namespace CaliforniaLaw.LAB.S255

/-- Facts about a Labor Commissioner award for seasonal labor wages (LAB 255). -/
structure Case where
  /-- Amount of the Labor Commissioner's award, in cents (P01). -/
  awardCents : Nat := 0
  /-- There was fraud in obtaining the award (P01). -/
  fraud : Bool := false
  /-- A court has reviewed the award under the Code of Civil Procedure and set a different amount, in cents; none if there was no such review or it left the award unchanged (P01). -/
  courtAmountCents : Option Nat := none
  deriving DecidableEq, Repr

/-- The amount, in cents, of wages due and unpaid at termination of the employment that is conclusively presumed (P01). A court's amount replaces the award if there is one. None when there is fraud and no court amount, because the presumption does not apply. It does not say whether the wages were paid since. -/
-- "The amount of the award of the Labor Commissioner shall, in the absence of fraud, be
-- conclusively presumed to be the amount of the wages due and unpaid ... but shall be subject to
-- review by the courts in the manner provided by the Code of Civil Procedure."
def presumedWagesDueCents (c : Case) : Option Nat :=
  match c.courtAmountCents with
  | some n => some n
  | none => if c.fraud then none else some c.awardCents

#guard presumedWagesDueCents { awardCents := 5000 } == some 5000
#guard presumedWagesDueCents { awardCents := 0 } == some 0
#guard presumedWagesDueCents { awardCents := 5000, fraud := true } == none
#guard presumedWagesDueCents { awardCents := 5000, courtAmountCents := some 4000 } == some 4000
#guard presumedWagesDueCents { awardCents := 5000, courtAmountCents := some 6000 } == some 6000
#guard presumedWagesDueCents { awardCents := 5000, fraud := true, courtAmountCents := some 4000 } == some 4000
#guard presumedWagesDueCents { awardCents := 5000, courtAmountCents := some 0 } == some 0
#guard presumedWagesDueCents {} == some 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- award, no fraud, no review (P01): award conclusively presumed in absence of fraud
#guard (presumedWagesDueCents {awardCents := 50000} == some 50000)

-- fraud, no court amount (P01): presumption only in absence of fraud
#guard (presumedWagesDueCents {awardCents := 50000, fraud := true} == (none : Option Nat))

-- court reduced amount (P01): subject to review by the courts; court amount replaces award
#guard (presumedWagesDueCents {awardCents := 50000, courtAmountCents := some 40000} == some 40000)

-- court increased amount (P01): court amount replaces award
#guard (presumedWagesDueCents {awardCents := 50000, courtAmountCents := some 60000} == some 60000)

-- fraud with court amount (P01): court amount replaces the award; None only for fraud without court amount
#guard (presumedWagesDueCents {awardCents := 50000, fraud := true, courtAmountCents := some 40000} == some 40000)

-- zero award (P01): award of zero is presumed
#guard (presumedWagesDueCents {awardCents := 0} == some 0)

-- court sets zero (P01): court amount replaces award
#guard (presumedWagesDueCents {awardCents := 50000, courtAmountCents := some 0} == some 0)

-- court same as award (P01): same amount either way
#guard (presumedWagesDueCents {awardCents := 50000, courtAmountCents := some 50000} == some 50000)

-- one cent award (P01): award presumed
#guard (presumedWagesDueCents {awardCents := 1} == some 1)

-- fraud, zero award (P01): fraud removes presumption
#guard (presumedWagesDueCents {awardCents := 0, fraud := true} == (none : Option Nat))

-- fraud, small award (P01): fraud removes presumption
#guard (presumedWagesDueCents {awardCents := 100, fraud := true} == (none : Option Nat))

-- zero award, court sets one cent (P01): court amount replaces award
#guard (presumedWagesDueCents {awardCents := 0, courtAmountCents := some 1} == some 1)

end CaliforniaLaw.LAB.S255
