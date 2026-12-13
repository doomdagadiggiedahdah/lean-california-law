/-!
# Labor Code § 863

Status: **passed**

## The law

Stats. 2016, Ch. 313, Sec. 2 (AB 1066, 2015-16 session). In force from 2017-01-01.

**P01** (a) Notwithstanding Section 860 or 862, the Governor may temporarily suspend scheduled phase in of the overtime requirements set forth in Section 860, or subdivision (a) of Section 862 only if the Governor suspends scheduled minimum wage increases pursuant to clause (i) of subparagraph (A) of, and subparagraph (B) of, paragraph (3) of subdivision (d) of Section 1182.12.

**P02** (b) If the Governor makes a final determination to temporarily suspend scheduled phase in of the overtime requirements set
forth in Section 860 or subdivision (a) of Section 862 for the following year, all implementation dates applicable to Section 860 and subdivision (a) of Section 862 that are suspended subsequent to the September 1 final determination date, consistent with clause (i) of subparagraph (A) of, and subparagraph (B) of, paragraph (3) of subdivision (d) of Section 1182.12, shall be postponed by an additional year, but the full implementation of the overtime requirements set forth in Section 860 or subdivision (a) of Section 862 shall in no event be later than January 1, 2022.

**P03** The Governor’s temporary suspension under this section shall be by proclamation.

**P04** (c) The Governor’s authority to suspend the scheduled overtime requirements under this section shall end upon the phase in of the overtime requirements contained in subdivision (d) of Section
860, the phase in of the overtime requirements contained in subdivision (c) of Section 862, or January 1, 2025, whichever occurs first.
-/

/-!
## Choices made where the text is open

- P04 "whichever occurs first": read as authority ending when EITHER 860(d) or 862(c) is phased in (for both), not separately per section. Please confirm.
- P04 "end upon ... January 1, 2025": read as authority absent on January 1, 2025 itself (year < 2025).
- P02 "by an additional year" with the cap "no later than January 1, 2022": modelled as min(scheduledYear + 1, 2022); a scheduled year already after 2022 would be pulled back to 2022, which may not be intended.
- P02 applies only if the suspension is valid (governorMaySuspend) and the suspension came after the September 1 determination date; the text's wording "suspended subsequent to the September 1 final determination date" is ambiguous on that timing.
- Header has no fact for the Governor's "final determination" itself or the "for the following year" condition; assumed covered by suspendedAfterSept1Determination.
- The section's start (2017-01-01) is not applied as a lower date bound.
- Scheduled years after 2022: whether the January 1, 2022 cap pulls the result back to 2022 even with no valid suspension, or applies only to postponed dates.
- Whether the September 1 final determination date must itself fall before January 1, 2025 or before the phase in, as opposed to the action date.
-/

/-!
## Points a checker marked as unclear or missing

- P02 implementationYearAfterSuspension uses min(scheduledYear+1, 2022), so a scheduledYear above 2022 is pulled back to 2022. The cap says full implementation 'shall in no event be later than January 1, 2022', so this can be defended, though a postponement moving a date earlier is odd.
- P02 the 2022 cap is applied to every implementation date, not only full implementation; this has no effect when intermediate dates fall before full implementation.
- P02 is modelled in whole years; exact dates (e.g. Sept 1 determination) are reduced to a boolean.
-/

namespace CaliforniaLaw.LAB.S863

/-- A calendar date (P04). -/
structure Date where
  /-- Year. -/
  year : Nat := 2017
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a Governor's suspension of overtime phase-in (Labor Code 863). -/
structure Case where
  /-- Date on which the Governor acts (P04). -/
  actionDate : Date := {}
  /-- The Governor also suspends the scheduled minimum wage increases under Section 1182.12(d)(3) (P01). -/
  suspendsMinimumWageIncreases : Bool := false
  /-- The suspension is made by proclamation (P03). -/
  byProclamation : Bool := false
  /-- The overtime requirements of Section 860(d) have been phased in (P04). -/
  phasedIn860d : Bool := false
  /-- The overtime requirements of Section 862(c) have been phased in (P04). -/
  phasedIn862c : Bool := false
  /-- Year in which an overtime implementation date was scheduled before the suspension (P02). -/
  scheduledYear : Nat := 2019
  /-- The implementation date is suspended after the September 1 final determination date (P02). -/
  suspendedAfterSept1Determination : Bool := false
  deriving DecidableEq, Repr

/-- True if the Governor currently has authority to make a valid temporary suspension of the overtime phase-in (P01, P03, P04). Does not cover whether the Governor chooses to. -/
-- P01: "the Governor may temporarily suspend ... only if the Governor suspends scheduled minimum wage increases"
-- P03: "The Governor's temporary suspension under this section shall be by proclamation."
-- P04: "authority ... shall end upon the phase in of ... subdivision (d) of Section 860, the phase in
-- of ... subdivision (c) of Section 862, or January 1, 2025, whichever occurs first."
-- Authority ends ON January 1, 2025, so only dates in 2024 or earlier qualify.
def governorMaySuspend (c : Case) : Bool :=
  c.suspendsMinimumWageIncreases && c.byProclamation
  && !c.phasedIn860d && !c.phasedIn862c && c.actionDate.year < 2025

/-- Implementation year of the scheduled overtime requirement after a valid suspension: scheduled year plus one, but never later than 2022 (P02). If the suspension does not apply, the scheduled year. -/
-- P02: "shall be postponed by an additional year, but the full implementation ... shall in no event
-- be later than January 1, 2022."
def implementationYearAfterSuspension (c : Case) : Nat :=
  if governorMaySuspend c && c.suspendedAfterSept1Determination
  then min (c.scheduledYear + 1) 2022 else c.scheduledYear

