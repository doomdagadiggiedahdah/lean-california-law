/-!
# Vehicle Code § 21655.7

Status: **passed**

## The law

Stats. 1981, Ch. 1055, Sec. 12. In force from between 1981-01-01 and 1983-01-01 (exact day not in files).

**P01** A local authority, with respect to any highway under its jurisdiction, may authorize or permit a portion of the highway to be used exclusively for a public mass transit guideway.
-/

/-!
## Choices made where the text is open

- "may authorize or permit" is read as a permission that holds when all three facts are true; other legal requirements are not modelled.
-/

namespace CaliforniaLaw.VEH.S21655_7

/-- Facts about a proposed use of a highway portion. Source: VEH 21655.7. -/
structure Case where
  /-- The actor is a local authority. P01 -/
  isLocalAuthority : Bool := true
  /-- The highway is under that local authority's jurisdiction. P01 -/
  highwayUnderJurisdiction : Bool := true
  /-- The use is exclusive use of a portion of the highway for a public mass transit guideway. P01 -/
  exclusiveMassTransitGuideway : Bool := true
  deriving DecidableEq, Repr

/-- Whether the local authority may authorize or permit the portion of highway to be used. Does NOT cover other legal requirements. -/
/- "A local authority, with respect to any highway under its jurisdiction, may authorize or permit a portion of the highway to be used exclusively for a public mass transit guideway." -/
def mayAuthorize (c : Case) : Bool :=
  c.isLocalAuthority && c.highwayUnderJurisdiction && c.exclusiveMassTransitGuideway

#guard mayAuthorize {} == true
#guard mayAuthorize { isLocalAuthority := false } == false
#guard mayAuthorize { highwayUnderJurisdiction := false } == false
#guard mayAuthorize { exclusiveMassTransitGuideway := false } == false
#guard mayAuthorize { isLocalAuthority := false, highwayUnderJurisdiction := false } == false
#guard mayAuthorize { isLocalAuthority := false, exclusiveMassTransitGuideway := false } == false
#guard mayAuthorize { highwayUnderJurisdiction := false, exclusiveMassTransitGuideway := false } == false
#guard mayAuthorize { isLocalAuthority := false, highwayUnderJurisdiction := false, exclusiveMassTransitGuideway := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): local authority, own highway, exclusive mass transit guideway
#guard (mayAuthorize {} == true)

-- all conditions met explicit (P01): all three elements of P01
#guard (mayAuthorize {isLocalAuthority := true, highwayUnderJurisdiction := true, exclusiveMassTransitGuideway := true} == true)

-- not a local authority (P01): power given to a local authority only
#guard (mayAuthorize {isLocalAuthority := false} == false)

-- highway not under its jurisdiction (P01): only highways under its jurisdiction
#guard (mayAuthorize {highwayUnderJurisdiction := false} == false)

-- use not mass transit guideway (P01): only exclusive use for public mass transit guideway
#guard (mayAuthorize {exclusiveMassTransitGuideway := false} == false)

-- not authority and not jurisdiction (P01): two elements missing
#guard (mayAuthorize {isLocalAuthority := false, highwayUnderJurisdiction := false} == false)

-- not authority and other use (P01): two elements missing
#guard (mayAuthorize {isLocalAuthority := false, exclusiveMassTransitGuideway := false} == false)

-- not jurisdiction and other use (P01): two elements missing
#guard (mayAuthorize {highwayUnderJurisdiction := false, exclusiveMassTransitGuideway := false} == false)

-- nothing met (P01): no element met
#guard (mayAuthorize {isLocalAuthority := false, highwayUnderJurisdiction := false, exclusiveMassTransitGuideway := false} == false)

-- decide form all met (P01): all elements met
#guard (decide (mayAuthorize {} = true))

-- decide form other use (P01): use outside P01
#guard (decide (mayAuthorize {exclusiveMassTransitGuideway := false} = false))

-- decide form not authority (P01): actor must be a local authority
#guard (decide (mayAuthorize {isLocalAuthority := false, highwayUnderJurisdiction := true} = false))

end CaliforniaLaw.VEH.S21655_7
