/-!
# Civil Code § 1942.8

Status: **passed**

## The law

Stats. 2025, Ch. 506, Sec. 1 (AB 1414, 2025-26 session). In force from 2026-01-01.

**P01** (a) For any residential tenancy commenced, renewed, or continuing on a month-to-month or other periodic basis, on or after January 1, 2026, a
landlord or their agent shall allow the tenant to opt out of paying for any subscription from a third-party internet service provider, such as through a bulk-billing arrangement, to provide service for wired internet, cellular, or satellite service that is offered in connection with the tenancy.

**P02** (b) A landlord or their agent shall not retaliate against a tenant for exercising the
tenant’s rights under this section, consistent with the protections provided in Section 1942.5.

**P03** (c) If the landlord or their agent violates subdivision (a), the tenant may deduct the cost of the subscription to the third-party internet service provider from the rent.

**P04** (d) This section does not prevent a
landlord or their agent from offering bulk-billing arrangements to their tenants.

**P05** (e) For the purposes of this section,
“internet service provider” has the same meaning as that term is defined in Section 3100.
-/

/-!
## Choices made where the text is open

- P01: does "on a month-to-month or other periodic basis" qualify only "continuing", or also "commenced" and "renewed"? I followed the header description (only "continuing"). Confirm.
- P05: the meaning of "internet service provider" comes from Section 3100, which is not in this text; I rely on the header field thirdPartyIspSubscription.
- P03: the deduction is the subscription cost for the rent period as given; the text does not say whether it can be taken more than once or for past periods.
- P02 (retaliation, Section 1942.5) is not modelled.
- Whether "on a month-to-month or other periodic basis" modifies "commenced" and "renewed" as well as "continuing", i.e. whether a fixed-term tenancy commenced or renewed on or after 2026-01-01 is covered.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'commenced, renewed, or continuing on a month-to-month or other periodic basis' - the code reads 'periodic basis' as qualifying only 'continuing', so fixed-term tenancies commenced or renewed on or after 2026-01-01 are covered. Reading it as qualifying all three verbs is also grammatical.
-/

namespace CaliforniaLaw.CIV.S1942_8

/-- Facts about one residential tenancy and one internet subscription (P01-P05). -/
structure Case where
  /-- The tenancy is residential (P01). -/
  residential : Bool := true
  /-- The tenancy commenced on or after January 1, 2026 (P01). Independent of the other tenancy-timing fields: a fixed-term lease signed in March 2026 has this true. -/
  commencedOnOrAfter2026 : Bool := false
  /-- The tenancy was renewed on or after January 1, 2026 (P01). -/
  renewedOnOrAfter2026 : Bool := false
  /-- The tenancy is month-to-month or other periodic (P01). False for a fixed term. -/
  periodic : Bool := false
  /-- The tenancy is continuing on or after January 1, 2026 (P01). A fixed-term lease signed in 2025 that is merely still running, with no renewal, has this true but periodic false. -/
  continuingOnOrAfter2026 : Bool := false
  /-- The subscription is from a third-party internet service provider (as defined in Section 3100: one yes/no) for wired internet, cellular or satellite service, such as through bulk billing (P01, P05). -/
  thirdPartyIspSubscription : Bool := true
  /-- The subscription is offered in connection with the tenancy (P01). -/
  offeredWithTenancy : Bool := true
  /-- The landlord or agent allowed the tenant to opt out of paying for it (P01). -/
  landlordAllowedOptOut : Bool := false
  /-- Cost of the subscription to be deducted, in cents for the rent period (P03). -/
  subscriptionCostCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the landlord must allow the tenant to opt out (P01): the tenancy is residential and was commenced or renewed on or after 2026-01-01, or is periodic and continuing on or after it; and the subscription is a covered third-party ISP subscription offered in connection with the tenancy. True even if the landlord complied. Does NOT cover retaliation (P02). -/
-- P01: "For any residential tenancy commenced, renewed, or continuing on a month-to-month or other periodic basis, on or after January 1, 2026, a landlord or their agent shall allow the tenant to opt out of paying for any subscription from a third-party internet service provider ... that is offered in connection with the tenancy."
-- P05: "'internet service provider' has the same meaning as that term is defined in Section 3100." (taken as the yes/no field thirdPartyIspSubscription)
-- Reading chosen (as in the header description): "on a month-to-month or other periodic basis" qualifies only "continuing";
-- commenced or renewed tenancies qualify whether fixed-term or periodic.
def mustAllowOptOut (c : Case) : Bool :=
  c.residential
    && (c.commencedOnOrAfter2026 || c.renewedOnOrAfter2026
        || (c.periodic && c.continuingOnOrAfter2026))
    && c.thirdPartyIspSubscription
    && c.offeredWithTenancy

