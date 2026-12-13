/-!
# Labor Code § 1427

Status: **passed**

## The law

Stats. 2016, Ch. 373, Sec. 1 (AB 1978, 2015-16 session). In force from 2017-01-01.

**P01** The Division of Labor Standards Enforcement shall collect from each employer an initial nonrefundable application fee of five hundred dollars ($500), and an annual fee of five hundred dollars ($500) on the anniversary date of initial application, and may periodically adjust the registration fee in an amount sufficient to fund all direct and indirect costs to administer and enforce this part.
-/

/-!
## Choices made where the text is open

- "The registration fee" may be adjusted: does an adjustment apply to both the initial and annual fee? The header gives separate adjusted amounts, so I used each as given.
- Whether an adjusted amount is sufficient to fund costs is left to the Division and is not modelled.
- Whether "the registration fee" the Division may adjust covers the initial fee, the annual fee, or both; and whether an adjustment to 0 is allowed.
-/

/-!
## Points a checker marked as unclear or missing

- 'may periodically adjust the registration fee' does not say whether this means the application fee, the annual fee, or both. The model allows each one to be adjusted separately, which is a fair reading.
- the case where both the initial-application flag and the anniversary flag are true cannot really happen. The code picks the initial fee.
- the model accepts any adjusted amount, including 0. It does not check whether the amount is 'sufficient to fund all direct and indirect costs'.
- the initial fee is nonrefundable, and the model has no way to express refunds.
-/

namespace CaliforniaLaw.LAB.S1427

/-- Facts about the registration fee the Division of Labor Standards Enforcement collects from an employer (LAB 1427). -/
structure Case where
  /-- This is the employer's initial application (P01). -/
  isInitialApplication : Bool := false
  /-- Today is the anniversary date of the employer's initial application (P01). -/
  isAnniversaryOfInitialApplication : Bool := false
  /-- If the Division has adjusted the initial application fee, the adjusted amount in cents; none if no adjustment is in effect (P01). -/
  adjustedInitialFeeCents : Option Nat := none
  /-- If the Division has adjusted the annual fee, the adjusted amount in cents; none if no adjustment is in effect (P01). -/
  adjustedAnnualFeeCents : Option Nat := none
  deriving DecidableEq, Repr

/-- The fee in cents due in this situation. A fee is due only on the initial application (initial fee: 50000, or adjustedInitialFeeCents if set) or on the anniversary date (annual fee: 50000, or adjustedAnnualFeeCents if set); if both flags are true the initial fee applies; if neither is true the answer is 0 even if an adjustment is in effect (an adjustment changes only the amount, never when a fee is due) (P01). Does NOT cover whether an adjusted amount is sufficient to fund costs, or refunds. -/
-- "collect from each employer an initial nonrefundable application fee of five hundred dollars
-- ($500), and an annual fee of five hundred dollars ($500) on the anniversary date of initial
-- application, and may periodically adjust the registration fee ..."
def feeDueCents (c : Case) : Nat :=
  if c.isInitialApplication then c.adjustedInitialFeeCents.getD 50000
  else if c.isAnniversaryOfInitialApplication then c.adjustedAnnualFeeCents.getD 50000
  else 0

#guard feeDueCents { isInitialApplication := true } == 50000
#guard feeDueCents { isAnniversaryOfInitialApplication := true } == 50000
#guard feeDueCents {} == 0
#guard feeDueCents { isInitialApplication := true, isAnniversaryOfInitialApplication := true } == 50000
#guard feeDueCents { isInitialApplication := true, adjustedInitialFeeCents := some 60000 } == 60000
#guard feeDueCents { isAnniversaryOfInitialApplication := true, adjustedAnnualFeeCents := some 55000 } == 55000
#guard feeDueCents { adjustedInitialFeeCents := some 60000, adjustedAnnualFeeCents := some 55000 } == 0
#guard feeDueCents { isInitialApplication := true, adjustedAnnualFeeCents := some 55000 } == 50000
#guard feeDueCents { isAnniversaryOfInitialApplication := true, adjustedInitialFeeCents := some 60000 } == 50000
#guard feeDueCents { isInitialApplication := true, isAnniversaryOfInitialApplication := true, adjustedInitialFeeCents := some 0 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- initial application, no adjustment (P01): $500 initial fee
#guard (feeDueCents {isInitialApplication := true} == 50000)

-- anniversary, no adjustment (P01): $500 annual fee on anniversary
#guard (feeDueCents {isAnniversaryOfInitialApplication := true} == 50000)

-- neither: no fee (P01): fees due only on initial application or anniversary
#guard (feeDueCents {} == 0)

-- neither, adjustments in effect: still no fee (P01): adjustment changes amount, not timing
#guard (feeDueCents {adjustedInitialFeeCents := some 60000, adjustedAnnualFeeCents := some 70000} == 0)

-- initial with adjusted initial fee (P01): Division may adjust the fee
#guard (feeDueCents {isInitialApplication := true, adjustedInitialFeeCents := some 60000} == 60000)

-- initial with only annual adjusted (P01): annual adjustment does not affect initial fee
#guard (feeDueCents {isInitialApplication := true, adjustedAnnualFeeCents := some 70000} == 50000)

-- anniversary with adjusted annual fee (P01): adjusted annual fee
#guard (feeDueCents {isAnniversaryOfInitialApplication := true, adjustedAnnualFeeCents := some 45000} == 45000)

-- anniversary with only initial adjusted (P01): initial adjustment does not affect annual fee
#guard (feeDueCents {isAnniversaryOfInitialApplication := true, adjustedInitialFeeCents := some 60000} == 50000)

-- both flags: initial fee applies (P01): header: if both, initial fee
#guard (feeDueCents {isInitialApplication := true, isAnniversaryOfInitialApplication := true, adjustedInitialFeeCents := some 60000, adjustedAnnualFeeCents := some 70000} == 60000)

-- both flags, no adjustment (P01): initial fee $500
#guard (feeDueCents {isInitialApplication := true, isAnniversaryOfInitialApplication := true} == 50000)

-- anniversary, adjusted to 50001 (P01): adjusted amount used exactly
#guard (feeDueCents {isAnniversaryOfInitialApplication := true, adjustedAnnualFeeCents := some 50001} == 50001)

-- initial, adjusted to 49999 (P01): adjusted amount used exactly
#guard (feeDueCents {isInitialApplication := true, adjustedInitialFeeCents := some 49999} == 49999)

end CaliforniaLaw.LAB.S1427
