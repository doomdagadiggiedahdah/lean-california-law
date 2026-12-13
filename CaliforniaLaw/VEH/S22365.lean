/-!
# Vehicle Code § 22365

Status: **passed**

## The law

Stats. 1997, Ch. 16, Sec. 1 (SB 191, 1997-98 session). In force from 1997-05-30.

**P01** Notwithstanding any other provision of law, any county or city, which is contained, in whole or in part, within the South Coast Air Quality Management District, may, if the county or city determines that it is necessary to achieve or maintain state or federal ambient air quality standards for particulate matter, determine and declare by ordinance a prima facie speed limit that is lower than that which the county or city is otherwise permitted by this code to establish, for any unpaved road under the jurisdiction of the county or city and within the district.

**P02** That declared prima facie speed limit shall be effective when appropriate signs giving notice thereof are erected along the road.
-/

/-!
## Choices made where the text is open

- "Appropriate signs" (P02) is taken as the single flag signsErected; what counts as appropriate is for a person or court to decide.
- "Lower than otherwise permitted" is a flag defaulting to true; the code's other limits are not in this source.
- Limit not lower than otherwise permitted: the section grants authority for a lower limit; whether a non-lower limit counts as "not authorized under this section" or simply irrelevant is unclear.
-/

namespace CaliforniaLaw.VEH.S22365

/-- Facts about a city or county's lower prima facie speed limit on an unpaved road (VEH 22365). -/
structure Case where
  /-- P01: the county or city is contained wholly or partly within the South Coast Air Quality Management District. -/
  inSouthCoastDistrict : Bool := false
  /-- P01: the county or city determined the lower limit is necessary to achieve or maintain state or federal ambient air quality standards for particulate matter. -/
  determinedNecessaryForParticulates : Bool := false
  /-- P01: the road is unpaved. -/
  roadUnpaved : Bool := false
  /-- P01: the road is under the jurisdiction of the county or city and within the district. -/
  roadUnderJurisdictionAndInDistrict : Bool := false
  /-- P01: the limit is declared by ordinance. -/
  declaredByOrdinance : Bool := false
  /-- P01: the limit is lower than the county or city could otherwise establish under the code. -/
  lowerThanOtherwisePermitted : Bool := true
  /-- P02: appropriate signs giving notice are erected along the road. -/
  signsErected : Bool := false
  deriving DecidableEq, Repr

/-- Whether the county or city had authority under this section to declare the lower limit (P01). -/
/- Law (P01): "any county or city, which is contained, in whole or in part, within the South Coast Air
   Quality Management District, may, if the county or city determines that it is necessary to achieve or
   maintain state or federal ambient air quality standards for particulate matter, determine and declare
   by ordinance a prima facie speed limit that is lower than that which the county or city is otherwise
   permitted by this code to establish, for any unpaved road under the jurisdiction of the county or
   city and within the district." All conditions must hold. -/
def mayDeclareLimit (c : Case) : Bool :=
  c.inSouthCoastDistrict && c.determinedNecessaryForParticulates && c.roadUnpaved &&
    c.roadUnderJurisdictionAndInDistrict && c.declaredByOrdinance && c.lowerThanOtherwisePermitted

/-- Whether the declared limit is in effect: authorized under P01 and signs erected (P02). -/
/- Law (P02): "That declared prima facie speed limit shall be effective when appropriate signs giving
   notice thereof are erected along the road." -/
def limitInEffect (c : Case) : Bool :=
  mayDeclareLimit c && c.signsErected

