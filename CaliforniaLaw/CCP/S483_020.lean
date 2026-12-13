/-!
# Code of Civil Procedure § 483.020

Status: **passed**

## The law

Stats. 1997, Ch. 222, Sec. 6 (AB 1258, 1997-98 session). In force from 1998-01-01.

**P01** (a) Subject to subdivisions (d) and (e), the amount to be secured by the attachment in an unlawful detainer proceeding is the sum of the following:

**P02** (1) The amount of the rent due and unpaid as of the date of filing the complaint in the unlawful detainer proceeding.

**P03** (2) Any additional amount included by the court under subdivision (c).

**P04** (3) Any
additional amount included by the court under Section 482.110.

**P05** (b) In an unlawful detainer proceeding, the plaintiff’s application for a right to attach order and a writ of attachment pursuant to this title may include (in addition to the rent due and unpaid as of the date of the filing of the complaint and any additional estimated amount authorized by Section 482.110) an amount equal to the rent for the period from the date the complaint is filed until the estimated date of judgment or such earlier estimated date as possession has been or is likely to be delivered to the plaintiff, such amount to be computed at the rate provided in the lease.

**P06** (c) The amount to be secured by the attachment in the unlawful detainer proceeding may, in the discretion of the court, include an additional amount equal to the amount of rent for the period from the date the complaint is filed until the
estimated date of judgment or such earlier estimated date as possession has been or is likely to be delivered to the plaintiff, such amount to be computed at the rate provided in the lease.

**P07** (d) Except as provided in subdivision (e), the amount to be secured by the attachment as otherwise determined under this section shall be reduced by the amounts described in subdivision (b) of Section 483.015.

**P08** (e) Where the plaintiff has received a payment or holds a deposit to secure (1) the payment of rent and the performance of other obligations under the lease or (2) only the performance of other obligations under the lease, the amount of the payment or deposit shall not be subtracted in determining the amount to be secured by the attachment.
-/

/-!
## Choices made where the text is open

- Subdivision (b) says the plaintiff's application "may include" future rent, while (c) lets the court include it "in its discretion". I read the amount as including future rent only when the court includes it. Is that right?
- Can the reduction under 483.015(b) take the amount below zero? I floor it at 0.
- The content of Section 483.015(b) is outside this section; the header supplies the total.
- Result when the 483.015(b) reductions exceed the sum of the items (whether zero or some other treatment).
- Whether the plaintiff's inclusion of future rent in the application under (b), without the court's discretionary inclusion under (c), adds to the amount to be secured.
-/

/-!
## Points a checker marked as unclear or missing

- Nat subtraction stops the amount at 0 when the 483.015(b) reductions exceed the sum. The section does not say what happens if reductions are larger than the amount.
- P05 lets the plaintiff's application include future rent. The code counts future rent only when the court includes it under (c). That fits P01-P03, but the plaintiff's requested amount is not an output.
- Splitting payments and deposits between reductions483015b and paymentOrDepositHeld depends on 483.015(b), which is not in the file. A deposit securing rent only falls outside (e) and has to be entered as a reduction by hand.
-/

namespace CaliforniaLaw.CCP.S483_020

/-- Facts for the amount to be secured by attachment in an unlawful detainer proceeding (CCP 483.020). All money in cents. -/
structure Case where
  /-- Rent due and unpaid as of the date the complaint was filed, in cents (P02). -/
  rentDueUnpaid : Nat := 0
  /-- Rent for the period from complaint filing until the estimated date of judgment (or the earlier estimated date possession is or will be delivered to plaintiff), computed at the lease rate, in cents (P05, P06). -/
  futureRentEstimate : Nat := 0
  /-- True if the court, in its discretion, includes the future rent amount in the amount to be secured (subdivision (c), P03, P06). -/
  courtIncludesFutureRent : Bool := false
  /-- Additional amount the court includes under Section 482.110, in cents; 0 if none (P04). -/
  amount482110 : Nat := 0
  /-- Total of the amounts described in Section 483.015(b) that reduce the amount, in cents, EXCLUDING any payment received or deposit held by the plaintiff described in `paymentOrDepositHeld`. Such a payment or deposit must be entered only in `paymentOrDepositHeld`, never here (P07). -/
  reductions483015b : Nat := 0
  /-- Payment received or deposit held by the plaintiff to secure rent and other lease obligations, or only other lease obligations, in cents; 0 if none. It is not subtracted from the amount (P08). Not also counted in `reductions483015b`. -/
  paymentOrDepositHeld : Nat := 0
  deriving DecidableEq, Repr

