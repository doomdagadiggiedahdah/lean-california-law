/-!
# Civil Code § 1694.8

Status: **passed**

## The law

Stats. 1989, Ch. 138, Sec. 2 (AB 320, 1989-90 session). In force from 1990-01-01.

**P01** Every weight loss contract shall contain language providing that:

**P02** (a) If by reason of death or disability the buyer is unable to receive all services for which the buyer has contracted, the buyer and the buyer’s estate may elect to be relieved of the obligation to make payments for services other than those received before death or the onset of disability, except as provided in paragraph (3).

**P03** (1) If the buyer has prepaid any amount for services, so much of the amount prepaid that is allocable to services that the buyer has
not received shall be promptly refunded to the buyer or his or her representative.

**P04** (2) “Disability” means a condition which precludes the buyer from physically using the services specified in the contract during the term of disability and the condition is verified in writing by a physician designated and remunerated by the buyer.

**P05** The written verification of the physician shall be presented to the seller.

**P06** (3) If the physician determines that the duration of the disability will be less than six months, the seller may extend the term of the contract for a period of six months at no additional charge to the buyer in lieu of cancellation.

**P07** (b) If the buyer relocates his or her primary residence further than 50 miles from the weight loss center and is unable to transfer the contract to a comparable facility, the buyer may
elect to be relieved of the obligation to make payment for services other than those received prior to that relocation, and if the buyer has prepaid any amount for weight loss services, so much of the amount prepaid that is allocable to services that the buyer has not received shall be promptly refunded to the buyer.

**P08** A buyer who elects to be relieved of further obligation pursuant to this subdivision may be charged a predetermined fee not to exceed one hundred dollars ($100) or, if more than half the life of the contract has expired, a predetermined fee not to exceed fifty dollars ($50).
-/

/-!
## Choices made where the text is open

- P06: the "except as provided in paragraph (3)" — I read it as removing relief only when the disability is under six months AND the seller actually extends the term. Is the buyer instead barred whenever the seller may extend?
- P08: "more than half the life of the contract has expired" — I used strictly more than half (exactly half gives the $100 cap).
- P08: the header has predeterminedFeeCents but the function only returns the cap; whether a fee over the cap is void is not modelled.
- P01 requires the contract to "contain language"; I model the content of the language, not whether a given contract contains it.
- P03: refund is applied for death, disability and relocation alike; P03 sits under subdivision (a) so its application to relocation relies on P07's own refund clause.
- P02: whether a refund is due when the buyer does not elect relief is not stated; I return 0.
- Disability verified by the buyer's physician but the written verification was never presented to the seller (P05): the section says it "shall be presented" but does not say whether relief depends on it.
- Physician finds disability under six months but the seller has not (yet) chosen whether to extend: whether the buyer's election is effective before the seller decides (P06).
- Death or disability refund (P03) when the buyer/estate has not elected relief: whether the refund is tied to the election.
-/

/-!
## Points a checker marked as unclear or missing

- P08's 'this subdivision' is read as (b) only, so no fee cap is computed for death or disability. This fits where P08 sits in the text.
- P08 does not say when 'more than half the life' is measured (at relocation or at election). The code uses time of relocation.
- P05 ('shall be presented') is treated as a condition of disability relief. This is a fair reading.
- Reason is a single value, so a buyer who is both disabled and relocated can only be evaluated under one ground at a time.
-/

namespace CaliforniaLaw.CIV.S1694_8

/-- Reason the buyer seeks relief (P02, P07). -/
inductive Reason where
  /-- None. -/
  | none
  /-- Death of the buyer (P02). -/
  | death
  /-- Disability of the buyer (P02). -/
  | disability
  /-- Relocation of primary residence (P07). -/
  | relocation
  deriving DecidableEq, Repr

