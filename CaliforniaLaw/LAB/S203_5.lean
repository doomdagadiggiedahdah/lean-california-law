/-!
# Labor Code § 203.5

Status: **passed**

## The law

Stats. 1989, Ch. 1281, Sec. 1 (SB 814, 1989-90 session). In force from 1990-01-01.

**P01** (a) If a bonding company issuing a bond which secures the payment of wages for labor or the surety on a bond willfully fails to pay, without abatement or reduction, any verified claim made for wages found to be due and payable, the claim for wages shall continue as a penalty against the bonding company or surety from the date on which demand for payment was made at the same rate until paid as the wages upon which the claim is based, except that the claim shall not continue as a penalty for more than 30 days.

**P02** (b) This section shall not apply to contractor’s bonds required pursuant to Section 7071.6 of the Business and Professions Code.
-/

/-!
## Choices made where the text is open

- How days are counted from the date of demand (is the demand day day 0 or day 1)? The rule uses the header's daysSinceDemand as given.
- "Verified claim ... found to be due and payable" is taken as one fact (verifiedClaimDue); whether a claim must be both verified and adjudicated is not separated.
- The penalty is the daily wage rate times penalty days ("at the same rate"); the plainest reading, taken from the header's definition.
-/

/-!
## Points a checker marked as unclear or missing

- the penalty rate is given only as a daily rate. Wages on hourly or other bases must be converted outside the model.
-/

namespace CaliforniaLaw.LAB.S203_5

/-- Facts about a wage claim against a bonding company or surety. Source: LAB 203.5. -/
structure Case where
  /-- The bond secures payment of wages for labor. P01 -/
  bondSecuresWages : Bool := true
  /-- The bond is a contractor's bond required under B&P Code 7071.6. P02 -/
  isContractorsBond71 : Bool := false
  /-- The wage claim is verified and the wages are found due and payable. P01 -/
  verifiedClaimDue : Bool := true
  /-- The bonding company or surety willfully failed to pay the claim without abatement or reduction. P01 -/
  willfulFailure : Bool := false
  /-- Wage rate of the underlying claim, in cents per day. P01 -/
  dailyWageRateCents : Nat := 0
  /-- Days from the demand for payment until paid (or until the measuring date if unpaid). P01 -/
  daysSinceDemand : Nat := 0
  deriving DecidableEq, Repr

/-- Number of days the claim continues as a penalty: days since demand, at most 30; 0 if not applicable. -/
-- P01: "If a bonding company issuing a bond which secures the payment of wages for labor ... willfully fails to pay, without abatement or reduction, any verified claim made for wages found to be due and payable, the claim for wages shall continue as a penalty ... from the date on which demand for payment was made ... until paid ..., except that the claim shall not continue as a penalty for more than 30 days."
-- P02: "(b) This section shall not apply to contractor's bonds required pursuant to Section 7071.6 of the Business and Professions Code."
-- The "except" attaches to the continuation of the penalty: cap of 30 days (min).
def penaltyDays (c : Case) : Nat :=
  if c.bondSecuresWages && !c.isContractorsBond71 && c.verifiedClaimDue && c.willfulFailure then
    min c.daysSinceDemand 30
  else 0

/-- Penalty in cents: daily wage rate times penalty days. Does NOT include the underlying wages. -/
-- P01: "the claim for wages shall continue as a penalty ... at the same rate until paid as the wages upon which the claim is based"
def penaltyCents (c : Case) : Nat :=
  c.dailyWageRateCents * penaltyDays c

#guard penaltyDays { willfulFailure := true, daysSinceDemand := 29 } == 29
#guard penaltyDays { willfulFailure := true, daysSinceDemand := 30 } == 30
#guard penaltyDays { willfulFailure := true, daysSinceDemand := 31 } == 30
#guard penaltyDays { willfulFailure := true, daysSinceDemand := 0 } == 0
#guard penaltyDays { willfulFailure := false, daysSinceDemand := 10 } == 0
#guard penaltyDays { willfulFailure := true, isContractorsBond71 := true, daysSinceDemand := 10 } == 0
#guard penaltyDays { willfulFailure := true, bondSecuresWages := false, daysSinceDemand := 10 } == 0
#guard penaltyDays { willfulFailure := true, verifiedClaimDue := false, daysSinceDemand := 10 } == 0
#guard penaltyCents { willfulFailure := true, dailyWageRateCents := 1000, daysSinceDemand := 31 } == 30000
#guard penaltyCents { willfulFailure := true, dailyWageRateCents := 1000, daysSinceDemand := 5 } == 5000
#guard penaltyCents { willfulFailure := false, dailyWageRateCents := 1000, daysSinceDemand := 5 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- willful 30 days (P01): up to 30 days
#guard (penaltyDays {willfulFailure := true, daysSinceDemand := 30} == 30)

-- willful 29 days (P01): under cap
#guard (penaltyDays {willfulFailure := true, daysSinceDemand := 29} == 29)

-- willful 31 days (P01): not more than 30 days
#guard (penaltyDays {willfulFailure := true, daysSinceDemand := 31} == 30)

-- willful 100 days (P01): capped
#guard (penaltyDays {willfulFailure := true, daysSinceDemand := 100} == 30)

-- not willful (P01): requires willful failure
#guard (penaltyDays {willfulFailure := false, daysSinceDemand := 20} == 0)

-- contractor bond (P02): section does not apply
#guard (penaltyDays {willfulFailure := true, isContractorsBond71 := true, daysSinceDemand := 20} == 0)

-- claim not verified due (P01): verified claim found due required
#guard (penaltyDays {willfulFailure := true, verifiedClaimDue := false, daysSinceDemand := 20} == 0)

-- bond not for wages (P01): bond securing wages required
#guard (penaltyDays {willfulFailure := true, bondSecuresWages := false, daysSinceDemand := 20} == 0)

-- cents 30 days (P01): 100.00 x 30
#guard (penaltyCents {willfulFailure := true, dailyWageRateCents := 10000, daysSinceDemand := 30} == 300000)

-- cents 29 days (P01): 100.00 x 29
#guard (penaltyCents {willfulFailure := true, dailyWageRateCents := 10000, daysSinceDemand := 29} == 290000)

-- cents 31 days (P01): capped at 30 days
#guard (penaltyCents {willfulFailure := true, dailyWageRateCents := 10000, daysSinceDemand := 31} == 300000)

-- cents 10 days odd rate (P01): same rate as wages
#guard (penaltyCents {willfulFailure := true, dailyWageRateCents := 12345, daysSinceDemand := 10} == 123450)

-- cents not willful (P01): no penalty
#guard (penaltyCents {willfulFailure := false, dailyWageRateCents := 10000, daysSinceDemand := 10} == 0)

-- cents contractor bond (P02): excluded
#guard (penaltyCents {willfulFailure := true, isContractorsBond71 := true, dailyWageRateCents := 10000, daysSinceDemand := 10} == 0)

-- zero days (P01): no days elapsed
#guard (penaltyCents {willfulFailure := true, dailyWageRateCents := 10000, daysSinceDemand := 0} == 0)

end CaliforniaLaw.LAB.S203_5
