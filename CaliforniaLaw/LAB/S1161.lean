/-!
# Labor Code § 1161

Status: **passed**

## The law

Stats. 2002, Ch. 664, Sec. 160 (AB 3034, 2001-02 session). In force from 2003-01-01.

**P01** (a) The Agricultural Employee Relief Fund is hereby created as a special fund in the State Treasury and is continuously appropriated to the Agricultural Labor Relations Board for the purposes specified in subdivision (c).

**P02** The board shall act as a trustee of all moneys deposited in the fund.

**P03** (b) Any monetary relief ordered by the board pursuant to this part to be paid by an employer to an employee shall be collected by the board on behalf of the employee.

**P04** All monetary relief so collected by the board shall be remitted to the employee for whom the board collected the money.

**P05** (c) (1) Notwithstanding Section 1519 of the Code of Civil Procedure, if the board has made a diligent effort to locate an employee on whose behalf the board has collected monetary relief pursuant to this part, and is unable to locate the employee or the lawful representative of the employee for a period of two years after the date the board collected the monetary relief, the board shall deposit those moneys in the fund.

**P06** (2) Moneys in the fund shall be used by the board to pay employees the unpaid balance of any monetary relief ordered by the board to be paid by an employer to an employee.

**P07** Prior to making any payment from the fund, the board first shall make a finding that, in an individual case, the collection of the full amount of the monetary relief ordered is not possible after reasonable efforts have been made to collect the balance from the employer.

**P08** (d) As used in this section, “fund” means the Agricultural Employee Relief Fund.

**P09** (e) On or before July 1, 2002, the board shall report to the Legislature on the status of the fund.
-/

/-!
## Choices made where the text is open

- P05: "for a period of two years after the date the board collected": I deposit only once asOf is on or after the second anniversary of collectedOn (and the header flag says the whole period was unlocatable). Is that the intended timing, and what happens for a Feb 29 collection date?
- P05: "those moneys" is read as the collected amount not yet remitted (collected minus remitted).
- P05: "diligent effort" is a court/board judgment; taken as the header's boolean.
- P06-P07: the unpaid balance is ordered minus collected from the employer (as in the header), not minus what was remitted.
- Whether depositToFundCents must also check that asOf is at least two years after collectedOn when unableToLocateForTwoYears is true (e.g. asOf exactly two years after, or one day before), and how "a period of two years after the date" counts the boundary day.
- Whether the deposit is limited to the unpaid part when some was remitted, versus the whole amount collected (header says unremitted; statute says "those moneys").
-/

/-!
## Points a checker marked as unclear or missing

- The code counts the two-year period (P05) as complete on the anniversary of the collection date itself. Counting it as complete only the day after is also defensible.
- The code says only the collected money not yet remitted counts as 'those moneys' to deposit (P05). This is a fair reading.
- P07 also requires reasonable efforts to collect from the employer. That is folded into the single input boardFindingFullCollectionImpossible. The amount of money available in the fund is not modeled.
-/

namespace CaliforniaLaw.LAB.S1161

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2024. -/
  year : Nat := 2000
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one amount of monetary relief ordered by the Agricultural Labor Relations Board (the board) to be paid by an employer to one employee (P03, P05-P07). -/
structure Case where
  /-- Total monetary relief the board ordered the employer to pay the employee, in cents (P06). -/
  orderedCents : Nat := 0
  /-- Amount the board has actually collected from the employer for this employee, in cents (P03, P05). -/
  collectedCents : Nat := 0
  /-- Amount of the collected money already remitted to the employee, in cents (P04). -/
  remittedCents : Nat := 0
  /-- Date the board collected the money (P05). -/
  collectedOn : Date := {}
  /-- The date as of which the question is asked. -/
  asOf : Date := {}
  /-- The board made a diligent effort to locate the employee (P05). -/
  diligentEffortMade : Bool := false
  /-- The board was unable to locate the employee or the employee's lawful representative during the entire two years after the collection date (P05). -/
  unableToLocateForTwoYears : Bool := false
  /-- The board has made a finding, in this individual case, that collecting the full ordered amount is not possible after reasonable efforts to collect the balance from the employer (P07). -/
  boardFindingFullCollectionImpossible : Bool := false
  deriving DecidableEq, Repr

