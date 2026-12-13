/-!
# Vehicle Code § 21459

Status: **passed**

## The law

Stats. 1974, Ch. 545. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** (a) The Department of Transportation in respect to state highways and a local authority with respect to highways under its jurisdiction, is authorized to place and maintain upon highways distinctive roadway markings as described and with the effect set forth in Section 21460.

**P02** (b) The distinctive roadway markings shall be employed to designate any portion of a highway where the volume of traffic or the vertical or other curvature of the roadway renders it hazardous to drive on the left side of the marking or to indicate no driving to the left as provided in Section 21460, and shall not be employed for any other purpose.

**P03** (c) Any pavement marking other than as described in this section placed by the Department of Transportation or any local authority shall not be effective to indicate no driving over or to the left of the marking.
-/

/-!
## Choices made where the text is open

- (c) says a marking "other than as described in this section" is not effective. It is unclear whether "as described" includes the purpose limit in (b). I read it as including it, so a marking used for another purpose is not effective.
- (c) only says such a marking is not effective "to indicate no driving over or to the left". It does not say a marking that meets (a) and (b) is automatically effective; its effect is set by Section 21460. I return true when this section does not defeat it.
- Whether a state highway marking by a local authority (or the reverse) is outside jurisdiction is taken from the single header fact `withinPlacersJurisdiction`.
-/

/-!
## Points a checker marked as unclear or missing

- P02 bars using the markings for any other purpose. P03 makes 'other than as described in this section' markings ineffective. The code treats a marking used for another purpose as ineffective, which is a fair reading.
- P03 speaks only of markings placed by the Department or a local authority. It is silent on markings placed by anyone else, which P01 does not authorize. The code treats those as ineffective, which is a fair reading.
-/

namespace CaliforniaLaw.VEH.S21459

/-- Who placed the pavement marking (P01, P03). -/
inductive Placer where
  /-- Department of Transportation (on state highways, P01). -/
  | dot
  /-- A local authority (on highways under its jurisdiction, P01). -/
  | localAuthority
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Why the marking was placed (P02). -/
inductive Purpose where
  /-- Marks a portion of highway where traffic volume or vertical/other curvature makes it hazardous to drive on the left side of the marking (P02). -/
  | hazardousToDriveLeft
  /-- Indicates no driving to the left as provided in Section 21460 (P02). -/
  | indicateNoDrivingLeft
  /-- Any other purpose. -/
  | otherPurpose
  deriving DecidableEq, Repr

/-- One pavement marking on a highway. -/
structure Case where
  /-- Who placed the marking (P01, P03). -/
  placer : Placer := Placer.dot
  /-- The marking is a distinctive roadway marking as described in Section 21460 (P01, P03). -/
  isDescribedDistinctiveMarking : Bool := true
  /-- The purpose for which the marking was employed (P02). -/
  purpose : Purpose := Purpose.indicateNoDrivingLeft
  /-- The placer is the Department for a state highway, or a local authority for a highway under its jurisdiction (P01). -/
  withinPlacersJurisdiction : Bool := true
  deriving DecidableEq, Repr

/-- True if the marking was validly placed under this section and so is effective to indicate no driving over or to the left of it. False if it is not effective under this section. Does NOT cover the effect's details under Section 21460 or any penalty. -/
/- "(a) The Department of Transportation in respect to state highways and a local authority
   with respect to highways under its jurisdiction, is authorized to place and maintain upon
   highways distinctive roadway markings as described and with the effect set forth in
   Section 21460."
   "(b) The distinctive roadway markings shall be employed to designate any portion of a
   highway where the volume of traffic or the vertical or other curvature of the roadway
   renders it hazardous to drive on the left side of the marking or to indicate no driving
   to the left as provided in Section 21460, and shall not be employed for any other
   purpose."
   "(c) Any pavement marking other than as described in this section placed by the
   Department of Transportation or any local authority shall not be effective to indicate no
   driving over or to the left of the marking."
   Reading chosen: effective only if placed by DOT or a local authority within its
   jurisdiction, is the described marking, and is used for one of the two permitted purposes. -/
def markingEffective (c : Case) : Bool :=
  let authorised := match c.placer with
    | Placer.other => false
    | _ => true
  let purposeOk := match c.purpose with
    | Purpose.otherPurpose => false
    | _ => true
  authorised && c.withinPlacersJurisdiction && c.isDescribedDistinctiveMarking && purposeOk

#guard markingEffective { } == true
#guard markingEffective { placer := Placer.localAuthority } == true
#guard markingEffective { placer := Placer.other } == false
#guard markingEffective { isDescribedDistinctiveMarking := false } == false
#guard markingEffective { purpose := Purpose.hazardousToDriveLeft } == true
#guard markingEffective { purpose := Purpose.otherPurpose } == false
#guard markingEffective { withinPlacersJurisdiction := false } == false
#guard markingEffective { placer := Placer.localAuthority, withinPlacersJurisdiction := false } == false
#guard markingEffective { placer := Placer.localAuthority, purpose := Purpose.otherPurpose } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- DOT, described, no-driving-left, in jurisdiction (P01 P02): authorized placement for permitted purpose
#guard (markingEffective {} == true)

-- DOT, hazardous portion (P01 P02): permitted purpose
#guard (markingEffective {purpose := Purpose.hazardousToDriveLeft} == true)

-- local authority, no-driving-left (P01 P02): local authority on its highways
#guard (markingEffective {placer := Placer.localAuthority} == true)

-- local authority, hazardous (P01 P02): permitted purpose
#guard (markingEffective {placer := Placer.localAuthority, purpose := Purpose.hazardousToDriveLeft} == true)

-- other placer (P01): only DOT or local authority authorized
#guard (markingEffective {placer := Placer.other} == false)

-- other placer, hazardous (P01): only DOT or local authority authorized
#guard (markingEffective {placer := Placer.other, purpose := Purpose.hazardousToDriveLeft} == false)

-- DOT, not described marking (P03): other markings not effective
#guard (markingEffective {isDescribedDistinctiveMarking := false} == false)

-- local, not described marking (P03): other markings not effective
#guard (markingEffective {placer := Placer.localAuthority, isDescribedDistinctiveMarking := false} == false)

-- DOT, other purpose (P02): shall not be employed for any other purpose
#guard (markingEffective {purpose := Purpose.otherPurpose} == false)

-- local, other purpose (P02): shall not be employed for any other purpose
#guard (markingEffective {placer := Placer.localAuthority, purpose := Purpose.otherPurpose} == false)

-- DOT outside jurisdiction (P01): DOT only on state highways
#guard (markingEffective {withinPlacersJurisdiction := false} == false)

-- local outside jurisdiction (P01): local only on its highways
#guard (markingEffective {placer := Placer.localAuthority, withinPlacersJurisdiction := false} == false)

end CaliforniaLaw.VEH.S21459
