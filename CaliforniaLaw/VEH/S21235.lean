/-!
# Vehicle Code § 21235

Status: **passed**

## The law

Stats. 2018, Ch. 552, Sec. 1 (AB 2989, 2017-18 session). In force from 2019-01-01.

**P01** The operator of a motorized scooter shall not do any of the following:

**P02** (a) Operate a motorized scooter unless it is equipped with a brake that will enable the operator to make a braked wheel skid on dry, level, clean pavement.

**P03** (b) Operate a motorized scooter on a highway with a speed limit in excess of 25 miles per hour unless the motorized scooter is operated within a Class II or Class IV bikeway, except that a local authority may, by ordinance or resolution, authorize the operation of a motorized scooter outside of a Class II or Class IV bikeway on a highway with a speed limit of up to 35 miles per hour.

**P04** The 15 mile per hour maximum speed limit for the operation of a motorized
scooter specified in Section 22411 applies to the operation of a motorized scooter on all highways, including bikeways, regardless of a higher speed limit applicable to the highway.

**P05** (c) Operate a motorized scooter without wearing a properly fitted and fastened bicycle helmet that meets the standards described in Section 21212, if the operator is under 18 years of age.

**P06** (d) Operate a motorized scooter without a valid driver’s license or instruction permit.

**P07** (e) Operate a motorized scooter with any passengers in addition to the operator.

**P08** (f) Operate a motorized scooter carrying any package, bundle, or article that prevents the operator from keeping at least one hand upon the handlebars.

**P09** (g) Operate a motorized scooter upon a sidewalk, except as may be necessary to enter or leave adjacent property.

**P10** (h) Operate a motorized scooter on the highway with the handlebars raised so that the operator must elevate his or her hands above the level of his or her shoulders in order to grasp the normal steering grip area.

**P11** (i) Leave a motorized scooter lying on its side on any sidewalk, or park a motorized scooter on a sidewalk in any other position, so that there is not an adequate path for pedestrian traffic.

**P12** (j) Attach the motorized scooter or himself or herself while on the roadway, by any means, to any other vehicle on the roadway.
-/

/-!
## Choices made where the text is open

- P04: the 15 mph cap is counted as an extra act only when the scooter is on a highway ("on all highways, including bikeways"). Should it also count off highways? Not read so.
- P04 is a separate paragraph after (b), not a lettered act. Counting it as one additional violation follows the header's wording; confirm.
- (b): the local authority's authorization is read as helping only where the posted limit is 35 mph or less; above 35 the scooter must be in a Class II or IV bikeway.
- (b): a highway with a limit of exactly 25 mph is not restricted ("in excess of 25").
- (c): the helmet rule applies to operators under 18 (age 17 is covered, 18 is not). Whether a helmet is "properly fitted and fastened" is taken as one given fact.
- (d): the license or permit rule is read as applying to every operator regardless of age.
- (h): "on the highway" is read as requiring onHighway; handlebars raised off a highway are not counted.
- (i): "so that there is not an adequate path" is read as a requirement that the path be inadequate for the violation.
- (j): "while on the roadway" applies to both the scooter and the operator being attached; read as one act.
- Does "highway" in (b), (h) and P04 include the sidewalk or bikeway? Header has a single onHighway flag; taken as given.
- Whether exceeding 15 mph counts when the scooter is not on a highway (P04 speaks of "all highways").
- Whether raised handlebars count when not operated on the highway (P10 says "on the highway").
-/

/-!
## Points a checker marked as unclear or missing

- P11 is read so that the 'not an adequate path' condition applies to both leaving the scooter lying on its side and parking it. The text could be read as making lying on its side on any sidewalk a violation by itself.
- P04 restates the 15 mph limit from Section 22411. Counting it as an extra prohibited act is a modelling choice.
- P04 cross-references the Section 22411 cap and is not itself a lettered 'shall not' item. Counting it as an extra act is a modelling choice. The counterexample above only concerns applying it off-highway.
- P10 (h) requires operation 'on the highway', but the code counts handlebarsAboveShoulderLevel without checking onHighway. The field's documentation includes 'operated on the highway', so the flag carries the location condition itself. If the flag were set while onHighway is false, the two would be inconsistent.
- P04 is counted as an extra prohibited act. That is a fair reading, since it says the 22411 limit applies, but strictly that limit comes from Section 22411.
- P04 applies the 15 mph cap on 'all highways, including bikeways'. The speed cap only reaches bikeways through onHighway or inClassIIorIVBikeway. A Class I or Class III bikeway that is not flagged onHighway cannot be expressed, so a 16 mph ride on such a path gives no speed-cap violation.
- there is no field saying whether the scooter was actually being operated. The prohibitions in (a)-(h) apply only to operating. A case that is only about parking (i), for example with no skid brake or no license, would still count (a) or (d).
- P03 lets a local authority authorize operation 'by ordinance or resolution'. That is folded into one Bool, which is adequate.
-/