/-- Cents of the collected, unremitted relief that the board must deposit in the Agricultural Employee Relief Fund under P05 (notwithstanding CCP 1519). 0 if the deposit requirement is not met. Does not cover payments out of the fund. -/
/- "if the board has made a diligent effort to locate an employee ... and is unable to locate the employee or
   the lawful representative of the employee for a period of two years after the date the board collected the
   monetary relief, the board shall deposit those moneys in the fund." (P05)
   "All monetary relief so collected ... shall be remitted to the employee" (P04) -- so only the unremitted
   part is "those moneys". The two years must have elapsed as of asOf. -/
def depositToFundCents (c : Case) : Nat :=
  let twoYearsOn : Nat × Nat × Nat := (c.collectedOn.year + 2, c.collectedOn.month, c.collectedOn.day)
  let now : Nat × Nat × Nat := (c.asOf.year, c.asOf.month, c.asOf.day)
  let elapsed : Bool :=
    decide (twoYearsOn.1 < now.1)
    || (decide (twoYearsOn.1 = now.1) && decide (twoYearsOn.2.1 < now.2.1))
    || (decide (twoYearsOn.1 = now.1) && decide (twoYearsOn.2.1 = now.2.1) && decide (twoYearsOn.2.2 ≤ now.2.2))
  if c.diligentEffortMade && c.unableToLocateForTwoYears && elapsed then
    c.collectedCents - c.remittedCents
  else 0

/-- Maximum cents the board may pay this employee from the fund (P06-P07): the unpaid balance of the ordered relief (ordered minus collected from the employer), and 0 if the board has made no required finding. Does not cover whether the fund has enough money. -/
/- "Moneys in the fund shall be used by the board to pay employees the unpaid balance of any monetary relief
   ordered ... Prior to making any payment from the fund, the board first shall make a finding that, in an
   individual case, the collection of the full amount of the monetary relief ordered is not possible ..." (P06, P07) -/
def fundPaymentCents (c : Case) : Nat :=
  if c.boardFindingFullCollectionImpossible then c.orderedCents - c.collectedCents else 0

-- Tests
def depCase : Case :=
  { orderedCents := 10000, collectedCents := 6000, remittedCents := 2000,
    collectedOn := { year := 2020, month := 3, day := 15 },
    asOf := { year := 2022, month := 3, day := 15 },
    diligentEffortMade := true, unableToLocateForTwoYears := true }

#guard depositToFundCents depCase == 4000
#guard depositToFundCents { depCase with asOf := { year := 2022, month := 3, day := 14 } } == 0
#guard depositToFundCents { depCase with asOf := { year := 2022, month := 3, day := 16 } } == 4000
#guard depositToFundCents { depCase with asOf := { year := 2021, month := 12, day := 31 } } == 0
#guard depositToFundCents { depCase with diligentEffortMade := false } == 0
#guard depositToFundCents { depCase with unableToLocateForTwoYears := false } == 0
#guard depositToFundCents { depCase with remittedCents := 6000 } == 0
#guard depositToFundCents { depCase with remittedCents := 7000 } == 0
#guard fundPaymentCents { orderedCents := 10000, collectedCents := 6000, boardFindingFullCollectionImpossible := true } == 4000
#guard fundPaymentCents { orderedCents := 10000, collectedCents := 6000 } == 0
#guard fundPaymentCents { orderedCents := 10000, collectedCents := 10000, boardFindingFullCollectionImpossible := true } == 0
#guard fundPaymentCents { orderedCents := 10000, collectedCents := 12000, boardFindingFullCollectionImpossible := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- deposit: all conditions met, nothing remitted (P04 P05): diligent effort and unable to locate for two years: collected money goes to fund
#guard (depositToFundCents {orderedCents := 10000, collectedCents := 10000, collectedOn := ⟨2020, 3, 15⟩, asOf := ⟨2023, 1, 1⟩, diligentEffortMade := true, unableToLocateForTwoYears := true} == 10000)

-- deposit: no diligent effort (P05): diligent effort is required
#guard (depositToFundCents {orderedCents := 10000, collectedCents := 10000, collectedOn := ⟨2020, 3, 15⟩, asOf := ⟨2023, 1, 1⟩, diligentEffortMade := false, unableToLocateForTwoYears := true} == 0)

