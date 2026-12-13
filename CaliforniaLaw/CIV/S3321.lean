/-!
# Civil Code § 3321

Status: **passed**

## The law

Stats. 2010, Ch. 697, Sec. 19 (SB 189, 2009-10 session). In force from 2012-07-01.

**P01** (a) In each contract for public works of improvement, a prime design professional shall pay to each subconsultant design professional the amount due him or her from the payment received, not later than 15 days after receipt of each progress payment or final retention payment.

**P02** If the prime design professional disputes in good faith any portion of the amount due, he or she
may withhold from the payment an amount not to exceed 150 percent of the disputed amount.

**P03** The disputed amount withheld shall not be subject to any penalty authorized by this section.

**P04** (b) If any amount is wrongfully withheld or is not timely paid in violation of this section, the subconsultant design professional shall be entitled to a penalty of 1 1 2 percent of the improperly withheld amount, in lieu of any interest otherwise due, per month, for each month that payment is not made.

**P05** In any action for the collection of amounts withheld in violation of this section, the prevailing party shall be entitled to his or her reasonable attorney’s fees and costs.

**P06** (c) The penalty described in subdivision (b) shall be separate from, and in addition to, the design professionals liens provided by
Chapter 3 (commencing with Section 8300) of Title 2 of Part 6 of Division 4, mechanics liens provided by Chapter 4 (commencing with Section 8400) of Title 2 of Part 6 of Division 4, and stop payment notices on public works provided by Chapter 4 (commencing with Section 9350) of Title 3 of Part 6 of Division 4.

**P07** (d) None of the rights or obligations created by this section between prime design professionals and subconsultant design professionals shall apply to construction loan funds held by a lender pursuant to a construction loan agreement.

**P08** (e) For purposes of this section:

**P09** (1) “Public agency” means the state, any county, any city, any city and county, any district, any public authority, any public agency, any municipal corporation, or other political subdivision or political corporation of the state.

**P10** (2) “Design professional” means a person licensed as an architect pursuant to Chapter 3 (commencing with Section 5500) of Division 3 of the Business and Professions Code, registered as a professional engineer pursuant to Chapter 7 (commencing with Section 6700) of Division 3 of the Business and Professions Code, or licensed as a land surveyor pursuant to Chapter 15 (commencing with Section 8700) of Division 3 of the Business and Professions Code.

**P11** (3) “Prime design professional” means a design professional having a written contract directly with the public agency.

**P12** (4) “Subconsultant design professional” means a design professional having a written contract with a prime design professional.
-/

/-!
## Choices made where the text is open

- "1 1 2 percent" in P04 is read as 1 1/2 percent (1.5 percent) per month; please confirm.
- The penalty is read as simple (not compounded) and rounded down to whole cents.
- Withholding above 150 percent of the disputed amount: I treat only the lawful part (up to 150 percent) as free of penalty, and the rest of the unpaid amount as penalised. The text does not say this directly.
- The text says "wrongfully withheld or not timely paid"; I use the header's "not paid within 15 days" amount as the base for both.
- A court may decide what counts as a "good faith" dispute; the header gives this as a fact.
- Attorney's fees (P05) and liens (P06) are not modelled.
- Rounding of fractional cents when 150 percent of the disputed amount, or 1.5 percent of the late amount, is not a whole number of cents.
-/

/-!
## Points a checker marked as unclear or missing

- 'for each month that payment is not made' is read as complete months only (a payment 20 days late gets 0 penalty). Counting a partial month as a month would also be a fair reading.
- The full lawful withholding (up to 150% of the disputed amount) is exempt from the penalty, not just the disputed amount (P03). Withholding within the P02 limit is not 'wrongfully withheld' under P04, so this is a fair reading.
- P05 attorney's fees for the prevailing party and P06 liens are not modeled; they do not change the penalty amount.
-/

namespace CaliforniaLaw.CIV.S3321

