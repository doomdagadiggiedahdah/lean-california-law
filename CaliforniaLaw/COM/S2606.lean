/-!
# Commercial Code § 2606

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Acceptance of goods occurs when the buyer

**P02** (a) After a reasonable opportunity to inspect the goods signifies to the seller that the goods are conforming or that he will take or retain them in spite of their nonconformity; or

**P03** (b) Fails to make an effective rejection (subdivision (1) of Section 2602), but such acceptance does not occur until the buyer has had a reasonable opportunity to inspect them; or

**P04** (c) Does any act inconsistent with the seller’s ownership; but if such act is wrongful as against the
seller it is an acceptance only if ratified by him.

**P05** (2) Acceptance of a part of any commercial unit is acceptance of that entire unit.
-/

/-!
## Choices made where the text is open

- Whether the buyer's act in (c) must itself follow a reasonable opportunity to inspect is not stated; the rule does not require it.
- If the seller ratifies a wrongful act, the rule treats it as acceptance regardless of when the ratification happened.
- What counts as an "effective rejection" under Section 2602(1) is not in this section; it is taken as given by the header flag.
- What counts as a "commercial unit" is not defined in this section; units are taken as given by the header.
-/

namespace CaliforniaLaw.COM.S2606

/-- One piece of the goods (COM 2606). -/
structure Part where
  /-- The buyer has had a reasonable opportunity to inspect this part by now (P02, P03). -/
  hadReasonableOpportunityToInspect : Bool := false
  /-- The buyer signified to the seller that the part is conforming, and did so only after having had a reasonable opportunity to inspect. A signification made before that opportunity is false here (P02). -/
  signifiedConformingAfterInspection : Bool := false
  /-- The buyer signified to the seller that the buyer will take or retain the part despite nonconformity, and did so only after a reasonable opportunity to inspect (P02). -/
  signifiedWillKeepAfterInspection : Bool := false
  /-- The buyer failed to make an effective rejection under Section 2602(1) (P03). -/
  failedEffectiveRejection : Bool := false
  /-- The buyer did an act inconsistent with the seller's ownership (P04). -/
  actInconsistentWithOwnership : Bool := false
  /-- That act is wrongful as against the seller (P04). -/
  actWrongfulAgainstSeller : Bool := false
  /-- The seller ratified the act (P04). -/
  sellerRatifiedAct : Bool := false
deriving DecidableEq, Repr

/-- A commercial unit: a group of parts treated as a single whole (P05). -/
structure CommercialUnit where
  /-- The parts of the commercial unit. -/
  parts : List Part := []
deriving DecidableEq, Repr

/-- The goods delivered to a buyer, as commercial units. -/
structure Case where
  /-- The commercial units of the goods (P05). -/
  units : List CommercialUnit := []
deriving DecidableEq, Repr

-- Helper. "Acceptance of goods occurs when the buyer (a) after a reasonable opportunity to inspect
-- signifies ... conforming or that he will take or retain them in spite of their nonconformity; or
-- (b) fails to make an effective rejection ..., but such acceptance does not occur until the buyer has
-- had a reasonable opportunity to inspect them; or (c) does any act inconsistent with the seller's
-- ownership; but if such act is wrongful as against the seller it is an acceptance only if ratified by him."
def partAccepted (p : Part) : Bool :=
  let a := p.signifiedConformingAfterInspection || p.signifiedWillKeepAfterInspection
  let b := p.failedEffectiveRejection && p.hadReasonableOpportunityToInspect
  let cc := p.actInconsistentWithOwnership && (!p.actWrongfulAgainstSeller || p.sellerRatifiedAct)
  a || b || cc

-- Helper. "Acceptance of a part of any commercial unit is acceptance of that entire unit."
def unitAccepted (u : CommercialUnit) : Bool :=
  u.parts.any partAccepted

/-- Number of commercial units accepted: a unit counts if at least one of its parts is accepted under P02, P03 or P04 (acceptance of any part is acceptance of the entire unit, P05). -/
def acceptedUnitCount (c : Case) : Nat :=
  (c.units.filter unitAccepted).length

/-- Number of parts, across all units, that count as accepted, including parts accepted only because another part of their unit was accepted (P05). Does NOT cover consequences of acceptance. -/
def acceptedPartCount (c : Case) : Nat :=
  c.units.foldl (fun acc u => if unitAccepted u then acc + u.parts.length else acc) 0

