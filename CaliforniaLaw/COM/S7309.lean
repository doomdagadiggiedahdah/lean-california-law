/-!
# Commercial Code § 7309

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) A carrier that issues a bill of lading, whether negotiable or nonnegotiable, shall exercise the degree of care in relation to the goods which a reasonably careful person would exercise under similar circumstances.

**P02** This subdivision does not affect any statute, regulation, or rule of law that imposes liability upon a common carrier for damages not caused by its negligence.

**P03** (b) Damages may be limited by a term in the bill of lading or in a transportation agreement that the carrier’s liability may not exceed a value stated in the bill or transportation agreement if the carrier’s rates are dependent upon value and the consignor is afforded an opportunity to declare a higher value and the consignor is advised of the opportunity.

**P04** However, such a limitation is not effective with respect to the carrier’s
liability for conversion to its own use.

**P05** (c) Reasonable provisions as to the time and manner of presenting claims and commencing actions based on the shipment may be included in a bill of lading or a transportation agreement.
-/

/-!
## Choices made where the text is open

- P03 lists three conditions joined by "and" (rates value-dependent, opportunity to declare higher, consignor advised). I required all three, plus a limit term. A person should confirm.
- P03 "opportunity afforded" and "advised" are separate facts in the header; I required both.
- Whether a claim-timing provision is "reasonable" is left to a court; it is taken as a given fact.
- P01 and P02 (duty of care, liability without negligence for common carriers) are not modelled; the header does not cover liability.
- A stated value of zero with an otherwise effective limit term: whether a cap of 0 is a meaningful "value stated" is not addressed.
-/

/-!
## Points a checker marked as unclear or missing

- The P01 duty of reasonable care and the P02 rule that other strict-liability law survives are not modeled. recoverableCents assumes liability is already established.
-/

namespace CaliforniaLaw.COM.S7309

/-- A shipment loss where a carrier issued a bill of lading (COM 7309). -/
structure Case where
  /-- P01, P03: the actual damages for which the carrier is liable, in cents (before any limit). -/
  damagesCents : Nat := 0
  /-- P03: the bill of lading or transportation agreement has a term limiting liability to a stated value. -/
  hasLimitTerm : Bool := false
  /-- P03: the stated value cap in that term, in cents. Ignored when there is no limit term. -/
  limitCents : Nat := 0
  /-- P03: the carrier's rates are dependent upon value. -/
  ratesDependOnValue : Bool := false
  /-- P03: the consignor was afforded an opportunity to declare a higher value. -/
  opportunityToDeclareHigher : Bool := false
  /-- P03: the consignor was advised of that opportunity. -/
  consignorAdvised : Bool := false
  /-- P04: the loss is liability for conversion to the carrier's own use. -/
  conversionToOwnUse : Bool := false
  /-- P05: a bill of lading or transportation agreement contains a provision about the time or manner of presenting claims or commencing actions on the shipment. -/
  hasClaimProvision : Bool := false
  /-- P05: that provision is reasonable (a yes/no question left to a court). -/
  claimProvisionReasonable : Bool := true
  deriving DecidableEq, Repr

/-- Helper: the limit term is effective (P03 all conditions, P04 not conversion). -/
def limitEffective (c : Case) : Bool :=
  c.hasLimitTerm && c.ratesDependOnValue && c.opportunityToDeclareHigher &&
    c.consignorAdvised && !c.conversionToOwnUse

/-- The most the carrier must pay, in cents, assuming the carrier is liable for the damages: the damages, capped at the stated value only if the limit term is effective (P03: term present, rates value-dependent, opportunity afforded, consignor advised; P04: never effective for conversion to own use). Does NOT decide whether the carrier is liable or negligent. -/
-- "Damages may be limited by a term in the bill of lading or in a transportation agreement that the carrier's liability may not exceed a value stated ... if the carrier's rates are dependent upon value and the consignor is afforded an opportunity to declare a higher value and the consignor is advised of the opportunity."
-- "However, such a limitation is not effective with respect to the carrier's liability for conversion to its own use."
def recoverableCents (c : Case) : Nat :=
  if limitEffective c then Nat.min c.damagesCents c.limitCents else c.damagesCents

/-- True if the claim/action-timing provision is allowed (P05): there is such a provision and it is reasonable. False if there is none or it is unreasonable. -/
-- "Reasonable provisions as to the time and manner of presenting claims and commencing actions based on the shipment may be included..."
def claimProvisionAllowed (c : Case) : Bool :=
  c.hasClaimProvision && c.claimProvisionReasonable

def fullLimit : Case :=
  { damagesCents := 1000, hasLimitTerm := true, limitCents := 600, ratesDependOnValue := true,
    opportunityToDeclareHigher := true, consignorAdvised := true }