/-- One progress or final retention payment from a prime design professional to a subconsultant design professional. All money in cents. -/
structure Case where
  /-- The contract is for a public work of improvement (P01). -/
  publicWorks : Bool := true
  /-- Prime holds a written contract directly with a public agency and is a licensed architect, registered engineer or licensed land surveyor (P10, P11). -/
  primeIsDesignProfessionalWithPublicAgencyContract : Bool := true
  /-- Sub holds a written contract with the prime and is a design professional (P10, P12). -/
  subIsDesignProfessionalWithPrimeContract : Bool := true
  /-- The funds are construction loan funds held by a lender under a construction loan agreement (P07). -/
  constructionLoanFunds : Bool := false
  /-- Amount due the subconsultant from the payment the prime received (P01). -/
  amountDueCents : Nat := 0
  /-- Part of the amount due not paid to the sub within 15 days after the prime received the payment, whether or not paid since (P01, P04). -/
  notPaidWithin15DaysCents : Nat := 0
  /-- The prime disputes part of the amount due in good faith (P02). -/
  goodFaithDispute : Bool := false
  /-- The portion of the amount due that is disputed in good faith (P02). -/
  disputedAmountCents : Nat := 0
  /-- Amount the prime actually withheld because of the dispute (P02). -/
  withheldCents : Nat := 0
  /-- Number of complete months, counted from the end of the 15-day period, during which that payment was not made; a partial month is not counted. Counts up to the payment date, or up to now if still unpaid (P04). -/
  monthsNotPaid : Nat := 0
  deriving DecidableEq, Repr

/- Helper. Law (P01, P07, P10-P12): "In each contract for public works of improvement, a prime design professional shall pay to each subconsultant design professional ..."; "None of the rights or obligations ... shall apply to construction loan funds held by a lender". -/
def sectionApplies (c : Case) : Bool :=
  c.publicWorks && c.primeIsDesignProfessionalWithPublicAgencyContract &&
  c.subIsDesignProfessionalWithPrimeContract && !c.constructionLoanFunds

/-- Maximum amount in cents the prime may lawfully withhold: up to 150 percent of a good-faith disputed amount (P02); 0 if the section does not apply or there is no good-faith dispute. Does NOT cover attorney's fees. -/
/- Law (P02): "If the prime design professional disputes in good faith any portion of the amount due, he or she may withhold from the payment an amount not to exceed 150 percent of the disputed amount."
   150 percent is computed as disputed * 3 / 2, rounding down to whole cents. -/
def maxWithholdCents (c : Case) : Nat :=
  if sectionApplies c && c.goodFaithDispute then c.disputedAmountCents * 3 / 2 else 0

/-- Penalty in cents owed to the subconsultant: 1.5 percent per complete month not paid of the amount not paid in time, excluding the amount lawfully withheld in good-faith dispute (at most 150 percent of the disputed amount) (P02 to P04). It applies even if the amount was paid late afterward. Does NOT include attorney's fees, costs, liens or stop payment notices. 0 if the section does not apply. -/
/- Law (P03): "The disputed amount withheld shall not be subject to any penalty authorized by this section."
   Law (P04): "a penalty of 1 1 2 percent [read as 1 1/2 percent] of the improperly withheld amount, in lieu of any interest otherwise due, per month, for each month that payment is not made."
   Reading: simple (not compound) 1.5 percent per complete month on the unpaid amount minus the lawfully withheld part; rounded down to whole cents. -/
def penaltyCents (c : Case) : Nat :=
  if sectionApplies c then
    let lawful := if c.goodFaithDispute then Nat.min c.withheldCents (maxWithholdCents c) else 0
    let base := c.notPaidWithin15DaysCents - Nat.min c.notPaidWithin15DaysCents lawful
    base * 3 * c.monthsNotPaid / 200
  else 0

#guard maxWithholdCents { goodFaithDispute := true, disputedAmountCents := 1000 } = 1500
#guard maxWithholdCents { goodFaithDispute := true, disputedAmountCents := 1001 } = 1501
#guard maxWithholdCents { goodFaithDispute := false, disputedAmountCents := 1000 } = 0
#guard maxWithholdCents { goodFaithDispute := true, disputedAmountCents := 1000, constructionLoanFunds := true } = 0
#guard penaltyCents { amountDueCents := 10000, notPaidWithin15DaysCents := 10000, monthsNotPaid := 2 } = 300
#guard penaltyCents { amountDueCents := 10000, notPaidWithin15DaysCents := 10000, monthsNotPaid := 0 } = 0
#guard penaltyCents { amountDueCents := 10000, notPaidWithin15DaysCents := 10000, monthsNotPaid := 1 } = 150
#guard penaltyCents { amountDueCents := 10000, notPaidWithin15DaysCents := 10000, monthsNotPaid := 1, constructionLoanFunds := true } = 0
#guard penaltyCents { amountDueCents := 10000, notPaidWithin15DaysCents := 10000, monthsNotPaid := 1, publicWorks := false } = 0
-- exactly the maximum lawful withholding (150% of 4000 = 6000): penalty only on the other 4000
#guard penaltyCents { amountDueCents := 10000, notPaidWithin15DaysCents := 10000, goodFaithDispute := true, disputedAmountCents := 4000, withheldCents := 6000, monthsNotPaid := 1 } = 60
-- one over the maximum: excess is still penalised only through the unpaid base; lawful part stays 6000
#guard penaltyCents { amountDueCents := 10000, notPaidWithin15DaysCents := 10000, goodFaithDispute := true, disputedAmountCents := 4000, withheldCents := 7000, monthsNotPaid := 1 } = 60
#guard penaltyCents { amountDueCents := 10000, notPaidWithin15DaysCents := 10000, goodFaithDispute := true, disputedAmountCents := 4000, withheldCents := 5000, monthsNotPaid := 1 } = 75

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- max withhold 150 percent (P02): 150% of 20,000
#guard (maxWithholdCents {amountDueCents := 100000, goodFaithDispute := true, disputedAmountCents := 20000} == 30000)

