/-!
# Civil Code § 1689.13

Status: **passed**

## The law

Stats. 2020, Ch. 158, Sec. 7 (AB 2471, 2019-20 session). In force from 2021-01-01.

**P01** Sections 1689.5, 1689.6, 1689.7, 1689.10, 1689.12, and 1689.14 do not apply to a contract that meets all of the following requirements:

**P02** (a) The contract is initiated by the buyer or the buyer’s agent or insurance representative.

**P03** (b) The contract is executed in connection with making of emergency or immediately necessary repairs that are necessary for the immediate protection of persons or real or personal property.

**P04** (c) (1) The buyer gives the seller a separate statement that is dated and signed that describes the situation that requires immediate remedy, and expressly acknowledges and waives the
right to cancel the sale within three, five, or seven business days, whichever applies.

**P05** (2) The waiver of the five-day right to cancel added by the act that amended paragraph (1) shall apply to contracts entered into, or offers to purchase conveyed, on or after January 1, 2021.
-/

/-!
## Choices made where the text is open

- P05: "contracts entered into, or offers to purchase conveyed, on or after January 1, 2021": read as either date being enough (as the header says). Please confirm.
- P05 only limits the five-day waiver. A three- or seven-day waiver has no date limit in this reading.
- P04 "dated and signed": read as signed by the buyer, as the header says; nothing requires the seller's signature.
- Only the statement's own content is tested; nothing checks that cancelPeriodBusinessDays is 3, 5 or 7.
- A cancellation period other than 3, 5 or 7 business days: the section does not say.
-/

/-!
## Points a checker marked as unclear or missing

- what counts as an 'expressly' acknowledging waiver is folded into one flag, statementWaivesApplicableRight.
-/

namespace CaliforniaLaw.CIV.S1689_13

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2021. -/
  year : Nat := 2000
  /-- Month 1 to 12. -/
  month : Nat := 1
  /-- Day of month 1 to 31. -/
  day : Nat := 1
deriving DecidableEq, Repr

/-- A home-solicitation-type contract for emergency repairs and the buyer's waiver statement (CIV 1689.13). -/
structure Case where
  /-- The contract was initiated by the buyer or the buyer's agent or insurance representative (P02). -/
  initiatedByBuyerSide : Bool := false
  /-- The contract was executed in connection with emergency or immediately necessary repairs necessary for the immediate protection of persons or real or personal property (P03). -/
  emergencyRepairs : Bool := false
  /-- The buyer gave the seller a statement that is separate from the contract (P04). -/
  statementSeparate : Bool := false
  /-- The statement is dated (P04). -/
  statementDated : Bool := false
  /-- The statement is signed by the buyer (P04). -/
  statementSigned : Bool := false
  /-- The statement describes the situation that requires immediate remedy (P04). -/
  statementDescribesSituation : Bool := false
  /-- The statement expressly acknowledges and waives the right to cancel, naming the cancellation period that actually applies to this contract. This records only what the statement says, not whether the law gives the waiver effect (P04). -/
  statementWaivesApplicableRight : Bool := false
  /-- Length in business days (3, 5 or 7) of the cancellation right that applies to this contract (P04). -/
  cancelPeriodBusinessDays : Nat := 3
  /-- Date the contract was entered into (P05). -/
  contractDate : Date := {}
  /-- Date the offer to purchase was conveyed, if any (P05). -/
  offerConveyedDate : Option Date := none
deriving DecidableEq, Repr

/-- Helper: the date is on or after January 1, 2021 (P05). Any date in 2021 or later qualifies. -/
def dateOnOrAfter2021 (d : Date) : Bool := decide (d.year ≥ 2021)

/-- Helper: the five-day waiver date test of P05: "contracts entered into, or offers to purchase
conveyed, on or after January 1, 2021" - either date is enough. -/
def fiveDayWaiverDateOk (c : Case) : Bool :=
  dateOnOrAfter2021 c.contractDate ||
    (match c.offerConveyedDate with
     | some d => dateOnOrAfter2021 d
     | Option.none => false)