#guard recoverableCents fullLimit == 600
#guard recoverableCents { fullLimit with damagesCents := 600 } == 600
#guard recoverableCents { fullLimit with damagesCents := 601 } == 600
#guard recoverableCents { fullLimit with damagesCents := 599 } == 599
#guard recoverableCents { fullLimit with conversionToOwnUse := true } == 1000
#guard recoverableCents { fullLimit with ratesDependOnValue := false } == 1000
#guard recoverableCents { fullLimit with opportunityToDeclareHigher := false } == 1000
#guard recoverableCents { fullLimit with consignorAdvised := false } == 1000
#guard recoverableCents { fullLimit with hasLimitTerm := false } == 1000
#guard recoverableCents { fullLimit with limitCents := 0 } == 0
#guard claimProvisionAllowed { hasClaimProvision := true } == true
#guard claimProvisionAllowed { hasClaimProvision := true, claimProvisionReasonable := false } == false
#guard claimProvisionAllowed { hasClaimProvision := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- effective limit caps damages (P03): all conditions met; liability may not exceed stated value 5000
#guard (recoverableCents {damagesCents := 10000, hasLimitTerm := true, limitCents := 5000, ratesDependOnValue := true, opportunityToDeclareHigher := true, consignorAdvised := true} == 5000)

-- damages exactly at limit (P03): damages equal the cap
#guard (recoverableCents {damagesCents := 5000, hasLimitTerm := true, limitCents := 5000, ratesDependOnValue := true, opportunityToDeclareHigher := true, consignorAdvised := true} == 5000)

-- damages one under limit (P03): cap does not raise damages
#guard (recoverableCents {damagesCents := 4999, hasLimitTerm := true, limitCents := 5000, ratesDependOnValue := true, opportunityToDeclareHigher := true, consignorAdvised := true} == 4999)

-- damages one over limit (P03): capped at stated value
#guard (recoverableCents {damagesCents := 5001, hasLimitTerm := true, limitCents := 5000, ratesDependOnValue := true, opportunityToDeclareHigher := true, consignorAdvised := true} == 5000)

-- no limit term (P01 P03): no term limiting liability
#guard (recoverableCents {damagesCents := 10000, hasLimitTerm := false, limitCents := 5000, ratesDependOnValue := true, opportunityToDeclareHigher := true, consignorAdvised := true} == 10000)

-- rates not value-dependent (P03): limit only if rates depend on value
#guard (recoverableCents {damagesCents := 10000, hasLimitTerm := true, limitCents := 5000, ratesDependOnValue := false, opportunityToDeclareHigher := true, consignorAdvised := true} == 10000)

-- no opportunity to declare higher (P03): consignor must be afforded opportunity
#guard (recoverableCents {damagesCents := 10000, hasLimitTerm := true, limitCents := 5000, ratesDependOnValue := true, opportunityToDeclareHigher := false, consignorAdvised := true} == 10000)

-- consignor not advised (P03): consignor must be advised of the opportunity
#guard (recoverableCents {damagesCents := 10000, hasLimitTerm := true, limitCents := 5000, ratesDependOnValue := true, opportunityToDeclareHigher := true, consignorAdvised := false} == 10000)

-- conversion to own use (P03 P04): limitation not effective for conversion to own use
#guard (recoverableCents {damagesCents := 10000, hasLimitTerm := true, limitCents := 5000, ratesDependOnValue := true, opportunityToDeclareHigher := true, consignorAdvised := true, conversionToOwnUse := true} == 10000)

-- conversion, damages under limit (P04): full damages
#guard (recoverableCents {damagesCents := 3000, hasLimitTerm := true, limitCents := 5000, ratesDependOnValue := true, opportunityToDeclareHigher := true, consignorAdvised := true, conversionToOwnUse := true} == 3000)

-- no limit term, default (P01): no limit term by default
#guard (recoverableCents {damagesCents := 7777} == 7777)

-- large cap above damages (P03): liability may not exceed cap; damages below cap
#guard (recoverableCents {damagesCents := 10000, hasLimitTerm := true, limitCents := 20000, ratesDependOnValue := true, opportunityToDeclareHigher := true, consignorAdvised := true} == 10000)

-- no conditions except term (P03): rate/opportunity/advice conditions all missing
#guard (recoverableCents {damagesCents := 10000, hasLimitTerm := true, limitCents := 5000} == 10000)

-- reasonable claim provision (P05): reasonable provisions may be included
#guard (claimProvisionAllowed {hasClaimProvision := true, claimProvisionReasonable := true} == true)

-- unreasonable claim provision (P05): only reasonable provisions allowed
#guard (claimProvisionAllowed {hasClaimProvision := true, claimProvisionReasonable := false} == false)

-- no claim provision (P05): header: false if there is none
#guard (claimProvisionAllowed {hasClaimProvision := false} == false)

end CaliforniaLaw.COM.S7309
