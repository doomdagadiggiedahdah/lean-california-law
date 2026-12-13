/-!
# Commercial Code § 7601

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) If a document of title is lost, stolen, or destroyed, a court may order delivery of the goods or issuance of a substitute document and the bailee may without liability to any person comply with the order.

**P02** If the document was negotiable, a court may not order delivery of the goods or issuance of a substitute document without the claimant’s posting security unless it finds that any person that may suffer loss as a result of nonsurrender of possession or control of the document is adequately protected against the loss.

**P03** If the document was nonnegotiable, the court may require security.

**P04** The court may also order payment of the bailee’s reasonable costs and attorney’s fees in any action under this subdivision.

**P05** (b) A bailee that, without a court order, delivers goods to a person claiming under a missing
negotiable document of title is liable to any person injured thereby.

**P06** If the delivery is not in good faith, the bailee is liable for conversion.

**P07** Delivery in good faith is not conversion if the claimant posts security with the bailee in an amount at least double the value of the goods at the time of posting to indemnify any person injured by the delivery which files a notice of claim within one year after the delivery.
-/

/-!
## Choices made where the text is open

- P06/P07: if delivery is in good faith but security is under double the value (or none), is the bailee liable for conversion, or only liable to injured persons under P05? I chose conversion (security of at least double plus good faith is the only way out of conversion).
- P05/P07: when delivery is in good faith with enough security, I return liableToInjured, not none, since P05 liability to injured persons still seems to apply. Please confirm.
- P05: I require lostStolenDestroyed and negotiable as well as deliveredWithoutCourtOrder to treat the document as a "missing negotiable document". Is "missing" the same as lost, stolen or destroyed?
- P03: courts "may require" security for nonnegotiable documents; not modelled as a precondition.
- P07: the one-year claim-notice window is not in the header and is not modelled.
- Good-faith delivery without court order with no security or security below double the value (e.g. 19999 against 10000): P06 implies good faith is not conversion, while P07 implies good faith is not conversion only with double security. Left out.
- Delivery with a court order (deliveredWithoutCourtOrder false): P01 says compliance with the order is without liability, but the header does not say the delivery complied with an order. Left out.
- Delivery without court order under a nonnegotiable document: P05 covers only negotiable documents. Left out.
-/

/-!
## Points a checker marked as unclear or missing

- P06/P07 say only that bad-faith delivery is conversion and that good-faith delivery with security of at least double is not. The code treats good-faith delivery with less security as conversion, a fair negative inference from P07.
- P03 (the court may require security for a nonnegotiable document) is treated as discretionary, so it is not a precondition in courtMayOrderDelivery.
- The one-year notice-of-claim limit in P07 is not modeled.
-/

namespace CaliforniaLaw.COM.S7601

/-- The bailee's resulting liability when delivering goods under a missing document (P05-P07). -/
inductive Liability where
  /-- No liability. -/
  | none
  /-- Liable to any person injured by the delivery (P05). -/
  | liableToInjured
  /-- Liable for conversion (P06). -/
  | conversion
  deriving DecidableEq, Repr

/-- Facts about a lost, stolen or destroyed document of title (COM 7601). -/
structure Case where
  /-- The document of title is lost, stolen or destroyed (P01). -/
  lostStolenDestroyed : Bool := false
  /-- The document was negotiable (false means nonnegotiable) (P02, P03). -/
  negotiable : Bool := false
  /-- The claimant has posted security (P02). -/
  claimantPostedSecurityForCourt : Bool := false
  /-- The court finds every person who may suffer loss from nonsurrender is adequately protected (P02). -/
  courtFindsAdequatelyProtected : Bool := false
  /-- The bailee delivered goods without a court order (P05). -/
  deliveredWithoutCourtOrder : Bool := false
  /-- The bailee delivered in good faith (P06). -/
  deliveredInGoodFaith : Bool := false
  /-- Security posted with the bailee, in cents (P07). -/
  securityPostedWithBaileeCents : Nat := 0
  /-- Value of the goods at the time of posting, in cents (P07). -/
  goodsValueAtPostingCents : Nat := 0
  deriving DecidableEq, Repr

/-- True if a court may order delivery of goods or a substitute document (P01): the document is lost, stolen or destroyed, and, if negotiable, security was posted or the court finds adequate protection. Does NOT cover costs or fees. -/
-- (a) "If a document of title is lost, stolen, or destroyed, a court may order delivery of the goods or
-- issuance of a substitute document ... If the document was negotiable, a court may not order delivery
-- ... without the claimant's posting security unless it finds that any person that may suffer loss ...
-- is adequately protected ... If the document was nonnegotiable, the court may require security."
-- Nonnegotiable: security is optional for the court, so it is not a precondition here.
def courtMayOrderDelivery (c : Case) : Bool :=
  c.lostStolenDestroyed &&
  (!c.negotiable || c.claimantPostedSecurityForCourt || c.courtFindsAdequatelyProtected)

/-- The bailee's liability when it delivered without a court order to a person claiming under a missing negotiable document (P05-P07). Security of at least double the goods' value (P07) with good faith avoids conversion. Does NOT cover whether a claim notice was later filed. -/
-- (b) "A bailee that, without a court order, delivers goods to a person claiming under a missing
-- negotiable document of title is liable to any person injured thereby. If the delivery is not in good
-- faith, the bailee is liable for conversion. Delivery in good faith is not conversion if the claimant
-- posts security with the bailee in an amount at least double the value of the goods at the time of posting"
-- Reading chosen (unclear): conversion unless the delivery was in good faith AND security >= 2 x value;
-- otherwise the bailee is liable to injured persons. Not a missing negotiable document, or a court
-- order, gives Liability.none.
def baileeLiability (c : Case) : Liability :=
  if c.deliveredWithoutCourtOrder && c.negotiable && c.lostStolenDestroyed then
    if c.deliveredInGoodFaith && decide (c.securityPostedWithBaileeCents ≥ 2 * c.goodsValueAtPostingCents) then
      Liability.liableToInjured
    else
      Liability.conversion
  else
    Liability.none

