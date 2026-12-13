/-!
# Commercial Code § 2608

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) The buyer may revoke his acceptance of a lot or commercial unit whose nonconformity substantially impairs its value to him if he has accepted it

**P02** (a) On the reasonable assumption that its nonconformity would be cured and it has not been seasonably cured; or

**P03** (b) Without discovery of such nonconformity if his acceptance was reasonably induced either by the difficulty of discovery before acceptance or by the seller’s assurances.

**P04** (2) Revocation of acceptance must occur within a reasonable time after the
buyer discovers or should have discovered the ground for it and before any substantial change in condition of the goods which is not caused by their own defects.

**P05** It is not effective until the buyer notifies the seller of it.

**P06** (3) A buyer who so revokes has the same rights and duties with regard to the goods involved as if he had rejected them.
-/

/-!
## Choices made where the text is open

- "Reasonable time", "seasonably cured", "substantial impairment" and "substantial change" are court questions; the rule takes them as given Booleans from the header.
- P02 and P03 are read as alternatives (either ground suffices), each needing both of its listed facts.
- The header has no field for whether the buyer has in fact accepted the goods; the rule assumes acceptance. Please confirm that is intended.
-/

/-!
## Points a checker marked as unclear or missing

- the 'discovers or should have discovered' start of the reasonable-time clock is folded into the Bool withinReasonableTime.
- the exception for changes caused by the goods' own defects is folded into substantialChangeNotFromDefects. A change caused by defects correctly does not bar revocation if the field is set to false.
- P06 (the rights and duties of a rejecting buyer) is not modeled, as its doc states.
-/

namespace CaliforniaLaw.COM.S2608

/-- A buyer's attempt to revoke acceptance of a lot or commercial unit (COM 2608). -/
structure Case where
  /-- True if the nonconformity substantially impairs the value of the lot or unit to the buyer (P01). -/
  substantiallyImpairsValue : Bool := false
  /-- True if the buyer accepted on the reasonable assumption that the nonconformity would be cured (P02). -/
  acceptedOnAssumptionOfCure : Bool := false
  /-- True if the nonconformity has been seasonably cured (P02). -/
  seasonablyCured : Bool := false
  /-- True if the buyer accepted without discovering the nonconformity (P03). -/
  acceptedWithoutDiscovery : Bool := false
  /-- True if that acceptance was reasonably induced by difficulty of discovery before acceptance or by the seller's assurances (P03). -/
  inducedByDifficultyOrAssurances : Bool := false
  /-- True if revocation occurred within a reasonable time after the buyer discovered or should have discovered the ground (P04). -/
  withinReasonableTime : Bool := false
  /-- True if there was a substantial change in the goods' condition not caused by their own defects, before revocation (P04). -/
  substantialChangeNotFromDefects : Bool := false
  /-- True if the buyer notified the seller of the revocation (P05). -/
  buyerNotifiedSeller : Bool := false
  deriving DecidableEq, Repr

/-- True if the revocation of acceptance is valid and effective under subdivisions (1) and (2) (P01 to P05). Does not cover the buyer's rights and duties afterward (P06). -/
-- "The buyer may revoke his acceptance of a lot or commercial unit whose nonconformity
-- substantially impairs its value to him if he has accepted it (a) On the reasonable assumption
-- that its nonconformity would be cured and it has not been seasonably cured; or (b) Without
-- discovery of such nonconformity if his acceptance was reasonably induced either by the
-- difficulty of discovery before acceptance or by the seller's assurances."
-- "Revocation of acceptance must occur within a reasonable time after the buyer discovers or
-- should have discovered the ground for it and before any substantial change in condition of the
-- goods which is not caused by their own defects. It is not effective until the buyer notifies
-- the seller of it."
-- Reading: (a) and (b) are alternatives; the "and" inside (a) needs both assumption and no cure;
-- inside (b) both non-discovery and inducement.
def revocationEffective (c : Case) : Bool :=
  let groundA := c.acceptedOnAssumptionOfCure && !c.seasonablyCured
  let groundB := c.acceptedWithoutDiscovery && c.inducedByDifficultyOrAssurances
  c.substantiallyImpairsValue && (groundA || groundB)
    && c.withinReasonableTime && !c.substantialChangeNotFromDefects && c.buyerNotifiedSeller

