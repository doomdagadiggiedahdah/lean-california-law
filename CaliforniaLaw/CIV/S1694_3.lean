/-!
# Civil Code § 1694.3

Status: **passed**

## The law

Stats. 2017, Ch. 578, Sec. 4 (AB 314, 2017-18 session). In force from 2018-01-01.

**P01** (a) Every dating service contract shall contain language providing that:

**P02** (1) If by reason of death or disability the buyer is unable to receive all services for which the buyer has contracted, the buyer and the buyer’s estate may elect to be relieved of the obligation to make payments for services other than those received before death or the onset of
disability, except as provided in paragraph (4).

**P03** (2) If the buyer has prepaid any amount for services, so much of the amount prepaid that is allocable to services that the buyer has not received shall be promptly refunded to the buyer or his or her representative.

**P04** (3) “Disability” means a condition which precludes the buyer from physically using the services specified in the contract during the term of disability and the condition is verified in writing by a physician designated and remunerated by the buyer.

**P05** The written verification of the physician shall be presented to the seller.

**P06** (4) If the physician determines that the duration of the disability will be less than six months, the seller may extend the term of the contract for a period of six months at no additional charge to the buyer in lieu of cancellation.

**P07** (b) (1) If the buyer relocates his or her primary residence further than 50 miles from the dating service office and is unable to transfer the contract to a comparable facility, the buyer may elect to be relieved of the obligation to make payment for services other than those received prior to that relocation, and if the buyer has prepaid any amount for dating services, so much of the amount prepaid that is allocable to services that the buyer has not received shall be promptly refunded to the buyer.

**P08** A buyer who elects to be relieved of further obligation pursuant to this subdivision may be charged a predetermined fee not to exceed one hundred dollars ($100) or, if more than half the life of the contract has expired, a predetermined fee not to exceed fifty dollars ($50).

**P09** (2) Paragraph (1) shall not apply to online dating services that are generally available to
users on a regional, national, or global basis.

**P10** (c) In addition to any other requirements, online dating services shall also maintain both of the following features:

**P11** (1) A reference or link to dating safety awareness information that includes, at a minimum, a list or descriptions of safety measures reasonably aimed at increasing awareness of safer dating practices.

**P12** (2) A means to report issues or concerns relating to the behavior of other users of the online dating service arising out of their use of the service.
-/

/-!
## Choices made where the text is open

- "Death or disability" relief is modelled as needing the buyer's (or estate's) election, as the text says "may elect".
- Whether the seller's six-month extension is a choice by the seller that then blocks cancellation is unclear. I model it as: if the seller elected the extension for a verified disability under six months, disability relief is not available.
- A physician duration of exactly six months is not "less than six months", so no extension.
- The relocation fee when no fee was predetermined is modelled as zero (the text only allows a predetermined fee).
- The "more than half the life of the contract" fee test uses the given flag only. How life and expiry are measured is left to a person.
- Header gap: there are no facts on whether the contract actually contains the required language (P01), or on the online-service safety features (P10-P12). Those pieces are not modelled.
- For a disabled buyer, the section does not say whether relief covers services after the disability ends. I only model relief for unreceived services.
- Whether the P03 refund of prepaid amounts on death or disability requires the buyer or estate to have elected relief: P03 itself does not mention an election.
- Whether the seller may use the P06 extension when the disability is verified but the physician has not determined a duration (physicianDurationMonths = none).
- When the buyer both died or became disabled and also relocated, whether the P08 relocation fee may be charged.
- Whether a buyer whose disability lasts under six months is relieved if the seller extends the term but the buyer still cannot use the services during the extended term.
-/

/-!
## Points a checker marked as unclear or missing

- P03 refund is written without an express election condition; the code pays the refund only once the buyer/estate has elected relief (P02). Reading (a)(2) as part of the relief scheme is fair.
- P05 (presentation to seller) is folded into the definition of disability as a condition of relief; P04's text defines disability by the condition plus written physician verification only. Fair reading since P05 is mandatory.
- with no predetermined fee the code caps the relocation fee at 0 (P08 permits only a predetermined fee). Fair.
-/

namespace CaliforniaLaw.CIV.S1694_3