-- Tests
#guard courtMayOrderDelivery { lostStolenDestroyed := true, negotiable := true, claimantPostedSecurityForCourt := true }
#guard courtMayOrderDelivery { lostStolenDestroyed := true, negotiable := true, courtFindsAdequatelyProtected := true }
#guard !(courtMayOrderDelivery { lostStolenDestroyed := true, negotiable := true })
#guard courtMayOrderDelivery { lostStolenDestroyed := true, negotiable := false }
#guard !(courtMayOrderDelivery { negotiable := false, claimantPostedSecurityForCourt := true })
#guard baileeLiability { lostStolenDestroyed := true, negotiable := true, deliveredWithoutCourtOrder := true, deliveredInGoodFaith := true, securityPostedWithBaileeCents := 200, goodsValueAtPostingCents := 100 } == Liability.liableToInjured
#guard baileeLiability { lostStolenDestroyed := true, negotiable := true, deliveredWithoutCourtOrder := true, deliveredInGoodFaith := true, securityPostedWithBaileeCents := 199, goodsValueAtPostingCents := 100 } == Liability.conversion
#guard baileeLiability { lostStolenDestroyed := true, negotiable := true, deliveredWithoutCourtOrder := true, deliveredInGoodFaith := true, securityPostedWithBaileeCents := 201, goodsValueAtPostingCents := 100 } == Liability.liableToInjured
#guard baileeLiability { lostStolenDestroyed := true, negotiable := true, deliveredWithoutCourtOrder := true, deliveredInGoodFaith := false, securityPostedWithBaileeCents := 500, goodsValueAtPostingCents := 100 } == Liability.conversion
#guard baileeLiability { lostStolenDestroyed := true, negotiable := true, deliveredWithoutCourtOrder := false, deliveredInGoodFaith := true } == Liability.none
#guard baileeLiability { lostStolenDestroyed := true, negotiable := false, deliveredWithoutCourtOrder := true, deliveredInGoodFaith := true } == Liability.none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- lost nonnegotiable (P01 P03): security optional for nonnegotiable
#guard (courtMayOrderDelivery {lostStolenDestroyed := true, negotiable := false} == true)

-- lost negotiable, no security, not protected (P02): may not order without security unless protected
#guard (courtMayOrderDelivery {lostStolenDestroyed := true, negotiable := true} == false)

-- lost negotiable with security (P02): security posted
#guard (courtMayOrderDelivery {lostStolenDestroyed := true, negotiable := true, claimantPostedSecurityForCourt := true} == true)

-- lost negotiable, adequately protected (P02): court finding substitutes for security
#guard (courtMayOrderDelivery {lostStolenDestroyed := true, negotiable := true, courtFindsAdequatelyProtected := true} == true)

-- lost negotiable, both (P02): both
#guard (courtMayOrderDelivery {lostStolenDestroyed := true, negotiable := true, claimantPostedSecurityForCourt := true, courtFindsAdequatelyProtected := true} == true)

-- not lost, nonnegotiable (P01): document must be lost, stolen, destroyed
#guard (courtMayOrderDelivery {lostStolenDestroyed := false, negotiable := false} == false)

-- not lost, negotiable with security (P01): document must be lost, stolen, destroyed
#guard (courtMayOrderDelivery {lostStolenDestroyed := false, negotiable := true, claimantPostedSecurityForCourt := true} == false)

-- bad faith delivery (P05 P06): not in good faith: conversion
#guard (baileeLiability {lostStolenDestroyed := true, negotiable := true, deliveredWithoutCourtOrder := true, deliveredInGoodFaith := false} == Liability.conversion)

-- bad faith with double security (P06 P07): P07 safe harbor only for good faith
#guard (baileeLiability {lostStolenDestroyed := true, negotiable := true, deliveredWithoutCourtOrder := true, deliveredInGoodFaith := false, securityPostedWithBaileeCents := 20000, goodsValueAtPostingCents := 10000} == Liability.conversion)

-- good faith, security exactly double (P05 P07): at least double: not conversion, still liable to injured under P05
#guard (baileeLiability {lostStolenDestroyed := true, negotiable := true, deliveredWithoutCourtOrder := true, deliveredInGoodFaith := true, securityPostedWithBaileeCents := 20000, goodsValueAtPostingCents := 10000} == Liability.liableToInjured)

-- good faith, security over double (P05 P07): over double: not conversion
#guard (baileeLiability {lostStolenDestroyed := true, negotiable := true, deliveredWithoutCourtOrder := true, deliveredInGoodFaith := true, securityPostedWithBaileeCents := 20001, goodsValueAtPostingCents := 10000} == Liability.liableToInjured)

-- good faith, security triple (P05 P07): 15000 >= 10000
#guard (baileeLiability {lostStolenDestroyed := true, negotiable := true, deliveredWithoutCourtOrder := true, deliveredInGoodFaith := true, securityPostedWithBaileeCents := 15000, goodsValueAtPostingCents := 5000} == Liability.liableToInjured)

end CaliforniaLaw.COM.S7601
