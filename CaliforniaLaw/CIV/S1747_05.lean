/-!
# Civil Code § 1747.05

Status: **passed**

## The law

Stats. 2002, Ch. 862, Sec. 1 (SB 1617, 2001-02 session). In force from 2003-01-01.

**P01** (a) No credit card shall be issued except:

**P02** (1) In response to an oral or written request or application therefor.

**P03** (2) As a renewal of, or in substitution for, an accepted credit card whether that card is issued by the same or a successor card issuer.

**P04** (b) A credit card issued in substitution for an accepted credit card may be issued only if the
card issuer provides an activation process whereby the cardholder is required to contact the card issuer to activate the credit card prior to the first use of the credit card in a credit transaction.

**P05** (c) This section does not prohibit the completion of an overdraft protection advance or recurring-charge transaction that a cardholder has previously authorized on an accepted credit card.
-/

/-!
## Choices made where the text is open

- If a substitution card is also issued in response to a request, is the activation requirement (P04) still applicable? Read as yes, since P04 says any card issued in substitution.
- Does a renewal or substitution of a non-accepted card count if the card was also requested? Read as yes via P02.
- A requested card issued in substitution for a card that was never accepted, with no activation process: P04 speaks only of substitution "for an accepted credit card", so whether it applies is unclear.
-/

/-!
## Points a checker marked as unclear or missing

- P02/P04: a card that was requested (P02) and is also a substitute for an accepted card. The code still requires the P04 activation process. P04's literal text ('may be issued only if') covers every substitute card, so this is a fair reading.
-/

namespace CaliforniaLaw.CIV.S1747_05

/-- Whether, and how, a new card replaces an earlier card (P03). -/
inductive Replacement where
  /-- The card does not replace an earlier card. -/
  | none
  /-- The card renews an earlier card (P03). -/
  | renewal
  /-- The card is issued in substitution for an earlier card (P03, P04). -/
  | substitution
  deriving DecidableEq, Repr

/-- One issuance of a credit card (P01). -/
structure Case where
  /-- The card was issued in response to an oral or written request or application (P02). -/
  inResponseToRequest : Bool := false
  /-- Whether the card renews or substitutes for an earlier card (P03). -/
  replacement : Replacement := .none
  /-- The earlier card being renewed or substituted was an accepted credit card, from the same or a successor issuer (P03). -/
  replacedCardAccepted : Bool := false
  /-- The issuer provides an activation process requiring the cardholder to contact the issuer to activate the card before its first use in a credit transaction (P04). -/
  activationRequiredBeforeFirstUse : Bool := false
  deriving DecidableEq, Repr

/-- Helper: P03 route, renewal or substitution of an accepted card. -/
def replacesAcceptedCard (c : Case) : Bool :=
  c.replacement != Replacement.none && c.replacedCardAccepted

-- "(a) No credit card shall be issued except: (1) In response to an oral or written request or application therefor.
-- (2) As a renewal of, or in substitution for, an accepted credit card ..."
-- "(b) A credit card issued in substitution for an accepted credit card may be issued only if the card issuer provides an activation process ..."
-- The activation condition (b) applies only to a substitution for an ACCEPTED card, whatever route made it permitted.
/-- True if issuing this card is permitted: it was requested (P02), or it renews or substitutes for an accepted card (P03); and, if it is a substitution, the activation process exists (P04). Does NOT cover completing previously authorized overdraft advances or recurring charges, which this section does not prohibit (P05). -/
def issuancePermitted (c : Case) : Bool :=
  (c.inResponseToRequest || replacesAcceptedCard c)
    && (!(c.replacement == Replacement.substitution && c.replacedCardAccepted)
        || c.activationRequiredBeforeFirstUse)

#guard issuancePermitted { inResponseToRequest := true } = true
#guard issuancePermitted {} = false
#guard issuancePermitted { replacement := .renewal, replacedCardAccepted := true } = true
#guard issuancePermitted { replacement := .renewal, replacedCardAccepted := false } = false
#guard issuancePermitted { replacement := .substitution, replacedCardAccepted := true } = false
#guard issuancePermitted { replacement := .substitution, replacedCardAccepted := true, activationRequiredBeforeFirstUse := true } = true
#guard issuancePermitted { replacement := .substitution, replacedCardAccepted := false, activationRequiredBeforeFirstUse := true } = false
#guard issuancePermitted { inResponseToRequest := true, replacement := .substitution, replacedCardAccepted := false, activationRequiredBeforeFirstUse := false } = true
#guard issuancePermitted { inResponseToRequest := true, replacement := .substitution, replacedCardAccepted := true, activationRequiredBeforeFirstUse := false } = false
#guard issuancePermitted { inResponseToRequest := true, replacement := .renewal } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- requested card (P01 P02): issued in response to request
#guard (issuancePermitted {inResponseToRequest := true} == true)

-- unsolicited new card (P01): neither requested nor renewal/substitution
#guard (issuancePermitted {} == false)

-- renewal of accepted card (P03): renewal of accepted card allowed
#guard (issuancePermitted {replacement := Replacement.renewal, replacedCardAccepted := true} == true)

-- renewal without activation (P03 P04): activation rule only for substitutions
#guard (issuancePermitted {replacement := Replacement.renewal, replacedCardAccepted := true, activationRequiredBeforeFirstUse := false} == true)

-- renewal of non-accepted card (P03): renewal must be of an accepted card
#guard (issuancePermitted {replacement := Replacement.renewal, replacedCardAccepted := false} == false)

-- renewal of non-accepted card but requested (P02 P03): request suffices under P02
#guard (issuancePermitted {inResponseToRequest := true, replacement := Replacement.renewal, replacedCardAccepted := false} == true)

-- substitution with activation (P03 P04): substitution for accepted card with activation
#guard (issuancePermitted {replacement := Replacement.substitution, replacedCardAccepted := true, activationRequiredBeforeFirstUse := true} == true)

-- substitution without activation (P03 P04): substitution may be issued only if activation process
#guard (issuancePermitted {replacement := Replacement.substitution, replacedCardAccepted := true, activationRequiredBeforeFirstUse := false} == false)

-- requested substitution without activation (P02 P04): P04 'only if' applies to any card issued in substitution for an accepted card
#guard (issuancePermitted {inResponseToRequest := true, replacement := Replacement.substitution, replacedCardAccepted := true, activationRequiredBeforeFirstUse := false} == false)

-- substitution of non-accepted card, unrequested (P03): replaced card not accepted, no request
#guard (issuancePermitted {replacement := Replacement.substitution, replacedCardAccepted := false, activationRequiredBeforeFirstUse := true} == false)

-- activation alone, new unrequested card (P01 P04): activation does not authorize an unsolicited card
#guard (issuancePermitted {activationRequiredBeforeFirstUse := true} == false)

-- requested new card with activation (P02): requested
#guard (issuancePermitted {inResponseToRequest := true, activationRequiredBeforeFirstUse := true} == true)

-- audit 1 case 0 (whole section): The card was requested, so (a)(1) allows it. Subdivision (b)'s activation requirement covers only substitutes for an *accepted* credit card, and the replaced card here was not accepted, so (b) does not apply.
#guard (issuancePermitted { inResponseToRequest := true, replacement := .substitution, replacedCardAccepted := false, activationRequiredBeforeFirstUse := false } == true)

end CaliforniaLaw.CIV.S1747_05