/-- Amount to be secured by the attachment in the unlawful detainer proceeding, in cents, per subdivisions (a)-(e). Does NOT cover whether attachment is granted, or any other amounts. -/
-- "the amount to be secured by the attachment in an unlawful detainer proceeding is the sum of
-- the following: (1) The amount of the rent due and unpaid as of the date of filing the
-- complaint ... (2) Any additional amount included by the court under subdivision (c). (3) Any
-- additional amount included by the court under Section 482.110."
-- "(d) ... the amount to be secured by the attachment as otherwise determined under this
-- section shall be reduced by the amounts described in subdivision (b) of Section 483.015."
-- "(e) ... the amount of the payment or deposit shall not be subtracted"
-- Reading: future rent counts only when the court includes it (subdivision (c)); the
-- reduction cannot go below zero.
def amountToSecure (c : Case) : Nat :=
  let future := if c.courtIncludesFutureRent then c.futureRentEstimate else 0
  (c.rentDueUnpaid + future + c.amount482110) - c.reductions483015b

#guard amountToSecure { rentDueUnpaid := 1000 } == 1000
#guard amountToSecure { rentDueUnpaid := 1000, futureRentEstimate := 500 } == 1000
#guard amountToSecure { rentDueUnpaid := 1000, futureRentEstimate := 500, courtIncludesFutureRent := true } == 1500
#guard amountToSecure { rentDueUnpaid := 1000, amount482110 := 200 } == 1200
#guard amountToSecure { rentDueUnpaid := 1000, reductions483015b := 300 } == 700
#guard amountToSecure { rentDueUnpaid := 1000, reductions483015b := 1000 } == 0
#guard amountToSecure { rentDueUnpaid := 1000, reductions483015b := 1001 } == 0
#guard amountToSecure { rentDueUnpaid := 1000, paymentOrDepositHeld := 400 } == 1000
#guard amountToSecure { rentDueUnpaid := 1000, futureRentEstimate := 500, courtIncludesFutureRent := true, amount482110 := 100, reductions483015b := 600, paymentOrDepositHeld := 900 } == 1000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- rent only (P01 P02): rent due and unpaid
#guard (amountToSecure {rentDueUnpaid := 100000} == 100000)

-- court includes future rent (P03 P06): 100000 + 50000
#guard (amountToSecure {rentDueUnpaid := 100000, futureRentEstimate := 50000, courtIncludesFutureRent := true} == 150000)

-- court does not include future rent (P03 P06): discretionary amount not included
#guard (amountToSecure {rentDueUnpaid := 100000, futureRentEstimate := 50000, courtIncludesFutureRent := false} == 100000)

-- 482.110 amount (P04): 100000 + 20000
#guard (amountToSecure {rentDueUnpaid := 100000, amount482110 := 20000} == 120000)

-- all three items (P02 P03 P04): 100000 + 50000 + 20000
#guard (amountToSecure {rentDueUnpaid := 100000, futureRentEstimate := 50000, courtIncludesFutureRent := true, amount482110 := 20000} == 170000)

-- all items minus reductions (P07): 170000 - 30000
#guard (amountToSecure {rentDueUnpaid := 100000, futureRentEstimate := 50000, courtIncludesFutureRent := true, amount482110 := 20000, reductions483015b := 30000} == 140000)

-- deposit not subtracted (P08): deposit not subtracted
#guard (amountToSecure {rentDueUnpaid := 100000, paymentOrDepositHeld := 40000} == 100000)

-- deposit and reductions (P07 P08): only reductions subtracted: 100000 - 10000
#guard (amountToSecure {rentDueUnpaid := 100000, reductions483015b := 10000, paymentOrDepositHeld := 40000} == 90000)

-- reductions equal total (P07): 50000 - 50000
#guard (amountToSecure {rentDueUnpaid := 50000, reductions483015b := 50000} == 0)

-- reductions one cent under total (P07): 50000 - 49999
#guard (amountToSecure {rentDueUnpaid := 50000, reductions483015b := 49999} == 1)

-- all zero (P01): nothing to secure
#guard (amountToSecure {} == 0)

-- future rent excluded, deposit, 482.110, reductions (P04 P06 P07 P08): 80000 + 5000 - 15000
#guard (amountToSecure {rentDueUnpaid := 80000, futureRentEstimate := 40000, courtIncludesFutureRent := false, amount482110 := 5000, reductions483015b := 15000, paymentOrDepositHeld := 60000} == 70000)

-- only future rent included (P03 P06): 0 + 25000
#guard (amountToSecure {futureRentEstimate := 25000, courtIncludesFutureRent := true} == 25000)

end CaliforniaLaw.CCP.S483_020
