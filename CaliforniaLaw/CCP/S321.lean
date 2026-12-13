/-!
# Code of Civil Procedure § 321

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** In every action for the recovery of real property, or the possession thereof, the person establishing a legal title to the property is presumed to have been possessed thereof within the time required by law, and the occupation of the property by any other person is deemed to have been under and in subordination to the legal title, unless it appear that the property has been held and possessed adversely to such legal title, for five years before the commencement of the action.
-/

/-!
## Choices made where the text is open

- "Held and possessed adversely ... for five years" could mean at least five years or more than five years. I read it as at least five years, so exactly five years defeats the presumption.
- The "unless it appear" wording does not say who must show adverse possession or how strongly. The header gives a yes/no fact. Burden of proof is not modelled.
- Counting five years from a 29 February start date is not settled. I compared year, month and day in order. A start of 29 February 2020 is therefore reached on 1 March 2025, not on 28 February 2025.
- "Adversely to such legal title" is a legal conclusion. It is taken from the header's adverseHoldingStart field as given.
- The text gives no exact in-force day. The rule does not depend on it.
- Adverse holding starting on February 29 with commencement in a non-leap year: when exactly five years is reached is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- dates are counted by calendar year with exactly five years counting. Where adverse holding started on Feb 29, the anniversary falls on a 'Feb 29' that does not exist in a non-leap year, and the code treats it as later than Feb 28. That is a fair convention.
- adverseHoldingStart assumes the adverse holding lasted until the action commenced. A five-year adverse holding that ended before commencement cannot be entered, and the words ('held and possessed adversely ... for five years before the commencement') could defeat the presumption in that case.
-/

namespace CaliforniaLaw.CCP.S321

/-- A calendar date (P01). -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- One action concerning real property. -/
structure Case where
  /-- True if the action is for recovery of real property or its possession (P01). -/
  isRecoveryOfRealProperty : Bool := false
  /-- True if the person is establishing a legal title to the property (P01). -/
  establishesLegalTitle : Bool := false
  /-- Date the action was commenced (P01). -/
  commencement : Date := {}
  /-- Date from which the property was held and possessed adversely to the legal title, if it was (P01). None if never held adversely. Assume the adverse holding continued up to commencement. -/
  adverseHoldingStart : Option Date := none
  deriving DecidableEq, Repr

/-- a is on or before b (helper). -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year)
    || (a.year == b.year
        && (decide (a.month < b.month)
            || (a.month == b.month && decide (a.day ≤ b.day))))

/-- Helper: the property was held adversely for five years before commencement. The start date plus
five years must be on or before the commencement date (exactly five years counts). -/
def heldAdverselyFiveYears (c : Case) : Bool :=
  match c.adverseHoldingStart with
  | none => false
  | some d => dateLe { d with year := d.year + 5 } c.commencement

/-- Whether the presumptions apply: the titleholder is presumed possessed within the time required by law, and others' occupation is deemed subordinate to the legal title. False if not such an action, no legal title established, or the property was held adversely for five years before commencement (P01). Does not decide who ultimately wins. -/
/- P01: "In every action for the recovery of real property, or the possession thereof, the person
   establishing a legal title to the property is presumed to have been possessed thereof within the
   time required by law, and the occupation of the property by any other person is deemed to have
   been under and in subordination to the legal title, unless it appear that the property has been
   held and possessed adversely to such legal title, for five years before the commencement of the
   action."
   The "unless" attaches to both presumptions. -/
def presumptionApplies (c : Case) : Bool :=
  c.isRecoveryOfRealProperty && c.establishesLegalTitle && !heldAdverselyFiveYears c

