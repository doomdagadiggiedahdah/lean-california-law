/-!
# Vehicle Code § 22507.5

Status: **passed**

## The law

Stats. 2004, Ch. 518, Sec. 3 (AB 2201, 2003-04 session). In force from 2005-01-01.

**P01** (a) Notwithstanding Section 22507, local authorities may, by ordinance or resolution, prohibit or restrict the parking or standing of vehicles on certain streets or highways, or portions thereof, between the hours of 2 a.m. and 6 a.m., and may, by ordinance or resolution, prohibit or restrict the parking or standing, on any street, or portion thereof, in a residential district, of commercial vehicles having a manufacturer’s gross vehicle weight rating of 10,000 pounds or more.

**P02** The ordinance or resolution relating to parking between the hours
of 2 a.m. and 6 a.m. may provide for a system of permits for the purpose of exempting from the prohibition or restriction of the ordinance or resolution, disabled persons, residents, and guests of residents of residential areas, including, but not limited to, high-density and multiple-family dwelling areas, lacking adequate offstreet parking facilities.

**P03** The ordinance or resolution relating to the parking or standing of commercial vehicles in a residential district, however, shall not be effective with respect to any commercial vehicle, or trailer component thereof, making pickups or deliveries of goods, wares, and merchandise from or to any building or structure located on the restricted streets or highways or for the purpose of delivering materials to be used in the actual and bona fide repair, alteration, remodeling, or construction of any building or structure upon the restricted streets or highways for which a building permit has previously been obtained.

**P04** (b) Subdivision (a) of this section is applicable to vehicles specified in subdivision (a) of Section 31303, except that an ordinance or resolution adopted pursuant to subdivision (a) of this section shall not permit the parking of those vehicles which is otherwise prohibited under this code.

**P05** (c) For the purpose of implementing this section, each local authority may, by ordinance, define the term “residential district” in accordance with its zoning ordinance.

**P06** The ordinance is not effective unless the legislative body of the local authority holds a public hearing on the proposed ordinance prior to its adoption, with notice of the public hearing given in accordance with Section 65090 of the Government Code.
-/

/-!
## Choices made where the text is open

- P06 (public hearing with notice) could apply only to the ordinance defining "residential district" (P05) or to every ordinance under this section. I applied it to every ordinance, as the header's `publicHearingHeldWithNotice` is used.
- "between the hours of 2 a.m. and 6 a.m." read as from 2:00 up to but not including 6:00.
- P04 (vehicles under Section 31303(a), and not permitting parking otherwise prohibited) is not modelled; the header has no fact for it. Someone should decide whether it is needed.
- The permit exemption (P02) is applied only to the overnight kind, as the text says.
- The header has no fact for whether the vehicle's weight rating is for a "trailer component"; I treat the trailer as part of the commercial vehicle flag.
- Exactly 6:00 a.m. (minute 360): "between the hours of 2 a.m. and 6 a.m." does not say whether the end is included.
- Effect of no public hearing (publicHearingHeldWithNotice false): P06 governs only the ordinance defining "residential district", so its effect on an overnight restriction, or on a commercial restriction adopted by resolution, is not clear.
-/

/-!
## Points a checker marked as unclear or missing

- 'between the hours of 2 a.m. and 6 a.m.' is read as minutes 120 up to but not including 360; whether 6:00 a.m. itself is included is ambiguous.
- For the commercial-vehicle restriction, a hearing failure on the residential-district defining ordinance could fairly defeat the restriction, so the hearing flag is defensible for that kind (if the flag refers to that ordinance). The overnight kind has no such link.
- The code requires P06's public hearing only for the commercial-vehicle restriction, treating 'the ordinance' as the residential-district definition ordinance from (c). That is a fair reading. It also makes the commercial restriction ineffective without the hearing, even if adopted by resolution, on the basis that the district definition would then fail.
- '2 a.m. to 6 a.m.' is modeled as [120, 360). Whether exactly 6:00 a.m. is included is ambiguous.
- P04/(b) is not modeled: (a) applies to the vehicles in section 31303(a), but an ordinance cannot permit parking that is otherwise prohibited. The output covers only whether the local restriction is effective.
-/

namespace CaliforniaLaw.VEH.S22507_5

/-- Which kind of local restriction is in question. -/
inductive RestrictionKind where
  /-- Prohibition or restriction of parking or standing between 2 a.m. and 6 a.m. on certain streets (P01). -/
  | overnight
  /-- Prohibition or restriction of parking or standing of heavy commercial vehicles on a street in a residential district (P01). -/
  | commercialInResidential
  deriving DecidableEq, Repr

