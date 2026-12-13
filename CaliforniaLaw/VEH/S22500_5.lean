/-!
# Vehicle Code § 22500.5

Status: **passed**

## The law

Stats. 2012, Ch. 769, Sec. 36 (AB 2679, 2011-12 session). In force from 2013-01-01.

**P01** Upon agreement between a transit system operating buses engaged as common carriers in local transportation and a public school district or private school, local authorities may, by ordinance, permit schoolbuses owned by, or operated under contract for, that public school district or private school to stop for the loading or unloading of passengers alongside any or all curb spaces designated for the loading or unloading of
passengers of the transit system buses.
-/

/-!
## Points a checker marked as unclear or missing

- the fields transitSystemCommonCarrier and stopIsForLoadingUnloading default to true. That only affects which inputs are assumed by default, not the logic.
- whether the other party to the agreement is a public school district or a private school (as opposed to some other entity) is not a separate fact. It is implied by agreementExists.
-/

namespace CaliforniaLaw.VEH.S22500_5

/-- Facts about a schoolbus stopping at a transit bus curb space (VEH 22500.5). -/
structure Case where
  /-- A transit system operates buses as common carriers in local transportation (P01). -/
  transitSystemCommonCarrier : Bool := true
  /-- A school district or private school has an agreement with the transit system (P01). -/
  agreementExists : Bool := false
  /-- The schoolbus is owned by, or operated under contract for, the party to the agreement (P01). -/
  busOwnedOrContractedByParty : Bool := false
  /-- The local authority has adopted an ordinance permitting this (P01). -/
  ordinanceAdopted : Bool := false
  /-- The curb space is designated for loading or unloading passengers of the transit buses (P01). -/
  curbSpaceDesignatedForTransit : Bool := false
  /-- The stop is for loading or unloading passengers (P01). -/
  stopIsForLoadingUnloading : Bool := true
  deriving DecidableEq, Repr

/-- True iff the schoolbus is permitted by this section to stop at the curb space: agreement, ordinance, qualifying bus, designated space and loading purpose (P01). Does not cover other parking rules. -/
/- P01: "Upon agreement between a transit system operating buses engaged as common carriers in local
   transportation and a public school district or private school, local authorities may, by
   ordinance, permit schoolbuses owned by, or operated under contract for, that public school
   district or private school to stop for the loading or unloading of passengers alongside any or
   all curb spaces designated for the loading or unloading of passengers of the transit system
   buses."
   All conditions must hold together. -/
def schoolbusMayStop (c : Case) : Bool :=
  c.transitSystemCommonCarrier && c.agreementExists && c.busOwnedOrContractedByParty
    && c.ordinanceAdopted && c.curbSpaceDesignatedForTransit && c.stopIsForLoadingUnloading

#guard schoolbusMayStop { agreementExists := true, busOwnedOrContractedByParty := true, ordinanceAdopted := true, curbSpaceDesignatedForTransit := true } == true
#guard schoolbusMayStop { busOwnedOrContractedByParty := true, ordinanceAdopted := true, curbSpaceDesignatedForTransit := true } == false
#guard schoolbusMayStop { agreementExists := true, ordinanceAdopted := true, curbSpaceDesignatedForTransit := true } == false
#guard schoolbusMayStop { agreementExists := true, busOwnedOrContractedByParty := true, curbSpaceDesignatedForTransit := true } == false
#guard schoolbusMayStop { agreementExists := true, busOwnedOrContractedByParty := true, ordinanceAdopted := true } == false
#guard schoolbusMayStop { agreementExists := true, busOwnedOrContractedByParty := true, ordinanceAdopted := true, curbSpaceDesignatedForTransit := true, stopIsForLoadingUnloading := false } == false
#guard schoolbusMayStop { transitSystemCommonCarrier := false, agreementExists := true, busOwnedOrContractedByParty := true, ordinanceAdopted := true, curbSpaceDesignatedForTransit := true } == false
#guard schoolbusMayStop {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): agreement, ordinance, qualifying bus, transit curb space, loading purpose
#guard (schoolbusMayStop {transitSystemCommonCarrier := true, agreementExists := true, busOwnedOrContractedByParty := true, ordinanceAdopted := true, curbSpaceDesignatedForTransit := true, stopIsForLoadingUnloading := true} == true)

-- all met using defaults for carrier and purpose (P01): defaults are true for carrier and purpose
#guard (schoolbusMayStop {agreementExists := true, busOwnedOrContractedByParty := true, ordinanceAdopted := true, curbSpaceDesignatedForTransit := true} == true)

-- transit system not a common carrier (P01): agreement must be with a transit system operating buses as common carriers
#guard (schoolbusMayStop {transitSystemCommonCarrier := false, agreementExists := true, busOwnedOrContractedByParty := true, ordinanceAdopted := true, curbSpaceDesignatedForTransit := true} == false)

-- no agreement (P01): permission is 'upon agreement'
#guard (schoolbusMayStop {agreementExists := false, busOwnedOrContractedByParty := true, ordinanceAdopted := true, curbSpaceDesignatedForTransit := true} == false)

-- bus not owned or contracted by the school party (P01): only schoolbuses owned by or operated under contract for that district or school
#guard (schoolbusMayStop {agreementExists := true, busOwnedOrContractedByParty := false, ordinanceAdopted := true, curbSpaceDesignatedForTransit := true} == false)

-- no ordinance (P01): local authorities permit it by ordinance
#guard (schoolbusMayStop {agreementExists := true, busOwnedOrContractedByParty := true, ordinanceAdopted := false, curbSpaceDesignatedForTransit := true} == false)

-- curb space not designated for transit (P01): only curb spaces designated for transit loading
#guard (schoolbusMayStop {agreementExists := true, busOwnedOrContractedByParty := true, ordinanceAdopted := true, curbSpaceDesignatedForTransit := false} == false)

-- stop not for loading or unloading (P01): stop must be for loading or unloading passengers
#guard (schoolbusMayStop {agreementExists := true, busOwnedOrContractedByParty := true, ordinanceAdopted := true, curbSpaceDesignatedForTransit := true, stopIsForLoadingUnloading := false} == false)

-- everything false (P01): no condition met
#guard (schoolbusMayStop {transitSystemCommonCarrier := false, stopIsForLoadingUnloading := false} == false)

-- defaults only (P01): no agreement, ordinance, bus or space
#guard (schoolbusMayStop {} == false)

-- agreement but no ordinance and wrong space (P01): two conditions missing
#guard (schoolbusMayStop {agreementExists := true, busOwnedOrContractedByParty := true, ordinanceAdopted := false, curbSpaceDesignatedForTransit := false} == false)

-- ordinance but no agreement (P01): ordinance alone is not enough without the agreement
#guard (schoolbusMayStop {agreementExists := false, busOwnedOrContractedByParty := true, ordinanceAdopted := true, curbSpaceDesignatedForTransit := true, stopIsForLoadingUnloading := true} == false)

-- only not loading and not common carrier missing (P01): two conditions missing
#guard (schoolbusMayStop {transitSystemCommonCarrier := false, agreementExists := true, busOwnedOrContractedByParty := true, ordinanceAdopted := true, curbSpaceDesignatedForTransit := true, stopIsForLoadingUnloading := false} == false)

end CaliforniaLaw.VEH.S22500_5
