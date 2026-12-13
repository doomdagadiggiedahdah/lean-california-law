/-!
# Labor Code § 1298

Status: **passed**

## The law

Stats. 1994, Ch. 1175, Sec. 15 (AB 1900, 1993-94 session). In force from 1995-01-01.

**P01** (a) Notwithstanding Section 1308.1, no minor under 12 years of age shall be employed or permitted to work at any time in or in connection with the occupation of selling or distributing newspapers, magazines, periodicals, or circulars.

**P02** (b) This section shall not apply to a minor who is at least 10 years of age and is engaged as a newspaper carrier on the effective date of the act adding this subdivision.
-/

/-!
## Choices made where the text is open

- The exemption in (b) is read as lasting after the effective date, as long as the minor was at least 10 and a carrier on that date. It could instead be read as covering only carrier work. Please confirm.
- "Notwithstanding Section 1308.1" is not modelled, because that section is outside this law.
- The exemption covers "newspaper carrier" work, but the header sets it against the whole occupation (magazines, periodicals, circulars). A minor exempt as a carrier is treated as exempt from the whole prohibition. Please confirm.
- Whether "at least 10 years of age" in (b) is measured on the effective date or at the time of the work, e.g. a carrier aged 9 on the effective date who is now 10 or 11.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says 'at least 10 years of age and is engaged as a newspaper carrier on the effective date'. The code measures age on the effective date. A reading that measures age at the time of the work is grammatically possible, but the code's reading is fair.
- Once a minor qualifies under P02, the code exempts them from the whole section, including magazine or circular work. This matches 'This section shall not apply to a minor who...'.
-/

namespace CaliforniaLaw.LAB.S1298

structure Case where
  /-- The minor's age in whole years now, at the time of the work (P01). -/
  ageYears : Nat := 0
  /-- The minor's age in whole years on the effective date of the act adding subdivision (b) (P02). -/
  ageYearsOnEffectiveDate : Nat := 0
  /-- The work is in or in connection with selling or distributing newspapers, magazines, periodicals, or circulars (P01). -/
  newspaperOrPeriodicalOccupation : Bool := false
  /-- The minor was engaged as a newspaper carrier on the effective date of the act adding subdivision (b) (P02). -/
  carrierOnEffectiveDate : Bool := false
  deriving DecidableEq, Repr

-- Helper. "(b) This section shall not apply to a minor who is at least 10 years of age and
-- is engaged as a newspaper carrier on the effective date of the act adding this subdivision."
def exemptCarrier (c : Case) : Bool :=
  decide (10 ≤ c.ageYearsOnEffectiveDate) && c.carrierOnEffectiveDate

/-- True if employing or permitting this minor to work in this occupation is prohibited by this section. Does not cover other age or hour limits in other sections. -/
-- "(a) Notwithstanding Section 1308.1, no minor under 12 years of age shall be employed or
-- permitted to work at any time in or in connection with the occupation of selling or
-- distributing newspapers, magazines, periodicals, or circulars."
def workProhibited (c : Case) : Bool :=
  c.newspaperOrPeriodicalOccupation && decide (c.ageYears < 12) && !exemptCarrier c

#guard workProhibited { ageYears := 11, newspaperOrPeriodicalOccupation := true } == true
#guard workProhibited { ageYears := 12, newspaperOrPeriodicalOccupation := true } == false
#guard workProhibited { ageYears := 0, newspaperOrPeriodicalOccupation := true } == true
#guard workProhibited { ageYears := 11, newspaperOrPeriodicalOccupation := false } == false
#guard workProhibited { ageYears := 11, ageYearsOnEffectiveDate := 10, newspaperOrPeriodicalOccupation := true, carrierOnEffectiveDate := true } == false
#guard workProhibited { ageYears := 11, ageYearsOnEffectiveDate := 9, newspaperOrPeriodicalOccupation := true, carrierOnEffectiveDate := true } == true
#guard workProhibited { ageYears := 11, ageYearsOnEffectiveDate := 10, newspaperOrPeriodicalOccupation := true, carrierOnEffectiveDate := false } == true
#guard workProhibited { ageYears := 10, ageYearsOnEffectiveDate := 10, newspaperOrPeriodicalOccupation := true, carrierOnEffectiveDate := true } == false
#guard workProhibited { ageYears := 11, ageYearsOnEffectiveDate := 11, newspaperOrPeriodicalOccupation := true, carrierOnEffectiveDate := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- age 11 newspaper work (P01): under 12
#guard (workProhibited {ageYears := 11, ageYearsOnEffectiveDate := 11, newspaperOrPeriodicalOccupation := true, carrierOnEffectiveDate := false} == true)

-- age 12 newspaper work (P01): not under 12
#guard (workProhibited {ageYears := 12, ageYearsOnEffectiveDate := 12, newspaperOrPeriodicalOccupation := true, carrierOnEffectiveDate := false} == false)

-- age 13 newspaper work (P01): not under 12
#guard (workProhibited {ageYears := 13, ageYearsOnEffectiveDate := 13, newspaperOrPeriodicalOccupation := true} == false)

-- age 11 other occupation (P01): occupation not covered
#guard (workProhibited {ageYears := 11, ageYearsOnEffectiveDate := 11, newspaperOrPeriodicalOccupation := false} == false)

-- age 5 newspaper work (P01): under 12
#guard (workProhibited {ageYears := 5, ageYearsOnEffectiveDate := 5, newspaperOrPeriodicalOccupation := true} == true)

-- carrier at 10 on effective date, now 11 (P01 P02): at least 10 and carrier on effective date
#guard (workProhibited {ageYears := 11, ageYearsOnEffectiveDate := 10, newspaperOrPeriodicalOccupation := true, carrierOnEffectiveDate := true} == false)

-- carrier at 10, now 10 (P01 P02): exception applies
#guard (workProhibited {ageYears := 10, ageYearsOnEffectiveDate := 10, newspaperOrPeriodicalOccupation := true, carrierOnEffectiveDate := true} == false)

-- age 10 not a carrier (P01 P02): not engaged as carrier
#guard (workProhibited {ageYears := 10, ageYearsOnEffectiveDate := 10, newspaperOrPeriodicalOccupation := true, carrierOnEffectiveDate := false} == true)

-- carrier at 9, now 9 (P01 P02): not at least 10
#guard (workProhibited {ageYears := 9, ageYearsOnEffectiveDate := 9, newspaperOrPeriodicalOccupation := true, carrierOnEffectiveDate := true} == true)

-- carrier at 11 on effective date, now 11 (P01 P02): exception applies
#guard (workProhibited {ageYears := 11, ageYearsOnEffectiveDate := 11, newspaperOrPeriodicalOccupation := true, carrierOnEffectiveDate := true} == false)

-- age 9 not carrier (P01): under 12, no exception
#guard (workProhibited {ageYears := 9, ageYearsOnEffectiveDate := 9, newspaperOrPeriodicalOccupation := true, carrierOnEffectiveDate := false} == true)

-- default case (P01): occupation not covered
#guard (workProhibited {} == false)

-- carrier exception, other occupation (P01 P02): not covered either way
#guard (workProhibited {ageYears := 11, ageYearsOnEffectiveDate := 10, newspaperOrPeriodicalOccupation := false, carrierOnEffectiveDate := true} == false)

end CaliforniaLaw.LAB.S1298
