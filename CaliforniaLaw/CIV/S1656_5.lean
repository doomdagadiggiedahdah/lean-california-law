/-!
# Civil Code § 1656.5

Status: **passed**

## The law

Stats. 2017, Ch. 505, Sec. 1 (AB 1130, 2017-18 session). In force from 2018-01-01.

**P01** (a) Whether a qualified heavy equipment renter may add estimated personal property tax reimbursement to the rental price of heavy equipment property to a lessee depends solely upon the terms of the rental agreement.

**P02** It shall be presumed that the parties agreed to the addition of estimated personal property tax reimbursement to the rental price of heavy equipment property to a lessee if all of the following conditions occur:

**P03** (1) The rental agreement expressly provides for the addition of estimated personal property tax reimbursement.

**P04** (2) Estimated personal property tax reimbursement is separately stated and charged on the rental agreement.

**P05** (3) The estimated personal property tax reimbursement amount shall not exceed 0.75 percent of the rental price of the heavy equipment property.

**P06** (b) The presumptions created by this section are rebuttable presumptions.

**P07** (c) For purposes of this section:

**P08** (1) “Qualified heavy equipment renter” shall have the same meaning as provided in Section 31202 of the Revenue and Taxation Code.

**P09** (2) “Rental price”
means the total amount of the charge for renting the heavy equipment property, excluding any separately stated charges that are not rental charges, including, but not limited to, separately stated charges for delivery and pickup fees, damage waivers, environmental mitigation fees, sales tax reimbursement, or use taxes.
-/

/-!
## Choices made where the text is open

- P05 says the amount "shall not exceed 0.75 percent"; read as a condition of the presumption (at most 0.75 percent counts), not as a separate ban.
- The presumption is limited to qualified renters because P01 speaks of a qualified renter; the text of P02 does not itself repeat this.
- A separately stated charge that is "not a rental charge" is read as excluded only if it is listed in excludedChargesCents; deciding which charges are non-rental is left to a person.
- When the presumption does not apply (or is rebutted), whether the addition is allowed depends solely on the agreement terms; this is not modelled.
- How the 0.75 percent cap is applied when 0.75 percent of the rental price is not a whole number of cents.
-/

/-!
## Points a checker marked as unclear or missing

- P06 makes the presumption rebuttable. The code puts rebuttal inside the same function as the presumption, so a rebutted presumption returns false. That is a fair way to model 'presumption operates'. It still leaves open the P01 question of whether the agreement's terms actually allow the charge.
- P09 rental price. The code subtracts excluded charges, with a floor of 0. If the excluded charges are larger than the total, the price is 0, and then only a reimbursement of 0 passes the 0.75% cap. The inputs here are inconsistent, and the result is reasonable.
- P05 'shall not exceed 0.75 percent' is coded as <= using exact integer arithmetic (reimbursement*10000 <= price*75). That matches the words, and equality is allowed.
- P01 says the answer depends solely on the agreement's terms when there is no presumption. The code does not cover that question; it only covers the presumption.
-/

namespace CaliforniaLaw.CIV.S1656_5

/-- Facts about a heavy equipment rental (P01-P09). -/
structure Case where
  /-- The renter is a qualified heavy equipment renter as defined in Revenue and Taxation Code Section 31202 (P08); decided by that section. -/
  qualifiedRenter : Bool := false
  /-- The rental agreement expressly provides for adding estimated personal property tax reimbursement (P03). -/
  agreementExpress : Bool := false
  /-- Estimated personal property tax reimbursement is separately stated and charged on the rental agreement (P04). -/
  separatelyStated : Bool := false
  /-- Total charge for renting the equipment in cents, before excluding anything (P09). -/
  totalChargeCents : Nat := 0
  /-- Sum in cents of separately stated charges that are not rental charges (delivery and pickup fees, damage waivers, environmental mitigation fees, sales tax reimbursement, use taxes, etc.), which are excluded from the rental price (P09). Does not include the estimated property tax reimbursement itself unless it is also in totalChargeCents. -/
  excludedChargesCents : Nat := 0
  /-- Estimated personal property tax reimbursement amount charged, in cents (P05). -/
  reimbursementCents : Nat := 0
  /-- The presumption has been rebutted (P06). -/
  presumptionRebutted : Bool := false
  deriving DecidableEq, Repr

-- "'Rental price' means the total amount of the charge for renting the heavy equipment property,
-- excluding any separately stated charges that are not rental charges, including ... delivery and
-- pickup fees, damage waivers, environmental mitigation fees, sales tax reimbursement, or use taxes."
/-- Rental price in cents: total charge minus excluded separately stated non-rental charges, not below 0 (P09). -/
def rentalPriceCents (c : Case) : Nat :=
  c.totalChargeCents - c.excludedChargesCents

-- "It shall be presumed that the parties agreed to the addition of estimated personal property tax
-- reimbursement ... if all of the following conditions occur: (1) The rental agreement expressly
-- provides ...; (2) ... separately stated and charged ...; (3) ... shall not exceed 0.75 percent of
-- the rental price". "(b) The presumptions ... are rebuttable presumptions."
-- 0.75 percent: reimbursement <= rental price * 75 / 10000, tested without division.
-- Presumption applies only to a qualified heavy equipment renter (P01, P08).
/-- True if it is presumed the parties agreed to add estimated personal property tax reimbursement
(all of P03, P04, P05 hold, qualified renter, not rebutted; P01-P06). Does NOT cover whether the
agreement actually allows it when the presumption does not apply. -/
def presumedAgreedToReimbursement (c : Case) : Bool :=
  c.qualifiedRenter && c.agreementExpress && c.separatelyStated &&
    decide (c.reimbursementCents * 10000 ≤ rentalPriceCents c * 75) &&
    !c.presumptionRebutted

