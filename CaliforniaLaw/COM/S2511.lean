/-!
# Commercial Code § 2511

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 4 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (1) Unless otherwise agreed, tender of payment is a condition to the seller’s duty to tender and complete any delivery.

**P02** (2) Tender of payment is sufficient when made by any means or in any manner current in the ordinary course of business unless the seller demands payment in legal tender and gives any extension of time reasonably necessary to procure it.

**P03** (3) Subject to the provisions of this code on the effect of an
instrument on an obligation (Section 3310), payment by check is conditional and is defeated as between the parties by dishonor of the check on due presentment.
-/

/-!
## Choices made where the text is open

- P01 only says tender of payment is a condition to the seller's duty. It does not say the duty exists once the condition is met. I follow the header: sellerMustDeliver is true when the parties agreed otherwise or a sufficient tender was made. Please confirm.
- (2) "unless the seller demands payment in legal tender and gives any extension": I read the demand and the extension as both needed to limit the buyer to legal tender. A demand without an extension leaves other ordinary means sufficient.
- A tender that is not by an ordinary-course means is treated as insufficient, even if it was in legal tender. Please confirm.
- Section 3310 (effect of an instrument on the underlying obligation) is not modelled. A dishonored check makes the tender insufficient; whether the original obligation revives is left out.
- Whether a dishonored check can later be cured by re-tender is not stated, and is not modelled.
- tenderSufficient when buyerTenderedPayment is false: whether "sufficiency" of a tender that never happened is true or false.
-/

/-!
## Points a checker marked as unclear or missing

- P02 never says outright that a tender in legal tender is always sufficient. The code also requires meansCurrentInOrdinaryCourse when the buyer paid in legal tender after a demand plus an extension. Legal tender is necessarily current, so the facts are only inconsistent if a user sets meansCurrentInOrdinaryCourse=false with tenderedInLegalTender=true.
- P03 makes a check payment conditional; it is not insufficient when tendered. The code folds a later dishonor into tenderSufficient. That fairly models the payment being defeated as between the parties.
- The P03 override for the effect of an instrument (Section 3310) is not modelled. The code says so.
-/

namespace CaliforniaLaw.COM.S2511

/-- Facts about a sale of goods payment and delivery. -/
structure Case where
  /-- The parties agreed that tender of payment is not a condition to the seller's duty to deliver (P01). -/
  agreedOtherwise : Bool := false
  /-- The buyer tendered payment (P01). -/
  buyerTenderedPayment : Bool := false
  /-- Payment was made by a means or in a manner current in the ordinary course of business (P02). -/
  meansCurrentInOrdinaryCourse : Bool := true
  /-- The buyer's tender was made in legal tender (e.g. cash), as opposed to a check, wire or other non-legal-tender means (P02). -/
  tenderedInLegalTender : Bool := false
  /-- The seller demanded payment in legal tender (P02). -/
  sellerDemandedLegalTender : Bool := false
  /-- The seller gave any extension of time reasonably necessary to procure legal tender (P02). -/
  sellerGaveReasonableExtension : Bool := false
  /-- Payment was made by check (P03). -/
  paidByCheck : Bool := false
  /-- The check was dishonored on due presentment (P03). -/
  checkDishonoredOnDuePresentment : Bool := false
  deriving DecidableEq, Repr

/-- Whether the buyer's tender of payment is sufficient (P02): any ordinary-course means is enough unless the seller demanded legal tender and gave a reasonable extension, in which case only a tender in legal tender is sufficient; a check tender is defeated by dishonor on due presentment (P03). Does NOT cover the Sec. 3310 effect of an instrument beyond this. -/
-- (2) "Tender of payment is sufficient when made by any means or in any manner current in the ordinary course of business unless the seller demands payment in legal tender and gives any extension of time reasonably necessary to procure it."
-- (3) "payment by check is conditional and is defeated as between the parties by dishonor of the check on due presentment."
-- Reading: "unless" attaches to both demand AND extension together. A demand without an extension leaves ordinary means sufficient.
def tenderSufficient (c : Case) : Bool :=
  c.buyerTenderedPayment
  && c.meansCurrentInOrdinaryCourse
  && (!(c.sellerDemandedLegalTender && c.sellerGaveReasonableExtension) || c.tenderedInLegalTender)
  && !(c.paidByCheck && c.checkDishonoredOnDuePresentment)

/-- Whether the seller is bound to tender and complete delivery, because the buyer's sufficient tender of payment has occurred or the parties agreed otherwise (P01). Does NOT cover any other seller defenses. -/
-- (1) "Unless otherwise agreed, tender of payment is a condition to the seller's duty to tender and complete any delivery."
def sellerMustDeliver (c : Case) : Bool :=
  c.agreedOtherwise || tenderSufficient c

