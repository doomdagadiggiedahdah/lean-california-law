/-!
# Labor Code § 1309.6

Status: **passed**

## The law

Stats. 1995, Ch. 887, Sec. 10 (SB 443, 1995-96 session). In force from 1996-01-01.

**P01** (a) Any person who violates any provision of Section 1309.5 shall be liable for a civil penalty not to exceed seven thousand five hundred dollars ($7,500) for each violation, which shall be assessed and recovered in a civil action brought in the name of the people of the State of California by the Attorney General or by any district attorney, county counsel, or city attorney in any court of competent jurisdiction.

**P02** (b) If the action is brought by the Attorney General, one-half of the penalty collected shall be paid to the treasurer of the county in which the judgment was entered, and one-half to the State Treasurer.

**P03** If brought by a district attorney or county counsel, the entire amount of penalty collected shall be paid to the treasurer of the county in which the judgment was entered.

**P04** If brought by a city attorney or city prosecutor, one-half of the penalty shall be paid to the treasurer of the county and one-half to the city.
-/

/-!
## Choices made where the text is open

- P01 sets a ceiling only; the amount a court assesses is not modelled. Confirm that is intended.
- P04 says "city attorney or city prosecutor"; the header has one plaintiff kind for both and I treated them the same. Confirm.
- When the collected amount is odd, one cent is left unassigned (rounding down per header). Who gets the odd cent is not stated in the law.
- P04 says "the county" without saying which county (P02 and P03 say where judgment was entered). I assumed the same county.
-/

/-!
## Points a checker marked as unclear or missing

- P02/P04 split odd-cent amounts by flooring each half, so for 1001 cents collected by the AG or a city attorney, only 1000 cents are distributed. The section does not say how to round.
- P01 lists city attorney but not city prosecutor as an authorized plaintiff, while P04 distributes for both. The code merges them into one constructor, which matches P04's split.
- The model has no plaintiff type outside the P01 list, so it cannot tell whether an action by someone else is authorized. It only computes the split.
-/

namespace CaliforniaLaw.LAB.S1309_6

/-- Who brought the civil action (P01-P04). -/
inductive Plaintiff where
  /-- Attorney General (P02). -/
  | attorneyGeneral
  /-- A district attorney (P03). -/
  | districtAttorney
  /-- County counsel (P03). -/
  | countyCounsel
  /-- A city attorney or city prosecutor (P04). -/
  | cityAttorney
  deriving DecidableEq, Repr

/-- Facts of one civil action under this section. -/
structure Case where
  /-- Number of separate violations of Section 1309.5 found (P01). -/
  violations : Nat := 0
  /-- Who brought the action in the name of the people (P01-P04). -/
  plaintiff : Plaintiff := Plaintiff.attorneyGeneral
  /-- Total civil penalty actually collected, in cents (P02-P04). -/
  collectedCents : Nat := 0
  deriving DecidableEq, Repr

/-- Maximum total civil penalty in cents the section allows for the violations (P01: $7,500 each). Does NOT say what a court actually assesses. -/
/- P01: "liable for a civil penalty not to exceed seven thousand five hundred dollars ($7,500) for each violation"
   $7,500 = 750000 cents, times number of violations. -/
def maxPenaltyCents (c : Case) : Nat := c.violations * 750000

/-- Cents of the collected penalty paid to the State Treasurer (P02: half if the Attorney General sued, otherwise zero). Rounds down. -/
/- P02: "If the action is brought by the Attorney General, one-half of the penalty collected shall be paid
   to the treasurer of the county in which the judgment was entered, and one-half to the State Treasurer."
   P03 and P04 give the State Treasurer nothing. -/
def stateShareCents (c : Case) : Nat :=
  match c.plaintiff with
  | Plaintiff.attorneyGeneral => c.collectedCents / 2
  | _ => 0

/-- Cents of the collected penalty paid to the county treasurer of the county where judgment was entered (P02-P04). Rounds down for halves; the odd cent is not covered. -/
/- P02: AG: one-half to the county treasurer.
   P03: "If brought by a district attorney or county counsel, the entire amount of penalty collected shall be
   paid to the treasurer of the county in which the judgment was entered."
   P04: "If brought by a city attorney or city prosecutor, one-half of the penalty shall be paid to the
   treasurer of the county and one-half to the city." -/
def countyShareCents (c : Case) : Nat :=
  match c.plaintiff with
  | Plaintiff.attorneyGeneral => c.collectedCents / 2
  | Plaintiff.districtAttorney => c.collectedCents
  | Plaintiff.countyCounsel => c.collectedCents
  | Plaintiff.cityAttorney => c.collectedCents / 2

