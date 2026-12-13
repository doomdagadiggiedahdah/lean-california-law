/-!
# Commercial Code § 8210

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) In this section, “overissue” means the issue of securities in excess of the amount the issuer has corporate power to issue, but an overissue does not occur if appropriate action has cured the overissue.

**P02** (b) Except as otherwise provided in subdivisions (c) and (d), the provisions of this division that validate a security or compel its issue or reissue do not apply to the extent that validation, issue, or reissue would result in overissue.

**P03** (c) If an identical security not constituting an overissue is reasonably available for purchase, a person entitled to issue or validation may compel the issuer to purchase the security and deliver it if certificated or register its transfer if uncertificated, against surrender of any security certificate the person holds.

**P04** (d) If a security is not reasonably available for purchase, a person entitled to issue or validation may recover from the
issuer the price the person or the last purchaser for value paid for it with interest from the date of the person’s demand.
-/

/-!
## Choices made where the text is open

- Overissue is blocked only when validation would result in overissue and the overissue is not cured; the fields issuedExceedsCorporatePower is not otherwise used. Is that the intended reading?
- When both (c) and (d) could be argued (identical security available), I chose (c) compelPurchase; (d) applies only when none is reasonably available. The person's choice to not use the remedy is not modelled.
- "Reasonably available" is left to the header fact (a court question).
- validationWouldResultInOverissue true together with overissueCured true: whether the cure means no overissue results (issue allowed) or the field already controls; left out.
- No overissue but an identical security is reasonably available: (c) read literally would apply, but (c) is framed as an exception to (b); whether the result is issueOrValidate or compelPurchase is left out.
-/

/-!
## Points a checker marked as unclear or missing

- P04 'the price the person or the last purchaser for value paid' does not say which price controls; the code takes one pricePaidCents input, leaving the choice to the caller.
- issuedExceedsCorporatePower is unused; the decision turns on validationWouldResultInOverissue together with overissueCured. That is a consistent reading of P01/P02.
- P02 bars validation/issue only 'to the extent' it would result in overissue; the model is all-or-nothing per case, so a partial issue (part within corporate power, part beyond it) cannot be expressed.
- interest from the date of the person's demand (P04) is not computed, and the demand date is not a fact.
- the remedies in P03/P04 belong to 'a person entitled to issue or validation'; the model assumes this and has no fact for it. P03's 'against surrender of any security certificate the person holds' is not modelled.
-/

namespace CaliforniaLaw.COM.S8210

/-- What the person entitled to issue or validation can get (P02-P04). -/
inductive Remedy where
  /-- P02: validation, issue or reissue would result in overissue and no remedy applies; not available. -/
  | notAvailable
  /-- P02: validation, issue or reissue is allowed (no overissue results). -/
  | issueOrValidate
  /-- P03: compel the issuer to purchase an identical security and deliver or register it against surrender of the certificate. -/
  | compelPurchase
  /-- P04: recover from the issuer the price paid with interest from the date of demand, in cents (excluding interest). -/
  | recoverPrice (priceCents : Nat)
  deriving DecidableEq, Repr

/-- Facts about a person entitled to issue or validation of a security. -/
structure Case where
  /-- P01: the issuer has issued securities in excess of the amount it has corporate power to issue. -/
  issuedExceedsCorporatePower : Bool := false
  /-- P01: appropriate action has cured the overissue. -/
  overissueCured : Bool := false
  /-- P02: validating, issuing or reissuing this security would result in (add to) an overissue. -/
  validationWouldResultInOverissue : Bool := false
  /-- P03: an identical security not constituting an overissue is reasonably available for purchase. -/
  identicalSecurityReasonablyAvailable : Bool := false
  /-- P04: price in cents paid by the person or the last purchaser for value. -/
  pricePaidCents : Nat := 0
  deriving DecidableEq, Repr