namespace CaliforniaLaw.VEH.S21235

/-- One occasion of a motorized scooter operator's conduct (VEH 21235, P01-P12). -/
structure Case where
  /-- P02(a): the scooter is equipped with a brake that can make a braked wheel skid on dry, level, clean pavement. -/
  hasSkidBrake : Bool := true
  /-- P03(b): the scooter is being operated on a highway (as opposed to elsewhere). -/
  onHighway : Bool := false
  /-- P03(b): posted speed limit of the highway, in miles per hour. -/
  highwaySpeedLimitMph : Nat := 0
  /-- P03(b): the scooter is operated within a Class II or Class IV bikeway. -/
  inClassIIorIVBikeway : Bool := false
  /-- P03(b): a local authority, by ordinance or resolution, has authorized operation outside Class II/IV bikeways on this highway. -/
  localAuthorityAuthorizedOutsideBikeway : Bool := false
  /-- P04: actual speed of the scooter, in miles per hour (15 mph maximum under Section 22411 applies on all highways including bikeways). -/
  operatingSpeedMph : Nat := 0
  /-- P05(c): operator's age in whole years. -/
  operatorAgeYears : Nat := 18
  /-- P05(c): operator wears a properly fitted and fastened bicycle helmet meeting the Section 21212 standards. -/
  wearsProperHelmet : Bool := true
  /-- P06(d): operator has a valid driver's license or instruction permit. -/
  hasValidLicenseOrPermit : Bool := true
  /-- P07(e): number of passengers in addition to the operator. -/
  passengerCount : Nat := 0
  /-- P08(f): operator carries a package, bundle, or article that prevents keeping at least one hand on the handlebars. -/
  carryingArticlePreventingHandOnBars : Bool := false
  /-- P09(g): scooter is operated upon a sidewalk. -/
  operatedOnSidewalk : Bool := false
  /-- P09(g): the sidewalk use was necessary to enter or leave adjacent property. -/
  sidewalkUseNecessaryForAdjacentProperty : Bool := false
  /-- P10(h): operated on the highway with handlebars raised so the operator must lift hands above shoulder level to grasp the normal steering grip area. -/
  handlebarsAboveShoulderLevel : Bool := false
  /-- P11(i): scooter is left lying on its side, or parked in any other position, on a sidewalk. -/
  leftOrParkedOnSidewalk : Bool := false
  /-- P11(i): an adequate path for pedestrian traffic remains despite the scooter. -/
  adequatePedestrianPathRemains : Bool := true
  /-- P12(j): while on the roadway, the scooter or the operator is attached by any means to another vehicle on the roadway. -/
  attachedToOtherVehicleOnRoadway : Bool := false
  deriving DecidableEq, Repr

/-- 1 if true, else 0. -/
def b2n (b : Bool) : Nat := if b then 1 else 0

/- (a) "Operate a motorized scooter unless it is equipped with a brake ..." -/
def violatesA (c : Case) : Bool := !c.hasSkidBrake

/- (b) "Operate a motorized scooter on a highway with a speed limit in excess of 25 miles per hour unless the
motorized scooter is operated within a Class II or Class IV bikeway, except that a local authority may ...
authorize the operation ... outside of a Class II or Class IV bikeway on a highway with a speed limit of up to
35 miles per hour."  The "except" removes the violation only when authorized AND limit <= 35. -/
def violatesB (c : Case) : Bool :=
  c.onHighway && decide (c.highwaySpeedLimitMph > 25) && !c.inClassIIorIVBikeway
    && !(c.localAuthorityAuthorizedOutsideBikeway && decide (c.highwaySpeedLimitMph ≤ 35))

/- P04: "The 15 mile per hour maximum speed limit ... applies to the operation of a motorized scooter on all
highways, including bikeways, regardless of a higher speed limit applicable to the highway."
Counted as one extra act, when on a highway or in a bikeway (named expressly) and speed is over 15. -/
def violatesSpeedCap (c : Case) : Bool :=
  (c.onHighway || c.inClassIIorIVBikeway) && decide (c.operatingSpeedMph > 15)

/- (c) "Operate a motorized scooter without wearing a properly fitted and fastened bicycle helmet ...,
if the operator is under 18 years of age." -/
def violatesC (c : Case) : Bool := decide (c.operatorAgeYears < 18) && !c.wearsProperHelmet

/- (d) "Operate a motorized scooter without a valid driver's license or instruction permit." -/
def violatesD (c : Case) : Bool := !c.hasValidLicenseOrPermit