def paid : Case := { buyerTenderedPayment := true }

#guard tenderSufficient {} = false
#guard tenderSufficient paid = true
#guard tenderSufficient { paid with meansCurrentInOrdinaryCourse := false } = false
#guard tenderSufficient { paid with sellerDemandedLegalTender := true } = true
#guard tenderSufficient { paid with sellerDemandedLegalTender := true, sellerGaveReasonableExtension := true } = false
#guard tenderSufficient { paid with sellerDemandedLegalTender := true, sellerGaveReasonableExtension := true, tenderedInLegalTender := true } = true
#guard tenderSufficient { paid with sellerGaveReasonableExtension := true } = true
#guard tenderSufficient { paid with paidByCheck := true } = true
#guard tenderSufficient { paid with paidByCheck := true, checkDishonoredOnDuePresentment := true } = false
#guard sellerMustDeliver {} = false
#guard sellerMustDeliver paid = true
#guard sellerMustDeliver { agreedOtherwise := true } = true
#guard sellerMustDeliver { paid with paidByCheck := true, checkDishonoredOnDuePresentment := true } = false
#guard sellerMustDeliver { paid with paidByCheck := true, checkDishonoredOnDuePresentment := true, agreedOtherwise := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary-course tender (P02): any means current in ordinary course
#guard (tenderSufficient {buyerTenderedPayment := true} == true)

-- means not current in ordinary course (P02): not ordinary course
#guard (tenderSufficient {buyerTenderedPayment := true, meansCurrentInOrdinaryCourse := false} == false)

-- legal tender demanded with extension, paid in cash (P02): legal tender given
#guard (tenderSufficient {buyerTenderedPayment := true, sellerDemandedLegalTender := true, sellerGaveReasonableExtension := true, tenderedInLegalTender := true} == true)

-- legal tender demanded with extension, not paid in legal tender (P02): exception applies
#guard (tenderSufficient {buyerTenderedPayment := true, sellerDemandedLegalTender := true, sellerGaveReasonableExtension := true, tenderedInLegalTender := false} == false)

-- legal tender demanded without extension (P02): exception needs both demand and extension
#guard (tenderSufficient {buyerTenderedPayment := true, sellerDemandedLegalTender := true, sellerGaveReasonableExtension := false, tenderedInLegalTender := false} == true)

-- check dishonored (P03): defeated by dishonor
#guard (tenderSufficient {buyerTenderedPayment := true, paidByCheck := true, checkDishonoredOnDuePresentment := true} == false)

-- check honored (P03): conditional payment not defeated
#guard (tenderSufficient {buyerTenderedPayment := true, paidByCheck := true, checkDishonoredOnDuePresentment := false} == true)

-- check under legal tender demand with extension (P02 P03): check not legal tender
#guard (tenderSufficient {buyerTenderedPayment := true, paidByCheck := true, sellerDemandedLegalTender := true, sellerGaveReasonableExtension := true, tenderedInLegalTender := false} == false)

-- seller must deliver after sufficient tender (P01 P02): condition met
#guard (sellerMustDeliver {buyerTenderedPayment := true} == true)

-- no tender, no agreement (P01): tender of payment is a condition
#guard (sellerMustDeliver {} == false)

-- agreed otherwise, no tender (P01): unless otherwise agreed
#guard (sellerMustDeliver {agreedOtherwise := true} == true)

-- dishonored check, no agreement (P01 P03): tender defeated
#guard (sellerMustDeliver {buyerTenderedPayment := true, paidByCheck := true, checkDishonoredOnDuePresentment := true} == false)

-- insufficient tender but agreed otherwise (P01): agreement removes condition
#guard (sellerMustDeliver {agreedOtherwise := true, buyerTenderedPayment := true, meansCurrentInOrdinaryCourse := false} == true)

-- cash after demand and extension, must deliver (P01 P02): sufficient tender
#guard (sellerMustDeliver {buyerTenderedPayment := true, sellerDemandedLegalTender := true, sellerGaveReasonableExtension := true, tenderedInLegalTender := true} == true)

-- non-legal tender after demand and extension, no delivery duty (P01 P02): tender insufficient
#guard (sellerMustDeliver {buyerTenderedPayment := true, sellerDemandedLegalTender := true, sellerGaveReasonableExtension := true, tenderedInLegalTender := false} == false)

end CaliforniaLaw.COM.S2511
