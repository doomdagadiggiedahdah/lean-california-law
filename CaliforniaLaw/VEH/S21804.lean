/-!
# Vehicle Code § 21804

Status: **passed**

## The law

Stats. 1988, Ch. 623, Sec. 5. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** (a) The driver of any vehicle about to enter or cross a highway from any public or private property, or from an alley, shall yield the right-of-way to all traffic, as defined in Section 620, approaching on the highway close enough to constitute an immediate hazard, and shall continue to yield the right-of-way to that traffic until he or she can proceed with reasonable safety.

**P02** (b) A driver having yielded as prescribed in subdivision (a) may proceed to enter or cross the highway, and the drivers of all other vehicles approaching on the highway shall yield the right-of-way to the vehicle entering or crossing the intersection.
-/

/-!
## Choices made where the text is open

- If hazardous traffic is present but the driver can nonetheless proceed with reasonable safety, is there a duty to yield? I read the duty as ending once the driver can proceed with reasonable safety, so no duty in that case.
- If no traffic is an immediate hazard, I say there is no duty to yield even when the driver cannot proceed with reasonable safety, since the text ties the duty to hazardous traffic.
- (b) says "entering or crossing the intersection" while (a) speaks of entering a highway from property or an alley; I treated both as the same event.
- Does (b) need the driver to have yielded in fact, or only to have been under no duty? I required hasYielded.
- P01: hazard traffic present but the driver can proceed with reasonable safety (facts in tension) — whether yielding is still required.
- P01: no hazard traffic but the driver cannot proceed with reasonable safety.
- P02: driver has yielded but hazard traffic is still approaching and the driver cannot proceed safely — whether highway traffic must yield.
-/

/-!
## Points a checker marked as unclear or missing

- P01 is read as removing the entrant's duty once they can proceed with reasonable safety, even if traffic still counts as an immediate hazard. The two facts largely exclude each other, and 'continue to yield ... until he or she can proceed with reasonable safety' supports this reading.
-/

namespace CaliforniaLaw.VEH.S21804

/-- Where the driver is entering from (P01). -/
inductive Origin where
  /-- Public property (P01). -/
  | publicProperty
  /-- Private property (P01). -/
  | privateProperty
  /-- An alley (P01). -/
  | alley
  /-- Already on the highway. -/
  | onHighway
  deriving DecidableEq, Repr

/-- A driver entering or crossing a highway. -/
structure Case where
  /-- Where the driver is coming from (P01). -/
  origin : Origin := Origin.privateProperty
  /-- True if traffic (Section 620) is approaching on the highway close enough to be an immediate hazard (P01). -/
  immediateHazardTraffic : Bool := false
  /-- True if the driver can proceed with reasonable safety (P01). -/
  canProceedWithReasonableSafety : Bool := false
  /-- True if the driver has already yielded as required by (a) and now enters or crosses (P02). -/
  hasYielded : Bool := false
  deriving DecidableEq, Repr

/-- True if the entering driver must yield the right-of-way under (a). -/
/- "The driver of any vehicle about to enter or cross a highway from any public or private property, or from an alley, shall yield the right-of-way to all traffic ... approaching on the highway close enough to constitute an immediate hazard, and shall continue to yield the right-of-way to that traffic until he or she can proceed with reasonable safety."
   Read as: entering from property or an alley, hazardous traffic present, and the driver cannot yet proceed with reasonable safety. -/
def entrantMustYield (c : Case) : Bool :=
  c.origin != Origin.onHighway && c.immediateHazardTraffic && !c.canProceedWithReasonableSafety

/-- True if drivers of other vehicles approaching on the highway must yield to the entering vehicle under (b). -/
/- "(b) A driver having yielded as prescribed in subdivision (a) may proceed to enter or cross the highway, and the drivers of all other vehicles approaching on the highway shall yield the right-of-way to the vehicle entering or crossing the intersection." -/
def highwayTrafficMustYield (c : Case) : Bool :=
  c.origin != Origin.onHighway && c.hasYielded

#guard entrantMustYield { immediateHazardTraffic := true }
#guard entrantMustYield { origin := Origin.alley, immediateHazardTraffic := true }
#guard entrantMustYield { origin := Origin.publicProperty, immediateHazardTraffic := true }
#guard !entrantMustYield { origin := Origin.onHighway, immediateHazardTraffic := true }
#guard !entrantMustYield { immediateHazardTraffic := true, canProceedWithReasonableSafety := true }
#guard !entrantMustYield {}
#guard !entrantMustYield { canProceedWithReasonableSafety := false }
#guard highwayTrafficMustYield { hasYielded := true }
#guard highwayTrafficMustYield { origin := Origin.alley, hasYielded := true }
#guard !highwayTrafficMustYield {}
#guard !highwayTrafficMustYield { origin := Origin.onHighway, hasYielded := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- private property hazard (P01): yield to hazard traffic
#guard (entrantMustYield {origin := Origin.privateProperty, immediateHazardTraffic := true} == true)

-- public property hazard (P01): public property
#guard (entrantMustYield {origin := Origin.publicProperty, immediateHazardTraffic := true} == true)

-- alley hazard (P01): alley
#guard (entrantMustYield {origin := Origin.alley, immediateHazardTraffic := true} == true)

-- already on highway (P01): not entering from property or alley
#guard (entrantMustYield {origin := Origin.onHighway, immediateHazardTraffic := true} == false)

-- no hazard safe (P01): no hazardous traffic
#guard (entrantMustYield {origin := Origin.privateProperty, canProceedWithReasonableSafety := true} == false)

-- alley no hazard safe (P01): no hazardous traffic
#guard (entrantMustYield {origin := Origin.alley, canProceedWithReasonableSafety := true} == false)

-- highway yields after entrant yielded (P02): (b)
#guard (highwayTrafficMustYield {origin := Origin.privateProperty, hasYielded := true, canProceedWithReasonableSafety := true} == true)

-- alley entrant yielded (P02): (b)
#guard (highwayTrafficMustYield {origin := Origin.alley, hasYielded := true, canProceedWithReasonableSafety := true} == true)

-- public entrant yielded (P02): (b)
#guard (highwayTrafficMustYield {origin := Origin.publicProperty, hasYielded := true, canProceedWithReasonableSafety := true} == true)

-- entrant did not yield (P02): must have yielded
#guard (highwayTrafficMustYield {origin := Origin.privateProperty, canProceedWithReasonableSafety := true} == false)

-- on highway not entrant (P02): (b) is for entering vehicles
#guard (highwayTrafficMustYield {origin := Origin.onHighway, hasYielded := true, canProceedWithReasonableSafety := true} == false)

-- default case no hazard (P01): no hazard
#guard (entrantMustYield {canProceedWithReasonableSafety := true} == false)

end CaliforniaLaw.VEH.S21804