-- Tests
#guard mayDeclareLimit { inSouthCoastDistrict := true, determinedNecessaryForParticulates := true, roadUnpaved := true, roadUnderJurisdictionAndInDistrict := true, declaredByOrdinance := true }
#guard !mayDeclareLimit { determinedNecessaryForParticulates := true, roadUnpaved := true, roadUnderJurisdictionAndInDistrict := true, declaredByOrdinance := true }
#guard !mayDeclareLimit { inSouthCoastDistrict := true, roadUnpaved := true, roadUnderJurisdictionAndInDistrict := true, declaredByOrdinance := true }
#guard !mayDeclareLimit { inSouthCoastDistrict := true, determinedNecessaryForParticulates := true, roadUnderJurisdictionAndInDistrict := true, declaredByOrdinance := true }
#guard !mayDeclareLimit { inSouthCoastDistrict := true, determinedNecessaryForParticulates := true, roadUnpaved := true, declaredByOrdinance := true }
#guard !mayDeclareLimit { inSouthCoastDistrict := true, determinedNecessaryForParticulates := true, roadUnpaved := true, roadUnderJurisdictionAndInDistrict := true }
#guard !mayDeclareLimit { inSouthCoastDistrict := true, determinedNecessaryForParticulates := true, roadUnpaved := true, roadUnderJurisdictionAndInDistrict := true, declaredByOrdinance := true, lowerThanOtherwisePermitted := false }
#guard limitInEffect { inSouthCoastDistrict := true, determinedNecessaryForParticulates := true, roadUnpaved := true, roadUnderJurisdictionAndInDistrict := true, declaredByOrdinance := true, signsErected := true }
#guard !limitInEffect { inSouthCoastDistrict := true, determinedNecessaryForParticulates := true, roadUnpaved := true, roadUnderJurisdictionAndInDistrict := true, declaredByOrdinance := true, signsErected := false }
#guard !limitInEffect { signsErected := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions (P01): all P01 conditions
#guard (mayDeclareLimit {inSouthCoastDistrict := true, determinedNecessaryForParticulates := true, roadUnpaved := true, roadUnderJurisdictionAndInDistrict := true, declaredByOrdinance := true} == true)

-- outside district (P01): must be in South Coast district
#guard (mayDeclareLimit {inSouthCoastDistrict := false, determinedNecessaryForParticulates := true, roadUnpaved := true, roadUnderJurisdictionAndInDistrict := true, declaredByOrdinance := true} == false)

-- no particulate determination (P01): determination required
#guard (mayDeclareLimit {inSouthCoastDistrict := true, determinedNecessaryForParticulates := false, roadUnpaved := true, roadUnderJurisdictionAndInDistrict := true, declaredByOrdinance := true} == false)

-- paved road (P01): unpaved roads only
#guard (mayDeclareLimit {inSouthCoastDistrict := true, determinedNecessaryForParticulates := true, roadUnpaved := false, roadUnderJurisdictionAndInDistrict := true, declaredByOrdinance := true} == false)

-- road not under jurisdiction (P01): road must be under its jurisdiction and in district
#guard (mayDeclareLimit {inSouthCoastDistrict := true, determinedNecessaryForParticulates := true, roadUnpaved := true, roadUnderJurisdictionAndInDistrict := false, declaredByOrdinance := true} == false)

-- not by ordinance (P01): declared by ordinance
#guard (mayDeclareLimit {inSouthCoastDistrict := true, determinedNecessaryForParticulates := true, roadUnpaved := true, roadUnderJurisdictionAndInDistrict := true, declaredByOrdinance := false} == false)

-- in effect with signs (P01 P02): effective when signs erected
#guard (limitInEffect {inSouthCoastDistrict := true, determinedNecessaryForParticulates := true, roadUnpaved := true, roadUnderJurisdictionAndInDistrict := true, declaredByOrdinance := true, signsErected := true} == true)

-- no signs (P02): not effective until signs
#guard (limitInEffect {inSouthCoastDistrict := true, determinedNecessaryForParticulates := true, roadUnpaved := true, roadUnderJurisdictionAndInDistrict := true, declaredByOrdinance := true, signsErected := false} == false)

-- signs but paved road (P01 P02): not authorized
#guard (limitInEffect {inSouthCoastDistrict := true, determinedNecessaryForParticulates := true, roadUnpaved := false, roadUnderJurisdictionAndInDistrict := true, declaredByOrdinance := true, signsErected := true} == false)

-- signs but outside district (P01 P02): not authorized
#guard (limitInEffect {inSouthCoastDistrict := false, determinedNecessaryForParticulates := true, roadUnpaved := true, roadUnderJurisdictionAndInDistrict := true, declaredByOrdinance := true, signsErected := true} == false)

-- authority unaffected by signs (P01): signs only matter for effectiveness
#guard (mayDeclareLimit {inSouthCoastDistrict := true, determinedNecessaryForParticulates := true, roadUnpaved := true, roadUnderJurisdictionAndInDistrict := true, declaredByOrdinance := true, signsErected := false} == true)

-- nothing (P01 P02): no conditions
#guard (limitInEffect {} == false)

end CaliforniaLaw.VEH.S22365
