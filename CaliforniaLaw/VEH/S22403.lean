/-!
# Vehicle Code § 22403

Status: **passed**

## The law

Stats. 1974, Ch. 545. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** Any local authority may, in the manner provided in Section 22404, determine the maximum speed, not less than five miles per hour, which can be maintained with safety to any bridge, elevated structure, tube, or tunnel under its jurisdiction, or may request the Department of Transportation to make such determination.
-/

/-!
## Choices made where the text is open

- Does "in the manner provided in Section 22404" also govern the route where the local authority requests the Department to make the determination? I assumed it only governs the local authority's own determination.
- Do the five mph minimum and the safety limit apply to the Department route ("such determination")? I assumed yes.
- This section only lets the local authority request; whether the Department's own determination is "authorized by this section" is taken from the header's description.
- Whether a determination is unauthorized when the proposed speed is not safely maintainable (safelyMaintainable false); the section describes the speed to be determined but the effect of the flag on authorization is not stated.
- Whether a Department determination made at the local authority's request must follow Section 22404 as tracked by followsSection22404 (caltrans with followsSection22404 false).
-/

/-!
## Points a checker marked as unclear or missing

- the code requires the 5 mph floor and jurisdiction on the request-to-Caltrans route too ('such determination'), and requires the Section 22404 manner only when the local authority determines it itself; both are fair readings.
- safelyMaintainable is an added condition taken from 'which can be maintained with safety'; it is defensible.
-/

namespace CaliforniaLaw.VEH.S22403

/-- Who determines the speed (P01). -/
inductive Determiner where
  /-- A local authority determines it, in the manner provided in Section 22404 (P01). -/
  | localAuthority
  /-- The Department of Transportation determines it at the local authority's request (P01). -/
  | caltrans
  deriving DecidableEq, Repr

/-- Facts about a proposed maximum speed determination for a bridge, elevated structure, tube or tunnel (P01). -/
structure Case where
  /-- The structure is a bridge, elevated structure, tube or tunnel under the local authority's jurisdiction (P01). -/
  structureUnderJurisdiction : Bool := true
  /-- Who makes the determination (P01). -/
  determiner : Determiner := Determiner.localAuthority
  /-- The local authority follows the manner provided in Section 22404 (P01). -/
  followsSection22404 : Bool := true
  /-- The proposed maximum speed in miles per hour (P01). -/
  proposedSpeedMph : Nat := 0
  /-- The proposed speed is one that can be maintained with safety on the structure (P01). -/
  safelyMaintainable : Bool := true
  deriving DecidableEq, Repr

/-
P01: "Any local authority may, in the manner provided in Section 22404, determine the
maximum speed, not less than five miles per hour, which can be maintained with safety to
any bridge, elevated structure, tube, or tunnel under its jurisdiction, or may request the
Department of Transportation to make such determination."
Reading chosen: the structure must be under the local authority's jurisdiction, the speed
at least 5 and safely maintainable on both routes; the Section 22404 manner is required
only when the local authority itself determines (the manner phrase attaches to "determine").
-/
/-- Whether the determination is authorized by this section: 1 yes, 0 no. Does not cover the Section 22404 procedure's content or enforcement. -/
def determinationAuthorized (c : Case) : Nat :=
  if c.structureUnderJurisdiction && decide (5 ≤ c.proposedSpeedMph) && c.safelyMaintainable &&
      (match c.determiner with
       | Determiner.localAuthority => c.followsSection22404
       | Determiner.caltrans => true)
  then 1 else 0

-- Tests
#guard determinationAuthorized { proposedSpeedMph := 5 } = 1
#guard determinationAuthorized { proposedSpeedMph := 4 } = 0
#guard determinationAuthorized { proposedSpeedMph := 6 } = 1
#guard determinationAuthorized { proposedSpeedMph := 25, followsSection22404 := false } = 0
#guard determinationAuthorized { proposedSpeedMph := 25, structureUnderJurisdiction := false } = 0
#guard determinationAuthorized { proposedSpeedMph := 25, safelyMaintainable := false } = 0
#guard determinationAuthorized { determiner := Determiner.caltrans, proposedSpeedMph := 25 } = 1
#guard determinationAuthorized { determiner := Determiner.caltrans, proposedSpeedMph := 25, followsSection22404 := false } = 1
#guard determinationAuthorized { determiner := Determiner.caltrans, proposedSpeedMph := 4 } = 0
#guard determinationAuthorized { determiner := Determiner.caltrans, proposedSpeedMph := 25, structureUnderJurisdiction := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default speed 0 (P01): speed must be not less than five mph
#guard (determinationAuthorized {} == 0)

-- local authority exactly 5 mph (P01): not less than five includes five
#guard (determinationAuthorized {determiner := Determiner.localAuthority, proposedSpeedMph := 5} == 1)

-- local authority 4 mph (P01): below the minimum
#guard (determinationAuthorized {determiner := Determiner.localAuthority, proposedSpeedMph := 4} == 0)

-- local authority 6 mph (P01): above the minimum
#guard (determinationAuthorized {determiner := Determiner.localAuthority, proposedSpeedMph := 6} == 1)

-- local authority 65 mph (P01): no maximum stated
#guard (determinationAuthorized {determiner := Determiner.localAuthority, proposedSpeedMph := 65} == 1)

-- structure not under jurisdiction (P01): only structures under its jurisdiction
#guard (determinationAuthorized {structureUnderJurisdiction := false, determiner := Determiner.localAuthority, proposedSpeedMph := 25} == 0)

-- local authority not following 22404 (P01): must be in the manner provided in Section 22404
#guard (determinationAuthorized {determiner := Determiner.localAuthority, followsSection22404 := false, proposedSpeedMph := 25} == 0)

-- caltrans on request 25 mph (P01): local authority may request the Department to make such determination
#guard (determinationAuthorized {determiner := Determiner.caltrans, proposedSpeedMph := 25} == 1)

-- caltrans exactly 5 mph (P01): such determination at the minimum
#guard (determinationAuthorized {determiner := Determiner.caltrans, proposedSpeedMph := 5} == 1)

-- caltrans 4 mph (P01): such determination is one of a speed not less than five mph
#guard (determinationAuthorized {determiner := Determiner.caltrans, proposedSpeedMph := 4} == 0)

-- caltrans structure not under jurisdiction (P01): the request is only for structures under the local authority's jurisdiction
#guard (determinationAuthorized {structureUnderJurisdiction := false, determiner := Determiner.caltrans, proposedSpeedMph := 25} == 0)

-- local authority 4 mph not under jurisdiction (P01): fails both conditions
#guard (determinationAuthorized {structureUnderJurisdiction := false, determiner := Determiner.localAuthority, proposedSpeedMph := 4} == 0)

end CaliforniaLaw.VEH.S22403
