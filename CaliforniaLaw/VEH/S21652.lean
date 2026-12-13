/-!
# Vehicle Code § 21652

Status: **passed**

## The law

Stats. 1963, Ch. 335. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** When any service road has been constructed on or along any public highway and the main thoroughfare of the highway has been separated from the service road, it is unlawful for any person to drive any vehicle into the main thoroughfare from the service road or from the main thoroughfare into the service road except through an opening in the dividing curb, section, separation, or line.
-/

namespace CaliforniaLaw.VEH.S21652

/-- Facts for driving between a service road and a main thoroughfare (VEH 21652). -/
structure Case where
  /-- A service road has been constructed on or along a public highway (P01). -/
  serviceRoadExists : Bool := false
  /-- The main thoroughfare has been separated from the service road (P01). -/
  separated : Bool := false
  /-- The driver drove a vehicle from the service road into the main thoroughfare, or from the main thoroughfare into the service road (P01). -/
  crossedBetweenRoads : Bool := false
  /-- The crossing was made through an opening in the dividing curb, section, separation, or line (P01). -/
  throughOpening : Bool := false
  deriving DecidableEq, Repr

/-- True when the driver's crossing is unlawful under this section. -/
-- "When any service road has been constructed on or along any public highway and the main
-- thoroughfare of the highway has been separated from the service road, it is unlawful for any
-- person to drive any vehicle into the main thoroughfare from the service road or from the main
-- thoroughfare into the service road except through an opening in the dividing curb, section,
-- separation, or line."
def crossingUnlawful (c : Case) : Bool :=
  c.serviceRoadExists && c.separated && c.crossedBetweenRoads && !c.throughOpening

#guard crossingUnlawful { serviceRoadExists := true, separated := true, crossedBetweenRoads := true } = true
#guard crossingUnlawful { serviceRoadExists := true, separated := true, crossedBetweenRoads := true, throughOpening := true } = false
#guard crossingUnlawful { serviceRoadExists := true, separated := false, crossedBetweenRoads := true } = false
#guard crossingUnlawful { serviceRoadExists := false, separated := true, crossedBetweenRoads := true } = false
#guard crossingUnlawful { serviceRoadExists := true, separated := true, crossedBetweenRoads := false } = false
#guard crossingUnlawful {} = false
#guard crossingUnlawful { serviceRoadExists := true, separated := true, crossedBetweenRoads := false, throughOpening := true } = false
#guard crossingUnlawful { serviceRoadExists := false, separated := false, crossedBetweenRoads := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- crossing not through opening (P01): all conditions, no opening
#guard (crossingUnlawful {serviceRoadExists := true, separated := true, crossedBetweenRoads := true, throughOpening := false} == true)

-- crossing through opening (P01): exception for opening
#guard (crossingUnlawful {serviceRoadExists := true, separated := true, crossedBetweenRoads := true, throughOpening := true} == false)

-- no service road (P01): needs service road
#guard (crossingUnlawful {serviceRoadExists := false, separated := true, crossedBetweenRoads := true} == false)

-- not separated (P01): needs separation
#guard (crossingUnlawful {serviceRoadExists := true, separated := false, crossedBetweenRoads := true} == false)

-- no crossing (P01): no driving between roads
#guard (crossingUnlawful {serviceRoadExists := true, separated := true, crossedBetweenRoads := false} == false)

-- defaults (P01): nothing happened
#guard (crossingUnlawful {} == false)

-- no service road, not separated (P01): conditions missing
#guard (crossingUnlawful {crossedBetweenRoads := true} == false)

-- no road, through opening (P01): no service road and used opening
#guard (crossingUnlawful {serviceRoadExists := false, separated := true, crossedBetweenRoads := true, throughOpening := true} == false)

-- not separated, through opening (P01): not separated
#guard (crossingUnlawful {serviceRoadExists := true, separated := false, crossedBetweenRoads := true, throughOpening := true} == false)

-- no crossing, opening flag (P01): no crossing
#guard (crossingUnlawful {serviceRoadExists := true, separated := true, crossedBetweenRoads := false, throughOpening := true} == false)

-- unlawful via decide (P01): default throughOpening false
#guard (decide (crossingUnlawful {serviceRoadExists := true, separated := true, crossedBetweenRoads := true} = true))

-- lawful via decide (P01): opening used
#guard (decide (crossingUnlawful {serviceRoadExists := true, separated := true, crossedBetweenRoads := true, throughOpening := true} = false))

end CaliforniaLaw.VEH.S21652