/-- Amount in cents the tenant may deduct from rent (P03): the subscription cost if the landlord had to allow opt-out and did not, else 0. -/
-- P03: "If the landlord or their agent violates subdivision (a), the tenant may deduct the cost of the subscription ... from the rent."
def rentDeductionCents (c : Case) : Nat :=
  if mustAllowOptOut c && !c.landlordAllowedOptOut then c.subscriptionCostCents else 0

#guard mustAllowOptOut {} == false
#guard mustAllowOptOut { commencedOnOrAfter2026 := true } == true
#guard mustAllowOptOut { renewedOnOrAfter2026 := true } == true
#guard mustAllowOptOut { periodic := true, continuingOnOrAfter2026 := true } == true
#guard mustAllowOptOut { continuingOnOrAfter2026 := true } == false
#guard mustAllowOptOut { periodic := true } == false
#guard mustAllowOptOut { commencedOnOrAfter2026 := true, residential := false } == false
#guard mustAllowOptOut { commencedOnOrAfter2026 := true, thirdPartyIspSubscription := false } == false
#guard mustAllowOptOut { commencedOnOrAfter2026 := true, offeredWithTenancy := false } == false
#guard rentDeductionCents { commencedOnOrAfter2026 := true, subscriptionCostCents := 5000 } == 5000
#guard rentDeductionCents { commencedOnOrAfter2026 := true, subscriptionCostCents := 5000, landlordAllowedOptOut := true } == 0
#guard rentDeductionCents { subscriptionCostCents := 5000 } == 0
#guard rentDeductionCents { commencedOnOrAfter2026 := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- periodic tenancy commenced 2026 (P01): commenced on or after Jan 1 2026
#guard (mustAllowOptOut {periodic := true, commencedOnOrAfter2026 := true} == true)

-- periodic tenancy renewed 2026 (P01): renewed on or after Jan 1 2026
#guard (mustAllowOptOut {periodic := true, renewedOnOrAfter2026 := true} == true)

-- periodic tenancy continuing (P01): continuing on periodic basis
#guard (mustAllowOptOut {periodic := true, continuingOnOrAfter2026 := true} == true)

-- fixed term merely continuing (P01): continuing must be on a periodic basis
#guard (mustAllowOptOut {periodic := false, continuingOnOrAfter2026 := true} == false)

-- no tenancy timing in 2026 (P01): not commenced, renewed, or continuing on or after 2026
#guard (mustAllowOptOut {periodic := true} == false)

-- not residential (P01): residential tenancies only
#guard (mustAllowOptOut {residential := false, periodic := true, commencedOnOrAfter2026 := true} == false)

-- not a third-party ISP subscription (P01 P05): only third-party ISP subscriptions
#guard (mustAllowOptOut {periodic := true, continuingOnOrAfter2026 := true, thirdPartyIspSubscription := false} == false)

-- not offered with tenancy (P01): must be offered in connection with tenancy
#guard (mustAllowOptOut {periodic := true, continuingOnOrAfter2026 := true, offeredWithTenancy := false} == false)

-- landlord complied, duty still exists (P01): duty applies regardless of compliance
#guard (mustAllowOptOut {periodic := true, continuingOnOrAfter2026 := true, landlordAllowedOptOut := true} == true)

-- landlord refused opt-out, deduct cost (P03): tenant may deduct cost of subscription
#guard (rentDeductionCents {periodic := true, continuingOnOrAfter2026 := true, landlordAllowedOptOut := false, subscriptionCostCents := 5000} == 5000)

-- landlord allowed opt-out, no deduction (P03): no violation
#guard (rentDeductionCents {periodic := true, continuingOnOrAfter2026 := true, landlordAllowedOptOut := true, subscriptionCostCents := 5000} == 0)

-- fixed term continuing, no deduction (P01 P03): no duty, no violation
#guard (rentDeductionCents {periodic := false, continuingOnOrAfter2026 := true, subscriptionCostCents := 5000} == 0)

-- not third-party ISP, no deduction (P03): no duty
#guard (rentDeductionCents {periodic := true, commencedOnOrAfter2026 := true, thirdPartyIspSubscription := false, subscriptionCostCents := 5000} == 0)

-- renewed periodic, refused, deduct (P01 P03): violation of (a)
#guard (rentDeductionCents {periodic := true, renewedOnOrAfter2026 := true, subscriptionCostCents := 7500} == 7500)

end CaliforniaLaw.CIV.S1942_8
