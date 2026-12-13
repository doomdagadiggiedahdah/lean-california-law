/-!
# Vehicle Code § 22651.9

Status: **passed**

## The law

Stats. 1993, Ch. 481, Sec. 1 (AB 1169, 1993-94 session). In force from 1993-09-27.

**P01** (a) Any peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, or any regularly employed and salaried employee, who is engaged in directing traffic or enforcing parking laws and regulations, of a city, county, or city and county in which a vehicle is located, may remove a vehicle located within the territorial limits in which the officer or employee may act when the vehicle is found upon a street or any public lands, if all of the following requirements are satisfied:

**P02** (1) Because of a sign or placard on the vehicle, it appears that the primary purpose of parking the vehicle at that location is to advertise to the public the private sale of that vehicle.

**P03** (2) Within the past 30 days, the vehicle is known to have been previously issued a notice of parking violation, under local ordinance, which was accompanied by a notice containing all of the following:

**P04** (A) A warning that an additional parking violation may result in the impoundment of the vehicle.

**P05** (B) A warning that the vehicle may be impounded pursuant to this section, even if moved to another street, so long as the signs or placards offering the vehicle for sale remain on the vehicle.

**P06** (C) A listing of the
streets or public lands subject to the resolution or ordinance adopted pursuant to paragraph (4), or if all streets are covered, a statement to that effect.

**P07** (3) The notice of parking violation was issued at least 24 hours prior to the removal of the vehicle.

**P08** (4) The local authority of the city, county, or city and county has, by resolution or ordinance, authorized the removal of vehicles pursuant to this section from the street or public lands on which the vehicle is located.

**P09** (b) Section 22852 applies to the removal of any vehicle pursuant to this section.
-/

/-!
## Choices made where the text is open

- "Within the past 30 days": I read this as including day 30 (days <= 30). Is day 30 inside the window?
- "At least 24 hours" is read as hours >= 24 (exactly 24 passes).
- The header gives daysSincePriorNotice and hoursSinceNotice separately; I assumed they describe the same notice and did not cross-check them.
- Whether it "appears" the primary purpose is advertising (P02) is left to the caller as a single yes/no fact.
- Prior notice exactly 30 days ago: whether "within the past 30 days" includes day 30.
-/

/-!
## Points a checker marked as unclear or missing

- 'Within the past 30 days' is read as including day 30, and 'at least 24 hours' as including exactly 24 hours. Both are fair readings.
- Days and hours are separate facts. The code cannot check that they agree, or that the violation notice was issued 'under local ordinance'.
- P09 (Section 22852 procedures) is not modeled.
-/

namespace CaliforniaLaw.VEH.S22651_9

/-- Facts about removal of a vehicle advertised for sale (Veh. Code 22651.9). -/
structure Case where
  /-- The remover is a peace officer, or a regularly employed salaried employee directing traffic or enforcing parking laws, of the city/county where the vehicle is located (P01). -/
  removerQualified : Bool := false
  /-- The vehicle is within the remover's territorial limits (P01). -/
  withinTerritory : Bool := true
  /-- The vehicle is on a street or public lands (P01). -/
  onStreetOrPublicLand : Bool := true
  /-- Because of a sign or placard, the primary purpose of parking appears to be advertising its private sale (P02). -/
  advertisedForSale : Bool := false
  /-- Days since a notice of parking violation was previously issued to the vehicle under local ordinance; none if never (P03). -/
  daysSincePriorNotice : Option Nat := none
  /-- The prior notice warned an additional violation may result in impoundment (P04). -/
  warnedImpoundment : Bool := false
  /-- The prior notice warned of impoundment even if moved to another street while signs remain (P05). -/
  warnedEvenIfMoved : Bool := false
  /-- The prior notice listed the covered streets or public lands, or stated that all streets are covered (P06). -/
  listedStreets : Bool := false
  /-- Hours between issuance of the notice and the removal (P07). -/
  hoursSinceNotice : Nat := 0
  /-- The local authority authorized removals under this section by resolution or ordinance for the street or lands where the vehicle is (P08). -/
  localAuthorization : Bool := false
  deriving DecidableEq, Repr

/-- Whether the vehicle may be removed under this section (all requirements met: within the past 30 days, at least 24 hours) (P01-P08). Does NOT cover post-removal procedures under Section 22852. -/
-- "may remove a vehicle ... if all of the following requirements are satisfied" (P01):
-- remover qualified, vehicle within territory, on a street or public lands, sign (P02),
-- prior notice within the past 30 days with all three warnings (P03-P06),
-- notice issued at least 24 hours before removal (P07), local authorization (P08).
-- Reading: "within the past 30 days" includes day 30 (d <= 30); "at least 24 hours" is >= 24.
def mayRemove (c : Case) : Bool :=
  c.removerQualified && c.withinTerritory && c.onStreetOrPublicLand && c.advertisedForSale &&
  (match c.daysSincePriorNotice with
   | some d => decide (d ≤ 30)
   | none => false) &&
  c.warnedImpoundment && c.warnedEvenIfMoved && c.listedStreets &&
  decide (c.hoursSinceNotice ≥ 24) && c.localAuthorization

def okCase : Case :=
  { removerQualified := true, advertisedForSale := true, daysSincePriorNotice := some 10,
    warnedImpoundment := true, warnedEvenIfMoved := true, listedStreets := true,
    hoursSinceNotice := 48, localAuthorization := true }