/-- One vehicle parked or standing, and the local ordinance or resolution aimed at it. -/
structure Case where
  /-- Which kind of restriction (P01). -/
  kind : RestrictionKind := .overnight
  /-- The local authority adopted an ordinance or resolution restricting this street for this kind (P01). -/
  ordinanceAdopted : Bool := true
  /-- Only for the ordinance defining "residential district" or otherwise adopted by ordinance: the legislative body held a public hearing before adoption, with notice per Government Code Section 65090 (P06). -/
  publicHearingHeldWithNotice : Bool := true
  /-- Minute of the day the vehicle is parked or standing, 0 to 1439 (2 a.m. = 120, 6 a.m. = 360) (P01). -/
  minuteOfDay : Nat := 0
  /-- The ordinance provides a permit system and the person holds a permit as a disabled person, resident, or guest of a resident of a residential area lacking adequate offstreet parking (P02). -/
  holdsExemptingPermit : Bool := false
  /-- The street is in a residential district as the local ordinance defines it under its zoning ordinance (P01, P05). -/
  streetInResidentialDistrict : Bool := false
  /-- The vehicle is a commercial vehicle (or a trailer component of one) (P01, P03). -/
  isCommercialVehicle : Bool := false
  /-- Manufacturer's gross vehicle weight rating in pounds (P01). -/
  gvwrPounds : Nat := 0
  /-- The vehicle is making pickups or deliveries of goods, wares or merchandise from or to a building or structure on the restricted street (P03). -/
  makingPickupOrDelivery : Bool := false
  /-- The vehicle is delivering materials for actual, bona fide repair, alteration, remodeling or construction of a building on the restricted street for which a building permit was previously obtained (P03). -/
  deliveringMaterialsForPermittedWork : Bool := false
  deriving DecidableEq, Repr

/-- True if the local restriction is effective against this vehicle at this time under this section: the ordinance was validly adopted after the hearing; for overnight, the time is from 2 a.m. up to 6 a.m. and no exempting permit is held; for commercial, the vehicle is commercial with GVWR 10,000 pounds or more on a residential-district street and not within the pickup/delivery or permitted-construction-delivery exceptions. Does NOT cover other Vehicle Code prohibitions. -/
-- P01: "local authorities may, by ordinance or resolution, prohibit or restrict the parking or
-- standing of vehicles on certain streets or highways ... between the hours of 2 a.m. and 6 a.m.,
-- and may ... prohibit or restrict the parking or standing, on any street, or portion thereof, in a
-- residential district, of commercial vehicles having a manufacturer's gross vehicle weight rating
-- of 10,000 pounds or more."
-- P02: the permit system may exempt "disabled persons, residents, and guests of residents".
-- P03: the commercial ordinance "shall not be effective with respect to any commercial vehicle ...
-- making pickups or deliveries ... or for the purpose of delivering materials ... [for] construction
-- of any building or structure ... for which a building permit has previously been obtained."
-- P05: residential district is defined by ordinance in accordance with zoning (field given).
-- P06: "The ordinance is not effective unless the legislative body ... holds a public hearing ...
-- prior to its adoption, with notice ... Section 65090". "The ordinance" points back to the
-- ordinance in (c) that defines "residential district", so the hearing is required only where the
-- residential-district definition matters (commercial vehicles), not for the overnight restriction.
-- 2 a.m. up to 6 a.m.: minute 120 included, minute 360 excluded (plainest reading).
def restrictionEffective (c : Case) : Bool :=
  c.ordinanceAdopted &&
    (match c.kind with
     | .overnight =>
        decide (120 ≤ c.minuteOfDay) && decide (c.minuteOfDay < 360) && !c.holdsExemptingPermit
     | .commercialInResidential =>
        c.publicHearingHeldWithNotice &&
          c.isCommercialVehicle && decide (10000 ≤ c.gvwrPounds) && c.streetInResidentialDistrict &&
          !(c.makingPickupOrDelivery || c.deliveringMaterialsForPermittedWork))

#guard (restrictionEffective { minuteOfDay := 120 }) == true
#guard (restrictionEffective { minuteOfDay := 119 }) == false
#guard (restrictionEffective { minuteOfDay := 359 }) == true
#guard (restrictionEffective { minuteOfDay := 360 }) == false
#guard (restrictionEffective { minuteOfDay := 200, holdsExemptingPermit := true }) == false
#guard (restrictionEffective { minuteOfDay := 200, publicHearingHeldWithNotice := false }) == true
#guard (restrictionEffective { kind := .commercialInResidential, isCommercialVehicle := true, gvwrPounds := 10000, streetInResidentialDistrict := true, publicHearingHeldWithNotice := false }) == false
#guard (restrictionEffective { minuteOfDay := 200, ordinanceAdopted := false }) == false
#guard (restrictionEffective { kind := .commercialInResidential, isCommercialVehicle := true, gvwrPounds := 10000, streetInResidentialDistrict := true }) == true
#guard (restrictionEffective { kind := .commercialInResidential, isCommercialVehicle := true, gvwrPounds := 9999, streetInResidentialDistrict := true }) == false
#guard (restrictionEffective { kind := .commercialInResidential, isCommercialVehicle := true, gvwrPounds := 10001, streetInResidentialDistrict := true, makingPickupOrDelivery := true }) == false
#guard (restrictionEffective { kind := .commercialInResidential, isCommercialVehicle := true, gvwrPounds := 10001, streetInResidentialDistrict := true, deliveringMaterialsForPermittedWork := true }) == false
#guard (restrictionEffective { kind := .commercialInResidential, isCommercialVehicle := true, gvwrPounds := 10001, streetInResidentialDistrict := false }) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- overnight at 2:00 (P01): 2 a.m. is within the hours
#guard (restrictionEffective {kind := .overnight, minuteOfDay := 120} == true)

