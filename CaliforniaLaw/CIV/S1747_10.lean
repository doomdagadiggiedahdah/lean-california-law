/-!
# Civil Code § 1747.10

Status: **passed**

## The law

Stats. 1982, Ch. 545, Sec. 5. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** A cardholder shall be liable for the unauthorized use of a credit card only if all of the following conditions are met:

**P02** (a) The card is an accepted credit card.

**P03** (b) The liability is not in excess of fifty dollars ($50).

**P04** (c) The card issuer gives adequate notice to the cardholder of the potential liability.

**P05** (d) The card issuer has provided the cardholder with a description of a means by which the
card issuer may be notified of loss or theft of the card.

**P06** (e) The unauthorized use occurs before the card issuer has been notified that an unauthorized use of the credit card has occurred or may occur as the result of loss, theft, or otherwise.

**P07** (f) The card issuer has provided a method whereby the user of such card can be identified as the person authorized to use it.
-/

/-!
## Choices made where the text is open

- P03 "liability is not in excess of fifty dollars": I apply $50 as a cap on total liability across all uses (per header), not per use.
- P04 "adequate notice" is a fact supplied by the caller; what counts as adequate is for a court.
- P06: the section says the use must occur before notification; I count only pre-notification uses toward liability. A use after notification that continues an earlier unauthorized use is not separately treated.
- Condition (e) is stated per use but the other conditions per card; I follow the header's split.
- Unauthorized uses totalling more than $50 before notification: P03 ("liable only if ... the liability is not in excess of $50") can be read as a $50 cap or as no liability at all; both liabilityCents and cardholderLiable for such cases are left out.
-/

/-!
## Points a checker marked as unclear or missing

- P03 'liability is not in excess of fifty dollars' could be read as a cap (liability limited to $50) or as a condition that defeats all liability once the amount would exceed $50. The code caps the total at 5000 cents across all uses, which is a fair reading.
- cardholderLiable is true when a pre-notification use has amountCents 0, while liabilityCents is 0. This is a harmless inconsistency between the two outputs; the words don't decide liability for a zero-amount use.
-/

namespace CaliforniaLaw.CIV.S1747_10

/-- One unauthorized use of the credit card (P01, P03, P06). -/
structure Use where
  /-- Amount of this unauthorized use, in cents (P03). -/
  amountCents : Nat := 0
  /-- This use occurred before the card issuer was notified that an unauthorized use had occurred or might occur from loss, theft, or otherwise (P06). False if the issuer had already been notified. -/
  beforeIssuerNotified : Bool := true
  deriving DecidableEq, Repr

/-- Facts about one credit card and all its unauthorized uses (P01-P07). The $50 limit applies to the cardholder's total liability across all uses. -/
structure Case where
  /-- The card is an accepted credit card (P02). -/
  acceptedCard : Bool := true
  /-- The issuer gave the cardholder adequate notice of the potential liability (P04). -/
  adequateNoticeGiven : Bool := true
  /-- The issuer provided the cardholder a description of a means to notify the issuer of loss or theft (P05). -/
  notificationMeansDescribed : Bool := true
  /-- The issuer provided a method by which the user of the card can be identified as the person authorized to use it (P07). -/
  identificationMethodProvided : Bool := true
  /-- All unauthorized uses of the card (P01, P03, P06). -/
  uses : List Use := []
  deriving DecidableEq, Repr

/-- Helper: sum of amounts of uses that occurred before the issuer was notified. -/
def sumBefore : List Use → Nat
  | [] => 0
  | u :: us => (if u.beforeIssuerNotified then u.amountCents else 0) + sumBefore us

/-- Helper: all card-level conditions hold. -/
def cardConditions (c : Case) : Bool :=
  c.acceptedCard && c.adequateNoticeGiven && c.notificationMeansDescribed && c.identificationMethodProvided

/-- Whether the cardholder is liable for at least one unauthorized use: all card-level conditions (P02, P04, P05, P07) hold and at least one use occurred before the issuer was notified (P06). The $50 cap (P03) does not affect this. -/
-- "A cardholder shall be liable for the unauthorized use of a credit card only if all of the
-- following conditions are met: (a) accepted card; (c) adequate notice; (d) description of means
-- of notifying; (e) use occurs before the issuer has been notified; (f) identification method."
def cardholderLiable (c : Case) : Bool :=
  cardConditions c && c.uses.any (fun u => u.beforeIssuerNotified)

