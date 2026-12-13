/-!
# Labor Code § 1149.3

Status: **passed**

## The law

Stats. 2023, Ch. 7, Sec. 3 (AB 113, 2023-24 session). In force from 2023-05-15.

**P01** (a) In cases that the board is required to determine the specific amount of a monetary remedy before issuing a final board order pursuant to Section 1160.3, the determination shall be completed within one year of any board order finding unfair labor practice liability and directing the payment of a monetary remedy.

**P02** (b) In cases that a determination is made concerning the amount of a monetary remedy that is continuing to accrue as described in Section 1160.3, and the board is required to determine any additional portion of the monetary remedy that has accrued after a final decision on employer liability, the board shall process to final board order a decision concerning the additional amount or amounts owed within one year of a final decision on employer liability, unless the board certifies to the parties that there is good cause for exceeding this time limit and provides a reasoned explanation for the assertion of good cause.

**P03** For purposes of this subdivision, “final decision on employer liability” means the date when a board order determining the specific amount of a monetary remedy owed by a respondent found to have engaged in an unfair labor practice becomes final because no appeal was sought or the date when a reviewing court dismisses an employer’s appeal or otherwise affirms the board’s order.

**P04** (c) If an employer’s liability and compliance proceedings are consolidated, the board shall act reasonably and without delay in reaching a final decision concerning the liability and amounts owed to workers, and shall explain to the parties any good cause for delay.
-/

/-!
## Choices made where the text is open

- "Within one year": I return the same month and day one year later as the last date. Whether the last day is that anniversary or the day before is for a person to decide.
- A 29 February trigger gives 28 February of the next year; the text does not say (1 March is the other choice).
- Good cause under (b) is read as removing the fixed date altogether (as the header says); the text does not say whether a later deadline then applies.
- Subd. (a) has no good-cause exception; a good-cause certification on a specificAmount case is ignored.
- Subd. (c) "reasonably and without delay" sets no date and is not modelled; whether a delay is reasonable is for a court.
- Subd. (b) defines the trigger date of the "final decision on employer liability"; I rely on the caller to supply it in triggerDate and do not check the appeal facts.
- Trigger date of February 29: whether the one-year deadline falls on February 28 or March 1 of the next year.
-/

/-!
## Points a checker marked as unclear or missing

- One year after 29 February is taken as 28 February; 1 March is also arguable, and the section's text does not say which.
- P02's exception needs both a good-cause certification and a reasoned explanation; one Bool covers both, so certification without explanation cannot be expressed.
- P01 says 'any board order' finding liability; with several such orders, which one starts the clock cannot be expressed (a single triggerDate).
-/

namespace CaliforniaLaw.LAB.S1149_3

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2023
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Which kind of monetary-remedy determination is at issue (P01-P04). -/
inductive Kind where
  /-- Board must determine the specific amount before issuing a final order; clock runs from a board order finding unfair labor practice liability and directing a monetary remedy (P01, subd. (a)). -/
  | specificAmount
  /-- Additional portion of a continuing-to-accrue remedy accrued after final decision on employer liability; clock runs from that final decision (P02-P03, subd. (b)). -/
  | additionalAccrued
  /-- Employer's liability and compliance proceedings are consolidated (P04, subd. (c)). -/
  | consolidated
  deriving DecidableEq, Repr

/-- Facts about one proceeding. -/
structure Case where
  /-- Kind of determination (P01-P04). -/
  kind : Kind := .specificAmount
  /-- Date of the triggering event: the board order finding liability (subd. (a)), or the final decision on employer liability, meaning the date the order becomes final because no appeal was sought or the date a reviewing court dismisses the appeal or affirms (subd. (b)) (P01, P03). -/
  triggerDate : Date := {}
  /-- True if the board certified to the parties good cause for exceeding the time limit and gave a reasoned explanation (P02). Only matters for subd. (b). -/
  goodCauseCertified : Bool := false
  deriving DecidableEq, Repr

-- Helper: one year after a date. A 29 February start gives 28 February of the next year
-- (the next year is never a leap year); this reading is listed in the open points above.
def oneYearAfter (d : Date) : Date :=
  if d.month == 2 && d.day == 29 then { year := d.year + 1, month := 2, day := 28 }
  else { year := d.year + 1, month := d.month, day := d.day }

