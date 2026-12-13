/-!
# Civil Code § 1718

Status: **passed**

## The law

Stats. 1973, Ch. 235. In force from between 1973-01-01 and 1975-01-01 (exact day not in files).

**P01** (a) As used in this section:

**P02** (1) “Farm machinery” means all tools and equipment used in relation to the operation of a farm.

**P03** (2) “Farm machinery repair shop” means a business which, for compensation, engages in the operation, on or off its premises, of repairing farm machinery.

**P04** (3) “Per-job basis” means each act of maintenance or repair which is performed on farm machinery.

**P05** (b) All work done by a
farm machinery repair shop, including all warranty work, shall be recorded on an invoice, which shall describe all service work done and parts supplied.

**P06** If more than one act of maintenance or repair is performed by a farm machinery repair shop, the invoice shall be written in such a way that the labor cost per hour and total labor cost, as well as the specific parts used and their cost, shall be recorded on a per-job basis.

**P07** However, where work is done on an agreed total-cost-per-job basis, or the work includes an agreed total cost for component unit replacement, the invoice shall describe the work done on such basis and the total cost for such work.

**P08** (c) Each farm machinery repair shop shall give to each customer, upon request, a written estimated price for labor and parts necessary, on a per-job basis.

**P09** It shall not charge for work done or parts supplied in excess of the estimated price without the
consent of the customer, which shall be obtained at some time after it is determined that the estimated price is insufficient and before the work not included in the estimate is done, or the parts not included in the estimate are supplied.

**P10** Nothing in this section shall be construed to require a farm machinery repair shop to give a written estimated price if the shop does not agree to perform the requested repair.

**P11** (d) Any violation of this section is a misdemeanor.
-/

/-!
## Choices made where the text is open

- If no estimate was given, is any charge allowed? Rules say yes (the cap only applies against a given estimate). A court might read it differently.
- Consent must come after the estimate is found insufficient and before the extra work; the header supplies this as one yes/no field, so the timing is not checked here.
- Invoice rules (P05-P07) and the misdemeanor penalty (P11) are not modelled because the header has no fields for them.
- Whether chargeAllowed should be true or false for a business that is not a farm machinery repair shop (the section simply does not apply) is not stated.
- Whether a shop that declined to perform (P10) but nonetheless gave an estimate is bound by P09 is not addressed.
-/

/-!
## Points a checker marked as unclear or missing

- When no estimate was given, chargeAllowed returns true even if the customer asked for one and the shop should have given it (mustGiveEstimate). P09 caps only 'the estimated price', so with no estimate there is nothing to exceed. This is a fair reading.
- The invoice duties are not modelled: P05 (all work and warranty work invoiced), P06 (a per-job breakdown when there is more than one act of repair), and P07 (the agreed total-cost exception). The code cannot answer whether an invoice complies.
- P11 (any violation is a misdemeanor) is not modelled.
- Customer consent under P09 is a single flag. It does not record how much extra the customer agreed to, so a charge above the consented amount is still allowed.
-/

namespace CaliforniaLaw.CIV.S1718

/-- Facts about one farm machinery repair job (CIV 1718). -/
structure Case where
  /-- True if the business, for compensation, repairs farm machinery (tools and equipment used in operating a farm), on or off its premises (P02, P03). -/
  isFarmMachineryRepairShop : Bool := true
  /-- True if the customer requested a written estimated price (P08). -/
  customerRequestedEstimate : Bool := false
  /-- True if the shop agreed to perform the requested repair (P10). -/
  shopAgreedToPerform : Bool := true
  /-- True if a written estimate was given for the job (P08). -/
  estimateGiven : Bool := false
  /-- Estimated price for labor and parts, in cents (P08). -/
  estimateCents : Nat := 0
  /-- Amount the shop actually charges for the work done and parts supplied, in cents (P09). -/
  chargeCents : Nat := 0
  /-- True if the customer consented to exceeding the estimate at some time after the estimate was determined insufficient and before the extra work or parts (P09). -/
  consentedAfterInsufficiency : Bool := false
  deriving DecidableEq, Repr

/-- Whether the shop must give a written estimate: true means it must. -/
-- "Each farm machinery repair shop shall give to each customer, upon request, a written estimated
-- price for labor and parts necessary, on a per-job basis."
-- "Nothing in this section shall be construed to require a farm machinery repair shop to give a
-- written estimated price if the shop does not agree to perform the requested repair."
def mustGiveEstimate (c : Case) : Bool :=
  c.isFarmMachineryRepairShop && c.customerRequestedEstimate && c.shopAgreedToPerform