#guard acceptedUnitCount {} = 0
#guard acceptedPartCount {} = 0
#guard acceptedUnitCount { units := [{ parts := [{}] }] } = 0
#guard acceptedUnitCount { units := [{ parts := [{ signifiedConformingAfterInspection := true }] }] } = 1
#guard acceptedUnitCount { units := [{ parts := [{ signifiedWillKeepAfterInspection := true }] }] } = 1
#guard acceptedUnitCount { units := [{ parts := [{ failedEffectiveRejection := true }] }] } = 0
#guard acceptedUnitCount { units := [{ parts := [{ failedEffectiveRejection := true, hadReasonableOpportunityToInspect := true }] }] } = 1
#guard acceptedUnitCount { units := [{ parts := [{ actInconsistentWithOwnership := true }] }] } = 1
#guard acceptedUnitCount { units := [{ parts := [{ actInconsistentWithOwnership := true, actWrongfulAgainstSeller := true }] }] } = 0
#guard acceptedUnitCount { units := [{ parts := [{ actInconsistentWithOwnership := true, actWrongfulAgainstSeller := true, sellerRatifiedAct := true }] }] } = 1
#guard acceptedPartCount { units := [{ parts := [{ signifiedConformingAfterInspection := true }, {}, {}] }, { parts := [{}, {}] }] } = 3
#guard acceptedUnitCount { units := [{ parts := [{ signifiedConformingAfterInspection := true }, {}] }, { parts := [{ failedEffectiveRejection := true, hadReasonableOpportunityToInspect := true }] }, { parts := [{}] }] } = 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no goods units (P01): nothing delivered
#guard (acceptedUnitCount {} == 0)

-- no goods parts (P01): nothing delivered
#guard (acceptedPartCount {} == 0)

-- signified conforming (P02): (a)
#guard (acceptedUnitCount {units := [{parts := [{hadReasonableOpportunityToInspect := true, signifiedConformingAfterInspection := true}]}]} == 1)

-- signified will keep (P02): (a) take despite nonconformity
#guard (acceptedUnitCount {units := [{parts := [{hadReasonableOpportunityToInspect := true, signifiedWillKeepAfterInspection := true}]}]} == 1)

-- failed rejection, no opportunity (P03): not until reasonable opportunity to inspect
#guard (acceptedUnitCount {units := [{parts := [{failedEffectiveRejection := true, hadReasonableOpportunityToInspect := false}]}]} == 0)

-- failed rejection after opportunity (P03): (b)
#guard (acceptedUnitCount {units := [{parts := [{failedEffectiveRejection := true, hadReasonableOpportunityToInspect := true}]}]} == 1)

-- opportunity only (P02 P03): no acceptance act
#guard (acceptedUnitCount {units := [{parts := [{hadReasonableOpportunityToInspect := true}]}]} == 0)

-- inconsistent act not wrongful (P04): (c)
#guard (acceptedUnitCount {units := [{parts := [{actInconsistentWithOwnership := true}]}]} == 1)

-- wrongful act not ratified (P04): wrongful only if ratified
#guard (acceptedUnitCount {units := [{parts := [{actInconsistentWithOwnership := true, actWrongfulAgainstSeller := true}]}]} == 0)

-- wrongful act ratified (P04): ratified by seller
#guard (acceptedUnitCount {units := [{parts := [{actInconsistentWithOwnership := true, actWrongfulAgainstSeller := true, sellerRatifiedAct := true}]}]} == 1)

-- ratified but no act (P04): no inconsistent act
#guard (acceptedUnitCount {units := [{parts := [{sellerRatifiedAct := true}]}]} == 0)

-- one part of three accepted, units (P05): one unit
#guard (acceptedUnitCount {units := [{parts := [{actInconsistentWithOwnership := true}, {}, {}]}]} == 1)

-- one part of three accepted, parts (P05): acceptance of part is acceptance of entire unit
#guard (acceptedPartCount {units := [{parts := [{actInconsistentWithOwnership := true}, {}, {}]}]} == 3)

-- two units one accepted, units (P05): second unit has no accepted part
#guard (acceptedUnitCount {units := [{parts := [{}, {hadReasonableOpportunityToInspect := true, signifiedConformingAfterInspection := true}]}, {parts := [{}, {}]}]} == 1)

-- two units one accepted, parts (P05): only the accepted unit's parts
#guard (acceptedPartCount {units := [{parts := [{}, {hadReasonableOpportunityToInspect := true, signifiedConformingAfterInspection := true}]}, {parts := [{}, {}]}]} == 2)

-- two units both accepted, parts (P05): 2 + 3
#guard (acceptedPartCount {units := [{parts := [{actInconsistentWithOwnership := true}, {}]}, {parts := [{}, {}, {failedEffectiveRejection := true, hadReasonableOpportunityToInspect := true}]}]} == 5)

-- two units both accepted, units (P05): both
#guard (acceptedUnitCount {units := [{parts := [{actInconsistentWithOwnership := true}, {}]}, {parts := [{}, {}, {failedEffectiveRejection := true, hadReasonableOpportunityToInspect := true}]}]} == 2)

-- unit of wrongful unratified parts (P04 P05): no part accepted
#guard (acceptedPartCount {units := [{parts := [{actInconsistentWithOwnership := true, actWrongfulAgainstSeller := true}, {failedEffectiveRejection := true}]}]} == 0)

-- two accepted parts in one unit (P05): parts not double counted
#guard (acceptedPartCount {units := [{parts := [{actInconsistentWithOwnership := true}, {actInconsistentWithOwnership := true}]}]} == 2)

end CaliforniaLaw.COM.S2606
