/-!
# Business and Professions Code § 17505

Status: **passed**

## The law

Stats. 1963, Ch. 1733. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** No person shall state, in an advertisement of his goods, that he is a producer, manufacturer, processor, wholesaler, or importer, or that he owns or controls a factory or other source of supply of goods, when such is not the fact, and no person shall in any other manner misrepresent the character, extent, volume, or type of his business.
-/

/-!
## Points a checker marked as unclear or missing

- the code does not model whether a false role or source claim made outside an advertisement of the person's goods falls under the second clause. The caller has to encode that through otherMisrepresentation.
-/

namespace CaliforniaLaw.BPC.S17505

/-- One person's statements about their business (P01). -/
structure Case where
  /-- The person stated, in an advertisement of his goods, that he is a producer, manufacturer, processor, wholesaler, or importer (P01). -/
  adClaimsProducerRole : Bool := false
  /-- That producer/manufacturer/processor/wholesaler/importer claim is in fact true (P01). Ignored if no such claim was made. -/
  producerRoleClaimTrue : Bool := false
  /-- The person stated, in an advertisement of his goods, that he owns or controls a factory or other source of supply of goods (P01). -/
  adClaimsOwnsSource : Bool := false
  /-- That claim of owning or controlling a factory or source of supply is in fact true (P01). Ignored if no such claim was made. -/
  ownsSourceClaimTrue : Bool := false
  /-- In any other manner (not covered by the two claims above), the person misrepresented the character, extent, volume, or type of his business (P01). -/
  otherMisrepresentation : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person's conduct is prohibited by the section: 1 if prohibited, 0 if not. Does not cover penalties or remedies. -/
-- P01: "No person shall state, in an advertisement of his goods, that he is a producer, ... or
-- that he owns or controls a factory ..., when such is not the fact, and no person shall in any
-- other manner misrepresent the character, extent, volume, or type of his business."
-- Each of the three prohibitions is separate; any one makes the conduct prohibited.
def isProhibited (c : Case) : Nat :=
  if (c.adClaimsProducerRole && !c.producerRoleClaimTrue)
      || (c.adClaimsOwnsSource && !c.ownsSourceClaimTrue)
      || c.otherMisrepresentation then 1 else 0

#guard isProhibited {} == 0
#guard isProhibited { adClaimsProducerRole := true, producerRoleClaimTrue := false } == 1
#guard isProhibited { adClaimsProducerRole := true, producerRoleClaimTrue := true } == 0
#guard isProhibited { adClaimsOwnsSource := true, ownsSourceClaimTrue := false } == 1
#guard isProhibited { adClaimsOwnsSource := true, ownsSourceClaimTrue := true } == 0
#guard isProhibited { otherMisrepresentation := true } == 1
#guard isProhibited { producerRoleClaimTrue := false, ownsSourceClaimTrue := false } == 0
#guard isProhibited { adClaimsProducerRole := true, producerRoleClaimTrue := true, adClaimsOwnsSource := true, ownsSourceClaimTrue := false } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing stated (P01): no claim and no misrepresentation
#guard (isProhibited {} == 0)

-- false producer claim (P01): claims to be producer etc. when not the fact
#guard (isProhibited {adClaimsProducerRole := true, producerRoleClaimTrue := false} == 1)

-- true producer claim (P01): only prohibited when such is not the fact
#guard (isProhibited {adClaimsProducerRole := true, producerRoleClaimTrue := true} == 0)

-- false factory claim (P01): claims to own or control a factory when not the fact
#guard (isProhibited {adClaimsOwnsSource := true, ownsSourceClaimTrue := false} == 1)

-- true factory claim (P01): claim is true
#guard (isProhibited {adClaimsOwnsSource := true, ownsSourceClaimTrue := true} == 0)

-- other misrepresentation only (P01): no person shall in any other manner misrepresent the business
#guard (isProhibited {otherMisrepresentation := true} == 1)

-- truth flag without claim (P01): no claim made, nothing false stated
#guard (isProhibited {producerRoleClaimTrue := false, ownsSourceClaimTrue := false} == 0)

-- true producer, false factory (P01): factory claim is false
#guard (isProhibited {adClaimsProducerRole := true, producerRoleClaimTrue := true, adClaimsOwnsSource := true, ownsSourceClaimTrue := false} == 1)

-- false producer, true factory (P01): producer claim is false
#guard (isProhibited {adClaimsProducerRole := true, producerRoleClaimTrue := false, adClaimsOwnsSource := true, ownsSourceClaimTrue := true} == 1)

-- both true claims (P01): both claims are fact
#guard (isProhibited {adClaimsProducerRole := true, producerRoleClaimTrue := true, adClaimsOwnsSource := true, ownsSourceClaimTrue := true} == 0)

-- true claims plus other misrepresentation (P01): other misrepresentation alone is prohibited
#guard (isProhibited {adClaimsProducerRole := true, producerRoleClaimTrue := true, adClaimsOwnsSource := true, ownsSourceClaimTrue := true, otherMisrepresentation := true} == 1)

-- everything false (P01): result is 1, not a count
#guard (isProhibited {adClaimsProducerRole := true, adClaimsOwnsSource := true, otherMisrepresentation := true} == 1)

end CaliforniaLaw.BPC.S17505
