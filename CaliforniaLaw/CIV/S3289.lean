/-!
# Civil Code § 3289

Status: **passed**

## The law

Stats. 1986, Ch. 176, Sec. 1. In force from 1986-06-23.

**P01** (a) Any legal rate of interest stipulated by a contract remains chargeable after a breach thereof, as before, until the contract is superseded by a verdict or other new obligation.

**P02** (b) If a contract entered into after January 1, 1986, does not stipulate a legal rate of interest, the obligation shall bear interest at a rate of 10 percent per annum after a breach.

**P03** For the purposes of this subdivision, the term contract shall not include a note secured by a deed of trust on real
property.
-/

/-!
## Choices made where the text is open

- "entered into after January 1, 1986" is read as strictly after, so a contract dated 1986-01-01 gets no 10 percent default. Confirm.
- The deed-of-trust note exclusion says "for the purposes of this subdivision", read as subdivision (b) only; a stipulated rate on such a note still continues under (a). Confirm.
- Whether a stipulated rate is a "legal" rate is not decided here; any stipulated rate in the input is treated as legal.
- A stipulated rate of 0 is treated as a stipulated rate (no 10 percent default). Confirm.
- Contract with a stipulated rate that has not been breached: whether the function should return the stipulated rate or none.
-/

/-!
## Points a checker marked as unclear or missing

- There is no input for the contract being superseded by a verdict or new obligation (P01). After that event the stipulated rate should stop being chargeable under (a), but the model still returns it.
- A contract that stipulates an illegal rate cannot be expressed. The input is defined as a legal rate, so whether (b)'s 10% would then apply cannot be tested.
-/

namespace CaliforniaLaw.CIV.S3289

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 1986
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about interest on a breached contract (CIV 3289). -/
structure Case where
  /-- True if the contract has been breached (P01, P02). -/
  breached : Bool := true
  /-- Date the contract was entered into (P02: after January 1, 1986). -/
  contractDate : Date := {}
  /-- Legal rate of interest stipulated by the contract, in hundredths of a percent per annum (10 percent = 1000); none if it stipulates no legal rate (P01, P02). -/
  stipulatedRateBasisPoints : Option Nat := none
  /-- True if the contract is a note secured by a deed of trust on real property (P03). -/
  isNoteSecuredByDeedOfTrust : Bool := false
  deriving DecidableEq, Repr

/-- Sortable key for a date. -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

-- P02: "entered into after January 1, 1986" is read as strictly after that day.
def afterJan1of1986 (d : Date) : Bool := Nat.blt 19860101 (dateKey d)

/-- Annual interest rate in hundredths of a percent chargeable after breach until superseded by a verdict or new obligation; none if this section gives no rate. Does not cover the amount of interest or rates before breach. -/
-- (a) "Any legal rate of interest stipulated by a contract remains chargeable after a breach
-- thereof, as before, until the contract is superseded by a verdict or other new obligation."
-- (b) "If a contract entered into after January 1, 1986, does not stipulate a legal rate of
-- interest, the obligation shall bear interest at a rate of 10 percent per annum after a breach.
-- For the purposes of this subdivision, the term contract shall not include a note secured by a
-- deed of trust on real property."
-- The deed-of-trust carve-out is limited to (b): a stipulated rate under (a) still applies to such a note.
def postBreachRateBasisPoints (c : Case) : Option Nat :=
  if c.breached then
    match c.stipulatedRateBasisPoints with
    | some r => some r
    | none =>
      if afterJan1of1986 c.contractDate && !c.isNoteSecuredByDeedOfTrust then some 1000 else none
  else none

#guard postBreachRateBasisPoints { stipulatedRateBasisPoints := some 700 } == some 700
#guard postBreachRateBasisPoints { contractDate := { year := 1986, month := 1, day := 2 } } == some 1000
#guard postBreachRateBasisPoints { contractDate := { year := 1986, month := 1, day := 1 } } == none
#guard postBreachRateBasisPoints { contractDate := { year := 1985, month := 12, day := 31 } } == none
#guard postBreachRateBasisPoints { contractDate := { year := 2020, month := 5, day := 5 }, isNoteSecuredByDeedOfTrust := true } == none
#guard postBreachRateBasisPoints { contractDate := { year := 2020, month := 5, day := 5 } } == some 1000
#guard postBreachRateBasisPoints { breached := false, contractDate := { year := 2020, month := 5, day := 5 } } == none
#guard postBreachRateBasisPoints { breached := false, stipulatedRateBasisPoints := some 700 } == none
#guard postBreachRateBasisPoints { stipulatedRateBasisPoints := some 700, isNoteSecuredByDeedOfTrust := true } == some 700
#guard postBreachRateBasisPoints { stipulatedRateBasisPoints := some 0, contractDate := { year := 2020, month := 5, day := 5 } } == some 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- stipulated rate continues (P01): stipulated legal rate remains chargeable after breach
#guard (postBreachRateBasisPoints {contractDate := {year := 1990, month := 5, day := 1}, stipulatedRateBasisPoints := some 750} == (some 750 : Option Nat))

-- stipulated rate, old contract (P01): (a) has no date limit
#guard (postBreachRateBasisPoints {contractDate := {year := 1980, month := 1, day := 1}, stipulatedRateBasisPoints := some 1500} == (some 1500 : Option Nat))

-- stipulated rate, deed of trust note (P01 P03): deed of trust exclusion is only for subdivision (b)
#guard (postBreachRateBasisPoints {contractDate := {year := 1990, month := 5, day := 1}, stipulatedRateBasisPoints := some 800, isNoteSecuredByDeedOfTrust := true} == (some 800 : Option Nat))

-- no rate, Jan 2 1986 (P02): entered after Jan 1 1986: 10 percent
#guard (postBreachRateBasisPoints {contractDate := {year := 1986, month := 1, day := 2}} == (some 1000 : Option Nat))

-- no rate, Jan 1 1986 (P02): not after January 1, 1986
#guard (postBreachRateBasisPoints {contractDate := {year := 1986, month := 1, day := 1}} == (none : Option Nat))

-- no rate, Dec 31 1985 (P02): before the date
#guard (postBreachRateBasisPoints {contractDate := {year := 1985, month := 12, day := 31}} == (none : Option Nat))

-- no rate, Feb 1 1986 (P02): after Jan 1 1986
#guard (postBreachRateBasisPoints {contractDate := {year := 1986, month := 2, day := 1}} == (some 1000 : Option Nat))

-- no rate, 1990 (P02): after Jan 1 1986
#guard (postBreachRateBasisPoints {contractDate := {year := 1990, month := 1, day := 1}} == (some 1000 : Option Nat))

-- no rate, deed of trust note (P02 P03): such a note is not a contract for (b)
#guard (postBreachRateBasisPoints {contractDate := {year := 1990, month := 1, day := 1}, isNoteSecuredByDeedOfTrust := true} == (none : Option Nat))

-- no rate, deed of trust, 1985 (P02 P03): excluded and too early
#guard (postBreachRateBasisPoints {contractDate := {year := 1985, month := 6, day := 1}, isNoteSecuredByDeedOfTrust := true} == (none : Option Nat))

-- no rate, not breached (P02): 10 percent applies only after a breach
#guard (postBreachRateBasisPoints {breached := false, contractDate := {year := 1990, month := 1, day := 1}} == (none : Option Nat))

-- no rate, 2020 (P02): after Jan 1 1986
#guard (postBreachRateBasisPoints {contractDate := {year := 2020, month := 7, day := 15}} == (some 1000 : Option Nat))

end CaliforniaLaw.CIV.S3289