/- (e) "Operate a motorized scooter with any passengers in addition to the operator." -/
def violatesE (c : Case) : Bool := decide (c.passengerCount > 0)

/- (f) "... carrying any package, bundle, or article that prevents the operator from keeping at least one hand
upon the handlebars." -/
def violatesF (c : Case) : Bool := c.carryingArticlePreventingHandOnBars

/- (g) "Operate a motorized scooter upon a sidewalk, except as may be necessary to enter or leave adjacent property." -/
def violatesG (c : Case) : Bool :=
  c.operatedOnSidewalk && !c.sidewalkUseNecessaryForAdjacentProperty

/- (h) "Operate a motorized scooter on the highway with the handlebars raised so that the operator must elevate
his or her hands above the level of his or her shoulders ..." -/
def violatesH (c : Case) : Bool := c.onHighway && c.handlebarsAboveShoulderLevel

/- (i) "Leave a motorized scooter lying on its side on any sidewalk, or park a motorized scooter on a sidewalk
in any other position, so that there is not an adequate path for pedestrian traffic." -/
def violatesI (c : Case) : Bool := c.leftOrParkedOnSidewalk && !c.adequatePedestrianPathRemains

/- (j) "Attach the motorized scooter or himself or herself while on the roadway, by any means, to any other
vehicle on the roadway." -/
def violatesJ (c : Case) : Bool := c.attachedToOtherVehicleOnRoadway

/-- Number of the prohibited acts in subdivisions (a) through (j) of this section that the case commits, counting each of (a)-(j) at most once; the 15 mph speed cap of P04 counts as one additional act when exceeded. Does not cover penalties or fines. -/
def violationCount (c : Case) : Nat :=
  b2n (violatesA c) + b2n (violatesB c) + b2n (violatesC c) + b2n (violatesD c)
    + b2n (violatesE c) + b2n (violatesF c) + b2n (violatesG c) + b2n (violatesH c)
    + b2n (violatesI c) + b2n (violatesJ c) + b2n (violatesSpeedCap c)

#guard violationCount {} = 0
#guard violationCount { hasSkidBrake := false } = 1
#guard violationCount { onHighway := true, highwaySpeedLimitMph := 25 } = 0
#guard violationCount { onHighway := true, highwaySpeedLimitMph := 26 } = 1
#guard violationCount { onHighway := true, highwaySpeedLimitMph := 26, inClassIIorIVBikeway := true } = 0
#guard violationCount { onHighway := true, highwaySpeedLimitMph := 35, localAuthorityAuthorizedOutsideBikeway := true } = 0
#guard violationCount { onHighway := true, highwaySpeedLimitMph := 36, localAuthorityAuthorizedOutsideBikeway := true } = 1
#guard violationCount { onHighway := true, highwaySpeedLimitMph := 30 } = 1
#guard violationCount { onHighway := true, operatingSpeedMph := 15 } = 0
#guard violationCount { onHighway := true, operatingSpeedMph := 16 } = 1
#guard violationCount { inClassIIorIVBikeway := true, operatingSpeedMph := 16 } = 1
#guard violationCount { inClassIIorIVBikeway := true, operatingSpeedMph := 15 } = 0
#guard violationCount { operatorAgeYears := 17, wearsProperHelmet := false } = 1
#guard violationCount { operatorAgeYears := 18, wearsProperHelmet := false } = 0
#guard violationCount { operatorAgeYears := 17, wearsProperHelmet := true } = 0
#guard violationCount { hasValidLicenseOrPermit := false } = 1
#guard violationCount { passengerCount := 3 } = 1
#guard violationCount { operatedOnSidewalk := true } = 1
#guard violationCount { operatedOnSidewalk := true, sidewalkUseNecessaryForAdjacentProperty := true } = 0
#guard violationCount { leftOrParkedOnSidewalk := true, adequatePedestrianPathRemains := false } = 1
#guard violationCount { leftOrParkedOnSidewalk := true } = 0
#guard violationCount { onHighway := true, handlebarsAboveShoulderLevel := true } = 1
#guard violationCount { hasSkidBrake := false, passengerCount := 2, attachedToOtherVehicleOnRoadway := true, carryingArticlePreventingHandOnBars := true } = 4

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- lawful default (P01): no prohibited act
#guard (violationCount {} == 0)

-- no skid brake (P02): (a)
#guard (violationCount {hasSkidBrake := false} == 1)

-- highway limit 25 (P03): not in excess of 25
#guard (violationCount {onHighway := true, highwaySpeedLimitMph := 25, operatingSpeedMph := 10} == 0)

-- highway limit 26 outside bikeway (P03): (b) limit over 25, not in bikeway
#guard (violationCount {onHighway := true, highwaySpeedLimitMph := 26, operatingSpeedMph := 10} == 1)

