/-!
# Vehicle Code § 21109

Status: **passed**

## The law

Stats. 1982, Ch. 1255, Sec. 4. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** (a) Local authorities may adopt rules and regulations by ordinance or resolution regulating vehicular and pedestrian traffic in subways, tubes, and tunnels or upon bridges or viaducts.

**P02** (b) The proposed ordinance or resolution shall not be effective as to any state highway until approved in writing by the Department of Transportation.

**P03** The Department of Transportation, in considering any proposed ordinance or resolution to prohibit or restrict the use by cargo tank vehicles displaying flammable liquids placards in tunnels of a length of 300 feet or greater, shall consult with the Department of the California Highway Patrol and hold a public hearing as provided in Section 21109.5 of the Vehicle Code.

**P04** In evaluating the feasibility of prohibiting or restricting the use of the structure by cargo tank vehicles displaying flammable liquids placards, the Department of Transportation shall conduct a traffic and engineering survey which includes an analysis of the relative risks to public safety in determining the feasibility of reasonable alternative routes.

**P05** (c) The rules or regulations shall not be effective until appropriate signs have been posted giving notice thereof to drivers and pedestrians approaching the highway structures.
-/

/-!
## Choices made where the text is open

- Does "appropriate signs" have any minimum content? I treat it as one yes/no fact.
- Is a state highway rule still needing Department approval if it is not a cargo tank restriction? I read (b) as applying to every proposed rule on a state highway.
-/

/-!
## Points a checker marked as unclear or missing

- P03/P04 require Caltrans to consult CHP, hold a public hearing, and conduct a traffic and engineering survey when considering a restriction on placarded flammable-liquid cargo tank vehicles in tunnels of 300 feet or more. Case has no fields for tunnel length, cargo-tank subject matter, or these steps, so written approval counts even if those steps were skipped. The text does not say that approval given without these steps is void, so this does not clearly change the effectiveness answer.
-/

namespace CaliforniaLaw.VEH.S21109

/-- Kind of structure the rule regulates (P01). -/
inductive StructureKind where
  | subway
  | tube
  | tunnel
  | bridge
  | viaduct
  | other
  deriving DecidableEq, Repr

/-- Facts about a local ordinance or resolution regulating traffic on a highway structure (P01-P05). -/
structure Case where
  /-- Kind of structure the rule covers (P01). -/
  kind : StructureKind := StructureKind.other
  /-- The rule was adopted by a local authority by ordinance or resolution (P01). -/
  adoptedByLocalAuthority : Bool := false
  /-- The structure is part of a state highway (P02). -/
  stateHighway : Bool := false
  /-- The Department of Transportation approved the rule in writing (P02). -/
  dotWrittenApproval : Bool := false
  /-- Appropriate signs giving notice have been posted to drivers and pedestrians approaching the structure (P05). -/
  signsPosted : Bool := false
  deriving DecidableEq, Repr

/-- True if the local rule is authorized (P01) and currently effective (P02 approval if state highway, P05 signs). Does not cover the Department's consultation, hearing, or survey steps for cargo tank vehicle restrictions (P03, P04). -/
-- (a) "Local authorities may adopt rules and regulations by ordinance or resolution regulating vehicular and
-- pedestrian traffic in subways, tubes, and tunnels or upon bridges or viaducts."
-- (b) "The proposed ordinance or resolution shall not be effective as to any state highway until approved in
-- writing by the Department of Transportation."
-- (c) "The rules or regulations shall not be effective until appropriate signs have been posted ..."
-- Reading: written approval is needed only for a state highway; signs are needed always.
def ruleEffective (c : Case) : Bool :=
  c.adoptedByLocalAuthority && (c.kind != StructureKind.other)
    && (!c.stateHighway || c.dotWrittenApproval) && c.signsPosted

#guard ruleEffective ({ kind := StructureKind.tunnel, adoptedByLocalAuthority := true, signsPosted := true } : Case) == true
#guard ruleEffective ({ kind := StructureKind.bridge, adoptedByLocalAuthority := true, signsPosted := false } : Case) == false
#guard ruleEffective ({ kind := StructureKind.viaduct, adoptedByLocalAuthority := true, stateHighway := true, signsPosted := true } : Case) == false
#guard ruleEffective ({ kind := StructureKind.viaduct, adoptedByLocalAuthority := true, stateHighway := true, dotWrittenApproval := true, signsPosted := true } : Case) == true
#guard ruleEffective ({ kind := StructureKind.other, adoptedByLocalAuthority := true, signsPosted := true } : Case) == false
#guard ruleEffective ({ kind := StructureKind.subway, adoptedByLocalAuthority := false, signsPosted := true } : Case) == false
#guard ruleEffective ({ kind := StructureKind.tube, adoptedByLocalAuthority := true, dotWrittenApproval := true, signsPosted := true } : Case) == true
#guard ruleEffective ({ kind := StructureKind.subway, adoptedByLocalAuthority := true, stateHighway := true, dotWrittenApproval := true, signsPosted := false } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default (P01): no local rule on a listed structure
#guard (ruleEffective ({} : Case) == false)

-- tunnel, local road, signs (P01 P05): authorized, no state highway, signs posted
#guard (ruleEffective {kind := StructureKind.tunnel, adoptedByLocalAuthority := true, signsPosted := true} == true)

-- tunnel, no signs (P05): not effective until signs posted
#guard (ruleEffective {kind := StructureKind.tunnel, adoptedByLocalAuthority := true} == false)

-- subway (P01 P05): subways listed
#guard (ruleEffective {kind := StructureKind.subway, adoptedByLocalAuthority := true, signsPosted := true} == true)

-- tube (P01 P05): tubes listed
#guard (ruleEffective {kind := StructureKind.tube, adoptedByLocalAuthority := true, signsPosted := true} == true)

-- bridge (P01 P05): bridges listed
#guard (ruleEffective {kind := StructureKind.bridge, adoptedByLocalAuthority := true, signsPosted := true} == true)

-- viaduct (P01 P05): viaducts listed
#guard (ruleEffective {kind := StructureKind.viaduct, adoptedByLocalAuthority := true, signsPosted := true} == true)

-- other structure (P01): not a listed structure
#guard (ruleEffective {kind := StructureKind.other, adoptedByLocalAuthority := true, signsPosted := true} == false)

-- not adopted by local authority (P01): P01 authorizes local authorities by ordinance or resolution
#guard (ruleEffective {kind := StructureKind.bridge, signsPosted := true} == false)

-- state highway without approval (P02): needs written DOT approval
#guard (ruleEffective {kind := StructureKind.tunnel, adoptedByLocalAuthority := true, stateHighway := true, signsPosted := true} == false)

-- state highway with approval and signs (P02 P05): both conditions met
#guard (ruleEffective {kind := StructureKind.tunnel, adoptedByLocalAuthority := true, stateHighway := true, dotWrittenApproval := true, signsPosted := true} == true)

-- state highway approved, no signs (P02 P05): signs still required
#guard (ruleEffective {kind := StructureKind.bridge, adoptedByLocalAuthority := true, stateHighway := true, dotWrittenApproval := true} == false)

-- approval on non-state road (P02 P05): approval unneeded but harmless
#guard (ruleEffective {kind := StructureKind.viaduct, adoptedByLocalAuthority := true, dotWrittenApproval := true, signsPosted := true} == true)

-- state highway, nothing else (P02 P05): no approval, no signs
#guard (ruleEffective {kind := StructureKind.subway, adoptedByLocalAuthority := true, stateHighway := true} == false)

end CaliforniaLaw.VEH.S21109