#guard governorMaySuspend ({ suspendsMinimumWageIncreases := true, byProclamation := true } : Case) == true
#guard governorMaySuspend ({ byProclamation := true } : Case) == false
#guard governorMaySuspend ({ suspendsMinimumWageIncreases := true } : Case) == false
#guard governorMaySuspend ({ suspendsMinimumWageIncreases := true, byProclamation := true, phasedIn860d := true } : Case) == false
#guard governorMaySuspend ({ suspendsMinimumWageIncreases := true, byProclamation := true, phasedIn862c := true } : Case) == false
#guard governorMaySuspend ({ actionDate := { year := 2024, month := 12, day := 31 }, suspendsMinimumWageIncreases := true, byProclamation := true } : Case) == true
#guard governorMaySuspend ({ actionDate := { year := 2025, month := 1, day := 1 }, suspendsMinimumWageIncreases := true, byProclamation := true } : Case) == false
#guard implementationYearAfterSuspension ({ scheduledYear := 2020, suspendsMinimumWageIncreases := true, byProclamation := true, suspendedAfterSept1Determination := true } : Case) == 2021
#guard implementationYearAfterSuspension ({ scheduledYear := 2021, suspendsMinimumWageIncreases := true, byProclamation := true, suspendedAfterSept1Determination := true } : Case) == 2022
#guard implementationYearAfterSuspension ({ scheduledYear := 2022, suspendsMinimumWageIncreases := true, byProclamation := true, suspendedAfterSept1Determination := true } : Case) == 2022
#guard implementationYearAfterSuspension ({ scheduledYear := 2020, suspendsMinimumWageIncreases := true, byProclamation := true } : Case) == 2020
#guard implementationYearAfterSuspension ({ scheduledYear := 2020, suspendedAfterSept1Determination := true } : Case) == 2020

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- valid suspension with minimum wage suspension and proclamation (P01 P03 P04): both conditions met, nothing phased in, before 2025
#guard (governorMaySuspend {suspendsMinimumWageIncreases := true, byProclamation := true} == true)

-- no minimum wage suspension (P01): may suspend only if the Governor suspends minimum wage increases
#guard (governorMaySuspend {suspendsMinimumWageIncreases := false, byProclamation := true} == false)

-- not by proclamation (P03): suspension shall be by proclamation
#guard (governorMaySuspend {suspendsMinimumWageIncreases := true, byProclamation := false} == false)

-- neither condition (P01 P03): no minimum wage suspension and no proclamation
#guard (governorMaySuspend {} == false)

-- 860(d) phased in (P04): authority ends on phase in of 860(d)
#guard (governorMaySuspend {suspendsMinimumWageIncreases := true, byProclamation := true, phasedIn860d := true} == false)

-- 862(c) phased in (P04): authority ends on phase in of 862(c)
#guard (governorMaySuspend {suspendsMinimumWageIncreases := true, byProclamation := true, phasedIn862c := true} == false)

-- December 31 2024 (P04): day before authority ends
#guard (governorMaySuspend {actionDate := {year := 2024, month := 12, day := 31}, suspendsMinimumWageIncreases := true, byProclamation := true} == true)

-- January 1 2025 (P04): authority ends upon January 1, 2025
#guard (governorMaySuspend {actionDate := {year := 2025, month := 1, day := 1}, suspendsMinimumWageIncreases := true, byProclamation := true} == false)

-- January 2 2025 (P04): after authority ended
#guard (governorMaySuspend {actionDate := {year := 2025, month := 1, day := 2}, suspendsMinimumWageIncreases := true, byProclamation := true} == false)

-- postpone 2019 to 2020 (P02): postponed by an additional year
#guard (implementationYearAfterSuspension {suspendsMinimumWageIncreases := true, byProclamation := true, suspendedAfterSept1Determination := true, scheduledYear := 2019} == 2020)

-- postpone 2020 to 2021 (P02): 2021 is not later than 2022
#guard (implementationYearAfterSuspension {suspendsMinimumWageIncreases := true, byProclamation := true, suspendedAfterSept1Determination := true, scheduledYear := 2020} == 2021)

-- postpone 2021 to 2022 (P02): exactly at the 2022 limit
#guard (implementationYearAfterSuspension {suspendsMinimumWageIncreases := true, byProclamation := true, suspendedAfterSept1Determination := true, scheduledYear := 2021} == 2022)

-- 2022 capped at 2022 (P02): in no event later than January 1, 2022
#guard (implementationYearAfterSuspension {suspendsMinimumWageIncreases := true, byProclamation := true, suspendedAfterSept1Determination := true, scheduledYear := 2022} == 2022)

-- invalid suspension: no minimum wage suspension (P01 P02): no valid suspension so no postponement
#guard (implementationYearAfterSuspension {suspendsMinimumWageIncreases := false, byProclamation := true, suspendedAfterSept1Determination := true, scheduledYear := 2019} == 2019)

-- invalid suspension: no proclamation (P02 P03): no valid suspension so no postponement
#guard (implementationYearAfterSuspension {suspendsMinimumWageIncreases := true, byProclamation := false, suspendedAfterSept1Determination := true, scheduledYear := 2020} == 2020)

-- date not suspended (P02): only dates suspended after the September 1 determination are postponed
#guard (implementationYearAfterSuspension {suspendsMinimumWageIncreases := true, byProclamation := true, suspendedAfterSept1Determination := false, scheduledYear := 2019} == 2019)

-- authority ended, no postponement (P02 P04): suspension invalid after 860(d) phase in
#guard (implementationYearAfterSuspension {suspendsMinimumWageIncreases := true, byProclamation := true, phasedIn860d := true, suspendedAfterSept1Determination := true, scheduledYear := 2020} == 2020)

end CaliforniaLaw.LAB.S863
