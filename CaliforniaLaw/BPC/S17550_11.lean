/-!
# Business and Professions Code § 17550.11

Status: **passed**

## The law

Stats. 2024, Ch. 853, Sec. 5 (AB 3281, 2023-24 session). In force from 2025-01-01.

**P01** (a) “Adequate bond” means a bond executed by an admitted surety insurer in an amount at all times no less than at least equal to the amount required to be held in a trust account pursuant to Section 17550.15 by any seller of travel in conjunction with such transportation, for the benefit of every passenger who sustains a monetary loss as a result of any violation of this article by a seller of travel or any failure by a seller of travel or by any official, agent, or employee of the seller of travel acting in the course or scope of their employment or agency.

**P02** A seller of travel filing the bond shall maintain the bond in force in the proper amount as a condition of continuing to engage in business.

**P03** The admitted surety insurer issuing the bond shall provide 30 days’ written notice before
cancellation or termination of the bond to the seller of travel filing the bond and the office of the Attorney General, Consumer Protection Section.

**P04** Cancellation of the bond shall not limit or exonerate the surety insurer from claims against the bond arising during the period it was in force.

**P05** (b) No passenger may recover upon the bond a sum greater than that which the passenger paid to the seller of travel, provided that this limitation shall not restrict a passenger from recovering sums greater than those paid to the seller of travel from sources other than the bond.
-/

/-!
## Choices made where the text is open

- P01: "no less than at least equal to" is read as bond amount >= required trust amount.
- Header seems to lack a fact for the bond's total limit or other claimants; recovery is not capped by the bond amount (header says so).
- P01 "at all times": the Case holds one point in time only; a caller must check each moment.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'at all times' — the Case holds one bond amount and one trust amount, so a bond that was adequate once but fell below the trust requirement later cannot be represented.
- P02-P04 (keeping the bond in force as a condition of doing business, 30 days' written notice to both the seller and the AG before cancellation, surety still liable for claims arising while the bond was in force) are not modeled; the Case has no fields for them.
- P01 says who the bond benefits (passengers whose loss comes from a violation or failure by the seller or its agents acting in the scope of their work). There is no fact for whether a loss qualifies; maxBondRecoveryCents assumes it does.
-/

namespace CaliforniaLaw.BPC.S17550_11

/-- Facts about a seller of travel's bond and a passenger's claim (BPC 17550.11). Money in cents. -/
structure Case where
  /-- The bond is executed by an admitted surety insurer (P01). -/
  suretyIsAdmitted : Bool := true
  /-- Bond amount, cents (P01). -/
  bondAmountCents : Nat := 0
  /-- Amount required to be held in trust under Section 17550.15, cents (P01). -/
  trustRequiredCents : Nat := 0
  /-- The passenger's monetary loss from a violation or failure covered by P01, cents. -/
  passengerLossCents : Nat := 0
  /-- Amount the passenger paid to the seller of travel, cents (P05). -/
  paidToSellerCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the bond is an adequate bond as to form and amount: admitted surety and amount at least equal to the required trust amount (P01). Does NOT cover notice of cancellation. -/
-- P01: "a bond executed by an admitted surety insurer in an amount at all times no less than at least equal to the amount required to be held in a trust account"
def bondAdequate (c : Case) : Bool :=
  c.suretyIsAdmitted && decide (c.trustRequiredCents ≤ c.bondAmountCents)

/-- Most in cents a passenger may recover on the bond: the loss, capped at the amount the passenger paid the seller (P05). Does NOT cover recovery from other sources or the total bond amount. -/
-- P05: "No passenger may recover upon the bond a sum greater than that which the passenger paid to the seller of travel"
def maxBondRecoveryCents (c : Case) : Nat :=
  min c.passengerLossCents c.paidToSellerCents

#guard bondAdequate { bondAmountCents := 100, trustRequiredCents := 100 } == true
#guard bondAdequate { bondAmountCents := 99, trustRequiredCents := 100 } == false
#guard bondAdequate { bondAmountCents := 101, trustRequiredCents := 100 } == true
#guard bondAdequate { bondAmountCents := 100, trustRequiredCents := 100, suretyIsAdmitted := false } == false
#guard bondAdequate {} == true
#guard maxBondRecoveryCents { passengerLossCents := 100, paidToSellerCents := 100 } == 100
#guard maxBondRecoveryCents { passengerLossCents := 101, paidToSellerCents := 100 } == 100
#guard maxBondRecoveryCents { passengerLossCents := 99, paidToSellerCents := 100 } == 99
#guard maxBondRecoveryCents { passengerLossCents := 0, paidToSellerCents := 100 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- bond equals trust requirement (P01): at least equal
#guard (bondAdequate {bondAmountCents := 5000000, trustRequiredCents := 5000000} == true)

-- bond one cent short (P01): less than required
#guard (bondAdequate {bondAmountCents := 4999999, trustRequiredCents := 5000000} == false)

-- bond one cent over (P01): more than required
#guard (bondAdequate {bondAmountCents := 5000001, trustRequiredCents := 5000000} == true)

-- non-admitted surety (P01): must be admitted surety insurer
#guard (bondAdequate {suretyIsAdmitted := false, bondAmountCents := 6000000, trustRequiredCents := 5000000} == false)

-- non-admitted and short (P01): fails both
#guard (bondAdequate {suretyIsAdmitted := false, bondAmountCents := 100, trustRequiredCents := 5000000} == false)

-- zero required, zero bond (P01): 0 is at least 0
#guard (bondAdequate {bondAmountCents := 0, trustRequiredCents := 0} == true)

-- loss less than paid (P05): the loss
#guard (maxBondRecoveryCents {passengerLossCents := 100000, paidToSellerCents := 200000} == 100000)

-- loss more than paid (P05): capped at amount paid
#guard (maxBondRecoveryCents {passengerLossCents := 300000, paidToSellerCents := 200000} == 200000)

-- loss equals paid (P05): equal
#guard (maxBondRecoveryCents {passengerLossCents := 200000, paidToSellerCents := 200000} == 200000)

-- loss one over paid (P05): cap
#guard (maxBondRecoveryCents {passengerLossCents := 200001, paidToSellerCents := 200000} == 200000)

-- loss one under paid (P05): under cap
#guard (maxBondRecoveryCents {passengerLossCents := 199999, paidToSellerCents := 200000} == 199999)

-- nothing paid (P05): cannot recover more than paid
#guard (maxBondRecoveryCents {passengerLossCents := 50000, paidToSellerCents := 0} == 0)

-- no loss (P01 P05): no loss
#guard (maxBondRecoveryCents {passengerLossCents := 0, paidToSellerCents := 50000} == 0)

end CaliforniaLaw.BPC.S17550_11
