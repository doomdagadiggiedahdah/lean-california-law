/-!
# Vehicle Code § 22503

Status: **passed**

## The law

Stats. 1974, Ch. 545. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** Local authorities may by ordinance permit angle parking on any roadway, or left-hand parking upon one-way roadways of divided highways, except that no ordinance is effective with respect to any state highway until the proposed ordinance has been submitted to and approved in writing by the Department of Transportation.
-/

/-!
## Choices made where the text is open

- "Left-hand parking upon one-way roadways of divided highways" can be read as one-way roadways that are part of divided highways. I used the header's `leftHandOneWayDivided` as given.
- For `other` parking kinds I return false (this section does not make them effective). Should it instead return true, since the section says nothing about them?
- The approval is modelled as a yes/no fact. Whether approval came before the ordinance took effect ("until") is not in the header.
-/

/-!
## Points a checker marked as unclear or missing

- submission and written approval are merged into the single flag approvedInWritingByDOT. That is acceptable, since approval of the proposed ordinance presupposes that it was submitted.
- the code does not check whether the measure is an ordinance passed by a local authority. The model assumes it is.
-/

namespace CaliforniaLaw.VEH.S22503

/-- Kind of parking an ordinance would permit (P01). -/
inductive ParkingKind where
  /-- Angle parking on any roadway (P01). -/
  | angle
  /-- Left-hand parking on a one-way roadway of a divided highway (P01). -/
  | leftHandOneWayDivided
  /-- Any other parking arrangement (not covered by P01). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a local ordinance (VEH 22503). -/
structure Case where
  /-- Kind of parking the local ordinance permits (P01). -/
  kind : ParkingKind := .angle
  /-- The roadway is on a state highway (P01). -/
  onStateHighway : Bool := false
  /-- The proposed ordinance was submitted to and approved in writing by the Department of Transportation (P01). -/
  approvedInWritingByDOT : Bool := false
  deriving DecidableEq, Repr

/-- Is the ordinance effective under this section? true = yes. Does NOT cover other requirements. -/
/- "Local authorities may by ordinance permit angle parking on any roadway, or left-hand parking
   upon one-way roadways of divided highways, except that no ordinance is effective with respect
   to any state highway until the proposed ordinance has been submitted to and approved in
   writing by the Department of Transportation."
   The "except" attaches to state highways only. Kinds not listed are not authorised by this
   section, so they are not effective under it. -/
def ordinanceEffective (c : Case) : Bool :=
  let authorised := match c.kind with
    | .angle => true
    | .leftHandOneWayDivided => true
    | .other => false
  authorised && (!c.onStateHighway || c.approvedInWritingByDOT)

#guard ordinanceEffective { kind := .angle } = true
#guard ordinanceEffective { kind := .leftHandOneWayDivided } = true
#guard ordinanceEffective { kind := .other } = false
#guard ordinanceEffective { kind := .angle, onStateHighway := true } = false
#guard ordinanceEffective { kind := .angle, onStateHighway := true, approvedInWritingByDOT := true } = true
#guard ordinanceEffective { kind := .leftHandOneWayDivided, onStateHighway := true } = false
#guard ordinanceEffective { kind := .leftHandOneWayDivided, onStateHighway := true, approvedInWritingByDOT := true } = true
#guard ordinanceEffective { kind := .other, onStateHighway := true, approvedInWritingByDOT := true } = false
#guard ordinanceEffective { kind := .angle, approvedInWritingByDOT := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- angle, not state highway (P01): local authority may permit angle parking on any roadway
#guard (ordinanceEffective {kind := ParkingKind.angle, onStateHighway := false, approvedInWritingByDOT := false} == true)

-- angle, state highway, no approval (P01): state highway needs written DOT approval
#guard (ordinanceEffective {kind := ParkingKind.angle, onStateHighway := true, approvedInWritingByDOT := false} == false)

-- angle, state highway, approved (P01): approved in writing by DOT
#guard (ordinanceEffective {kind := ParkingKind.angle, onStateHighway := true, approvedInWritingByDOT := true} == true)

-- angle, not state highway, approved (P01): approval not needed but harmless
#guard (ordinanceEffective {kind := ParkingKind.angle, onStateHighway := false, approvedInWritingByDOT := true} == true)

-- left-hand, not state highway (P01): left-hand parking on one-way roadways of divided highways permitted
#guard (ordinanceEffective {kind := ParkingKind.leftHandOneWayDivided, onStateHighway := false, approvedInWritingByDOT := false} == true)

-- left-hand, state highway, no approval (P01): exception for state highways
#guard (ordinanceEffective {kind := ParkingKind.leftHandOneWayDivided, onStateHighway := true, approvedInWritingByDOT := false} == false)

-- left-hand, state highway, approved (P01): approved in writing
#guard (ordinanceEffective {kind := ParkingKind.leftHandOneWayDivided, onStateHighway := true, approvedInWritingByDOT := true} == true)

-- other kind, not state highway (P01): section authorizes only angle or left-hand parking
#guard (ordinanceEffective {kind := ParkingKind.other, onStateHighway := false, approvedInWritingByDOT := false} == false)

-- other kind, state highway, approved (P01): not a kind this section authorizes
#guard (ordinanceEffective {kind := ParkingKind.other, onStateHighway := true, approvedInWritingByDOT := true} == false)

-- default (P01): default is angle parking, not state highway
#guard (ordinanceEffective {} == true)

-- default on state highway (P01): angle parking on state highway without approval
#guard (ordinanceEffective {onStateHighway := true} == false)

-- left-hand, not state highway, approved (P01): approval not required off state highways
#guard (ordinanceEffective {kind := ParkingKind.leftHandOneWayDivided, onStateHighway := false, approvedInWritingByDOT := true} == true)

end CaliforniaLaw.VEH.S22503