/-- Whether the shop's charge is permitted: true means allowed. Does not cover invoice content or the misdemeanor penalty. -/
-- "It shall not charge for work done or parts supplied in excess of the estimated price without
-- the consent of the customer, which shall be obtained at some time after it is determined that
-- the estimated price is insufficient and before the work not included in the estimate is done,
-- or the parts not included in the estimate are supplied."
-- Reading: the cap applies only where an estimate was given; with no estimate there is no
-- "estimated price" to exceed. A charge exactly equal to the estimate is allowed.
def chargeAllowed (c : Case) : Bool :=
  !c.isFarmMachineryRepairShop || !c.estimateGiven ||
    decide (c.chargeCents ≤ c.estimateCents) || c.consentedAfterInsufficiency

#guard mustGiveEstimate { customerRequestedEstimate := true } = true
#guard mustGiveEstimate {} = false
#guard mustGiveEstimate { customerRequestedEstimate := true, shopAgreedToPerform := false } = false
#guard mustGiveEstimate { customerRequestedEstimate := true, isFarmMachineryRepairShop := false } = false
#guard chargeAllowed { estimateGiven := true, estimateCents := 10000, chargeCents := 10000 } = true
#guard chargeAllowed { estimateGiven := true, estimateCents := 10000, chargeCents := 10001 } = false
#guard chargeAllowed { estimateGiven := true, estimateCents := 10000, chargeCents := 9999 } = true
#guard chargeAllowed { estimateGiven := true, estimateCents := 10000, chargeCents := 20000, consentedAfterInsufficiency := true } = true
#guard chargeAllowed { estimateGiven := false, estimateCents := 0, chargeCents := 5000 } = true
#guard chargeAllowed { isFarmMachineryRepairShop := false, estimateGiven := true, chargeCents := 5 } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- requested and shop agrees (P08): estimate given upon request
#guard (mustGiveEstimate {customerRequestedEstimate := true} == true)

-- not requested (P08): only upon request
#guard (mustGiveEstimate {customerRequestedEstimate := false} == false)

-- requested but shop declines job (P08 P10): no estimate needed if shop does not agree to repair
#guard (mustGiveEstimate {customerRequestedEstimate := true, shopAgreedToPerform := false} == false)

-- not a repair shop (P03 P08): duty is on farm machinery repair shops
#guard (mustGiveEstimate {isFarmMachineryRepairShop := false, customerRequestedEstimate := true} == false)

-- charge equals estimate (P09): not in excess of estimate
#guard (chargeAllowed {estimateGiven := true, estimateCents := 10000, chargeCents := 10000} == true)

-- charge one cent over, no consent (P09): excess without consent
#guard (chargeAllowed {estimateGiven := true, estimateCents := 10000, chargeCents := 10001} == false)

-- charge one cent over, consent (P09): consent obtained in proper window
#guard (chargeAllowed {estimateGiven := true, estimateCents := 10000, chargeCents := 10001, consentedAfterInsufficiency := true} == true)

-- charge one cent under (P09): below estimate
#guard (chargeAllowed {estimateGiven := true, estimateCents := 10000, chargeCents := 9999} == true)

-- charge well over, no consent (P09): excess without consent
#guard (chargeAllowed {estimateGiven := true, estimateCents := 10000, chargeCents := 15000} == false)

-- charge well over, consent (P09): consent given
#guard (chargeAllowed {estimateGiven := true, estimateCents := 10000, chargeCents := 15000, consentedAfterInsufficiency := true} == true)

-- no estimate given (P09): no estimated price to exceed
#guard (chargeAllowed {estimateGiven := false, chargeCents := 50000} == true)

-- zero estimate, charge 1 cent (P09): exceeds estimated price without consent
#guard (chargeAllowed {estimateGiven := true, estimateCents := 0, chargeCents := 1} == false)

-- requested and agreed, explicit (P08 P10): all conditions met
#guard (mustGiveEstimate {isFarmMachineryRepairShop := true, customerRequestedEstimate := true, shopAgreedToPerform := true} == true)

end CaliforniaLaw.CIV.S1718
