/-!
# Vehicle Code § 22851.12

Status: **passed**

## The law

Stats. 1998, Ch. 203, Sec. 7 (SB 1650, 1997-98 session). In force from 1999-01-01.

**P01** The lienholder may charge a fee for lien-sale preparations not to exceed seventy dollars ($70) in the case of a vehicle having a value determined to be four thousand dollars ($4,000) or less and not to exceed one hundred dollars ($100) in the case of a vehicle having a value determined to be greater than four thousand dollars ($4,000), from any person who redeems the vehicle prior to disposal or is sold through a lien sale pursuant to this chapter.

**P02** These charges may commence and become part of the possessory lien when the lienholder requests the names and addresses of all persons having an interest in the vehicle from the department.

**P03** Not more than 50 percent of the allowable fee may be charged until the lien sale notifications are mailed to all interested parties and the lienholder or the registration service agent has possession of the required lien processing documents.

**P04** This charge shall not be made in the case of any vehicle redeemed prior to 72 hours from the initial storage.
-/

/-!
## Choices made where the text is open

- "Prior to 72 hours from the initial storage" is read as strictly fewer than 72 hours; exactly 72 hours allows the fee. Please confirm.
- P04 only bars the fee for vehicles redeemed early; a vehicle sold at lien sale within 72 hours is not covered by that bar. Confirm this is intended.
- "Value determined" is taken as the value given in the case; the text does not say who determines it or when.
- Before the department request (P02) the allowed fee is taken as zero ("may commence ... when").
- 50 percent of the cap is computed by integer division; the caps ($70 and $100) are even so no rounding arises.
- Outcome `neither` (vehicle not yet redeemed or sold): P01 lets the fee be charged from a person who redeems or a vehicle that is sold, but P02 says the charge may commence and become part of the possessory lien on the department request. So it is not clear whether the "maximum fee at this point" is 0 or the accrued cap before any outcome.
-/

/-!
## Points a checker marked as unclear or missing

- Outcome.neither returns 0. P01 names the payers as a redeemer or a vehicle sold at lien sale; 'charges may commence and become part of the possessory lien' (P02) could mean the fee accrues before either event. The code models what may be collected, which is a fair reading.
- hoursStoredAtRedemption is a Nat, so fractional hours (e.g. 71.9h) must be floored by the caller. Flooring gives the right answer for 'prior to 72 hours'.
-/

namespace CaliforniaLaw.VEH.S22851_12

/-- What happened to the vehicle (P01, P04). -/
inductive Outcome where
  /-- The vehicle was redeemed before disposal (P01). -/
  | redeemed
  /-- The vehicle was sold through a lien sale under this chapter (P01). -/
  | soldAtLienSale
  /-- Neither redeemed nor sold (P01). -/
  | neither
  deriving DecidableEq, Repr

/-- Facts about one lien-sale vehicle. -/
structure Case where
  /-- Value determined for the vehicle, in cents (P01). $4,000 is 400000. -/
  valueCents : Nat := 0
  /-- Outcome of the vehicle (P01). -/
  outcome : Outcome := Outcome.neither
  /-- Hours from initial storage to redemption; only matters if redeemed (P04). -/
  hoursStoredAtRedemption : Nat := 0
  /-- Lienholder has requested names and addresses of interested persons from the department (P02). -/
  requestedNamesFromDepartment : Bool := false
  /-- Lien sale notifications have been mailed to all interested parties (P03). -/
  notificationsMailed : Bool := false
  /-- Lienholder or registration service agent has possession of the required lien processing documents (P03). -/
  hasLienProcessingDocuments : Bool := false
  deriving DecidableEq, Repr