/-- What remedy the person entitled to issue or validation has (P01-P04). Does NOT compute interest. -/
-- (a) "'overissue' means the issue of securities in excess of the amount the issuer has corporate power
-- to issue, but an overissue does not occur if appropriate action has cured the overissue."
-- (b) "Except as otherwise provided in subdivisions (c) and (d), the provisions of this division that
-- validate a security or compel its issue or reissue do not apply to the extent that validation, issue,
-- or reissue would result in overissue."
-- (c) "If an identical security not constituting an overissue is reasonably available for purchase, a
-- person entitled ... may compel the issuer to purchase the security and deliver it ..."
-- (d) "If a security is not reasonably available for purchase, a person entitled ... may recover from the
-- issuer the price the person or the last purchaser for value paid for it with interest ..."
-- Reading: an overissue that is cured does not occur, so a cured overissue blocks nothing.
def remedy (c : Case) : Remedy :=
  if c.validationWouldResultInOverissue && !c.overissueCured then
    if c.identicalSecurityReasonablyAvailable then Remedy.compelPurchase
    else Remedy.recoverPrice c.pricePaidCents
  else Remedy.issueOrValidate

#guard remedy {} = Remedy.issueOrValidate
#guard remedy { validationWouldResultInOverissue := true } = Remedy.recoverPrice 0
#guard remedy { validationWouldResultInOverissue := true, identicalSecurityReasonablyAvailable := true } = Remedy.compelPurchase
#guard remedy { validationWouldResultInOverissue := true, pricePaidCents := 1 } = Remedy.recoverPrice 1
#guard remedy { validationWouldResultInOverissue := true, pricePaidCents := 12345 } = Remedy.recoverPrice 12345
#guard remedy { issuedExceedsCorporatePower := true, overissueCured := true, validationWouldResultInOverissue := true } = Remedy.issueOrValidate
#guard remedy { issuedExceedsCorporatePower := true, validationWouldResultInOverissue := true, identicalSecurityReasonablyAvailable := true, pricePaidCents := 5 } = Remedy.compelPurchase
#guard remedy { identicalSecurityReasonablyAvailable := true } = Remedy.issueOrValidate
#guard remedy { issuedExceedsCorporatePower := true } = Remedy.issueOrValidate

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no overissue (P02): (b) bars only where overissue would result
#guard (remedy {} == Remedy.issueOrValidate)

-- issuer over power, but this one adds none (P01 P02): this validation would not result in overissue
#guard (remedy {issuedExceedsCorporatePower := true, validationWouldResultInOverissue := false} == Remedy.issueOrValidate)

-- cured, no further overissue (P01 P02): no overissue results
#guard (remedy {issuedExceedsCorporatePower := true, overissueCured := true} == Remedy.issueOrValidate)

-- overissue, not available, $5000 (P04): (d) recover price paid
#guard (remedy {validationWouldResultInOverissue := true, pricePaidCents := 500000} == Remedy.recoverPrice 500000)

-- overissue, identical available (P03): (c)
#guard (remedy {validationWouldResultInOverissue := true, identicalSecurityReasonablyAvailable := true} == Remedy.compelPurchase)

-- overissue, identical available, price set (P03): (c) applies when available
#guard (remedy {validationWouldResultInOverissue := true, identicalSecurityReasonablyAvailable := true, pricePaidCents := 5000} == Remedy.compelPurchase)

-- overissue, not available, $100 (P04): (d) recover price paid
#guard (remedy {validationWouldResultInOverissue := true, pricePaidCents := 10000} == Remedy.recoverPrice 10000)

-- overissue, not available, price 0 (P04): (d) price paid is 0
#guard (remedy {validationWouldResultInOverissue := true, pricePaidCents := 0} == Remedy.recoverPrice 0)

-- overissue, not available, 1 cent (P04): (d)
#guard (remedy {validationWouldResultInOverissue := true, pricePaidCents := 1} == Remedy.recoverPrice 1)

-- overissue, not available, $1234.56 (P04): (d)
#guard (remedy {validationWouldResultInOverissue := true, pricePaidCents := 123456} == Remedy.recoverPrice 123456)

-- overissue with exceeding power, not available (P01 P04): (d)
#guard (remedy {issuedExceedsCorporatePower := true, validationWouldResultInOverissue := true, pricePaidCents := 2500} == Remedy.recoverPrice 2500)

-- overissue, not available is not notAvailable (P04): (d) always gives a remedy when not available
#guard (!(remedy {validationWouldResultInOverissue := true, pricePaidCents := 700} == Remedy.notAvailable))

end CaliforniaLaw.COM.S8210