-- max withhold 150 percent large (P02): 150% of 100,000
#guard (maxWithholdCents {amountDueCents := 500000, goodFaithDispute := true, disputedAmountCents := 100000} == 150000)

-- no good faith dispute (P02): withholding only for good-faith dispute
#guard (maxWithholdCents {amountDueCents := 100000, disputedAmountCents := 20000} == 0)

-- withhold not public works (P01): section does not apply
#guard (maxWithholdCents {publicWorks := false, amountDueCents := 100000, goodFaithDispute := true, disputedAmountCents := 20000} == 0)

-- withhold construction loan funds (P07): section does not apply
#guard (maxWithholdCents {constructionLoanFunds := true, amountDueCents := 100000, goodFaithDispute := true, disputedAmountCents := 20000} == 0)

-- penalty 1 month (P04): 1.5% of 100,000
#guard (penaltyCents {amountDueCents := 100000, notPaidWithin15DaysCents := 100000, monthsNotPaid := 1} == 1500)

-- penalty 2 months (P04): 1,500 x 2
#guard (penaltyCents {amountDueCents := 100000, notPaidWithin15DaysCents := 100000, monthsNotPaid := 2} == 3000)

-- penalty 12 months (P04): 3,000 x 12
#guard (penaltyCents {amountDueCents := 200000, notPaidWithin15DaysCents := 200000, monthsNotPaid := 12} == 36000)

-- penalty 0 months (P04): no complete month
#guard (penaltyCents {amountDueCents := 100000, notPaidWithin15DaysCents := 100000} == 0)

-- all paid on time (P01 P04): nothing late
#guard (penaltyCents {amountDueCents := 100000, monthsNotPaid := 3} == 0)

-- withheld exactly 150 percent (P02 P03): lawful withholding not penalized
#guard (penaltyCents {amountDueCents := 100000, notPaidWithin15DaysCents := 30000, goodFaithDispute := true, disputedAmountCents := 20000, withheldCents := 30000, monthsNotPaid := 2} == 0)

-- withheld under 150 percent plus other late (P02 P04): 1.5% of 30,000
#guard (penaltyCents {amountDueCents := 100000, notPaidWithin15DaysCents := 50000, goodFaithDispute := true, disputedAmountCents := 20000, withheldCents := 20000, monthsNotPaid := 1} == 450)

-- withheld over 150 percent (P02 P04): excess 10,000 x 1.5% x 2
#guard (penaltyCents {amountDueCents := 100000, notPaidWithin15DaysCents := 40000, goodFaithDispute := true, disputedAmountCents := 20000, withheldCents := 40000, monthsNotPaid := 2} == 300)

-- withheld without good faith (P02 P04): no lawful withholding, 1.5% of 50,000
#guard (penaltyCents {amountDueCents := 100000, notPaidWithin15DaysCents := 50000, disputedAmountCents := 50000, withheldCents := 50000, monthsNotPaid := 1} == 750)

-- penalty not public works (P01): section does not apply
#guard (penaltyCents {publicWorks := false, amountDueCents := 100000, notPaidWithin15DaysCents := 100000, monthsNotPaid := 2} == 0)

-- penalty construction loan funds (P07): section does not apply
#guard (penaltyCents {constructionLoanFunds := true, amountDueCents := 100000, notPaidWithin15DaysCents := 100000, monthsNotPaid := 2} == 0)

-- penalty prime not with agency (P11): not a prime design professional
#guard (penaltyCents {primeIsDesignProfessionalWithPublicAgencyContract := false, amountDueCents := 100000, notPaidWithin15DaysCents := 100000, monthsNotPaid := 2} == 0)

-- penalty sub not design professional (P12): not a subconsultant design professional
#guard (penaltyCents {subIsDesignProfessionalWithPrimeContract := false, amountDueCents := 100000, notPaidWithin15DaysCents := 100000, monthsNotPaid := 2} == 0)

end CaliforniaLaw.CIV.S3321