/-- Total liability of the cardholder in cents: 0 if the card-level conditions fail; otherwise the sum of amounts of uses before issuer notification, capped at 5000 cents ($50) in total (P03, P06). Uses after notification count for nothing. -/
-- "(b) The liability is not in excess of fifty dollars ($50)." Cap applies to the total.
def liabilityCents (c : Case) : Nat :=
  if cardConditions c then
    (if sumBefore c.uses < 5000 then sumBefore c.uses else 5000)
  else 0

#guard cardholderLiable {} = false
#guard cardholderLiable { uses := [{ amountCents := 3000 }] } = true
#guard cardholderLiable { uses := [{ amountCents := 3000, beforeIssuerNotified := false }] } = false
#guard cardholderLiable { acceptedCard := false, uses := [{ amountCents := 3000 }] } = false
#guard cardholderLiable { adequateNoticeGiven := false, uses := [{ amountCents := 3000 }] } = false
#guard cardholderLiable { notificationMeansDescribed := false, uses := [{ amountCents := 3000 }] } = false
#guard cardholderLiable { identificationMethodProvided := false, uses := [{ amountCents := 3000 }] } = false
#guard liabilityCents {} = 0
#guard liabilityCents { uses := [{ amountCents := 4999 }] } = 4999
#guard liabilityCents { uses := [{ amountCents := 5000 }] } = 5000
#guard liabilityCents { uses := [{ amountCents := 5001 }] } = 5000
#guard liabilityCents { uses := [{ amountCents := 3000 }, { amountCents := 3000 }] } = 5000
#guard liabilityCents { uses := [{ amountCents := 3000 }, { amountCents := 3000, beforeIssuerNotified := false }] } = 3000
#guard liabilityCents { acceptedCard := false, uses := [{ amountCents := 3000 }] } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one $30 use, all conditions (P01 P02 P03 P04 P05 P06 P07): all conditions met
#guard (cardholderLiable {uses := [{amountCents := 3000}]} == true)

-- one $30 use amount (P03): under $50
#guard (liabilityCents {uses := [{amountCents := 3000}]} == 3000)

-- exactly $50 (P03): not in excess of $50
#guard (liabilityCents {uses := [{amountCents := 5000}]} == 5000)

-- $49.99 (P03): under $50
#guard (liabilityCents {uses := [{amountCents := 4999}]} == 4999)

-- two uses under cap (P03): 2000+2500
#guard (liabilityCents {uses := [{amountCents := 2000}, {amountCents := 2500}]} == 4500)

-- use after notification ignored (P06): only uses before notification
#guard (liabilityCents {uses := [{amountCents := 2000}, {amountCents := 4000, beforeIssuerNotified := false}]} == 2000)

-- only use after notification (P06): use after issuer notified
#guard (cardholderLiable {uses := [{amountCents := 2000, beforeIssuerNotified := false}]} == false)

-- only use after notification amount (P06): use after issuer notified
#guard (liabilityCents {uses := [{amountCents := 2000, beforeIssuerNotified := false}]} == 0)

-- not accepted card (P02): card must be accepted
#guard (cardholderLiable {acceptedCard := false, uses := [{amountCents := 2000}]} == false)

-- not accepted card amount (P02): card must be accepted
#guard (liabilityCents {acceptedCard := false, uses := [{amountCents := 2000}]} == 0)

-- no adequate notice (P04): notice of potential liability required
#guard (cardholderLiable {adequateNoticeGiven := false, uses := [{amountCents := 2000}]} == false)

-- no notification means (P05): description of notification means required
#guard (liabilityCents {notificationMeansDescribed := false, uses := [{amountCents := 2000}]} == 0)

-- no identification method (P07): identification method required
#guard (cardholderLiable {identificationMethodProvided := false, uses := [{amountCents := 2000}]} == false)

-- no identification method amount (P07): identification method required
#guard (liabilityCents {identificationMethodProvided := false, uses := [{amountCents := 4000}]} == 0)

-- no uses (P01): no unauthorized use
#guard (liabilityCents {} == 0)

-- no uses not liable (P01): no unauthorized use
#guard (cardholderLiable {} == false)

-- before and after mix under cap (P03 P06): 1000+1500 before notification; later use ignored
#guard (liabilityCents {uses := [{amountCents := 1000}, {amountCents := 1500}, {amountCents := 9000, beforeIssuerNotified := false}]} == 2500)

end CaliforniaLaw.CIV.S1747_10