/-- A dating service contract and the buyer's circumstances. -/
structure Case where
  /-- The service is an online dating service generally available to users on a regional, national
  or global basis (P09). -/
  isOnlineRegionalNationalGlobal : Bool := false
  /-- The buyer died and so cannot receive all contracted services (P02). -/
  buyerDied : Bool := false
  /-- The buyer has a disability and so cannot receive all contracted services (P02, P04). -/
  buyerDisabled : Bool := false
  /-- The disability precludes physical use of the services during its term and is verified in writing
  by a physician designated and paid by the buyer, and the writing was presented to the seller
  (P04, P05). -/
  disabilityVerifiedAndPresented : Bool := false
  /-- Physician's determined duration of the disability in months, if determined (P06). -/
  physicianDurationMonths : Option Nat := none
  /-- The seller elected to extend the contract six months at no charge in lieu of cancellation (P06). -/
  sellerElectedExtension : Bool := false
  /-- Distance in miles of the buyer's NEW primary residence from the dating service office (not the
  distance moved) (P07). -/
  newResidenceMilesFromOffice : Nat := 0
  /-- The buyer relocated their primary residence (P07). -/
  buyerRelocated : Bool := false
  /-- The buyer is unable to transfer the contract to a comparable facility (P07). -/
  cannotTransferContract : Bool := false
  /-- The contract sets a relocation fee in advance (predetermined) (P08). -/
  relocationFeePredetermined : Bool := false
  /-- More than half the life of the contract has expired at the time of relief (P08). -/
  moreThanHalfTermExpired : Bool := false
  /-- Buyer (or estate) has elected to be relieved of payment obligations (P02, P07). -/
  buyerElectedRelief : Bool := false
  /-- Amount, in cents, of prepaid money allocable to services the buyer has not received (P03, P07). -/
  unreceivedPrepaidCents : Nat := 0
  deriving DecidableEq, Repr

-- "(b)(1) If the buyer relocates his or her primary residence further than 50 miles from the dating
-- service office and is unable to transfer the contract to a comparable facility ... (2) Paragraph
-- (1) shall not apply to online dating services that are generally available to users on a regional,
-- national, or global basis." (P07, P09)
def relocationApplies (c : Case) : Bool :=
  c.buyerRelocated && decide (c.newResidenceMilesFromOffice > 50) && c.cannotTransferContract
    && !c.isOnlineRegionalNationalGlobal

-- "If the physician determines that the duration of the disability will be less than six months"
-- (P06). Exactly six months is not less than six.
def shortDisability (c : Case) : Bool :=
  match c.physicianDurationMonths with
  | some d => decide (d < 6)
  | none => false

/-- Whether the buyer is relieved of payment for services not yet received: elected relief and either
death, or verified-and-presented disability (unless the seller extended the term under a
disability of under six months), or relocation (new residence over 50 miles from office, no
comparable transfer, not an online regional/national/global service) (P02-P07, P09). -/
-- "the buyer and the buyer's estate may elect to be relieved of the obligation to make payments for
-- services other than those received before death or the onset of disability, except as provided in
-- paragraph (4)." (P02) "the seller may extend the term of the contract for a period of six months
-- at no additional charge ... in lieu of cancellation." (P06)
def buyerRelieved (c : Case) : Bool :=
  c.buyerElectedRelief
    && (c.buyerDied
        || (c.buyerDisabled && c.disabilityVerifiedAndPresented
            && !(c.sellerElectedExtension && shortDisability c))
        || relocationApplies c)

/-- Amount in cents promptly refundable to the buyer or their representative: the unreceived prepaid
portion when the buyer is relieved, else 0 (P03, P07). -/
-- "so much of the amount prepaid that is allocable to services that the buyer has not received shall
-- be promptly refunded" (P03, P07)
def refundDueCents (c : Case) : Nat :=
  if buyerRelieved c then c.unreceivedPrepaidCents else 0

/-- Maximum fee in cents the seller may charge a buyer relieved because of relocation (P08): `some 0`
if no fee was predetermined, else `some 10000`, or `some 5000` if more than half the term has
expired; `none` if the relocation relief does not apply. -/
-- "may be charged a predetermined fee not to exceed one hundred dollars ($100) or, if more than half
-- the life of the contract has expired, a predetermined fee not to exceed fifty dollars ($50)." (P08)
def maxRelocationFeeCents (c : Case) : Option Nat :=
  if c.buyerElectedRelief && relocationApplies c then
    (if c.relocationFeePredetermined then
      (if c.moreThanHalfTermExpired then some 5000 else some 10000)
     else some 0)
  else none

/-- Months by which the seller may extend the contract at no charge in lieu of cancellation (P06): 6 if
the disability is verified and presented and the physician determines duration under six
months, else 0. -/
-- "If the physician determines that the duration of the disability will be less than six months, the
-- seller may extend the term of the contract for a period of six months" (P06)
def sellerExtensionMonths (c : Case) : Nat :=
  if c.disabilityVerifiedAndPresented && shortDisability c then 6 else 0