/-- Maximum lien-sale preparation fee, in cents, that the lienholder may charge at this point
(P01-P04): the cap by value ($70 if value <= $4,000, else $100), zero if not yet commenced
(P02), zero if outcome is neither redeemed nor sold, zero if redeemed before 72 hours, and at most
50 percent of the cap until notifications are mailed AND documents held (P03). Does not cover
other charges or storage fees. -/
/- P01: "not to exceed seventy dollars ($70) in the case of a vehicle having a value determined to be
four thousand dollars ($4,000) or less and not to exceed one hundred dollars ($100) in the case of a
vehicle having a value determined to be greater than four thousand dollars ($4,000), from any person
who redeems the vehicle prior to disposal or is sold through a lien sale"
P02: "These charges may commence ... when the lienholder requests the names and addresses ... from the department."
P03: "Not more than 50 percent of the allowable fee may be charged until the lien sale notifications are
mailed to all interested parties and the lienholder or the registration service agent has possession of
the required lien processing documents."
P04: "This charge shall not be made in the case of any vehicle redeemed prior to 72 hours from the initial storage."
Reading: exactly 72 hours is not "prior to 72 hours", so the fee is allowed. "and" in P03: both needed for the full fee. -/
def maxPrepFeeCents (c : Case) : Nat :=
  let cap : Nat := if c.valueCents ≤ 400000 then 7000 else 10000
  let outcomeOk : Bool :=
    match c.outcome with
    | Outcome.redeemed => decide (72 ≤ c.hoursStoredAtRedemption)
    | Outcome.soldAtLienSale => true
    | Outcome.neither => false
  if c.requestedNamesFromDepartment && outcomeOk then
    (if c.notificationsMailed && c.hasLienProcessingDocuments then cap else cap / 2)
  else 0

#guard maxPrepFeeCents { valueCents := 400000, outcome := Outcome.soldAtLienSale, requestedNamesFromDepartment := true, notificationsMailed := true, hasLienProcessingDocuments := true } == 7000
#guard maxPrepFeeCents { valueCents := 400001, outcome := Outcome.soldAtLienSale, requestedNamesFromDepartment := true, notificationsMailed := true, hasLienProcessingDocuments := true } == 10000
#guard maxPrepFeeCents { valueCents := 399999, outcome := Outcome.soldAtLienSale, requestedNamesFromDepartment := true, notificationsMailed := true, hasLienProcessingDocuments := true } == 7000
#guard maxPrepFeeCents { valueCents := 400000, outcome := Outcome.soldAtLienSale, requestedNamesFromDepartment := true } == 3500
#guard maxPrepFeeCents { valueCents := 500000, outcome := Outcome.soldAtLienSale, requestedNamesFromDepartment := true, notificationsMailed := true } == 5000
#guard maxPrepFeeCents { valueCents := 500000, outcome := Outcome.soldAtLienSale, requestedNamesFromDepartment := true, hasLienProcessingDocuments := true } == 5000
#guard maxPrepFeeCents { outcome := Outcome.redeemed, hoursStoredAtRedemption := 71, requestedNamesFromDepartment := true, notificationsMailed := true, hasLienProcessingDocuments := true } == 0
#guard maxPrepFeeCents { outcome := Outcome.redeemed, hoursStoredAtRedemption := 72, requestedNamesFromDepartment := true, notificationsMailed := true, hasLienProcessingDocuments := true } == 7000
#guard maxPrepFeeCents { outcome := Outcome.neither, requestedNamesFromDepartment := true, notificationsMailed := true, hasLienProcessingDocuments := true } == 0
#guard maxPrepFeeCents { outcome := Outcome.soldAtLienSale, notificationsMailed := true, hasLienProcessingDocuments := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- sold, value exactly $4,000, all steps done (P01 P02 P03): $4,000 or less: cap $70
#guard (maxPrepFeeCents {valueCents := 400000, outcome := Outcome.soldAtLienSale, requestedNamesFromDepartment := true, notificationsMailed := true, hasLienProcessingDocuments := true} == 7000)

-- sold, value $4,000.01, all steps done (P01 P02 P03): greater than $4,000: cap $100
#guard (maxPrepFeeCents {valueCents := 400001, outcome := Outcome.soldAtLienSale, requestedNamesFromDepartment := true, notificationsMailed := true, hasLienProcessingDocuments := true} == 10000)