#guard presumptionApplies ({ isRecoveryOfRealProperty := true, establishesLegalTitle := true } : Case) = true
#guard presumptionApplies ({ establishesLegalTitle := true } : Case) = false
#guard presumptionApplies ({ isRecoveryOfRealProperty := true } : Case) = false
-- exactly five years: adverse for five years, presumption does not apply
#guard presumptionApplies ({ isRecoveryOfRealProperty := true, establishesLegalTitle := true, commencement := { year := 2025, month := 6, day := 1 }, adverseHoldingStart := some { year := 2020, month := 6, day := 1 } } : Case) = false
-- one day short of five years
#guard presumptionApplies ({ isRecoveryOfRealProperty := true, establishesLegalTitle := true, commencement := { year := 2025, month := 5, day := 31 }, adverseHoldingStart := some { year := 2020, month := 6, day := 1 } } : Case) = true
-- one day over five years
#guard presumptionApplies ({ isRecoveryOfRealProperty := true, establishesLegalTitle := true, commencement := { year := 2025, month := 6, day := 2 }, adverseHoldingStart := some { year := 2020, month := 6, day := 1 } } : Case) = false
-- well over five years
#guard presumptionApplies ({ isRecoveryOfRealProperty := true, establishesLegalTitle := true, commencement := { year := 2025, month := 1, day := 1 }, adverseHoldingStart := some { year := 1990, month := 1, day := 1 } } : Case) = false
-- four years
#guard presumptionApplies ({ isRecoveryOfRealProperty := true, establishesLegalTitle := true, commencement := { year := 2025, month := 1, day := 1 }, adverseHoldingStart := some { year := 2021, month := 1, day := 1 } } : Case) = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- never held adversely (P01): titleholder presumed possessed
#guard (presumptionApplies {isRecoveryOfRealProperty := true, establishesLegalTitle := true, commencement := {year := 2020, month := 3, day := 10}} == true)

-- adverse exactly five years (P01): held adversely for five years before commencement
#guard (presumptionApplies {isRecoveryOfRealProperty := true, establishesLegalTitle := true, commencement := {year := 2020, month := 3, day := 10}, adverseHoldingStart := some {year := 2015, month := 3, day := 10}} == false)

-- adverse one day short of five years (P01): less than five years adverse
#guard (presumptionApplies {isRecoveryOfRealProperty := true, establishesLegalTitle := true, commencement := {year := 2020, month := 3, day := 10}, adverseHoldingStart := some {year := 2015, month := 3, day := 11}} == true)

-- adverse five years and a day (P01): more than five years adverse
#guard (presumptionApplies {isRecoveryOfRealProperty := true, establishesLegalTitle := true, commencement := {year := 2020, month := 3, day := 10}, adverseHoldingStart := some {year := 2015, month := 3, day := 9}} == false)

-- adverse ten years (P01): well over five years
#guard (presumptionApplies {isRecoveryOfRealProperty := true, establishesLegalTitle := true, commencement := {year := 2020, month := 3, day := 10}, adverseHoldingStart := some {year := 2010, month := 1, day := 1}} == false)

-- adverse about one year (P01): short adverse holding does not defeat presumption
#guard (presumptionApplies {isRecoveryOfRealProperty := true, establishesLegalTitle := true, commencement := {year := 2020, month := 3, day := 10}, adverseHoldingStart := some {year := 2019, month := 1, day := 1}} == true)

-- adverse exactly four years (P01): four years is under five
#guard (presumptionApplies {isRecoveryOfRealProperty := true, establishesLegalTitle := true, commencement := {year := 2020, month := 3, day := 10}, adverseHoldingStart := some {year := 2016, month := 3, day := 10}} == true)

-- adverse four years eleven months (P01): under five years
#guard (presumptionApplies {isRecoveryOfRealProperty := true, establishesLegalTitle := true, commencement := {year := 2020, month := 3, day := 10}, adverseHoldingStart := some {year := 2015, month := 4, day := 10}} == true)

-- adverse five years one month (P01): over five years
#guard (presumptionApplies {isRecoveryOfRealProperty := true, establishesLegalTitle := true, commencement := {year := 2020, month := 3, day := 10}, adverseHoldingStart := some {year := 2015, month := 2, day := 10}} == false)

-- not a recovery action (P01): only in actions for recovery of real property
#guard (presumptionApplies {isRecoveryOfRealProperty := false, establishesLegalTitle := true, commencement := {year := 2020, month := 3, day := 10}} == false)

-- no legal title established (P01): presumption is for the person establishing legal title
#guard (presumptionApplies {isRecoveryOfRealProperty := true, establishesLegalTitle := false, commencement := {year := 2020, month := 3, day := 10}} == false)

-- not recovery and long adverse (P01): both conditions fail
#guard (presumptionApplies {isRecoveryOfRealProperty := false, establishesLegalTitle := true, commencement := {year := 2020, month := 3, day := 10}, adverseHoldingStart := some {year := 2001, month := 1, day := 1}} == false)

end CaliforniaLaw.CCP.S321