#guard revocationEffective { substantiallyImpairsValue := true, acceptedOnAssumptionOfCure := true, withinReasonableTime := true, buyerNotifiedSeller := true } = true
#guard revocationEffective { substantiallyImpairsValue := true, acceptedOnAssumptionOfCure := true, seasonablyCured := true, withinReasonableTime := true, buyerNotifiedSeller := true } = false
#guard revocationEffective { substantiallyImpairsValue := true, acceptedWithoutDiscovery := true, inducedByDifficultyOrAssurances := true, withinReasonableTime := true, buyerNotifiedSeller := true } = true
#guard revocationEffective { substantiallyImpairsValue := true, acceptedWithoutDiscovery := true, withinReasonableTime := true, buyerNotifiedSeller := true } = false
#guard revocationEffective { substantiallyImpairsValue := false, acceptedOnAssumptionOfCure := true, withinReasonableTime := true, buyerNotifiedSeller := true } = false
#guard revocationEffective { substantiallyImpairsValue := true, acceptedOnAssumptionOfCure := true, withinReasonableTime := true, buyerNotifiedSeller := false } = false
#guard revocationEffective { substantiallyImpairsValue := true, acceptedOnAssumptionOfCure := true, withinReasonableTime := false, buyerNotifiedSeller := true } = false
#guard revocationEffective { substantiallyImpairsValue := true, acceptedOnAssumptionOfCure := true, withinReasonableTime := true, substantialChangeNotFromDefects := true, buyerNotifiedSeller := true } = false
#guard revocationEffective {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- path (a) all met (P01 P02 P04 P05): accepted assuming cure, not cured, timely, notified
#guard (revocationEffective {substantiallyImpairsValue := true, acceptedOnAssumptionOfCure := true, seasonablyCured := false, withinReasonableTime := true, substantialChangeNotFromDefects := false, buyerNotifiedSeller := true} == true)

-- path (b) all met (P01 P03 P04 P05): acceptance without discovery reasonably induced
#guard (revocationEffective {substantiallyImpairsValue := true, acceptedWithoutDiscovery := true, inducedByDifficultyOrAssurances := true, withinReasonableTime := true, buyerNotifiedSeller := true} == true)

-- path (a) but cured (P02): cured seasonably, and (b) not met
#guard (revocationEffective {substantiallyImpairsValue := true, acceptedOnAssumptionOfCure := true, seasonablyCured := true, withinReasonableTime := true, buyerNotifiedSeller := true} == false)

-- cured under (a) but (b) met (P02 P03): (a) or (b) suffices
#guard (revocationEffective {substantiallyImpairsValue := true, acceptedOnAssumptionOfCure := true, seasonablyCured := true, acceptedWithoutDiscovery := true, inducedByDifficultyOrAssurances := true, withinReasonableTime := true, buyerNotifiedSeller := true} == true)

-- no substantial impairment (P01): nonconformity must substantially impair value
#guard (revocationEffective {substantiallyImpairsValue := false, acceptedOnAssumptionOfCure := true, withinReasonableTime := true, buyerNotifiedSeller := true} == false)

-- not within reasonable time (P04): must be within reasonable time
#guard (revocationEffective {substantiallyImpairsValue := true, acceptedOnAssumptionOfCure := true, withinReasonableTime := false, buyerNotifiedSeller := true} == false)

-- substantial change not from defects (P04): must be before substantial change not caused by defects
#guard (revocationEffective {substantiallyImpairsValue := true, acceptedOnAssumptionOfCure := true, withinReasonableTime := true, substantialChangeNotFromDefects := true, buyerNotifiedSeller := true} == false)

-- seller not notified (P05): not effective until buyer notifies seller
#guard (revocationEffective {substantiallyImpairsValue := true, acceptedOnAssumptionOfCure := true, withinReasonableTime := true, buyerNotifiedSeller := false} == false)

-- without discovery but not induced (P03): acceptance must be reasonably induced
#guard (revocationEffective {substantiallyImpairsValue := true, acceptedWithoutDiscovery := true, inducedByDifficultyOrAssurances := false, withinReasonableTime := true, buyerNotifiedSeller := true} == false)

-- induced but discovered (P03): (b) requires acceptance without discovery; (a) not met
#guard (revocationEffective {substantiallyImpairsValue := true, acceptedWithoutDiscovery := false, inducedByDifficultyOrAssurances := true, withinReasonableTime := true, buyerNotifiedSeller := true} == false)

-- neither path (P01): neither (a) nor (b)
#guard (revocationEffective {substantiallyImpairsValue := true, withinReasonableTime := true, buyerNotifiedSeller := true} == false)

-- defaults (P01): nothing met
#guard (revocationEffective {} == false)

-- path (b) not notified (P05): notice required
#guard (revocationEffective {substantiallyImpairsValue := true, acceptedWithoutDiscovery := true, inducedByDifficultyOrAssurances := true, withinReasonableTime := true, buyerNotifiedSeller := false} == false)

-- path (b) late (P04): not within reasonable time
#guard (revocationEffective {substantiallyImpairsValue := true, acceptedWithoutDiscovery := true, inducedByDifficultyOrAssurances := true, withinReasonableTime := false, buyerNotifiedSeller := true} == false)

end CaliforniaLaw.COM.S2608