/-- A weight loss contract and the buyer's election for relief. -/
structure Case where
  /-- The reason for relief (P02, P07). -/
  reason : Reason := Reason.none
  /-- The buyer (or estate) elects to be relieved of further payment obligations (P02, P07). -/
  buyerElects : Bool := false
  /-- By reason of death or disability the buyer cannot receive all contracted services (P02). -/
  unableToReceiveAllServices : Bool := false
  /-- Disability precludes the buyer from physically using the contracted services during its term (P04). -/
  disabilityPrecludesUse : Bool := false
  /-- The disability is verified in writing by a physician designated and paid by the buyer (P04). -/
  verifiedByBuyersPhysician : Bool := false
  /-- The physician's written verification was presented to the seller (P05). -/
  verificationPresented : Bool := false
  /-- The physician determines the disability will last less than six months (P06). -/
  disabilityUnderSixMonths : Bool := false
  /-- The seller extends the contract six months at no charge in lieu of cancellation (P06). -/
  sellerExtends : Bool := false
  /-- Distance in miles from the weight loss center to the buyer's new primary residence (P07). -/
  relocationMiles : Nat := 0
  /-- The buyer can transfer the contract to a comparable facility (P07). -/
  canTransfer : Bool := false
  /-- Total life of the contract in days (P08). -/
  termDays : Nat := 0
  /-- Days of the contract elapsed at the time of relocation (P08). -/
  daysElapsed : Nat := 0
  /-- Amount prepaid that is allocable to services not received, in cents (P03, P07). -/
  unusedPrepaidCents : Nat := 0
  /-- Predetermined fee the seller wants to charge on relocation, in cents (P08). -/
  predeterminedFeeCents : Nat := 0
  deriving DecidableEq, Repr

-- P02 (a) "If by reason of death or disability the buyer is unable to receive all services
-- for which the buyer has contracted, the buyer and the buyer's estate may elect to be
-- relieved of the obligation to make payments for services other than those received before
-- death or the onset of disability, except as provided in paragraph (3)."
/-- Helper: relief by death (P02). -/
def deathApplies (c : Case) : Bool :=
  c.reason == Reason.death && c.buyerElects && c.unableToReceiveAllServices

-- P04 "'Disability' means a condition which precludes the buyer from physically using the
-- services ... and the condition is verified in writing by a physician designated and
-- remunerated by the buyer." P05 "The written verification of the physician shall be
-- presented to the seller." P06 "If the physician determines that the duration of the
-- disability will be less than six months, the seller may extend the term of the contract for
-- a period of six months at no additional charge to the buyer in lieu of cancellation."
-- Plainest reading: the paragraph (3) exception removes relief only if the seller actually extends.
/-- Helper: relief by disability (P02, P04, P05, P06). -/
def disabilityApplies (c : Case) : Bool :=
  c.reason == Reason.disability && c.buyerElects && c.unableToReceiveAllServices &&
  c.disabilityPrecludesUse && c.verifiedByBuyersPhysician && c.verificationPresented &&
  !(c.disabilityUnderSixMonths && c.sellerExtends)

-- P07 (b) "If the buyer relocates his or her primary residence further than 50 miles from the
-- weight loss center and is unable to transfer the contract to a comparable facility, the
-- buyer may elect to be relieved of the obligation to make payment for services other than
-- those received prior to that relocation..."
/-- Helper: relief by relocation (P07). -/
def relocationApplies (c : Case) : Bool :=
  c.reason == Reason.relocation && c.buyerElects &&
  decide (c.relocationMiles > 50) && !c.canTransfer

/-- 1 if the buyer is relieved of payment for services other than those received before death, disability onset or relocation; else 0. -/
def relievedOfPayments (c : Case) : Nat :=
  if deathApplies c || disabilityApplies c || relocationApplies c then 1 else 0

/-- Cents of prepaid amount allocable to unreceived services that must be promptly refunded when relief applies; 0 otherwise. -/
-- P03 "so much of the amount prepaid that is allocable to services that the buyer has not
-- received shall be promptly refunded to the buyer or his or her representative." (also P07)
def refundDueCents (c : Case) : Nat :=
  if relievedOfPayments c == 1 then c.unusedPrepaidCents else 0