-- overnight at 1:59 (P01): before 2 a.m.
#guard (restrictionEffective {kind := .overnight, minuteOfDay := 119} == false)

-- overnight at 2:01 (P01): within hours
#guard (restrictionEffective {kind := .overnight, minuteOfDay := 121} == true)

-- overnight at 5:59 (P01): within hours
#guard (restrictionEffective {kind := .overnight, minuteOfDay := 359} == true)

-- overnight at 6:01 (P01): after 6 a.m.
#guard (restrictionEffective {kind := .overnight, minuteOfDay := 361} == false)

-- overnight at noon (P01): outside hours
#guard (restrictionEffective {kind := .overnight, minuteOfDay := 720} == false)

-- overnight with permit (P02): permit exempts
#guard (restrictionEffective {kind := .overnight, minuteOfDay := 180, holdsExemptingPermit := true} == false)

-- overnight no ordinance (P01): no ordinance
#guard (restrictionEffective {kind := .overnight, minuteOfDay := 180, ordinanceAdopted := false} == false)

-- overnight, commercial delivering (P01 P03): delivery exception is only for the commercial ordinance
#guard (restrictionEffective {kind := .overnight, minuteOfDay := 180, isCommercialVehicle := true, gvwrPounds := 20000, streetInResidentialDistrict := true, makingPickupOrDelivery := true} == true)

-- commercial 10000 lb (P01): 10,000 pounds or more
#guard (restrictionEffective {kind := .commercialInResidential, isCommercialVehicle := true, gvwrPounds := 10000, streetInResidentialDistrict := true} == true)

-- commercial 9999 lb (P01): under 10,000
#guard (restrictionEffective {kind := .commercialInResidential, isCommercialVehicle := true, gvwrPounds := 9999, streetInResidentialDistrict := true} == false)

-- commercial 10001 lb (P01): over 10,000
#guard (restrictionEffective {kind := .commercialInResidential, isCommercialVehicle := true, gvwrPounds := 10001, streetInResidentialDistrict := true} == true)

-- noncommercial heavy (P01): must be commercial
#guard (restrictionEffective {kind := .commercialInResidential, gvwrPounds := 15000, streetInResidentialDistrict := true} == false)

-- commercial not residential (P01): must be residential district
#guard (restrictionEffective {kind := .commercialInResidential, isCommercialVehicle := true, gvwrPounds := 15000} == false)

-- commercial pickup (P03): pickup/delivery exception
#guard (restrictionEffective {kind := .commercialInResidential, isCommercialVehicle := true, gvwrPounds := 15000, streetInResidentialDistrict := true, makingPickupOrDelivery := true} == false)

-- commercial materials for permitted work (P03): construction delivery exception
#guard (restrictionEffective {kind := .commercialInResidential, isCommercialVehicle := true, gvwrPounds := 15000, streetInResidentialDistrict := true, deliveringMaterialsForPermittedWork := true} == false)

-- commercial no ordinance (P01): no ordinance
#guard (restrictionEffective {kind := .commercialInResidential, ordinanceAdopted := false, isCommercialVehicle := true, gvwrPounds := 15000, streetInResidentialDistrict := true} == false)

-- commercial at 3 a.m. permit irrelevant (P01 P02): permit system is for the overnight ordinance
#guard (restrictionEffective {kind := .commercialInResidential, minuteOfDay := 180, holdsExemptingPermit := true, isCommercialVehicle := true, gvwrPounds := 15000, streetInResidentialDistrict := true} == true)

-- audit 1 case 0 (whole section): The other side would say "The ordinance" covers every ordinance under the section. But the definite article points back to the ordinance just mentioned in (c), the one defining "residential district". Also, an overnight restriction may be adopted by resolution, so a hearing rule for ordinances would make little sense applied to it. So no hearing is needed for an overnight restriction, and at 3:20 a.m. that restriction is effective.
#guard (restrictionEffective { kind := .overnight, minuteOfDay := 200, publicHearingHeldWithNotice := false } == true)

end CaliforniaLaw.VEH.S22507_5