/-- 1 if Civil Code sections 1689.5, 1689.6, 1689.7, 1689.10, 1689.12 and 1689.14 do not apply to this contract, else 0. All of P02 to P04 must hold; and when the applicable period is five days the waiver counts only if the contract was entered into, or the offer to purchase conveyed, on or after 2021-01-01 (either date is enough). Does NOT say whether other law applies. -/
-- "do not apply to a contract that meets all of the following requirements: (a) initiated by the
-- buyer or the buyer's agent or insurance representative. (b) ... emergency or immediately necessary
-- repairs ... (c)(1) The buyer gives the seller a separate statement that is dated and signed that
-- describes the situation that requires immediate remedy, and expressly acknowledges and waives the
-- right to cancel the sale within three, five, or seven business days, whichever applies.
-- (2) The waiver of the five-day right to cancel ... shall apply to contracts entered into, or
-- offers to purchase conveyed, on or after January 1, 2021."
def exempt (c : Case) : Nat :=
  if c.initiatedByBuyerSide && c.emergencyRepairs && c.statementSeparate && c.statementDated
      && c.statementSigned && c.statementDescribesSituation && c.statementWaivesApplicableRight
      && (c.cancelPeriodBusinessDays != 5 || fiveDayWaiverDateOk c) then 1 else 0

/-- Test helper: a case meeting every requirement with the three-day period. -/
def okCase : Case :=
  { initiatedByBuyerSide := true, emergencyRepairs := true, statementSeparate := true,
    statementDated := true, statementSigned := true, statementDescribesSituation := true,
    statementWaivesApplicableRight := true }

#guard exempt okCase == 1
#guard exempt {} == 0
#guard exempt { okCase with initiatedByBuyerSide := false } == 0
#guard exempt { okCase with emergencyRepairs := false } == 0
#guard exempt { okCase with statementSeparate := false } == 0
#guard exempt { okCase with statementDated := false } == 0
#guard exempt { okCase with statementSigned := false } == 0
#guard exempt { okCase with statementDescribesSituation := false } == 0
#guard exempt { okCase with statementWaivesApplicableRight := false } == 0
#guard exempt { okCase with cancelPeriodBusinessDays := 7 } == 1
#guard exempt { okCase with cancelPeriodBusinessDays := 5 } == 0
#guard exempt { okCase with cancelPeriodBusinessDays := 5, contractDate := { year := 2020, month := 12, day := 31 } } == 0
#guard exempt { okCase with cancelPeriodBusinessDays := 5, contractDate := { year := 2021, month := 1, day := 1 } } == 1
#guard exempt { okCase with cancelPeriodBusinessDays := 5, contractDate := { year := 2020, month := 12, day := 31 }, offerConveyedDate := some { year := 2021, month := 1, day := 1 } } == 1
#guard exempt { okCase with cancelPeriodBusinessDays := 5, contractDate := { year := 2020, month := 6, day := 1 }, offerConveyedDate := some { year := 2020, month := 12, day := 31 } } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met, 3-day period, old date (P01 P02 P03 P04): date rule only for five-day waiver
#guard (exempt {initiatedByBuyerSide := true, emergencyRepairs := true, statementSeparate := true, statementDated := true, statementSigned := true, statementDescribesSituation := true, statementWaivesApplicableRight := true, cancelPeriodBusinessDays := 3, contractDate := ({year := 2015, month := 6, day := 1} : Date)} == 1)

-- all met, 7-day period, old date (P01 P04): seven-day waiver not date-limited
#guard (exempt {initiatedByBuyerSide := true, emergencyRepairs := true, statementSeparate := true, statementDated := true, statementSigned := true, statementDescribesSituation := true, statementWaivesApplicableRight := true, cancelPeriodBusinessDays := 7, contractDate := ({year := 2015, month := 6, day := 1} : Date)} == 1)

-- 5-day, contract on 2021-01-01 (P04 P05): on or after January 1, 2021
#guard (exempt {initiatedByBuyerSide := true, emergencyRepairs := true, statementSeparate := true, statementDated := true, statementSigned := true, statementDescribesSituation := true, statementWaivesApplicableRight := true, cancelPeriodBusinessDays := 5, contractDate := ({year := 2021, month := 1, day := 1} : Date)} == 1)

-- 5-day, contract 2020-12-31 (P04 P05): five-day waiver not effective before 2021
#guard (exempt {initiatedByBuyerSide := true, emergencyRepairs := true, statementSeparate := true, statementDated := true, statementSigned := true, statementDescribesSituation := true, statementWaivesApplicableRight := true, cancelPeriodBusinessDays := 5, contractDate := ({year := 2020, month := 12, day := 31} : Date)} == 0)

