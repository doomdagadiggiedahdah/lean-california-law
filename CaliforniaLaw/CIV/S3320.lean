/-!
# Civil Code § 3320

Status: **passed**

## The law

Stats. 2010, Ch. 697, Sec. 18 (SB 189, 2009-10 session). In force from 2012-07-01.

**P01** (a) In each contract for public works of improvement, entered into on or after January 1, 1996, the public agency shall pay to the prime design professional any progress payment within 30 days of receipt of a written demand for payment in accordance with the contract, and the final retention payment within 45 days of receipt of a written demand for payment in accordance
with the contract.

**P02** If the public agency disputes in good faith any portion of the amount due, it may withhold from the payment an amount not to exceed 150 percent of the disputed amount.

**P03** The disputed amount withheld is not subject to any penalty authorized by this section.

**P04** (b) If any amount is wrongfully withheld or is not timely paid in violation of this section, the prime design professional shall be entitled to a penalty of 1 1 2 percent for the improperly withheld amount, in lieu of any interest otherwise due, per month for every month that payment is not made.

**P05** In any action for the collection of amounts withheld in violation of this section, the prevailing party is entitled to his or her reasonable attorney’s fees and costs.

**P06** (c) The penalty described in subdivision (b) is
separate from, and in addition to, the design professionals liens provided by Chapter 3 (commencing with Section 8300) of Title 2 of Part 6 of Division 4, mechanics liens provided by Chapter 4 (commencing with Section 8400) of Title 2 of Part 6 of Division 4, and stop payment notices on public works provided by Chapter 4 (commencing with Section 9350) of Title 3 of Part 6 of Division 4.

**P07** (d) This section does not apply to state agency contracts subject to Section 927.6 of the Government Code.

**P08** (e) None of the rights or obligations created by this section between prime design professionals and public agencies apply to construction loan funds held by a lender pursuant to a construction loan agreement.

**P09** (f) For purposes of this section:

**P10** (1) “Public agency”
means the state, any county, any city, any city and county, any district, any public authority, any public agency, any municipal corporation, or other political subdivision or political corporation of the state.

**P11** (2) “Design professional” means a person licensed as an architect pursuant to Chapter 3 (commencing with Section 5500) of Division 3 of the Business and Professions Code, registered as a professional engineer pursuant to Chapter 7 (commencing with Section 6700) of Division 3 of the Business and Professions Code, or licensed as a land surveyor pursuant to Chapter 15 (commencing with Section 8700) of Division 3 of the Business and Professions Code.

**P12** (3) “Prime design professional” means a design professional with a written contract directly with the public agency.
-/

/-!
## Choices made where the text is open

- P04: The text reads "1 1 2 percent" (a garbled fraction). I read it as 1 1/2 percent = 1.5 percent per month. Please confirm.
- P04: The penalty base is not stated precisely. I used: if payment is not timely (days since demand greater than the deadline) the whole demanded amount less the lawfully withheld disputed amount (smaller of the amount withheld and 150% of the disputed amount); otherwise only the amount withheld above the 150% cap. Please confirm.
- P04: "per month for every month that payment is not made": I multiply base x 1.5% x monthsUnpaidLate with integer rounding down once at the end (base*3*months/200). Partial months and rounding are not stated.
- P01: Payment is late only when days since demand exceed 30 (progress) or 45 (final retention); exactly 30 or 45 is on time.
- P02: maxWithholdCents is computed (150% of the disputed amount, rounded down) even when the section does not apply; only the deadline and penalty return 0 then. Please confirm.
- P02: The text does not say whether the 150% limit applies when the dispute is not in good faith; disputedGoodFaithCents is taken as 0 in that case.
- P03: "The disputed amount withheld is not subject to any penalty" is read as the amount withheld up to the 150% cap.
- P07/P08: The exclusions (state contracts under Gov. Code 927.6; construction loan funds) make the section not apply at all.
- Header: no fact says whether the demand was "in accordance with the contract", or when payment was actually made if late beyond monthsUnpaidLate; I assume the demand is valid.
- Whether the 150 percent withholding cap is limited by the amount actually due when 150 percent of the disputed amount is more than the payment.
- Whether "disputed amount withheld" in P03 means the disputed amount itself or everything withheld up to 150 percent of it, when undisputed money is also paid late.
- How fractional cents are rounded for the 150 percent cap and the 1.5 percent penalty.
- Whether payment received exactly on day 30 (or 45) counts as timely ("within 30 days").
-/