/-- Cents of the collected penalty paid to the city (P04: half if city attorney or prosecutor sued, otherwise zero). Rounds down. -/
/- P04: "one-half of the penalty shall be paid to the treasurer of the county and one-half to the city." -/
def cityShareCents (c : Case) : Nat :=
  match c.plaintiff with
  | Plaintiff.cityAttorney => c.collectedCents / 2
  | _ => 0

#guard maxPenaltyCents {} = 0
#guard maxPenaltyCents { violations := 1 } = 750000
#guard maxPenaltyCents { violations := 3 } = 2250000
#guard stateShareCents { collectedCents := 1000 } = 500
#guard countyShareCents { collectedCents := 1000 } = 500
#guard stateShareCents { plaintiff := Plaintiff.districtAttorney, collectedCents := 1000 } = 0
#guard countyShareCents { plaintiff := Plaintiff.districtAttorney, collectedCents := 1000 } = 1000
#guard countyShareCents { plaintiff := Plaintiff.countyCounsel, collectedCents := 1001 } = 1001
#guard cityShareCents { plaintiff := Plaintiff.cityAttorney, collectedCents := 1000 } = 500
#guard countyShareCents { plaintiff := Plaintiff.cityAttorney, collectedCents := 1000 } = 500
#guard cityShareCents { plaintiff := Plaintiff.cityAttorney, collectedCents := 1001 } = 500
#guard cityShareCents { collectedCents := 1000 } = 0
#guard stateShareCents { plaintiff := Plaintiff.cityAttorney, collectedCents := 1000 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- zero violations max (P01): 7,500 per violation times zero
#guard (maxPenaltyCents {violations := 0} == 0)

-- one violation max (P01): $7,500 for each violation
#guard (maxPenaltyCents {violations := 1} == 750000)

-- two violations max (P01): 2 x $7,500 = $15,000
#guard (maxPenaltyCents {violations := 2} == 1500000)

-- three violations max by city attorney (P01): 3 x $7,500 = $22,500 regardless of who sues
#guard (maxPenaltyCents {violations := 3, plaintiff := Plaintiff.cityAttorney} == 2250000)

-- AG state share (P02): half to State Treasurer
#guard (stateShareCents {violations := 2, plaintiff := Plaintiff.attorneyGeneral, collectedCents := 1000000} == 500000)

-- AG county share (P02): half to county treasurer
#guard (countyShareCents {violations := 2, plaintiff := Plaintiff.attorneyGeneral, collectedCents := 1000000} == 500000)

-- AG city share zero (P02): AG action: nothing to a city
#guard (cityShareCents {violations := 2, plaintiff := Plaintiff.attorneyGeneral, collectedCents := 1000000} == 0)

-- AG odd cent state (P02): half of 1001 rounded down
#guard (stateShareCents {violations := 1, plaintiff := Plaintiff.attorneyGeneral, collectedCents := 1001} == 500)

-- AG odd cent county (P02): half of 1001 rounded down
#guard (countyShareCents {violations := 1, plaintiff := Plaintiff.attorneyGeneral, collectedCents := 1001} == 500)

-- DA county gets all (P03): entire amount to county treasurer
#guard (countyShareCents {violations := 1, plaintiff := Plaintiff.districtAttorney, collectedCents := 750000} == 750000)

-- DA state share zero (P03): entire amount to county
#guard (stateShareCents {violations := 1, plaintiff := Plaintiff.districtAttorney, collectedCents := 750000} == 0)

-- DA city share zero (P03): entire amount to county
#guard (cityShareCents {violations := 1, plaintiff := Plaintiff.districtAttorney, collectedCents := 750000} == 0)

-- county counsel odd amount all to county (P03): entire amount, no halving
#guard (countyShareCents {violations := 1, plaintiff := Plaintiff.countyCounsel, collectedCents := 1001} == 1001)

-- county counsel state zero (P03): entire amount to county
#guard (stateShareCents {violations := 1, plaintiff := Plaintiff.countyCounsel, collectedCents := 1001} == 0)

-- city attorney city share (P04): half to the city
#guard (cityShareCents {violations := 2, plaintiff := Plaintiff.cityAttorney, collectedCents := 1000000} == 500000)

-- city attorney county share (P04): half to the county
#guard (countyShareCents {violations := 2, plaintiff := Plaintiff.cityAttorney, collectedCents := 1000000} == 500000)

-- city attorney state zero (P04): city action: nothing to state
#guard (stateShareCents {violations := 2, plaintiff := Plaintiff.cityAttorney, collectedCents := 1000000} == 0)

-- city attorney odd cent city (P04): half of 1001 rounded down
#guard (cityShareCents {violations := 1, plaintiff := Plaintiff.cityAttorney, collectedCents := 1001} == 500)

-- nothing collected (P02): half of nothing
#guard (countyShareCents {violations := 1, plaintiff := Plaintiff.attorneyGeneral, collectedCents := 0} == 0)

end CaliforniaLaw.LAB.S1309_6
