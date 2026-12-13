/-!
# Civil Code § 1738.7

Status: **passed**

## The law

Stats. 1975, Ch. 953. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** A work of fine art received as a consignment shall remain trust property, notwithstanding the subsequent purchase thereof by the consignee directly or indirectly for the consignee’s own account until the price is paid in full to the consignor.

**P02** If such work is thereafter resold to a bona fide purchaser before the consignor has been paid in full, the proceeds of the resale received by the consignee shall constitute funds held in trust for the benefit of the consignor to the extent necessary to pay any balance still due to the consignor and such trusteeship shall continue until the fiduciary obligation of the consignee with respect to such transaction is discharged in
full.
-/

/-!
## Choices made where the text is open

- Does "such work is thereafter resold" in P02 require that the consignee first bought the work (consigneePurchased)? I did not require it; any resale to a bona fide purchaser of a consigned work before full payment creates the trust on proceeds.
- Is the work itself still trust property after resale to a bona fide purchaser? The text is silent; I did not end trust status on resale (workIsTrustProperty depends only on consignment and payment).
- For a consignment where the consignee never bought the work, what does "price is paid in full" mean for P01? I used the paidInFull flag the same way.
- The trust amount is the lesser of the proceeds and the balance due ("to the extent necessary"); I assume paidInFull and balanceDueCents agree.
- Header gap: no field marks whether the work is "fine art" under the Civil Code definitions; I assume receivedOnConsignment implies it.
- Resale to a bona fide purchaser when the consignee never bought the work: "such work" may refer only to a work the consignee bought.
- Whether the work itself is still trust property after it is resold to a bona fide purchaser.
- A work not bought by the consignee with paidInFull true: "until the price is paid in full" is tied to the consignee's purchase.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'If such work is thereafter resold' could mean a resale after the consignee's own purchase only. The code applies P02 to any resale of the consigned work to a bona fide purchaser, which is a fair reading.
- paidInFull is a current-state flag. P02 asks whether the consignor was paid in full before the resale. Payment after the resale is handled only through balanceDue and the discharged flag.
-/

namespace CaliforniaLaw.CIV.S1738_7

/-- One consigned work of fine art and its sale (CIV 1738.7). -/
structure Case where
  /-- The work of fine art was received by the consignee as a consignment (P01). -/
  receivedOnConsignment : Bool := true
  /-- Consignee later bought the work, directly or indirectly, for the consignee's own account (P01). -/
  consigneePurchased : Bool := false
  /-- The price owed to the consignor has been paid in full (P01, P02). -/
  paidInFull : Bool := false
  /-- Balance still due to the consignor, in cents (P02). 0 if none. -/
  balanceDueCents : Nat := 0
  /-- The work was resold to a bona fide purchaser (P02). -/
  resoldToBonaFidePurchaser : Bool := false
  /-- Proceeds of the resale received by the consignee, in cents (P02). -/
  proceedsReceivedCents : Nat := 0
  /-- The consignee's fiduciary obligation for this transaction has been fully discharged (P02). -/
  fiduciaryObligationDischarged : Bool := false
  deriving DecidableEq, Repr

/-- True if the work itself is still trust property (P01). Does not cover resale proceeds. -/
/- P01: "A work of fine art received as a consignment shall remain trust property, notwithstanding the subsequent purchase thereof by the consignee directly or indirectly for the consignee's own account until the price is paid in full to the consignor."
   Reading: the consignee's purchase does not end trust status; only full payment does. -/
def workIsTrustProperty (c : Case) : Bool :=
  c.receivedOnConsignment && !c.paidInFull

/-- Amount, in cents, of the resale proceeds held in trust for the consignor (P02). Does not cover the work itself or any other remedy. -/
/- P02: "If such work is thereafter resold to a bona fide purchaser before the consignor has been paid in full, the proceeds of the resale received by the consignee shall constitute funds held in trust for the benefit of the consignor to the extent necessary to pay any balance still due to the consignor and such trusteeship shall continue until the fiduciary obligation of the consignee with respect to such transaction is discharged in full."
   Reading: trust amount is the lesser of the proceeds and the balance due; zero once the obligation is discharged. -/
def proceedsHeldInTrustCents (c : Case) : Nat :=
  if c.receivedOnConsignment && c.resoldToBonaFidePurchaser && !c.paidInFull &&
      !c.fiduciaryObligationDischarged then
    min c.proceedsReceivedCents c.balanceDueCents
  else 0