/-- Maximum cents the seller may charge on a relocation election: 10000, or 5000 if more than half the contract life has expired; 0 if relocation relief does not apply. Does NOT cover death or disability. -/
-- P08 "may be charged a predetermined fee not to exceed one hundred dollars ($100) or, if more
-- than half the life of the contract has expired, a predetermined fee not to exceed fifty
-- dollars ($50)." More than half: 2 * elapsed > term; exactly half gives the $100 cap.
def maxRelocationFeeCents (c : Case) : Nat :=
  if relocationApplies c then
    (if c.termDays < 2 * c.daysElapsed then 5000 else 10000)
  else 0

def reloc : Case :=
  { reason := Reason.relocation, buyerElects := true, relocationMiles := 51,
    termDays := 100, daysElapsed := 10, unusedPrepaidCents := 20000 }

#guard relievedOfPayments reloc == 1
#guard relievedOfPayments { reloc with relocationMiles := 50 } == 0
#guard relievedOfPayments { reloc with canTransfer := true } == 0
#guard maxRelocationFeeCents { reloc with daysElapsed := 50 } == 10000
#guard maxRelocationFeeCents { reloc with daysElapsed := 51 } == 5000
#guard maxRelocationFeeCents { reloc with relocationMiles := 50 } == 0
#guard refundDueCents reloc == 20000
#guard relievedOfPayments { reason := Reason.death, buyerElects := true, unableToReceiveAllServices := true } == 1
#guard relievedOfPayments { reason := Reason.death, buyerElects := false, unableToReceiveAllServices := true } == 0
#guard relievedOfPayments { reason := Reason.disability, buyerElects := true, unableToReceiveAllServices := true, disabilityPrecludesUse := true, verifiedByBuyersPhysician := true, verificationPresented := true } == 1
#guard relievedOfPayments { reason := Reason.disability, buyerElects := true, unableToReceiveAllServices := true, disabilityPrecludesUse := true, verifiedByBuyersPhysician := true, verificationPresented := false } == 0
#guard relievedOfPayments { reason := Reason.disability, buyerElects := true, unableToReceiveAllServices := true, disabilityPrecludesUse := true, verifiedByBuyersPhysician := true, verificationPresented := true, disabilityUnderSixMonths := true, sellerExtends := true } == 0
#guard refundDueCents { reason := Reason.death, buyerElects := false, unusedPrepaidCents := 500 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- death, elects (P02): death; buyer's estate may elect relief
#guard (relievedOfPayments {reason := Reason.death, buyerElects := true, unableToReceiveAllServices := true} == 1)

-- death, refund (P02 P03): prepaid amount allocable to unreceived services refunded
#guard (refundDueCents {reason := Reason.death, buyerElects := true, unableToReceiveAllServices := true, unusedPrepaidCents := 25000} == 25000)

-- death, no election (P02): relief is by election
#guard (relievedOfPayments {reason := Reason.death, buyerElects := false, unableToReceiveAllServices := true} == 0)

-- death, able to receive services (P02): requires inability to receive all services by reason of death
#guard (relievedOfPayments {reason := Reason.death, buyerElects := true, unableToReceiveAllServices := false} == 0)

-- no reason (P02 P07): no death, disability or relocation
#guard (relievedOfPayments {reason := Reason.none, buyerElects := true, unableToReceiveAllServices := true, relocationMiles := 100} == 0)

-- disability fully verified (P02 P04 P05): disability as defined, verified and presented
#guard (relievedOfPayments {reason := Reason.disability, buyerElects := true, unableToReceiveAllServices := true, disabilityPrecludesUse := true, verifiedByBuyersPhysician := true, verificationPresented := true} == 1)

-- disability refund (P03): unused prepaid refunded
#guard (refundDueCents {reason := Reason.disability, buyerElects := true, unableToReceiveAllServices := true, disabilityPrecludesUse := true, verifiedByBuyersPhysician := true, verificationPresented := true, unusedPrepaidCents := 12345} == 12345)