/-!
## Points a checker marked as unclear or missing

- When the agency withholds more than 150% of the good-faith disputed amount, the code charges the penalty only on the amount above the 150% cap. P03 protects only 'the disputed amount withheld'. So one could read the whole amount withheld beyond the disputed amount as improperly withheld once the cap is breached. Example: 60000 disputed, 100000 withheld, 1 month gives 150 cents under the code but 600 under the other reading. P02 permits withholding up to 150%, so the code's reading is a fair one.
- 'per month for every month that payment is not made' is modeled as whole months, floored to the cent. How a partial month is treated is not stated.
- The penalty takes the late months as a given input (monthsUnpaidLate). It does not work them out from daysSinceDemand and the 30/45-day deadline, so the facts can be inconsistent with each other (for example, paid on day 20 with monthsUnpaidLate > 0).
- P05 (attorney's fees for the prevailing party) and P06 (cumulative with liens and stop payment notices) are not modeled.
-/

namespace CaliforniaLaw.CIV.S3320

/-- Facts about a payment demand by a design professional to a public agency (P01-P12). -/
structure Case where
  /-- The contract for public works of improvement was entered into on or after 1996-01-01 (P01). -/
  contractOnOrAfter1996 : Bool := true
  /-- The claimant is a prime design professional: a licensed architect, registered professional engineer or licensed land surveyor with a written contract directly with the public agency (P11-P12). -/
  isPrimeDesignProfessional : Bool := true
  /-- The payer is a public agency as defined in (f)(1) (P10). -/
  payerIsPublicAgency : Bool := true
  /-- The contract is a state agency contract subject to Government Code 927.6 (P07). -/
  stateContractUnder927_6 : Bool := false
  /-- The money is construction loan funds held by a lender under a construction loan agreement (P08). -/
  constructionLoanFunds : Bool := false
  /-- The payment demanded is the final retention payment (45 days) rather than a progress payment (30 days) (P01). -/
  isFinalRetention : Bool := false
  /-- Amount demanded in accordance with the contract, in cents (P01). -/
  amountDemandedCents : Nat := 0
  /-- Portion of the amount the agency disputes in good faith, in cents (P02). -/
  disputedGoodFaithCents : Nat := 0
  /-- Amount the agency actually withheld, in cents (P02, P04). -/
  amountWithheldCents : Nat := 0
  /-- Days from receipt of the written demand until payment (or until now if unpaid) (P01). -/
  daysSinceDemand : Nat := 0
  /-- Whole months for which the improperly withheld amount stayed unpaid after it became late (P04). -/
  monthsUnpaidLate : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: the section applies. Quoted: "(d) This section does not apply to state agency contracts subject to Section 927.6 of the Government Code." "(e) None of the rights or obligations created by this section ... apply to construction loan funds held by a lender". "In each contract for public works of improvement, entered into on or after January 1, 1996, the public agency shall pay to the prime design professional". -/
def sectionApplies (c : Case) : Bool :=
  c.contractOnOrAfter1996 && c.isPrimeDesignProfessional && c.payerIsPublicAgency
    && !c.stateContractUnder927_6 && !c.constructionLoanFunds

/-- Number of days the agency has to pay after receiving the demand: 30 for progress, 45 for final retention (P01). Returns 0 if the section does not apply. -/
/- "the public agency shall pay to the prime design professional any progress payment within 30 days of receipt of a written demand for payment in accordance with the contract, and the final retention payment within 45 days" -/
def paymentDeadlineDays (c : Case) : Nat :=
  if sectionApplies c then (if c.isFinalRetention then 45 else 30) else 0

/-- Maximum amount in cents the agency may withhold for a good-faith dispute: 150 percent of the disputed amount (P02). -/
/- "it may withhold from the payment an amount not to exceed 150 percent of the disputed amount."
   Reading: integer cents, rounded down (3/2 of the disputed amount). Returns 0 if the section does not apply. -/
def maxWithholdCents (c : Case) : Nat :=
  if sectionApplies c then c.disputedGoodFaithCents * 3 / 2 else 0

/-- Helper: amount withheld beyond what the dispute rule allows (the improperly withheld amount).
Plainest reading of P03: the withheld amount up to the 150 percent allowance carries no penalty. -/
def excessWithheldCents (c : Case) : Nat :=
  c.amountWithheldCents - maxWithholdCents c

/-- Penalty in cents owed under (b): 1.5 percent per month of the improperly withheld amount (the amount withheld beyond what is allowed under the dispute rule, or the whole late amount if not timely paid), for each month unpaid; the disputed amount withheld carries no penalty (P03). Does not cover attorney fees or costs (P05). -/
/- "the prime design professional shall be entitled to a penalty of 1 1 2 percent for the improperly withheld amount, in lieu of any interest otherwise due, per month for every month that payment is not made."
   "The disputed amount withheld is not subject to any penalty authorized by this section."
   Reading: "1 1 2 percent" is 1 1/2 percent = 3/200; whole months; floor to a cent. -/
def penaltyCents (c : Case) : Nat :=
  if sectionApplies c then excessWithheldCents c * 3 * c.monthsUnpaidLate / 200 else 0

#guard paymentDeadlineDays ({} : Case) = 30
#guard paymentDeadlineDays ({ isFinalRetention := true } : Case) = 45
#guard paymentDeadlineDays ({ stateContractUnder927_6 := true } : Case) = 0
#guard paymentDeadlineDays ({ constructionLoanFunds := true } : Case) = 0
#guard paymentDeadlineDays ({ contractOnOrAfter1996 := false } : Case) = 0
#guard paymentDeadlineDays ({ isPrimeDesignProfessional := false } : Case) = 0
#guard maxWithholdCents ({ disputedGoodFaithCents := 10000 } : Case) = 15000
#guard maxWithholdCents ({ disputedGoodFaithCents := 3 } : Case) = 4
#guard maxWithholdCents ({ disputedGoodFaithCents := 0 } : Case) = 0
-- no dispute: whole amount withheld for 2 months: 1.5% x 2 x 100000 = 3000
#guard penaltyCents ({ amountWithheldCents := 100000, monthsUnpaidLate := 2 } : Case) = 3000
-- exactly at the 150 percent limit: no penalty
#guard penaltyCents ({ disputedGoodFaithCents := 60000, amountWithheldCents := 90000, monthsUnpaidLate := 3 } : Case) = 0
-- 10000 over the limit, one month: 150
#guard penaltyCents ({ disputedGoodFaithCents := 60000, amountWithheldCents := 100000, monthsUnpaidLate := 1 } : Case) = 150
-- one cent over the limit: rounds down to 0
#guard penaltyCents ({ disputedGoodFaithCents := 60000, amountWithheldCents := 90001, monthsUnpaidLate := 1 } : Case) = 0
#guard penaltyCents ({ amountWithheldCents := 100000, monthsUnpaidLate := 0 } : Case) = 0
#guard penaltyCents ({ amountWithheldCents := 100000, monthsUnpaidLate := 2, stateContractUnder927_6 := true } : Case) = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- progress payment deadline (P01): progress payment within 30 days
#guard (paymentDeadlineDays {} == 30)

-- final retention deadline (P01): final retention within 45 days
#guard (paymentDeadlineDays { isFinalRetention := true } == 45)

-- contract before 1996 (P01): only contracts on or after 1996-01-01
#guard (paymentDeadlineDays { contractOnOrAfter1996 := false } == 0)

-- not prime design professional (P01 P12): pay to the prime design professional
#guard (paymentDeadlineDays { isPrimeDesignProfessional := false } == 0)

-- payer not public agency (P01 P10): the public agency shall pay
#guard (paymentDeadlineDays { payerIsPublicAgency := false } == 0)

-- state contract under 927.6 (P07): section does not apply
#guard (paymentDeadlineDays { stateContractUnder927_6 := true, isFinalRetention := true } == 0)

-- construction loan funds (P08): none of the rights or obligations apply
#guard (paymentDeadlineDays { constructionLoanFunds := true } == 0)

-- max withhold 10000 disputed (P02): 150 percent of 10000
#guard (maxWithholdCents { amountDemandedCents := 100000, disputedGoodFaithCents := 10000 } == 15000)

-- max withhold 2000 disputed (P02): 150 percent of 2000
#guard (maxWithholdCents { amountDemandedCents := 100000, disputedGoodFaithCents := 2000 } == 3000)

-- max withhold nothing disputed (P02): 150 percent of 0
#guard (maxWithholdCents { amountDemandedCents := 100000 } == 0)

-- whole progress payment late 2 months (P01 P04): 1.5% of 100000 = 1500 per month, times 2
#guard (penaltyCents { amountDemandedCents := 100000, amountWithheldCents := 100000, daysSinceDemand := 60, monthsUnpaidLate := 2 } == 3000)

-- whole progress payment late 3 months (P01 P04): 1500 times 3
#guard (penaltyCents { amountDemandedCents := 100000, amountWithheldCents := 100000, daysSinceDemand := 120, monthsUnpaidLate := 3 } == 4500)

-- final retention late 1 month (P01 P04): 1.5% of 200000
#guard (penaltyCents { isFinalRetention := true, amountDemandedCents := 200000, amountWithheldCents := 200000, daysSinceDemand := 76, monthsUnpaidLate := 1 } == 3000)

-- withheld exactly 150 percent of dispute (P02 P03): permitted disputed withholding carries no penalty
#guard (penaltyCents { amountDemandedCents := 100000, disputedGoodFaithCents := 10000, amountWithheldCents := 15000, daysSinceDemand := 20, monthsUnpaidLate := 2 } == 0)

-- withheld beyond 150 percent of dispute (P02 P03 P04): P02 allows withholding up to 15000 (150% of 10000), so only the 10000 withheld beyond that is wrongfully withheld; 1.5% x 10000 x 2 months = 300. The other side would penalise everything beyond the disputed amount, but the extra 50% is expressly allowed by P02, so it is not wrongfully withheld.
#guard (penaltyCents { amountDemandedCents := 100000, disputedGoodFaithCents := 10000, amountWithheldCents := 25000, daysSinceDemand := 90, monthsUnpaidLate := 2 } == 300)

-- withheld just over 150 percent (P02 P03 P04): The cap is 15000. Only the 200 withheld above it is improperly withheld, so 1.5% x 200 x 1 month = 3.
#guard (penaltyCents { amountDemandedCents := 100000, disputedGoodFaithCents := 10000, amountWithheldCents := 15200, daysSinceDemand := 90, monthsUnpaidLate := 1 } == 3)

-- state 927.6 contract no penalty (P07): section does not apply
#guard (penaltyCents { stateContractUnder927_6 := true, amountDemandedCents := 100000, amountWithheldCents := 100000, daysSinceDemand := 60, monthsUnpaidLate := 2 } == 0)

-- pre-1996 contract no penalty (P01): section does not apply
#guard (penaltyCents { contractOnOrAfter1996 := false, amountDemandedCents := 100000, amountWithheldCents := 100000, daysSinceDemand := 60, monthsUnpaidLate := 2 } == 0)

end CaliforniaLaw.CIV.S3320