-- highway limit 26 in bikeway (P03): within Class II/IV bikeway
#guard (violationCount {onHighway := true, highwaySpeedLimitMph := 26, inClassIIorIVBikeway := true, operatingSpeedMph := 10} == 0)

-- limit 35 with local authorization (P03): local authority may authorize up to 35
#guard (violationCount {onHighway := true, highwaySpeedLimitMph := 35, localAuthorityAuthorizedOutsideBikeway := true, operatingSpeedMph := 10} == 0)

-- limit 34 with local authorization (P03): up to 35
#guard (violationCount {onHighway := true, highwaySpeedLimitMph := 34, localAuthorityAuthorizedOutsideBikeway := true, operatingSpeedMph := 10} == 0)

-- limit 36 with local authorization (P03): authorization only up to 35
#guard (violationCount {onHighway := true, highwaySpeedLimitMph := 36, localAuthorityAuthorizedOutsideBikeway := true, operatingSpeedMph := 10} == 1)

-- limit 30 without authorization (P03): (b)
#guard (violationCount {onHighway := true, highwaySpeedLimitMph := 30, operatingSpeedMph := 10} == 1)

-- speed 15 on highway (P04): 15 mph maximum not exceeded
#guard (violationCount {onHighway := true, highwaySpeedLimitMph := 25, operatingSpeedMph := 15} == 0)

-- speed 16 on highway (P04): over 15 mph maximum
#guard (violationCount {onHighway := true, highwaySpeedLimitMph := 25, operatingSpeedMph := 16} == 1)

-- speed 16 in bikeway on 40 mph highway (P03 P04): bikeway excuses (b) but 15 mph cap applies on bikeways regardless of higher limit
#guard (violationCount {onHighway := true, highwaySpeedLimitMph := 40, inClassIIorIVBikeway := true, operatingSpeedMph := 16} == 1)

-- age 17 no helmet (P05): (c) under 18
#guard (violationCount {operatorAgeYears := 17, wearsProperHelmet := false} == 1)

-- age 18 no helmet (P05): not under 18
#guard (violationCount {operatorAgeYears := 18, wearsProperHelmet := false} == 0)

-- age 17 with helmet (P05): helmet worn
#guard (violationCount {operatorAgeYears := 17, wearsProperHelmet := true} == 0)

-- no license (P06): (d)
#guard (violationCount {hasValidLicenseOrPermit := false} == 1)

-- one passenger (P07): (e)
#guard (violationCount {passengerCount := 1} == 1)

-- carrying article (P08): (f)
#guard (violationCount {carryingArticlePreventingHandOnBars := true} == 1)

-- sidewalk to leave property (P09): exception for entering/leaving adjacent property
#guard (violationCount {operatedOnSidewalk := true, sidewalkUseNecessaryForAdjacentProperty := true} == 0)

-- sidewalk riding (P09): (g)
#guard (violationCount {operatedOnSidewalk := true} == 1)

-- high handlebars on highway (P10): (h)
#guard (violationCount {onHighway := true, highwaySpeedLimitMph := 25, operatingSpeedMph := 10, handlebarsAboveShoulderLevel := true} == 1)

-- parked blocking sidewalk vs not (P11): (i) only if no adequate path
#guard (violationCount {leftOrParkedOnSidewalk := true, adequatePedestrianPathRemains := false} == 1 && violationCount {leftOrParkedOnSidewalk := true, adequatePedestrianPathRemains := true} == 0)

-- attached to vehicle (P12): (j)
#guard (violationCount {attachedToOtherVehicleOnRoadway := true} == 1)

-- combination of five (P02 P03 P04 P06 P07): (a), (b), speed cap, (d), (e) each once
#guard (violationCount {hasSkidBrake := false, onHighway := true, highwaySpeedLimitMph := 30, operatingSpeedMph := 20, hasValidLicenseOrPermit := false, passengerCount := 2} == 5)

-- audit 1 case 0 (whole section): P04 expressly extends the 15 mph cap to bikeways, so riding at 16 mph in a Class II/IV bikeway exceeds it. That makes one violation, and the case commits no other prohibited act. The other side's reading, that onHighway=false puts the case outside P04, fails because P04 names bikeways specifically.
#guard (violationCount { inClassIIorIVBikeway := true, operatingSpeedMph := 16 } == 1)

-- audit 2 case 0 (whole section): The 15 mph cap in P04 applies only to operation on highways. Here the scooter is not on a highway and none of the other flags triggers a violation, so the count is 0.
#guard (violationCount { onHighway := false, operatingSpeedMph := 20 } == 0)

end CaliforniaLaw.VEH.S21235
