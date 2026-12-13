/-!
# Labor Code § 206

Status: **passed**

## The law

Stats. 1975, Ch. 312. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** (a) In case of a dispute over wages, the employer shall pay, without condition and within the time set by this article, all wages, or parts thereof, conceded by him to be due, leaving to the employee all remedies he might otherwise be entitled to as to any balance claimed.

**P02** (b) If, after an investigation and hearing, the Labor Commissioner has determined the validity of any employee’s claim for wages, the claim is due and payable within 10 days after receipt of notice by the employer that such wages are due.

**P03** Any employer having the ability to pay who willfully fails to pay such wages within 10 days shall, in addition to any other applicable penalty, pay treble the amount of any damages accruing to the employee as a direct and foreseeable consequence of such failure to pay.
-/

/-!
## Choices made where the text is open

- Does "pay treble the amount of any damages" mean 3 times the damages in total (modelled) or the damages plus a further treble amount (4 times)?
- Does "such wages" in P03 mean only wages the Labor Commissioner found valid under P02 (modelled), or also conceded wages under P01?
- P01 says "within the time set by this article", but the article's time is not in this section. Is the conceded amount due now regardless of time?
- Should the 10 days be counted from notice, so that exactly 10 days is still timely? I rely on the fact unpaidAfterTenDays and ignore daysSinceNotice.
- concededAmountDue when there is no dispute over wages (inDispute false): (a) speaks only "in case of a dispute", so whether the result is 0 or the conceded amount is not stated.
- trebleDamagesOwed when inDispute is false but the Labor Commissioner found the claim valid: whether (b) and the treble penalty require a separate "dispute" flag is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- daysSinceNotice is unused and unpaidAfterTenDays is an independent Bool. Contradictory input (for example daysSinceNotice := 5 with unpaidAfterTenDays := true) yields treble damages even though the 10 days have not run. On consistent facts the answer is right.
- the requirement that P02 needs both an investigation and a hearing is folded into commissionerFoundValid; 'direct and foreseeable' is folded into damagesCents.
-/

namespace CaliforniaLaw.LAB.S206

/-- A wage dispute between employer and employee (P01-P03). -/
structure Case where
  /-- There is a dispute over wages (P01). -/
  inDispute : Bool := false
  /-- Wages the employer concedes are due, in cents (P01). -/
  concededCents : Nat := 0
  /-- After investigation and hearing, the Labor Commissioner determined the employee's claim valid (P02). -/
  commissionerFoundValid : Bool := false
  /-- Days since the employer received notice that wages are due (P02). -/
  daysSinceNotice : Nat := 0
  /-- Wages not paid within 10 days of notice (P03). -/
  unpaidAfterTenDays : Bool := false
  /-- The employer has the ability to pay (P03). -/
  employerAbleToPay : Bool := false
  /-- The failure to pay was willful (P03). -/
  willful : Bool := false
  /-- Damages accruing to the employee as a direct and foreseeable consequence of the failure to pay, in cents (P03). -/
  damagesCents : Nat := 0
  deriving DecidableEq, Repr

/-- Amount in cents the employer must pay unconditionally now as conceded wages (P01). Does not cover the disputed balance. -/
/- P01: "In case of a dispute over wages, the employer shall pay, without condition and within the
   time set by this article, all wages, or parts thereof, conceded by him to be due". -/
def concededAmountDue (c : Case) : Nat :=
  if c.inDispute then c.concededCents else 0

/-- Additional amount in cents the employer must pay, treble the damages (P03); 0 if conditions not met. Does not cover other penalties. -/
/- P02: "the claim is due and payable within 10 days after receipt of notice by the employer".
   P03: "Any employer having the ability to pay who willfully fails to pay such wages within 10 days
   shall, in addition to any other applicable penalty, pay treble the amount of any damages accruing
   to the employee as a direct and foreseeable consequence of such failure to pay."
   "such wages" is read as wages found valid by the Commissioner (P02). Treble = 3 x damages.
   daysSinceNotice is not used: the fact unpaidAfterTenDays carries the 10-day test. -/
def trebleDamagesOwed (c : Case) : Nat :=
  if c.commissionerFoundValid && c.unpaidAfterTenDays && c.employerAbleToPay && c.willful then
    3 * c.damagesCents
  else 0