-- sold, value $3,999.99, all steps done (P01 P02 P03): under $4,000: cap $70
#guard (maxPrepFeeCents {valueCents := 399999, outcome := Outcome.soldAtLienSale, requestedNamesFromDepartment := true, notificationsMailed := true, hasLienProcessingDocuments := true} == 7000)

-- sold, $4,000, mailed but no documents (P01 P02 P03): 50 percent of $70 until both mailed and documents held
#guard (maxPrepFeeCents {valueCents := 400000, outcome := Outcome.soldAtLienSale, requestedNamesFromDepartment := true, notificationsMailed := true, hasLienProcessingDocuments := false} == 3500)

-- sold, $5,000, documents but not mailed (P01 P02 P03): 50 percent of $100
#guard (maxPrepFeeCents {valueCents := 500000, outcome := Outcome.soldAtLienSale, requestedNamesFromDepartment := true, notificationsMailed := false, hasLienProcessingDocuments := true} == 5000)

-- sold, $5,000, neither mailed nor documents (P01 P02 P03): 50 percent of $100
#guard (maxPrepFeeCents {valueCents := 500000, outcome := Outcome.soldAtLienSale, requestedNamesFromDepartment := true} == 5000)

-- names not yet requested (P01 P02): charges commence only on the request to the department
#guard (maxPrepFeeCents {valueCents := 500000, outcome := Outcome.soldAtLienSale, requestedNamesFromDepartment := false, notificationsMailed := true, hasLienProcessingDocuments := true} == 0)

-- redeemed at 71 hours, high value (P01 P04): redeemed prior to 72 hours: no charge
#guard (maxPrepFeeCents {valueCents := 500000, outcome := Outcome.redeemed, hoursStoredAtRedemption := 71, requestedNamesFromDepartment := true, notificationsMailed := true, hasLienProcessingDocuments := true} == 0)

-- redeemed at exactly 72 hours (P01 P04): 72 hours is not prior to 72 hours
#guard (maxPrepFeeCents {valueCents := 500000, outcome := Outcome.redeemed, hoursStoredAtRedemption := 72, requestedNamesFromDepartment := true, notificationsMailed := true, hasLienProcessingDocuments := true} == 10000)

-- redeemed at 73 hours, low value (P01 P04): after 72 hours, $70 cap
#guard (maxPrepFeeCents {valueCents := 100000, outcome := Outcome.redeemed, hoursStoredAtRedemption := 73, requestedNamesFromDepartment := true, notificationsMailed := true, hasLienProcessingDocuments := true} == 7000)

-- redeemed at 72 hours, $4,000, nothing mailed (P01 P03 P04): half of $70 before mailing and documents
#guard (maxPrepFeeCents {valueCents := 400000, outcome := Outcome.redeemed, hoursStoredAtRedemption := 72, requestedNamesFromDepartment := true} == 3500)

-- redeemed at 71 hours, half stage (P03 P04): 72-hour bar wins over the 50 percent allowance
#guard (maxPrepFeeCents {valueCents := 400000, outcome := Outcome.redeemed, hoursStoredAtRedemption := 71, requestedNamesFromDepartment := true} == 0)

-- redeemed late but names not requested (P02 P04): charge never commenced
#guard (maxPrepFeeCents {valueCents := 400000, outcome := Outcome.redeemed, hoursStoredAtRedemption := 100, requestedNamesFromDepartment := false, notificationsMailed := true, hasLienProcessingDocuments := true} == 0)

-- sold, hours field irrelevant (P01 P04): 72-hour rule is only for redeemed vehicles
#guard (maxPrepFeeCents {valueCents := 400001, outcome := Outcome.soldAtLienSale, hoursStoredAtRedemption := 10, requestedNamesFromDepartment := true, notificationsMailed := true, hasLienProcessingDocuments := true} == 10000)

-- sold, value zero (P01 P03): $0 is $4,000 or less
#guard (maxPrepFeeCents {valueCents := 0, outcome := Outcome.soldAtLienSale, requestedNamesFromDepartment := true, notificationsMailed := true, hasLienProcessingDocuments := true} == 7000)

end CaliforniaLaw.VEH.S22851_12