-- disability not physician-verified (P04): disability definition requires physician written verification
#guard (relievedOfPayments {reason := Reason.disability, buyerElects := true, unableToReceiveAllServices := true, disabilityPrecludesUse := true, verifiedByBuyersPhysician := false, verificationPresented := true} == 0)

-- condition does not preclude use (P04): not a disability as defined
#guard (relievedOfPayments {reason := Reason.disability, buyerElects := true, unableToReceiveAllServices := true, disabilityPrecludesUse := false, verifiedByBuyersPhysician := true, verificationPresented := true} == 0)

-- short disability, seller extends (P02 P06): seller extends six months in lieu of cancellation
#guard (relievedOfPayments {reason := Reason.disability, buyerElects := true, unableToReceiveAllServices := true, disabilityPrecludesUse := true, verifiedByBuyersPhysician := true, verificationPresented := true, disabilityUnderSixMonths := true, sellerExtends := true} == 0)

-- short disability, seller extends, no refund (P02 P06): no relief, so no refund
#guard (refundDueCents {reason := Reason.disability, buyerElects := true, unableToReceiveAllServices := true, disabilityPrecludesUse := true, verifiedByBuyersPhysician := true, verificationPresented := true, disabilityUnderSixMonths := true, sellerExtends := true, unusedPrepaidCents := 20000} == 0)

-- relocation 51 miles (P07): further than 50 miles, cannot transfer
#guard (relievedOfPayments {reason := Reason.relocation, buyerElects := true, relocationMiles := 51, canTransfer := false} == 1)

-- relocation exactly 50 miles (P07): 50 miles is not further than 50
#guard (relievedOfPayments {reason := Reason.relocation, buyerElects := true, relocationMiles := 50, canTransfer := false} == 0)

-- relocation 49 miles (P07): not further than 50 miles
#guard (relievedOfPayments {reason := Reason.relocation, buyerElects := true, relocationMiles := 49, canTransfer := false} == 0)

-- relocation can transfer (P07): relief only if unable to transfer
#guard (relievedOfPayments {reason := Reason.relocation, buyerElects := true, relocationMiles := 200, canTransfer := true} == 0)

-- relocation refund (P07): unused prepaid refunded
#guard (refundDueCents {reason := Reason.relocation, buyerElects := true, relocationMiles := 51, unusedPrepaidCents := 30000} == 30000)

-- relocation 50 miles no refund (P07): relief does not apply
#guard (refundDueCents {reason := Reason.relocation, buyerElects := true, relocationMiles := 50, unusedPrepaidCents := 30000} == 0)

-- fee exactly half expired (P08): half is not more than half: $100 cap
#guard (maxRelocationFeeCents {reason := Reason.relocation, buyerElects := true, relocationMiles := 51, termDays := 100, daysElapsed := 50} == 10000)

-- fee one day over half (P08): more than half expired: $50 cap
#guard (maxRelocationFeeCents {reason := Reason.relocation, buyerElects := true, relocationMiles := 51, termDays := 100, daysElapsed := 51} == 5000)

-- fee one day under half (P08): $100 cap
#guard (maxRelocationFeeCents {reason := Reason.relocation, buyerElects := true, relocationMiles := 51, termDays := 100, daysElapsed := 49} == 10000)

-- fee odd term just over half (P08): 51 > 50.5
#guard (maxRelocationFeeCents {reason := Reason.relocation, buyerElects := true, relocationMiles := 80, termDays := 101, daysElapsed := 51} == 5000)

-- fee odd term just under half (P08): 50 < 50.5
#guard (maxRelocationFeeCents {reason := Reason.relocation, buyerElects := true, relocationMiles := 80, termDays := 101, daysElapsed := 50} == 10000)

-- fee when relocation relief not available (P07 P08): no relocation relief
#guard (maxRelocationFeeCents {reason := Reason.relocation, buyerElects := true, relocationMiles := 50, termDays := 100, daysElapsed := 10} == 0)

end CaliforniaLaw.CIV.S1694_8