#guard rentalPriceCents { totalChargeCents := 12000, excludedChargesCents := 2000 } = 10000
#guard rentalPriceCents { totalChargeCents := 1000, excludedChargesCents := 1000 } = 0
#guard rentalPriceCents { totalChargeCents := 1000, excludedChargesCents := 1500 } = 0
#guard presumedAgreedToReimbursement { qualifiedRenter := true, agreementExpress := true, separatelyStated := true, totalChargeCents := 10000, reimbursementCents := 75 } = true
#guard presumedAgreedToReimbursement { qualifiedRenter := true, agreementExpress := true, separatelyStated := true, totalChargeCents := 10000, reimbursementCents := 76 } = false
#guard presumedAgreedToReimbursement { qualifiedRenter := true, agreementExpress := true, separatelyStated := true, totalChargeCents := 10000, reimbursementCents := 74 } = true
#guard presumedAgreedToReimbursement { qualifiedRenter := true, agreementExpress := true, separatelyStated := true, totalChargeCents := 12000, excludedChargesCents := 2000, reimbursementCents := 76 } = false
#guard presumedAgreedToReimbursement { qualifiedRenter := false, agreementExpress := true, separatelyStated := true, totalChargeCents := 10000, reimbursementCents := 10 } = false
#guard presumedAgreedToReimbursement { qualifiedRenter := true, agreementExpress := false, separatelyStated := true, totalChargeCents := 10000, reimbursementCents := 10 } = false
#guard presumedAgreedToReimbursement { qualifiedRenter := true, agreementExpress := true, separatelyStated := false, totalChargeCents := 10000, reimbursementCents := 10 } = false
#guard presumedAgreedToReimbursement { qualifiedRenter := true, agreementExpress := true, separatelyStated := true, totalChargeCents := 10000, reimbursementCents := 10, presumptionRebutted := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- rental price, nothing excluded (P09): total charge
#guard (rentalPriceCents { totalChargeCents := 400000 } == 400000)

-- rental price excludes delivery etc. (P09): excluding separately stated non-rental charges
#guard (rentalPriceCents { totalChargeCents := 500000, excludedChargesCents := 100000 } == 400000)

-- rental price not below zero (P09): header floor
#guard (rentalPriceCents { totalChargeCents := 1000, excludedChargesCents := 5000 } == 0)

-- reimbursement exactly 0.75% (P02 P03 P04 P05): 0.75% of 400000 = 3000, not exceeding
#guard (presumedAgreedToReimbursement { qualifiedRenter := true, agreementExpress := true, separatelyStated := true, totalChargeCents := 400000, reimbursementCents := 3000 } == true)

-- reimbursement one cent over (P05): exceeds 0.75%
#guard (presumedAgreedToReimbursement { qualifiedRenter := true, agreementExpress := true, separatelyStated := true, totalChargeCents := 400000, reimbursementCents := 3001 } == false)

-- reimbursement one cent under (P05): below 0.75%
#guard (presumedAgreedToReimbursement { qualifiedRenter := true, agreementExpress := true, separatelyStated := true, totalChargeCents := 400000, reimbursementCents := 2999 } == true)

-- cap on rental price not total (P05 P09): 0.75% of 400000 = 3000; 3750 exceeds
#guard (presumedAgreedToReimbursement { qualifiedRenter := true, agreementExpress := true, separatelyStated := true, totalChargeCents := 500000, excludedChargesCents := 100000, reimbursementCents := 3750 } == false)

-- with exclusions, at cap (P05 P09): 0.75% of 400000 = 3000
#guard (presumedAgreedToReimbursement { qualifiedRenter := true, agreementExpress := true, separatelyStated := true, totalChargeCents := 500000, excludedChargesCents := 100000, reimbursementCents := 3000 } == true)

-- not express (P03): (1) required
#guard (presumedAgreedToReimbursement { qualifiedRenter := true, agreementExpress := false, separatelyStated := true, totalChargeCents := 400000, reimbursementCents := 3000 } == false)

-- not separately stated (P04): (2) required
#guard (presumedAgreedToReimbursement { qualifiedRenter := true, agreementExpress := true, separatelyStated := false, totalChargeCents := 400000, reimbursementCents := 3000 } == false)

-- rebutted (P06): rebuttable presumption
#guard (presumedAgreedToReimbursement { qualifiedRenter := true, agreementExpress := true, separatelyStated := true, totalChargeCents := 400000, reimbursementCents := 3000, presumptionRebutted := true } == false)

-- not qualified renter (P01 P08): applies to qualified renter
#guard (presumedAgreedToReimbursement { qualifiedRenter := false, agreementExpress := true, separatelyStated := true, totalChargeCents := 400000, reimbursementCents := 3000 } == false)

-- rebutted and over cap (P05 P06): neither
#guard (presumedAgreedToReimbursement { qualifiedRenter := true, agreementExpress := true, separatelyStated := true, totalChargeCents := 400000, reimbursementCents := 5000, presumptionRebutted := true } == false)

-- small rental at cap (P05): 0.75% of 40000 = 300
#guard (presumedAgreedToReimbursement { qualifiedRenter := true, agreementExpress := true, separatelyStated := true, totalChargeCents := 40000, reimbursementCents := 300 } == true)

-- small rental over cap (P05): exceeds 300
#guard (presumedAgreedToReimbursement { qualifiedRenter := true, agreementExpress := true, separatelyStated := true, totalChargeCents := 40000, reimbursementCents := 301 } == false)

end CaliforniaLaw.CIV.S1656_5
