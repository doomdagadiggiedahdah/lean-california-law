/-!
# Commercial Code § 8104

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) A person acquires a security or an interest therein, under this division, if either of the following applies:

**P02** (1) The person is a purchaser to whom a security is delivered pursuant to Section 8301; or

**P03** (2) The person acquires a security entitlement to the security pursuant to Section 8501.

**P04** (b) A person acquires a financial asset, other than a security, or an interest therein, under this division, if the person acquires a security entitlement to the financial asset.

**P05** (c) A person who acquires a security entitlement to a security or other financial asset has the rights specified in Chapter 5 (commencing with Section 8501), but is a purchaser of any security, security entitlement, or other financial asset held by the securities intermediary only to the extent provided in Section 8503.

**P06** (d) Unless the context shows that a
different meaning is intended, a person who is required by other law, regulation, rule, or agreement to transfer, deliver, present, surrender, exchange, or otherwise put in the possession of another person a security or financial asset satisfies that requirement by causing the other person to acquire an interest in the security or financial asset pursuant to subdivision (a) or (b).
-/

/-!
## Choices made where the text is open

- Subdivision (d) is read as applying only when there is a requirement from other law or agreement; if there is none, the rule returns false rather than "not applicable".
- Whether a non-security financial asset delivered under Section 8301 can be acquired is read as no, following (b).
- Section 8301 and 8501 facts are taken as given by the header; their own conditions are outside this section.
- A non-security financial asset "delivered under Section 8301" without an entitlement: 8301 concerns securities, so the fact combination is incoherent and (b) says only "if", not "only if".
- satisfiesDeliveryRequirement when no other law or agreement imposes a delivery requirement: there is no requirement to satisfy.
-/

/-!
## Points a checker marked as unclear or missing

- P06 — causedOtherToAcquireInterest is an input that bundles 'acquired under (a) or (b)'. It is not computed from acquiresAsset. This is consistent with the words if the input is entered correctly.
- P05 — the rights of an entitlement holder and limited purchaser status under 8503 are not modelled. No modelled output depends on them.
-/

namespace CaliforniaLaw.COM.S8104

/-- Facts for Commercial Code 8104 (acquisition of securities and financial assets). -/
structure Case where
  /-- P01-P04: the asset is a security (true) or a financial asset other than a security (false). -/
  assetIsSecurity : Bool := true
  /-- P02: the person is a purchaser to whom the security is delivered under Section 8301. -/
  purchaserDeliveredUnder8301 : Bool := false
  /-- P03, P04: the person acquires a security entitlement to the asset under Section 8501. -/
  acquiredEntitlementUnder8501 : Bool := false
  /-- P06: other law, regulation, rule or agreement requires the person to transfer, deliver, present, surrender, exchange or otherwise put the security or financial asset in another's possession. -/
  requiredToDeliverByOtherLaw : Bool := false
  /-- P06: the person caused the other person to acquire an interest in it under (a) or (b), i.e. in the way matching this case's asset type. -/
  causedOtherToAcquireInterest : Bool := false
  /-- P06: the context shows a different meaning is intended. -/
  contextShowsDifferentMeaning : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person acquires the asset or an interest in it under this division (P01-P04): security via 8301 delivery or 8501 entitlement; non-security financial asset only via 8501 entitlement. Does NOT cover the rights or purchaser status under P05. -/
-- (a) "A person acquires a security or an interest therein ... if either of the following
-- applies: (1) The person is a purchaser to whom a security is delivered pursuant to Section
-- 8301; or (2) The person acquires a security entitlement to the security pursuant to Section
-- 8501." (b) "A person acquires a financial asset, other than a security, or an interest
-- therein ... if the person acquires a security entitlement to the financial asset."
def acquiresAsset (c : Case) : Bool :=
  if c.assetIsSecurity then c.purchaserDeliveredUnder8301 || c.acquiredEntitlementUnder8501
  else c.acquiredEntitlementUnder8501