#guard workIsTrustProperty {} = true
#guard workIsTrustProperty { consigneePurchased := true } = true
#guard workIsTrustProperty { consigneePurchased := true, paidInFull := true } = false
#guard workIsTrustProperty { receivedOnConsignment := false } = false
#guard proceedsHeldInTrustCents { resoldToBonaFidePurchaser := true, proceedsReceivedCents := 10000, balanceDueCents := 6000 } = 6000
#guard proceedsHeldInTrustCents { resoldToBonaFidePurchaser := true, proceedsReceivedCents := 5000, balanceDueCents := 6000 } = 5000
#guard proceedsHeldInTrustCents { resoldToBonaFidePurchaser := true, proceedsReceivedCents := 6000, balanceDueCents := 6000 } = 6000
#guard proceedsHeldInTrustCents { resoldToBonaFidePurchaser := true, proceedsReceivedCents := 10000, balanceDueCents := 0 } = 0
#guard proceedsHeldInTrustCents { resoldToBonaFidePurchaser := true, paidInFull := true, proceedsReceivedCents := 10000, balanceDueCents := 6000 } = 0
#guard proceedsHeldInTrustCents { resoldToBonaFidePurchaser := true, fiduciaryObligationDischarged := true, proceedsReceivedCents := 10000, balanceDueCents := 6000 } = 0
#guard proceedsHeldInTrustCents { resoldToBonaFidePurchaser := false, proceedsReceivedCents := 10000, balanceDueCents := 6000 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- consigned work, nothing else (P01): a work received on consignment remains trust property
#guard (workIsTrustProperty {} == true)

-- consignee bought it, not paid (P01): remains trust property notwithstanding the purchase, until paid in full
#guard (workIsTrustProperty {consigneePurchased := true, paidInFull := false} == true)

-- consignee bought it, balance outstanding (P01): not yet paid in full
#guard (workIsTrustProperty {consigneePurchased := true, paidInFull := false, balanceDueCents := 1000} == true)

-- consignee bought it, paid in full (P01): trust status lasts until the price is paid in full
#guard (workIsTrustProperty {consigneePurchased := true, paidInFull := true} == false)

-- not received on consignment (P01): the rule covers only consigned works
#guard (workIsTrustProperty {receivedOnConsignment := false} == false)

-- not consigned, purchased, unpaid (P01): not consigned
#guard (workIsTrustProperty {receivedOnConsignment := false, consigneePurchased := true} == false)

-- resale proceeds exceed balance (P02): held in trust only to the extent needed to pay the balance
#guard (proceedsHeldInTrustCents {consigneePurchased := true, resoldToBonaFidePurchaser := true, balanceDueCents := 60000, proceedsReceivedCents := 100000} == 60000)

-- proceeds less than balance (P02): all proceeds received are held in trust
#guard (proceedsHeldInTrustCents {consigneePurchased := true, resoldToBonaFidePurchaser := true, balanceDueCents := 60000, proceedsReceivedCents := 40000} == 40000)

-- proceeds equal balance (P02): exactly the balance
#guard (proceedsHeldInTrustCents {consigneePurchased := true, resoldToBonaFidePurchaser := true, balanceDueCents := 50000, proceedsReceivedCents := 50000} == 50000)

-- proceeds one cent over balance (P02): capped at balance
#guard (proceedsHeldInTrustCents {consigneePurchased := true, resoldToBonaFidePurchaser := true, balanceDueCents := 60000, proceedsReceivedCents := 60001} == 60000)

-- proceeds one cent under balance (P02): limited by proceeds received
#guard (proceedsHeldInTrustCents {consigneePurchased := true, resoldToBonaFidePurchaser := true, balanceDueCents := 60000, proceedsReceivedCents := 59999} == 59999)

-- not resold (P02): no resale, no proceeds trust
#guard (proceedsHeldInTrustCents {consigneePurchased := true, resoldToBonaFidePurchaser := false, balanceDueCents := 60000, proceedsReceivedCents := 100000} == 0)

-- resold after payment in full (P02): applies only if resold before consignor paid in full
#guard (proceedsHeldInTrustCents {consigneePurchased := true, paidInFull := true, resoldToBonaFidePurchaser := true, balanceDueCents := 0, proceedsReceivedCents := 100000} == 0)

-- fiduciary obligation discharged (P02): trusteeship continues only until the obligation is discharged in full
#guard (proceedsHeldInTrustCents {consigneePurchased := true, resoldToBonaFidePurchaser := true, balanceDueCents := 60000, proceedsReceivedCents := 100000, fiduciaryObligationDischarged := true} == 0)

-- not consigned work resold (P01 P02): applies only to a consigned work
#guard (proceedsHeldInTrustCents {receivedOnConsignment := false, consigneePurchased := true, resoldToBonaFidePurchaser := true, balanceDueCents := 60000, proceedsReceivedCents := 100000} == 0)

end CaliforniaLaw.CIV.S1738_7
