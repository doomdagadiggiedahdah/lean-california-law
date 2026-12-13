/-!
# Vehicle Code § 22402

Status: **passed**

## The law

Stats. 1974, Ch. 545. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** The Department of Transportation may, in the manner provided in Section 22404 determine the maximum speed, not less than five miles per hour, which can be maintained with safety to any bridge, elevated structure, tube, or tunnel on a state highway.

**P02** Said department may also make a determination with reference to any other highway upon receiving a request therefor from the board of supervisors or road commissioner of the county, the governing body of the local authority having jurisdiction over the bridge, elevated structure, tube, or tunnel.
-/

/-!
## Choices made where the text is open

- P02 lists "the board of supervisors or road commissioner of the county, the governing body of the local authority": is the last item an alternative requester or an explanation of the first? The header folds all into one yes/no field, and I treated any such request as enough.
- Do the five mph minimum and the Section 22404 manner (stated in P01) also apply to determinations on other highways under P02? I assumed yes.
- Is the "any other highway" request required only for structures under local jurisdiction? Not modelled; no header field for it.
- Whether the five-mph minimum of P01 also binds a P02 determination on another highway (e.g. other highway, requested, 4 mph).
- Whether a P02 determination on another highway must also be made in the Section 22404 manner (other highway, requested, madeInSection22404Manner false).
-/

/-!
## Points a checker marked as unclear or missing

- P02 does not restate the 5 mph floor or the Section 22404 manner; the code applies both to other highways too ('also make a determination'), a fair reading.
- the three possible requesters in P02 (board of supervisors, road commissioner, governing body of the local authority) are merged into one Bool; any one suffices, which matches the words.
- the structure kind (bridge, elevated structure, tube, tunnel) is not a fact; the code assumes the structure is one of these.
-/

namespace CaliforniaLaw.VEH.S22402

/-- Kind of highway concerned (P01, P02). -/
inductive HighwayKind where
  /-- P01: a state highway. -/
  | stateHighway
  /-- P02: any other highway. -/
  | otherHighway
  deriving DecidableEq, Repr

/-- Facts about a proposed determination of maximum safe speed at a bridge, elevated structure, tube or tunnel. -/
structure Case where
  /-- P01, P02: the kind of highway. -/
  highway : HighwayKind := HighwayKind.stateHighway
  /-- P01, P02: the speed to be determined, in miles per hour. -/
  speedMph : Nat := 0
  /-- P02: the county board of supervisors or road commissioner, or the local authority with jurisdiction over the structure, has requested the determination. -/
  requestedByCountyOrLocalAuthority : Bool := false
  /-- P01: the determination is made in the manner provided in Section 22404 (treated as one yes/no field). -/
  madeInSection22404Manner : Bool := true
  deriving DecidableEq, Repr

/-
P01: "The Department of Transportation may, in the manner provided in Section 22404
determine the maximum speed, not less than five miles per hour, which can be maintained
with safety to any bridge, elevated structure, tube, or tunnel on a state highway."
P02: "Said department may also make a determination with reference to any other highway
upon receiving a request therefor from the board of supervisors or road commissioner of the
county, the governing body of the local authority having jurisdiction over the bridge,
elevated structure, tube, or tunnel."
Reading chosen: the five mph minimum and the Section 22404 manner apply to both kinds of
highway ("also make a determination"); for other highways a request is needed.
-/
/-- True when the Department of Transportation may make this determination (P01, P02). Does not cover whether the speed is actually safe. -/
def departmentMayDetermine (c : Case) : Bool :=
  decide (5 ≤ c.speedMph) && c.madeInSection22404Manner &&
    (match c.highway with
     | HighwayKind.stateHighway => true
     | HighwayKind.otherHighway => c.requestedByCountyOrLocalAuthority)

-- Tests
#guard departmentMayDetermine { speedMph := 5 } = true
#guard departmentMayDetermine { speedMph := 4 } = false
#guard departmentMayDetermine { speedMph := 6 } = true
#guard departmentMayDetermine { speedMph := 0 } = false
#guard departmentMayDetermine { speedMph := 25, requestedByCountyOrLocalAuthority := true } = true
#guard departmentMayDetermine { highway := HighwayKind.otherHighway, speedMph := 25 } = false
#guard departmentMayDetermine { highway := HighwayKind.otherHighway, speedMph := 25, requestedByCountyOrLocalAuthority := true } = true
#guard departmentMayDetermine { highway := HighwayKind.otherHighway, speedMph := 4, requestedByCountyOrLocalAuthority := true } = false
#guard departmentMayDetermine { highway := HighwayKind.otherHighway, speedMph := 5, requestedByCountyOrLocalAuthority := true } = true
#guard departmentMayDetermine { speedMph := 25, madeInSection22404Manner := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default case speed 0 (P01): speed must be not less than five mph
#guard (departmentMayDetermine {} == false)

-- state highway exactly 5 mph (P01): not less than five includes five
#guard (departmentMayDetermine {highway := HighwayKind.stateHighway, speedMph := 5} == true)

-- state highway 4 mph (P01): below the five mph minimum
#guard (departmentMayDetermine {highway := HighwayKind.stateHighway, speedMph := 4} == false)

-- state highway 6 mph (P01): above the minimum on a state highway
#guard (departmentMayDetermine {highway := HighwayKind.stateHighway, speedMph := 6} == true)

-- state highway 25 mph no request needed (P01): P01 needs no request for state highways
#guard (departmentMayDetermine {highway := HighwayKind.stateHighway, speedMph := 25, requestedByCountyOrLocalAuthority := false} == true)

-- state highway 25 mph with request (P01): a request does not hurt
#guard (departmentMayDetermine {highway := HighwayKind.stateHighway, speedMph := 25, requestedByCountyOrLocalAuthority := true} == true)

-- state highway not in 22404 manner (P01): must be done in the manner provided in Section 22404
#guard (departmentMayDetermine {highway := HighwayKind.stateHighway, speedMph := 25, madeInSection22404Manner := false} == false)

-- other highway with request 25 mph (P02): P02 allows it upon request
#guard (departmentMayDetermine {highway := HighwayKind.otherHighway, speedMph := 25, requestedByCountyOrLocalAuthority := true} == true)

-- other highway without request (P02): P02 only upon receiving a request
#guard (departmentMayDetermine {highway := HighwayKind.otherHighway, speedMph := 25, requestedByCountyOrLocalAuthority := false} == false)

-- other highway with request exactly 5 mph (P01 P02): requested and at the minimum, allowed under any reading
#guard (departmentMayDetermine {highway := HighwayKind.otherHighway, speedMph := 5, requestedByCountyOrLocalAuthority := true} == true)

-- other highway 4 mph no request (P01 P02): no request, so not allowed
#guard (departmentMayDetermine {highway := HighwayKind.otherHighway, speedMph := 4, requestedByCountyOrLocalAuthority := false} == false)

-- state highway 4 mph not in manner (P01): fails both conditions
#guard (departmentMayDetermine {highway := HighwayKind.stateHighway, speedMph := 4, madeInSection22404Manner := false} == false)

end CaliforniaLaw.VEH.S22402