/-- Whether the person satisfies the requirement to deliver etc. by causing the other person to acquire an interest (P06). False if context shows a different meaning. -/
-- (d) "Unless the context shows that a different meaning is intended, a person who is
-- required by other law, regulation, rule, or agreement to transfer, deliver, ... a security
-- or financial asset satisfies that requirement by causing the other person to acquire an
-- interest in the security or financial asset pursuant to subdivision (a) or (b)."
def satisfiesDeliveryRequirement (c : Case) : Bool :=
  c.requiredToDeliverByOtherLaw && c.causedOtherToAcquireInterest && !c.contextShowsDifferentMeaning

#guard acquiresAsset { purchaserDeliveredUnder8301 := true }
#guard acquiresAsset { acquiredEntitlementUnder8501 := true }
#guard !(acquiresAsset {})
#guard !(acquiresAsset { assetIsSecurity := false, purchaserDeliveredUnder8301 := true })
#guard acquiresAsset { assetIsSecurity := false, acquiredEntitlementUnder8501 := true }
#guard !(acquiresAsset { assetIsSecurity := false })
#guard satisfiesDeliveryRequirement { requiredToDeliverByOtherLaw := true, causedOtherToAcquireInterest := true }
#guard !(satisfiesDeliveryRequirement { requiredToDeliverByOtherLaw := true, causedOtherToAcquireInterest := true, contextShowsDifferentMeaning := true })
#guard !(satisfiesDeliveryRequirement { requiredToDeliverByOtherLaw := true })
#guard !(satisfiesDeliveryRequirement { causedOtherToAcquireInterest := true })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- security delivered under 8301 (P01 P02): purchaser to whom security delivered
#guard (acquiresAsset {assetIsSecurity := true, purchaserDeliveredUnder8301 := true} == true)

-- security via entitlement (P01 P03): security entitlement under 8501
#guard (acquiresAsset {assetIsSecurity := true, acquiredEntitlementUnder8501 := true} == true)

-- security both ways (P01 P02 P03): either suffices
#guard (acquiresAsset {assetIsSecurity := true, purchaserDeliveredUnder8301 := true, acquiredEntitlementUnder8501 := true} == true)

-- security neither way (P01): neither listed method applies
#guard (acquiresAsset {assetIsSecurity := true} == false)

-- financial asset via entitlement (P04): acquires security entitlement to financial asset
#guard (acquiresAsset {assetIsSecurity := false, acquiredEntitlementUnder8501 := true} == true)

-- financial asset no entitlement (P04): no entitlement acquired
#guard (acquiresAsset {assetIsSecurity := false} == false)

-- delivery requirement satisfied (P06): caused other to acquire interest under (a) or (b)
#guard (satisfiesDeliveryRequirement {requiredToDeliverByOtherLaw := true, causedOtherToAcquireInterest := true} == true)

-- context shows different meaning (P06): rule yields to contrary context
#guard (satisfiesDeliveryRequirement {requiredToDeliverByOtherLaw := true, causedOtherToAcquireInterest := true, contextShowsDifferentMeaning := true} == false)

-- did not cause acquisition (P06): rule only satisfied by causing acquisition
#guard (satisfiesDeliveryRequirement {requiredToDeliverByOtherLaw := true, causedOtherToAcquireInterest := false} == false)

-- financial asset requirement satisfied (P04 P06): applies to financial assets via (b)
#guard (satisfiesDeliveryRequirement {assetIsSecurity := false, requiredToDeliverByOtherLaw := true, causedOtherToAcquireInterest := true} == true)

-- not caused and context differs (P06): neither condition favors satisfaction
#guard (satisfiesDeliveryRequirement {requiredToDeliverByOtherLaw := true, contextShowsDifferentMeaning := true} == false)

-- security delivered, financial-asset flag irrelevant entitlement absent (P02): 8301 delivery alone suffices for a security
#guard (acquiresAsset {assetIsSecurity := true, purchaserDeliveredUnder8301 := true, acquiredEntitlementUnder8501 := false} == true)

end CaliforniaLaw.COM.S8104
