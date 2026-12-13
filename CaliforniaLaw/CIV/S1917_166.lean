/-!
# Civil Code § 1917.166

Status: **passed**

## The law

Stats. 2010, Ch. 697, Sec. 11 (SB 189, 2009-10 session). In force from 2012-07-01.

**P01** The lien of a shared appreciation loan, including the principal amount and all interest, whether accrued or to be accrued, and all amounts of contingent deferred interest, shall attach from the time of the recordation of the deed of trust securing the loan, and the lien, including the lien of the interest accrued or to be accrued and of the contingent deferred
interest, shall have priority over any other lien or encumbrance affecting the property secured by the shared appreciation instrument, recorded after the time of recordation of the shared appreciation instrument.

**P02** However, nothing in this section or Section 1917.165 shall preclude a junior lien or encumbrance subordinate to the obligation of the shared appreciation loan.

**P03** In no case may a junior lien achieve priority over the lien securing the obligation of the shared appreciation loan, provided that nothing in this section shall be construed to supersede Section 8450.
-/

/-!
## Choices made where the text is open

- Same-day recording: the section gives priority over liens "recorded after". I treat same-day as not after, so no priority from this section. Order within a day may matter.
- If Section 8450 gives the other lien priority, I let that win even over a lien subordinate by agreement. Is that right? The content of Section 8450 is not in this file, so it is a given fact.
- A lien recorded before the loan but subordinate by agreement: I give the loan priority.
- Header gap: no fact for whether the shared appreciation instrument itself was recorded or who is the lienholder.
- Other lien recorded on the same day as the loan's deed of trust ("after the time of recordation" cannot be resolved from day numbers).
- Other lien is subordinate by agreement and Section 8450 also gives it priority: which controls.
-/

/-!
## Points a checker marked as unclear or missing

- The code lets Section 8450 override even an express subordination agreement. P03 only says this section does not supersede 8450, and what 8450 itself provides is supplied as an input fact, so this is acceptable.
-/

namespace CaliforniaLaw.CIV.S1917_166

/-- Facts about a shared appreciation loan lien and one other lien or encumbrance on the same property (P01-P03). -/
structure Case where
  /-- Day number (any consistent count) when the deed of trust securing the shared appreciation loan was recorded (P01). -/
  loanRecordedDay : Nat := 0
  /-- Day number (same count) when the other lien/encumbrance was recorded (P01). -/
  otherRecordedDay : Nat := 0
  /-- The other lien or encumbrance is, by its terms, subordinate to the shared appreciation loan (a junior lien) (P02). -/
  otherIsSubordinateByAgreement : Bool := false
  /-- Section 8450 (a separate statute) gives the other lien priority, so this section does not supersede it (P03). Decided under Section 8450. -/
  section8450GivesOtherPriority : Bool := false
  deriving DecidableEq, Repr

/-- Whether the shared appreciation loan lien (principal, interest accrued or to accrue, contingent deferred interest) has priority over the other lien. Does NOT cover the amount of the lien or any other priority rules. -/
-- "the lien ... shall have priority over any other lien or encumbrance affecting the property ..., recorded after the time of recordation of the shared appreciation instrument."
-- "nothing in this section or Section 1917.165 shall preclude a junior lien or encumbrance subordinate to the obligation of the shared appreciation loan."
-- "In no case may a junior lien achieve priority over the lien ..., provided that nothing in this section shall be construed to supersede Section 8450."
-- Reading: Section 8450 priority wins; otherwise the loan has priority if the other is subordinate by agreement or was recorded strictly after the loan.
-- Same-day recording is not "after", so no priority from this section.
def loanHasPriority (c : Case) : Bool :=
  if c.section8450GivesOtherPriority then false
  else c.otherIsSubordinateByAgreement || decide (c.loanRecordedDay < c.otherRecordedDay)

-- Tests
#guard loanHasPriority { loanRecordedDay := 10, otherRecordedDay := 11 } = true
#guard loanHasPriority { loanRecordedDay := 10, otherRecordedDay := 10 } = false
#guard loanHasPriority { loanRecordedDay := 10, otherRecordedDay := 9 } = false
#guard loanHasPriority { loanRecordedDay := 10, otherRecordedDay := 9, otherIsSubordinateByAgreement := true } = true
#guard loanHasPriority { loanRecordedDay := 10, otherRecordedDay := 11, section8450GivesOtherPriority := true } = false
#guard loanHasPriority { loanRecordedDay := 10, otherRecordedDay := 9, otherIsSubordinateByAgreement := true, section8450GivesOtherPriority := true } = false
#guard loanHasPriority { loanRecordedDay := 0, otherRecordedDay := 1 } = true
#guard loanHasPriority {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- other recorded later (P01): priority over liens recorded after
#guard (loanHasPriority {loanRecordedDay := 10, otherRecordedDay := 20} == true)

-- other recorded one day later (P01): recorded after
#guard (loanHasPriority {loanRecordedDay := 10, otherRecordedDay := 11} == true)

-- other recorded much later (P01): recorded after
#guard (loanHasPriority {loanRecordedDay := 10, otherRecordedDay := 1000} == true)

-- day 0 and 1 (P01): recorded after
#guard (loanHasPriority {loanRecordedDay := 0, otherRecordedDay := 1} == true)

-- later but 8450 (P03): section does not supersede 8450
#guard (loanHasPriority {loanRecordedDay := 10, otherRecordedDay := 20, section8450GivesOtherPriority := true} == false)

-- one day later but 8450 (P03): section does not supersede 8450
#guard (loanHasPriority {loanRecordedDay := 20, otherRecordedDay := 21, section8450GivesOtherPriority := true} == false)

-- later and subordinate (P01 P02 P03): junior lien cannot achieve priority
#guard (loanHasPriority {loanRecordedDay := 10, otherRecordedDay := 20, otherIsSubordinateByAgreement := true} == true)

-- earlier but subordinate (P02 P03): junior lien subordinate to the loan cannot achieve priority
#guard (loanHasPriority {loanRecordedDay := 20, otherRecordedDay := 10, otherIsSubordinateByAgreement := true} == true)

-- earlier not subordinate (P01): priority only over liens recorded after
#guard (loanHasPriority {loanRecordedDay := 20, otherRecordedDay := 10} == false)

-- one day earlier (P01): not recorded after
#guard (loanHasPriority {loanRecordedDay := 20, otherRecordedDay := 19} == false)

-- earlier and 8450 (P01 P03): earlier and 8450 priority
#guard (loanHasPriority {loanRecordedDay := 20, otherRecordedDay := 10, section8450GivesOtherPriority := true} == false)

-- later explicit flags false (P01): recorded after
#guard (loanHasPriority {loanRecordedDay := 5, otherRecordedDay := 6, otherIsSubordinateByAgreement := false, section8450GivesOtherPriority := false} == true)

end CaliforniaLaw.CIV.S1917_166
