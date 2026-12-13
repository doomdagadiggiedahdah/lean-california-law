/-!
# Civil Code § 1917.004

Status: **passed**

## The law

Stats. 1987, Ch. 652, Sec. 1. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** (a) The lien of a shared appreciation loan, including the principle amount and all interest, whether accrued or to be accrued, and all amounts of contingent deferred interest, shall attach from the time of the recordation of the deed of trust securing the loan, and the lien, including the lien of the interest accrued, or to be accrued, and of the contingent deferred interest, shall have priority over any other lien or encumbrance affecting the property encumbered by the shared appreciation deed of trust which is recorded after the time of recordation of the shared appreciation deed of trust.

**P02** Nothing in this section shall
preclude a junior or subordinate lien to the deed of trust securing the shared appreciation loan.

**P03** (b) Any deed of trust that acts as security for a shared appreciation loan shall indicate on the document that the deed of trust secures a shared appreciation loan.
-/

/-!
## Choices made where the text is open

- Does a lien recorded after that is "junior or subordinate" still lose priority? I read (a) as giving priority over every later-recorded lien, with P02 only confirming that junior liens are allowed.
- Does failing the marking rule in (b) affect the lien's priority in (a)? The text does not say; I kept the two rules separate.
- Whether the lien keeps priority over a later lien when the deed of trust does not indicate that it secures a shared appreciation loan (P03 does not say what happens if the marking is missing).
-/

/-!
## Points a checker marked as unclear or missing

- The section is silent on liens recorded at the same moment. The code treats them as not 'after', which matches the words.
- The code does not say which items the lien covers (principal, accrued and future interest, contingent deferred interest) or when it attaches. The lien is a single Bool.
-/

namespace CaliforniaLaw.CIV.S1917_004

/-- Facts about a shared appreciation loan lien and one competing lien (CIV 1917.004). -/
structure Case where
  /-- The loan is a shared appreciation loan. P01, P03 -/
  isSharedAppreciationLoan : Bool := true
  /-- The competing lien or encumbrance on the same property was recorded after the shared appreciation deed of trust was recorded. P01 -/
  otherLienRecordedAfter : Bool := false
  /-- The competing lien is a junior or subordinate lien to the deed of trust (as opposed to a lien recorded earlier). P02 -/
  otherLienIsJuniorOrSubordinate : Bool := false
  /-- The deed of trust document indicates on its face that it secures a shared appreciation loan. P03 -/
  deedIndicatesSharedAppreciation : Bool := false
  deriving DecidableEq, Repr

/-- True if the shared appreciation loan lien (principal, accrued or to accrue interest, contingent deferred interest) has priority over the other lien under subdivision (a). Does NOT cover liens recorded earlier by other rules. -/
-- "the lien ... shall have priority over any other lien or encumbrance affecting the property
-- encumbered by the shared appreciation deed of trust which is recorded after the time of
-- recordation of the shared appreciation deed of trust."
-- "Nothing in this section shall preclude a junior or subordinate lien": this permits junior
-- liens and does not change priority, so the junior flag is not needed for the result.
def hasPriorityOverOtherLien (c : Case) : Bool :=
  c.isSharedAppreciationLoan && c.otherLienRecordedAfter

/-- True if the deed of trust meets the marking requirement of subdivision (b) (vacuously true if the loan is not a shared appreciation loan). -/
-- "Any deed of trust that acts as security for a shared appreciation loan shall indicate on the
-- document that the deed of trust secures a shared appreciation loan."
def deedMeetsMarkingRule (c : Case) : Bool :=
  !c.isSharedAppreciationLoan || c.deedIndicatesSharedAppreciation

#guard hasPriorityOverOtherLien { otherLienRecordedAfter := true } == true
#guard hasPriorityOverOtherLien { otherLienRecordedAfter := false } == false
#guard hasPriorityOverOtherLien { otherLienRecordedAfter := true, isSharedAppreciationLoan := false } == false
#guard hasPriorityOverOtherLien { otherLienRecordedAfter := true, otherLienIsJuniorOrSubordinate := true } == true
#guard hasPriorityOverOtherLien { otherLienRecordedAfter := false, otherLienIsJuniorOrSubordinate := true } == false
#guard deedMeetsMarkingRule { deedIndicatesSharedAppreciation := true } == true
#guard deedMeetsMarkingRule { deedIndicatesSharedAppreciation := false } == false
#guard deedMeetsMarkingRule { isSharedAppreciationLoan := false, deedIndicatesSharedAppreciation := false } == true
#guard deedMeetsMarkingRule {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- later lien (P01): priority over later-recorded liens
#guard (hasPriorityOverOtherLien {otherLienRecordedAfter := true, deedIndicatesSharedAppreciation := true, otherLienIsJuniorOrSubordinate := false} == true)

-- earlier lien (P01): only liens recorded after
#guard (hasPriorityOverOtherLien {otherLienRecordedAfter := false} == false)

-- later junior lien (P01 P02): recorded after
#guard (hasPriorityOverOtherLien {otherLienRecordedAfter := true, otherLienIsJuniorOrSubordinate := true, deedIndicatesSharedAppreciation := true} == true)

-- not SAL (P01): only shared appreciation loans
#guard (hasPriorityOverOtherLien {isSharedAppreciationLoan := false, otherLienRecordedAfter := true} == false)

-- later lien with marked deed (P01 P03): recorded after
#guard (hasPriorityOverOtherLien {otherLienRecordedAfter := true, deedIndicatesSharedAppreciation := true} == true)

-- earlier lien, not SAL (P01): neither
#guard (hasPriorityOverOtherLien {isSharedAppreciationLoan := false} == false)

-- marked deed (P03): indicates SAL
#guard (deedMeetsMarkingRule {deedIndicatesSharedAppreciation := true} == true)

-- unmarked deed (P03): must indicate
#guard (deedMeetsMarkingRule {deedIndicatesSharedAppreciation := false} == false)

-- not SAL unmarked (P03): vacuous
#guard (deedMeetsMarkingRule {isSharedAppreciationLoan := false} == true)

-- not SAL marked (P03): vacuous
#guard (deedMeetsMarkingRule {isSharedAppreciationLoan := false, deedIndicatesSharedAppreciation := true} == true)

-- unmarked with later lien (P03): must indicate
#guard (deedMeetsMarkingRule {otherLienRecordedAfter := true} == false)

-- defaults (P01): other lien not recorded after
#guard (hasPriorityOverOtherLien {} == false)

end CaliforniaLaw.CIV.S1917_004