-- deposit: employee located (P04 P05): not unable to locate for two years; money is remitted to employee instead
#guard (depositToFundCents {orderedCents := 10000, collectedCents := 10000, collectedOn := ⟨2020, 3, 15⟩, asOf := ⟨2023, 1, 1⟩, diligentEffortMade := true, unableToLocateForTwoYears := false} == 0)

-- deposit: neither condition (P05): no condition met
#guard (depositToFundCents {orderedCents := 10000, collectedCents := 10000, collectedOn := ⟨2020, 3, 15⟩, asOf := ⟨2023, 1, 1⟩} == 0)

-- deposit: partly remitted (P04 P05): only collected unremitted money (10000-4000) deposited
#guard (depositToFundCents {orderedCents := 10000, collectedCents := 10000, remittedCents := 4000, collectedOn := ⟨2020, 3, 15⟩, asOf := ⟨2023, 1, 1⟩, diligentEffortMade := true, unableToLocateForTwoYears := true} == 6000)

-- deposit: fully remitted (P04 P05): nothing left unremitted
#guard (depositToFundCents {orderedCents := 10000, collectedCents := 10000, remittedCents := 10000, collectedOn := ⟨2020, 3, 15⟩, asOf := ⟨2023, 1, 1⟩, diligentEffortMade := true, unableToLocateForTwoYears := true} == 0)

-- deposit: nothing collected (P05): only collected moneys are deposited
#guard (depositToFundCents {orderedCents := 10000, collectedCents := 0, collectedOn := ⟨2020, 3, 15⟩, asOf := ⟨2023, 1, 1⟩, diligentEffortMade := true, unableToLocateForTwoYears := true} == 0)

-- deposit: partial collection, no finding needed (P05 P07): deposit depends only on P05 conditions; deposit is collected amount 2500
#guard (depositToFundCents {orderedCents := 10000, collectedCents := 2500, collectedOn := ⟨2019, 6, 1⟩, asOf := ⟨2024, 6, 1⟩, diligentEffortMade := true, unableToLocateForTwoYears := true, boardFindingFullCollectionImpossible := false} == 2500)

-- fund pay: finding, partial collection (P06 P07): unpaid balance 10000-3000
#guard (fundPaymentCents {orderedCents := 10000, collectedCents := 3000, boardFindingFullCollectionImpossible := true} == 7000)

-- fund pay: no finding (P07): finding required before any payment
#guard (fundPaymentCents {orderedCents := 10000, collectedCents := 3000, boardFindingFullCollectionImpossible := false} == 0)

-- fund pay: nothing collected (P06 P07): whole order unpaid
#guard (fundPaymentCents {orderedCents := 10000, collectedCents := 0, boardFindingFullCollectionImpossible := true} == 10000)

-- fund pay: fully collected (P06): no unpaid balance
#guard (fundPaymentCents {orderedCents := 10000, collectedCents := 10000, boardFindingFullCollectionImpossible := true} == 0)

-- fund pay: one cent short (P06 P07): unpaid balance 1 cent
#guard (fundPaymentCents {orderedCents := 10000, collectedCents := 9999, boardFindingFullCollectionImpossible := true} == 1)

-- fund pay: locate conditions irrelevant (P06 P07): P06-P07 need only the finding
#guard (fundPaymentCents {orderedCents := 5000, collectedCents := 0, diligentEffortMade := false, unableToLocateForTwoYears := false, boardFindingFullCollectionImpossible := true} == 5000)

-- combined: deposit full, no fund payment (P05 P06): full collection deposited; no unpaid balance
#guard (depositToFundCents {orderedCents := 10000, collectedCents := 10000, collectedOn := ⟨2020, 3, 15⟩, asOf := ⟨2023, 1, 1⟩, diligentEffortMade := true, unableToLocateForTwoYears := true, boardFindingFullCollectionImpossible := true} == 10000 && fundPaymentCents {orderedCents := 10000, collectedCents := 10000, collectedOn := ⟨2020, 3, 15⟩, asOf := ⟨2023, 1, 1⟩, diligentEffortMade := true, unableToLocateForTwoYears := true, boardFindingFullCollectionImpossible := true} == 0)

end CaliforniaLaw.LAB.S1161