-- 5-day, contract 2021-01-02 (P04 P05): after 2021-01-01
#guard (exempt {initiatedByBuyerSide := true, emergencyRepairs := true, statementSeparate := true, statementDated := true, statementSigned := true, statementDescribesSituation := true, statementWaivesApplicableRight := true, cancelPeriodBusinessDays := 5, contractDate := ({year := 2021, month := 1, day := 2} : Date)} == 1)

-- 5-day, old contract, offer 2021-01-01 (P05): offer conveyed on or after 2021-01-01
#guard (exempt {initiatedByBuyerSide := true, emergencyRepairs := true, statementSeparate := true, statementDated := true, statementSigned := true, statementDescribesSituation := true, statementWaivesApplicableRight := true, cancelPeriodBusinessDays := 5, contractDate := ({year := 2020, month := 12, day := 31} : Date), offerConveyedDate := some ({year := 2021, month := 1, day := 1} : Date)} == 1)

-- 5-day, both before 2021 (P05): neither date on or after 2021
#guard (exempt {initiatedByBuyerSide := true, emergencyRepairs := true, statementSeparate := true, statementDated := true, statementSigned := true, statementDescribesSituation := true, statementWaivesApplicableRight := true, cancelPeriodBusinessDays := 5, contractDate := ({year := 2020, month := 12, day := 31} : Date), offerConveyedDate := some ({year := 2020, month := 12, day := 31} : Date)} == 0)

-- 5-day, offer old, contract new (P05): contract entered into on or after 2021
#guard (exempt {initiatedByBuyerSide := true, emergencyRepairs := true, statementSeparate := true, statementDated := true, statementSigned := true, statementDescribesSituation := true, statementWaivesApplicableRight := true, cancelPeriodBusinessDays := 5, contractDate := ({year := 2021, month := 3, day := 1} : Date), offerConveyedDate := some ({year := 2020, month := 11, day := 1} : Date)} == 1)

-- not buyer-initiated (P02): must be initiated by buyer side
#guard (exempt {initiatedByBuyerSide := false, emergencyRepairs := true, statementSeparate := true, statementDated := true, statementSigned := true, statementDescribesSituation := true, statementWaivesApplicableRight := true, cancelPeriodBusinessDays := 3, contractDate := ({year := 2022, month := 1, day := 1} : Date)} == 0)

-- not emergency (P03): must be emergency repairs
#guard (exempt {initiatedByBuyerSide := true, emergencyRepairs := false, statementSeparate := true, statementDated := true, statementSigned := true, statementDescribesSituation := true, statementWaivesApplicableRight := true, cancelPeriodBusinessDays := 3, contractDate := ({year := 2022, month := 1, day := 1} : Date)} == 0)

-- statement not separate (P04): separate statement required
#guard (exempt {initiatedByBuyerSide := true, emergencyRepairs := true, statementSeparate := false, statementDated := true, statementSigned := true, statementDescribesSituation := true, statementWaivesApplicableRight := true, cancelPeriodBusinessDays := 3, contractDate := ({year := 2022, month := 1, day := 1} : Date)} == 0)

-- statement undated (P04): must be dated
#guard (exempt {initiatedByBuyerSide := true, emergencyRepairs := true, statementSeparate := true, statementDated := false, statementSigned := true, statementDescribesSituation := true, statementWaivesApplicableRight := true, cancelPeriodBusinessDays := 3, contractDate := ({year := 2022, month := 1, day := 1} : Date)} == 0)

-- statement unsigned (P04): must be signed
#guard (exempt {initiatedByBuyerSide := true, emergencyRepairs := true, statementSeparate := true, statementDated := true, statementSigned := false, statementDescribesSituation := true, statementWaivesApplicableRight := true, cancelPeriodBusinessDays := 3, contractDate := ({year := 2022, month := 1, day := 1} : Date)} == 0)

-- no description (P04): must describe situation
#guard (exempt {initiatedByBuyerSide := true, emergencyRepairs := true, statementSeparate := true, statementDated := true, statementSigned := true, statementDescribesSituation := false, statementWaivesApplicableRight := true, cancelPeriodBusinessDays := 3, contractDate := ({year := 2022, month := 1, day := 1} : Date)} == 0)

-- no waiver (P04): must expressly waive right to cancel
#guard (exempt {initiatedByBuyerSide := true, emergencyRepairs := true, statementSeparate := true, statementDated := true, statementSigned := true, statementDescribesSituation := true, statementWaivesApplicableRight := false, cancelPeriodBusinessDays := 3, contractDate := ({year := 2022, month := 1, day := 1} : Date)} == 0)

end CaliforniaLaw.CIV.S1689_13