#guard buyerRelieved { buyerElectedRelief := true, buyerDied := true } == true
#guard buyerRelieved { buyerDied := true } == false
#guard buyerRelieved { buyerElectedRelief := true, buyerDisabled := true, disabilityVerifiedAndPresented := true } == true
#guard buyerRelieved { buyerElectedRelief := true, buyerDisabled := true } == false
#guard buyerRelieved { buyerElectedRelief := true, buyerDisabled := true, disabilityVerifiedAndPresented := true, physicianDurationMonths := some 5, sellerElectedExtension := true } == false
#guard buyerRelieved { buyerElectedRelief := true, buyerDisabled := true, disabilityVerifiedAndPresented := true, physicianDurationMonths := some 6, sellerElectedExtension := true } == true
#guard buyerRelieved { buyerElectedRelief := true, buyerRelocated := true, newResidenceMilesFromOffice := 51, cannotTransferContract := true } == true
#guard buyerRelieved { buyerElectedRelief := true, buyerRelocated := true, newResidenceMilesFromOffice := 50, cannotTransferContract := true } == false
#guard buyerRelieved { buyerElectedRelief := true, buyerRelocated := true, newResidenceMilesFromOffice := 80, cannotTransferContract := true, isOnlineRegionalNationalGlobal := true } == false
#guard buyerRelieved { buyerElectedRelief := true, buyerRelocated := true, newResidenceMilesFromOffice := 80 } == false
#guard refundDueCents { buyerElectedRelief := true, buyerDied := true, unreceivedPrepaidCents := 12345 } == 12345
#guard refundDueCents { buyerDied := true, unreceivedPrepaidCents := 12345 } == 0
#guard maxRelocationFeeCents { buyerElectedRelief := true, buyerRelocated := true, newResidenceMilesFromOffice := 51, cannotTransferContract := true, relocationFeePredetermined := true } == some 10000
#guard maxRelocationFeeCents { buyerElectedRelief := true, buyerRelocated := true, newResidenceMilesFromOffice := 51, cannotTransferContract := true, relocationFeePredetermined := true, moreThanHalfTermExpired := true } == some 5000
#guard maxRelocationFeeCents { buyerElectedRelief := true, buyerRelocated := true, newResidenceMilesFromOffice := 51, cannotTransferContract := true } == some 0
#guard maxRelocationFeeCents { buyerElectedRelief := true, buyerDied := true } == none
#guard sellerExtensionMonths { disabilityVerifiedAndPresented := true, physicianDurationMonths := some 5 } == 6
#guard sellerExtensionMonths { disabilityVerifiedAndPresented := true, physicianDurationMonths := some 6 } == 0
#guard sellerExtensionMonths { physicianDurationMonths := some 2 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- death, relief elected (P01 P02): buyer's estate may elect relief on death
#guard (buyerRelieved {buyerDied := true, buyerElectedRelief := true} == true)

-- death, no election (P02): relief is something the buyer or estate may elect; no election, no relief
#guard (buyerRelieved {buyerDied := true, buyerElectedRelief := false} == false)

-- verified disability, no duration determined (P02 P04 P05): verified disability, paragraph (4) not triggered
#guard (buyerRelieved {buyerDisabled := true, disabilityVerifiedAndPresented := true, buyerElectedRelief := true} == true)

-- unverified disability (P02 P04): disability requires written physician verification
#guard (buyerRelieved {buyerDisabled := true, disabilityVerifiedAndPresented := false, buyerElectedRelief := true} == false)

-- disability 5 months, seller extends (P02 P06): under six months the seller may extend in lieu of cancellation
#guard (buyerRelieved {buyerDisabled := true, disabilityVerifiedAndPresented := true, physicianDurationMonths := some 5, sellerElectedExtension := true, buyerElectedRelief := true} == false)

-- disability 5 months, no extension (P02 P06): seller did not use the extension, so relief stands
#guard (buyerRelieved {buyerDisabled := true, disabilityVerifiedAndPresented := true, physicianDurationMonths := some 5, sellerElectedExtension := false, buyerElectedRelief := true} == true)

-- disability exactly 6 months, seller tries to extend (P02 P06): extension only allowed when duration is less than six months
#guard (buyerRelieved {buyerDisabled := true, disabilityVerifiedAndPresented := true, physicianDurationMonths := some 6, sellerElectedExtension := true, buyerElectedRelief := true} == true)