/-- The last date by which the board must complete the determination (subd. (a)) or process to final board order (subd. (b)): one year after the trigger date. None when no fixed date applies: consolidated proceedings (only "reasonably and without delay"), or when good cause for exceeding the limit was certified under (b). Does not cover whether delay was reasonable. -/
-- (a) "the determination shall be completed within one year of any board order finding unfair
--     labor practice liability and directing the payment of a monetary remedy."
-- (b) "the board shall process to final board order ... within one year of a final decision on
--     employer liability, unless the board certifies to the parties that there is good cause ..."
-- (c) "the board shall act reasonably and without delay" -> no fixed date.
def deadline (c : Case) : Option Date :=
  match c.kind with
  | Kind.specificAmount => some (oneYearAfter c.triggerDate)
  | Kind.additionalAccrued =>
      if c.goodCauseCertified then none else some (oneYearAfter c.triggerDate)
  | Kind.consolidated => none

#guard deadline {} == some { year := 2024, month := 1, day := 1 }
#guard deadline { triggerDate := { year := 2023, month := 5, day := 15 } } == some { year := 2024, month := 5, day := 15 }
#guard deadline { triggerDate := { year := 2023, month := 12, day := 31 } } == some { year := 2024, month := 12, day := 31 }
#guard deadline { triggerDate := { year := 2024, month := 2, day := 29 } } == some { year := 2025, month := 2, day := 28 }
#guard deadline { triggerDate := { year := 2024, month := 2, day := 28 } } == some { year := 2025, month := 2, day := 28 }
#guard deadline { kind := Kind.specificAmount, goodCauseCertified := true } == some { year := 2024, month := 1, day := 1 }
#guard deadline { kind := Kind.additionalAccrued, triggerDate := { year := 2024, month := 3, day := 1 } } == some { year := 2025, month := 3, day := 1 }
#guard deadline { kind := Kind.additionalAccrued, goodCauseCertified := true } == none
#guard deadline { kind := Kind.consolidated } == none
#guard deadline { kind := Kind.consolidated, goodCauseCertified := true } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- specific amount, 2023-05-15 (P01): one year after the liability order
#guard (deadline {kind := Kind.specificAmount, triggerDate := ⟨2023, 5, 15⟩} == (some ⟨2024, 5, 15⟩ : Option Date))

-- specific amount, Dec 31 (P01): one year later
#guard (deadline {kind := Kind.specificAmount, triggerDate := ⟨2023, 12, 31⟩} == (some ⟨2024, 12, 31⟩ : Option Date))

-- specific amount, Jan 1 (P01): one year later
#guard (deadline {kind := Kind.specificAmount, triggerDate := ⟨2025, 1, 1⟩} == (some ⟨2026, 1, 1⟩ : Option Date))

-- specific amount, Mar 1 of leap year (P01): one year later
#guard (deadline {kind := Kind.specificAmount, triggerDate := ⟨2024, 3, 1⟩} == (some ⟨2025, 3, 1⟩ : Option Date))

-- specific amount, good cause certified does not matter (P01 P02): good cause exception is only in (b)
#guard (deadline {kind := Kind.specificAmount, triggerDate := ⟨2023, 7, 4⟩, goodCauseCertified := true} == (some ⟨2024, 7, 4⟩ : Option Date))

-- additional accrued, no good cause (P02 P03): one year from final decision on employer liability
#guard (deadline {kind := Kind.additionalAccrued, triggerDate := ⟨2023, 6, 1⟩, goodCauseCertified := false} == (some ⟨2024, 6, 1⟩ : Option Date))

-- additional accrued, Feb 28 (P02): one year later
#guard (deadline {kind := Kind.additionalAccrued, triggerDate := ⟨2024, 2, 28⟩} == (some ⟨2025, 2, 28⟩ : Option Date))

-- additional accrued, Nov 30 (P02): one year later
#guard (deadline {kind := Kind.additionalAccrued, triggerDate := ⟨2023, 11, 30⟩} == (some ⟨2024, 11, 30⟩ : Option Date))

-- additional accrued, good cause certified (P02): good cause exception lifts the limit
#guard (deadline {kind := Kind.additionalAccrued, triggerDate := ⟨2023, 6, 1⟩, goodCauseCertified := true} == (none : Option Date))

-- consolidated (P04): only reasonably and without delay
#guard (deadline {kind := Kind.consolidated, triggerDate := ⟨2023, 6, 1⟩} == (none : Option Date))

-- consolidated with good cause (P04): no fixed date
#guard (deadline {kind := Kind.consolidated, triggerDate := ⟨2023, 6, 1⟩, goodCauseCertified := true} == (none : Option Date))

-- specific amount has a date (P01): fixed one-year limit
#guard (deadline {kind := Kind.specificAmount, triggerDate := ⟨2023, 9, 10⟩} != (none : Option Date))

end CaliforniaLaw.LAB.S1149_3