#guard concededAmountDue ({ inDispute := true, concededCents := 5000 } : Case) = 5000
#guard concededAmountDue ({ inDispute := false, concededCents := 5000 } : Case) = 0
#guard concededAmountDue ({ inDispute := true } : Case) = 0
#guard trebleDamagesOwed ({ commissionerFoundValid := true, unpaidAfterTenDays := true, employerAbleToPay := true, willful := true, damagesCents := 100 } : Case) = 300
#guard trebleDamagesOwed ({ commissionerFoundValid := true, unpaidAfterTenDays := true, employerAbleToPay := true, willful := false, damagesCents := 100 } : Case) = 0
#guard trebleDamagesOwed ({ commissionerFoundValid := true, unpaidAfterTenDays := true, employerAbleToPay := false, willful := true, damagesCents := 100 } : Case) = 0
#guard trebleDamagesOwed ({ commissionerFoundValid := true, unpaidAfterTenDays := false, employerAbleToPay := true, willful := true, damagesCents := 100 } : Case) = 0
#guard trebleDamagesOwed ({ commissionerFoundValid := false, unpaidAfterTenDays := true, employerAbleToPay := true, willful := true, damagesCents := 100 } : Case) = 0
#guard trebleDamagesOwed ({ commissionerFoundValid := true, unpaidAfterTenDays := true, employerAbleToPay := true, willful := true, damagesCents := 0 } : Case) = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- dispute, conceded $500 (P01): employer must pay all wages conceded to be due
#guard (concededAmountDue {inDispute := true, concededCents := 50000} == 50000)

-- dispute, nothing conceded (P01): nothing conceded
#guard (concededAmountDue {inDispute := true, concededCents := 0} == 0)

-- dispute, conceded with commissioner finding too (P01): conceded amount is just the conceded wages
#guard (concededAmountDue {inDispute := true, concededCents := 12345, commissionerFoundValid := true, daysSinceNotice := 11, unpaidAfterTenDays := true, employerAbleToPay := true, willful := true, damagesCents := 1000} == 12345)

-- all treble conditions (P02 P03): treble of 10000 = 30000
#guard (trebleDamagesOwed {inDispute := true, commissionerFoundValid := true, daysSinceNotice := 11, unpaidAfterTenDays := true, employerAbleToPay := true, willful := true, damagesCents := 10000} == 30000)

-- treble of one cent (P03): 3 x 1
#guard (trebleDamagesOwed {inDispute := true, commissionerFoundValid := true, daysSinceNotice := 11, unpaidAfterTenDays := true, employerAbleToPay := true, willful := true, damagesCents := 1} == 3)

-- treble of 33333 (P03): 3 x 33333 = 99999
#guard (trebleDamagesOwed {inDispute := true, commissionerFoundValid := true, daysSinceNotice := 30, unpaidAfterTenDays := true, employerAbleToPay := true, willful := true, damagesCents := 33333} == 99999)

-- no damages (P03): treble of zero
#guard (trebleDamagesOwed {inDispute := true, commissionerFoundValid := true, daysSinceNotice := 11, unpaidAfterTenDays := true, employerAbleToPay := true, willful := true, damagesCents := 0} == 0)

-- not willful (P03): only willful failure triggers treble
#guard (trebleDamagesOwed {inDispute := true, commissionerFoundValid := true, daysSinceNotice := 11, unpaidAfterTenDays := true, employerAbleToPay := true, willful := false, damagesCents := 10000} == 0)

-- unable to pay (P03): only an employer having the ability to pay
#guard (trebleDamagesOwed {inDispute := true, commissionerFoundValid := true, daysSinceNotice := 11, unpaidAfterTenDays := true, employerAbleToPay := false, willful := true, damagesCents := 10000} == 0)

-- paid within 10 days (P02 P03): no failure to pay within 10 days
#guard (trebleDamagesOwed {inDispute := true, commissionerFoundValid := true, daysSinceNotice := 10, unpaidAfterTenDays := false, employerAbleToPay := true, willful := true, damagesCents := 10000} == 0)

-- no commissioner determination (P02 P03): 'such wages' are those the Labor Commissioner determined valid under (b)
#guard (trebleDamagesOwed {inDispute := true, commissionerFoundValid := false, daysSinceNotice := 11, unpaidAfterTenDays := true, employerAbleToPay := true, willful := true, damagesCents := 10000} == 0)

-- neither willful nor able (P03): both conditions missing
#guard (trebleDamagesOwed {inDispute := true, commissionerFoundValid := true, daysSinceNotice := 20, unpaidAfterTenDays := true, damagesCents := 5000} == 0)

end CaliforniaLaw.LAB.S206