-- extension months, 5-month disability (P06): less than six months: six-month extension
#guard (sellerExtensionMonths {buyerDisabled := true, disabilityVerifiedAndPresented := true, physicianDurationMonths := some 5} == 6)

-- extension months, exactly 6 (P06): six is not less than six
#guard (sellerExtensionMonths {buyerDisabled := true, disabilityVerifiedAndPresented := true, physicianDurationMonths := some 6} == 0)

-- extension months, 7 (P06): over six months
#guard (sellerExtensionMonths {buyerDisabled := true, disabilityVerifiedAndPresented := true, physicianDurationMonths := some 7} == 0)

-- extension months, unverified (P04 P06): no verified disability
#guard (sellerExtensionMonths {buyerDisabled := true, disabilityVerifiedAndPresented := false, physicianDurationMonths := some 3} == 0)

-- relocation 51 miles (P07): further than 50 miles, cannot transfer
#guard (buyerRelieved {buyerRelocated := true, newResidenceMilesFromOffice := 51, cannotTransferContract := true, buyerElectedRelief := true} == true)

-- relocation exactly 50 miles (P07): must be further than 50 miles
#guard (buyerRelieved {buyerRelocated := true, newResidenceMilesFromOffice := 50, cannotTransferContract := true, buyerElectedRelief := true} == false)

-- relocation 51 miles, online regional service (P07 P09): relocation relief does not apply to such online services
#guard (buyerRelieved {isOnlineRegionalNationalGlobal := true, buyerRelocated := true, newResidenceMilesFromOffice := 51, cannotTransferContract := true, buyerElectedRelief := true} == false)

-- relocation 51 miles, can transfer (P07): relief only if unable to transfer
#guard (buyerRelieved {buyerRelocated := true, newResidenceMilesFromOffice := 51, cannotTransferContract := false, buyerElectedRelief := true} == false)

-- relocation 51 miles, no election (P07): buyer may elect; none made
#guard (buyerRelieved {buyerRelocated := true, newResidenceMilesFromOffice := 51, cannotTransferContract := true, buyerElectedRelief := false} == false)

-- refund on death (P02 P03): prepaid amount for unreceived services refunded
#guard (refundDueCents {buyerDied := true, buyerElectedRelief := true, unreceivedPrepaidCents := 12345} == 12345)

-- refund relocation 51 miles (P07): relocation relief refunds unreceived prepaid
#guard (refundDueCents {buyerRelocated := true, newResidenceMilesFromOffice := 51, cannotTransferContract := true, buyerElectedRelief := true, unreceivedPrepaidCents := 5000} == 5000)

-- no refund relocation 50 miles (P07): not relieved
#guard (refundDueCents {buyerRelocated := true, newResidenceMilesFromOffice := 50, cannotTransferContract := true, buyerElectedRelief := true, unreceivedPrepaidCents := 5000} == 0)

-- fee cap, half not expired (P07 P08): predetermined fee up to $100
#guard (maxRelocationFeeCents {buyerRelocated := true, newResidenceMilesFromOffice := 51, cannotTransferContract := true, buyerElectedRelief := true, relocationFeePredetermined := true, moreThanHalfTermExpired := false} == (some 10000 : Option Nat))

-- fee cap, more than half expired (P07 P08): over half the life expired: up to $50
#guard (maxRelocationFeeCents {buyerRelocated := true, newResidenceMilesFromOffice := 51, cannotTransferContract := true, buyerElectedRelief := true, relocationFeePredetermined := true, moreThanHalfTermExpired := true} == (some 5000 : Option Nat))

-- fee cap, not predetermined (P07 P08): only a predetermined fee may be charged
#guard (maxRelocationFeeCents {buyerRelocated := true, newResidenceMilesFromOffice := 51, cannotTransferContract := true, buyerElectedRelief := true, relocationFeePredetermined := false} == (some 0 : Option Nat))

-- fee cap, 50 miles (P07 P08): relocation relief does not apply
#guard (maxRelocationFeeCents {buyerRelocated := true, newResidenceMilesFromOffice := 50, cannotTransferContract := true, buyerElectedRelief := true, relocationFeePredetermined := true} == (none : Option Nat))

-- fee cap, online regional (P08 P09): paragraph (1) does not apply
#guard (maxRelocationFeeCents {isOnlineRegionalNationalGlobal := true, buyerRelocated := true, newResidenceMilesFromOffice := 51, cannotTransferContract := true, buyerElectedRelief := true, relocationFeePredetermined := true} == (none : Option Nat))

end CaliforniaLaw.CIV.S1694_3
