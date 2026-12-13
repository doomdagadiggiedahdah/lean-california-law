/-!
# Business and Professions Code § 17550.10

Status: **passed**

## The law

Stats. 1998, Ch. 924, Sec. 4 (SB 2175, 1997-98 session). In force from 1999-01-01.

**P01** “Travel certificate” means a writing that represents the holder is entitled to air or sea transportation or travel services, to a discount or reduced price for that transportation or those travel services, or to purchase that transportation or those travel services from a specified source, whether or not the holder is required to pay additional money or fulfill any requirements in order to utilize the certificate.
-/

/-!
## Choices made where the text is open

- Does "air or sea" modify both "transportation" and "travel services"? I followed the header: one field for air or sea transportation or travel services. Whether land-only travel services count is left to the caller.
- "Represents" the entitlement: is it enough that the writing says so, or must the entitlement be real? I treated it as what the writing represents.
-/

/-!
## Points a checker marked as unclear or missing

- Whether the entitlement is to 'air or sea' transportation or 'travel services' (as opposed to, say, land transportation that is not a travel service) is folded into the input flags and cannot be checked separately.
-/

namespace CaliforniaLaw.BPC.S17550_10

/-- A writing asked about as a travel certificate (P01). -/
structure Case where
  /-- It is a writing (P01). -/
  isWriting : Bool := false
  /-- It represents the holder is entitled to air or sea transportation or travel services (P01). -/
  entitlesToTransportOrServices : Bool := false
  /-- It represents the holder is entitled to a discount or reduced price for such transportation or services (P01). -/
  entitlesToDiscount : Bool := false
  /-- It represents the holder may purchase such transportation or services from a specified source (P01). -/
  entitlesToPurchaseFromSource : Bool := false
  /-- The holder must pay more money or meet requirements to use it; this does not matter (P01). -/
  requiresExtraPaymentOrConditions : Bool := false
  deriving DecidableEq, Repr

/-- Whether the writing is a "travel certificate" under P01. -/
/- "'Travel certificate' means a writing that represents the holder is entitled to air or sea
   transportation or travel services, to a discount or reduced price for that transportation or those
   travel services, or to purchase that transportation or those travel services from a specified
   source, whether or not the holder is required to pay additional money or fulfill any requirements
   in order to utilize the certificate."
   A writing plus any one of the three alternatives; the "whether or not" clause makes
   requiresExtraPaymentOrConditions irrelevant. -/
def isTravelCertificate (c : Case) : Bool :=
  c.isWriting &&
  (c.entitlesToTransportOrServices || c.entitlesToDiscount || c.entitlesToPurchaseFromSource)

/- Tests -/
#guard isTravelCertificate {} = false
#guard isTravelCertificate { isWriting := true } = false
#guard isTravelCertificate { isWriting := true, entitlesToTransportOrServices := true } = true
#guard isTravelCertificate { isWriting := true, entitlesToDiscount := true } = true
#guard isTravelCertificate { isWriting := true, entitlesToPurchaseFromSource := true } = true
#guard isTravelCertificate { entitlesToTransportOrServices := true } = false
#guard isTravelCertificate { isWriting := true, entitlesToDiscount := true, requiresExtraPaymentOrConditions := true } = true
#guard isTravelCertificate { isWriting := true, requiresExtraPaymentOrConditions := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- writing entitling to transport (P01): first prong
#guard (isTravelCertificate {isWriting := true, entitlesToTransportOrServices := true} == true)

-- writing for discount (P01): second prong
#guard (isTravelCertificate {isWriting := true, entitlesToDiscount := true} == true)

-- writing to purchase from source (P01): third prong
#guard (isTravelCertificate {isWriting := true, entitlesToPurchaseFromSource := true} == true)

-- extra payment required still counts (P01): whether or not holder must pay more
#guard (isTravelCertificate {isWriting := true, entitlesToDiscount := true, requiresExtraPaymentOrConditions := true} == true)

-- not a writing (P01): must be a writing
#guard (isTravelCertificate {isWriting := false, entitlesToTransportOrServices := true} == false)

-- writing with no entitlement (P01): represents nothing
#guard (isTravelCertificate {isWriting := true} == false)

-- writing, only extra conditions (P01): no entitlement
#guard (isTravelCertificate {isWriting := true, requiresExtraPaymentOrConditions := true} == false)

-- purchase from source with extra requirements (P01): requirements irrelevant
#guard (isTravelCertificate {isWriting := true, entitlesToPurchaseFromSource := true, requiresExtraPaymentOrConditions := true} == true)

-- transport with extra payment (P01): requirements irrelevant
#guard (isTravelCertificate {isWriting := true, entitlesToTransportOrServices := true, requiresExtraPaymentOrConditions := true} == true)

-- not a writing, discount (P01): must be a writing
#guard (isTravelCertificate {isWriting := false, entitlesToDiscount := true} == false)

-- defaults (P01): nothing
#guard (isTravelCertificate {} == false)

-- all prongs (P01): any prong suffices
#guard (isTravelCertificate {isWriting := true, entitlesToTransportOrServices := true, entitlesToDiscount := true, entitlesToPurchaseFromSource := true} == true)

end CaliforniaLaw.BPC.S17550_10