#guard mayRemove okCase == true
#guard mayRemove { okCase with daysSincePriorNotice := some 30 } == true
#guard mayRemove { okCase with daysSincePriorNotice := some 31 } == false
#guard mayRemove { okCase with daysSincePriorNotice := none } == false
#guard mayRemove { okCase with hoursSinceNotice := 24 } == true
#guard mayRemove { okCase with hoursSinceNotice := 23 } == false
#guard mayRemove { okCase with localAuthorization := false } == false
#guard mayRemove { okCase with warnedEvenIfMoved := false } == false
#guard mayRemove { okCase with listedStreets := false } == false
#guard mayRemove { okCase with withinTerritory := false } == false
#guard mayRemove {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all requirements met (P01 P02 P03 P04 P05 P06 P07 P08): all met
#guard (mayRemove {removerQualified := true, advertisedForSale := true, daysSincePriorNotice := some 5, warnedImpoundment := true, warnedEvenIfMoved := true, listedStreets := true, hoursSinceNotice := 120, localAuthorization := true} == true)

-- remover not qualified (P01): only listed officers/employees
#guard (mayRemove {removerQualified := false, advertisedForSale := true, daysSincePriorNotice := some 5, warnedImpoundment := true, warnedEvenIfMoved := true, listedStreets := true, hoursSinceNotice := 120, localAuthorization := true} == false)

-- outside territory (P01): must be within territorial limits
#guard (mayRemove {removerQualified := true, withinTerritory := false, advertisedForSale := true, daysSincePriorNotice := some 5, warnedImpoundment := true, warnedEvenIfMoved := true, listedStreets := true, hoursSinceNotice := 120, localAuthorization := true} == false)

-- not on street or public land (P01): must be found on street or public lands
#guard (mayRemove {removerQualified := true, onStreetOrPublicLand := false, advertisedForSale := true, daysSincePriorNotice := some 5, warnedImpoundment := true, warnedEvenIfMoved := true, listedStreets := true, hoursSinceNotice := 120, localAuthorization := true} == false)

-- not advertised for sale (P02): (1) fails
#guard (mayRemove {removerQualified := true, advertisedForSale := false, daysSincePriorNotice := some 5, warnedImpoundment := true, warnedEvenIfMoved := true, listedStreets := true, hoursSinceNotice := 120, localAuthorization := true} == false)

-- no prior notice (P03): (2) needs a prior notice
#guard (mayRemove {removerQualified := true, advertisedForSale := true, daysSincePriorNotice := none, warnedImpoundment := true, warnedEvenIfMoved := true, listedStreets := true, hoursSinceNotice := 120, localAuthorization := true} == false)

-- prior notice 29 days ago (P03 P07): within past 30 days
#guard (mayRemove {removerQualified := true, advertisedForSale := true, daysSincePriorNotice := some 29, warnedImpoundment := true, warnedEvenIfMoved := true, listedStreets := true, hoursSinceNotice := 700, localAuthorization := true} == true)

-- prior notice 31 days ago (P03): outside past 30 days
#guard (mayRemove {removerQualified := true, advertisedForSale := true, daysSincePriorNotice := some 31, warnedImpoundment := true, warnedEvenIfMoved := true, listedStreets := true, hoursSinceNotice := 744, localAuthorization := true} == false)

-- exactly 24 hours (P07): at least 24 hours
#guard (mayRemove {removerQualified := true, advertisedForSale := true, daysSincePriorNotice := some 1, warnedImpoundment := true, warnedEvenIfMoved := true, listedStreets := true, hoursSinceNotice := 24, localAuthorization := true} == true)

-- 23 hours (P07): less than 24 hours
#guard (mayRemove {removerQualified := true, advertisedForSale := true, daysSincePriorNotice := some 0, warnedImpoundment := true, warnedEvenIfMoved := true, listedStreets := true, hoursSinceNotice := 23, localAuthorization := true} == false)

-- 25 hours (P07): over 24 hours
#guard (mayRemove {removerQualified := true, advertisedForSale := true, daysSincePriorNotice := some 1, warnedImpoundment := true, warnedEvenIfMoved := true, listedStreets := true, hoursSinceNotice := 25, localAuthorization := true} == true)

-- missing impoundment warning (P04): (A) missing
#guard (mayRemove {removerQualified := true, advertisedForSale := true, daysSincePriorNotice := some 5, warnedImpoundment := false, warnedEvenIfMoved := true, listedStreets := true, hoursSinceNotice := 120, localAuthorization := true} == false)

-- missing moved warning (P05): (B) missing
#guard (mayRemove {removerQualified := true, advertisedForSale := true, daysSincePriorNotice := some 5, warnedImpoundment := true, warnedEvenIfMoved := false, listedStreets := true, hoursSinceNotice := 120, localAuthorization := true} == false)

-- missing street listing (P06): (C) missing
#guard (mayRemove {removerQualified := true, advertisedForSale := true, daysSincePriorNotice := some 5, warnedImpoundment := true, warnedEvenIfMoved := true, listedStreets := false, hoursSinceNotice := 120, localAuthorization := true} == false)

-- no local authorization (P08): (4) missing
#guard (mayRemove {removerQualified := true, advertisedForSale := true, daysSincePriorNotice := some 5, warnedImpoundment := true, warnedEvenIfMoved := true, listedStreets := true, hoursSinceNotice := 120, localAuthorization := false} == false)

-- recent notice but under 24 hours with all else (P03 P07): within 30 days but not yet 24 hours
#guard (mayRemove {removerQualified := true, advertisedForSale := true, daysSincePriorNotice := some 0, warnedImpoundment := true, warnedEvenIfMoved := true, listedStreets := true, hoursSinceNotice := 0, localAuthorization := true} == false)

end CaliforniaLaw.VEH.S22651_9
