/-!
# Vehicle Code § 22361

Status: **passed**

## The law

Stats. 1963, Ch. 209. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** On multiple-lane highways with two or more separate roadways different prima facie speed limits may be established for different roadways under any of the procedures specified in Sections 22354 to 22359, inclusive.
-/

/-!
## Choices made where the text is open

- Reading chosen: "may be established" is a permission that exists only when all three facts hold. The rule does not say the limits are valid under the cited procedures themselves.
-/

namespace CaliforniaLaw.VEH.S22361

/-- Facts about a highway and a speed-limit action. -/
structure Case where
  /-- The highway is a multiple-lane highway (P01). -/
  multipleLane : Bool := false
  /-- Number of separate roadways on the highway (P01). -/
  separateRoadways : Nat := 1
  /-- The limit is established under a procedure specified in Sections 22354 to 22359 inclusive (P01). -/
  usesProcedure22354to22359 : Bool := false
  deriving DecidableEq, Repr

/-- True when different prima facie speed limits may be established for different roadways of this highway (P01). Does NOT say what the limits are. -/
/- "On multiple-lane highways with two or more separate roadways different prima facie speed limits may be established
   for different roadways under any of the procedures specified in Sections 22354 to 22359, inclusive."
   All three conditions must hold. -/
def differentLimitsAllowed (c : Case) : Bool :=
  c.multipleLane && decide (2 ≤ c.separateRoadways) && c.usesProcedure22354to22359

#guard differentLimitsAllowed { multipleLane := true, separateRoadways := 2, usesProcedure22354to22359 := true } = true
#guard differentLimitsAllowed { multipleLane := true, separateRoadways := 3, usesProcedure22354to22359 := true } = true
#guard differentLimitsAllowed { multipleLane := true, separateRoadways := 1, usesProcedure22354to22359 := true } = false
#guard differentLimitsAllowed { multipleLane := true, separateRoadways := 0, usesProcedure22354to22359 := true } = false
#guard differentLimitsAllowed { multipleLane := false, separateRoadways := 2, usesProcedure22354to22359 := true } = false
#guard differentLimitsAllowed { multipleLane := true, separateRoadways := 2, usesProcedure22354to22359 := false } = false
#guard differentLimitsAllowed { } = false
#guard differentLimitsAllowed { multipleLane := true, separateRoadways := 2 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- multi-lane, 2 roadways, procedure (P01): two or more separate roadways, exactly at limit
#guard (differentLimitsAllowed {multipleLane := true, separateRoadways := 2, usesProcedure22354to22359 := true} == true)

-- multi-lane, 1 roadway (P01): fewer than two roadways
#guard (differentLimitsAllowed {multipleLane := true, separateRoadways := 1, usesProcedure22354to22359 := true} == false)

-- multi-lane, 3 roadways (P01): more than two
#guard (differentLimitsAllowed {multipleLane := true, separateRoadways := 3, usesProcedure22354to22359 := true} == true)

-- multi-lane, 0 roadways (P01): fewer than two
#guard (differentLimitsAllowed {multipleLane := true, separateRoadways := 0, usesProcedure22354to22359 := true} == false)

-- multi-lane, 10 roadways (P01): two or more
#guard (differentLimitsAllowed {multipleLane := true, separateRoadways := 10, usesProcedure22354to22359 := true} == true)

-- not multi-lane (P01): must be multiple-lane highway
#guard (differentLimitsAllowed {multipleLane := false, separateRoadways := 2, usesProcedure22354to22359 := true} == false)

-- no listed procedure (P01): must use procedures of 22354-22359
#guard (differentLimitsAllowed {multipleLane := true, separateRoadways := 2, usesProcedure22354to22359 := false} == false)

-- no procedure, 3 roadways (P01): procedure missing
#guard (differentLimitsAllowed {multipleLane := true, separateRoadways := 3, usesProcedure22354to22359 := false} == false)

-- not multi-lane, no procedure (P01): two elements missing
#guard (differentLimitsAllowed {multipleLane := false, separateRoadways := 2, usesProcedure22354to22359 := false} == false)

-- defaults (P01): nothing present
#guard (differentLimitsAllowed {} == false)

-- not multi-lane, 1 roadway, procedure (P01): neither highway condition
#guard (differentLimitsAllowed {multipleLane := false, separateRoadways := 1, usesProcedure22354to22359 := true} == false)

-- multi-lane, 1 roadway, no procedure (P01): missing two conditions
#guard (differentLimitsAllowed {multipleLane := true, separateRoadways := 1, usesProcedure22354to22359 := false} == false)

end CaliforniaLaw.VEH.S22361
