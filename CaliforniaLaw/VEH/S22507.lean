/-!
# Vehicle Code § 22507

Status: **passed**

## The law

Stats. 2001, Ch. 223, Sec. 1 (SB 779, 2001-02 session). In force from 2002-01-01.

**P01** (a) Local authorities may, by ordinance or resolution, prohibit or restrict the stopping, parking, or standing of vehicles, including, but not limited to, vehicles that are six feet or more in height (including any load thereon) within 100 feet of any intersection, on certain streets or highways, or portions thereof, during all or certain hours of the day.

**P02** The ordinance or resolution may include a designation of certain streets upon which preferential parking privileges are given to residents and merchants adjacent to the streets for their use
and the use of their guests, under which the residents and merchants may be issued a permit or permits that exempt them from the prohibition or restriction of the ordinance or resolution.

**P03** With the exception of alleys, the ordinance or resolution shall not apply until signs or markings giving adequate notice thereof have been placed.

**P04** A local ordinance or resolution adopted pursuant to this section may contain provisions that are reasonable and necessary to ensure the effectiveness of a preferential parking program.

**P05** (b) An ordinance or resolution adopted under this section may also authorize preferential parking permits for members of organizations, professions, or other designated groups, including, but not limited to, school personnel, to park on specified streets if the local authority determines that the use of the permits will not adversely affect parking conditions for residents and merchants in the area.
-/

/-!
## Choices made where the text is open

- Subdivision (b) permits for members of organizations, school personnel and similar groups: the text says they may "park on specified streets" but does not say they are exempt from the restriction. I treat them like (a) permits via the header's permitExempts flag. Please confirm.
- The "six feet or more in height ... within 100 feet of any intersection" language is an example ("including, but not limited to") and is not modelled as a condition.
- The alley exception applies only to the sign requirement, not to the restriction being in effect or to permits.
- Whether the ordinance's provisions are "reasonable and necessary" (P04) is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- the P05 condition is not modeled. Group permits are valid only if the local authority determines they will not adversely affect resident and merchant parking. The model folds permit validity into hasValidPermit.
- the 6 ft height and 100 ft intersection examples in P01 are illustrative ('including, but not limited to'). They are rightly left out of restrictionInEffectAtTime.
-/

namespace CaliforniaLaw.VEH.S22507

/-- A parking/stopping/standing situation under a local ordinance or resolution adopted under this section. -/
structure Case where
  /-- The local ordinance or resolution prohibits or restricts stopping/parking/standing on this street during the relevant hours (P01). -/
  restrictionInEffectAtTime : Bool := true
  /-- The location is an alley (P03). -/
  isAlley : Bool := false
  /-- Signs or markings giving adequate notice have been placed (P03). -/
  signsPlaced : Bool := false
  /-- The vehicle has a valid permit under the ordinance's preferential parking program for this street (P02, P05). -/
  hasValidPermit : Bool := false
  /-- The permit exempts the holder from the restriction under the ordinance (P02). -/
  permitExempts : Bool := true
  deriving DecidableEq, Repr

/-- Whether the restriction applies to the vehicle: the restriction must be in effect at that time, signs/markings placed unless the place is an alley, and the vehicle not exempted by a valid exempting permit. Does NOT cover penalties or whether the ordinance's content is reasonable. -/
/- (a) "Local authorities may, by ordinance or resolution, prohibit or restrict the stopping,
   parking, or standing of vehicles ... during all or certain hours of the day."
   "...under which the residents and merchants may be issued a permit or permits that exempt them
   from the prohibition or restriction of the ordinance or resolution."
   "With the exception of alleys, the ordinance or resolution shall not apply until signs or
   markings giving adequate notice thereof have been placed." -/
def restrictionApplies (c : Case) : Bool :=
  c.restrictionInEffectAtTime && (c.isAlley || c.signsPlaced) && !(c.hasValidPermit && c.permitExempts)

#guard restrictionApplies ({ signsPlaced := true } : Case)
#guard !restrictionApplies ({ signsPlaced := false } : Case)
#guard restrictionApplies ({ signsPlaced := false, isAlley := true } : Case)
#guard !restrictionApplies ({ signsPlaced := true, restrictionInEffectAtTime := false } : Case)
#guard !restrictionApplies ({ isAlley := true, restrictionInEffectAtTime := false } : Case)
#guard !restrictionApplies ({ signsPlaced := true, hasValidPermit := true } : Case)
#guard restrictionApplies ({ signsPlaced := true, hasValidPermit := true, permitExempts := false } : Case)
#guard restrictionApplies ({ signsPlaced := true, hasValidPermit := false, permitExempts := true } : Case)
#guard !restrictionApplies ({ isAlley := true, hasValidPermit := true } : Case)

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no signs, not alley (P03): not applicable until signs placed
#guard (restrictionApplies {} == false)

-- signs placed (P01 P03): in effect with signs
#guard (restrictionApplies {signsPlaced := true} == true)

-- alley, no signs (P03): alleys excepted from sign requirement
#guard (restrictionApplies {isAlley := true} == true)

-- alley, signs (P03): applies
#guard (restrictionApplies {isAlley := true, signsPlaced := true} == true)

-- not in effect at time, signs (P01): no restriction during these hours
#guard (restrictionApplies {restrictionInEffectAtTime := false, signsPlaced := true} == false)

-- not in effect, alley (P01 P03): no restriction in effect
#guard (restrictionApplies {restrictionInEffectAtTime := false, isAlley := true} == false)

-- valid exempting permit, signs (P02): permit exempts holder
#guard (restrictionApplies {signsPlaced := true, hasValidPermit := true} == false)

-- valid permit that does not exempt (P02): permit does not exempt
#guard (restrictionApplies {signsPlaced := true, hasValidPermit := true, permitExempts := false} == true)

-- exempting permit, alley no signs (P02 P03): permit exempts
#guard (restrictionApplies {isAlley := true, hasValidPermit := true} == false)

-- no permit, signs, exempts flag irrelevant (P02): no permit held
#guard (restrictionApplies {signsPlaced := true, permitExempts := false} == true)

-- not in effect, no signs (P01 P03): neither in effect nor signed
#guard (restrictionApplies {restrictionInEffectAtTime := false} == false)

-- non-exempting permit, no signs, not alley (P02 P03): no signs on a non-alley
#guard (restrictionApplies {hasValidPermit := true, permitExempts := false} == false)

-- non-exempting permit, alley (P02 P03): alley needs no signs; permit does not exempt
#guard (restrictionApplies {isAlley := true, hasValidPermit := true, permitExempts := false} == true)

end CaliforniaLaw.VEH.S22507
