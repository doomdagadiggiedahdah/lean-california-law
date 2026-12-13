/-!
# Vehicle Code § 21200

Status: **passed**

## The law

Stats. 2018, Ch. 139, Sec. 1 (AB 1755, 2017-18 session). In force from 2019-01-01.

**P01** (a) (1) A person riding a bicycle or operating a pedicab upon a highway has all the rights and is subject to all the provisions applicable to the driver of a vehicle by this division, including, but not limited to, provisions concerning driving under the influence of alcoholic beverages or drugs, and by Division 10 (commencing with Section 20000), Section 27400, Division 16.7 (commencing with Section 39000), Division 17 (commencing with Section 40000.1), and Division 18 (commencing with Section 42000), except those provisions which by their very nature can have no application.

**P02** (2) A person operating a bicycle on a Class I bikeway, as defined in subdivision

**P03** (a) of Section 890.4 of the Streets and Highways Code, has all the rights and is subject to all the provisions applicable to the driver of a vehicle pursuant to Section 20001, except those provisions which by their very nature can have no application.

**P04** (b) (1) A peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, operating a bicycle during the course of his or her duties is exempt from the requirements of subdivision (a), except as those requirements relate to driving under the influence of alcoholic beverages or drugs, if the bicycle is being operated under any of the following circumstances:

**P05** (A) In response
to an emergency call.

**P06** (B) While engaged in rescue operations.

**P07** (C) In the immediate pursuit of an actual or suspected violator of the law.

**P08** (2) This subdivision does not relieve a peace officer from the duty to operate a bicycle with due regard for the safety of all persons using the highway.
-/

/-!
## Choices made where the text is open

- Does the peace officer exemption in (b)(1) also cover the Class I bikeway rule in (a)(2)? (b)(1) says "requirements of subdivision (a)", so I read it as covering both (a)(1) and (a)(2).
- Does the DUI carve-out in (b)(1) matter on a Class I bikeway, where (a)(2) reaches only Section 20001? I used the provisionIsDuiProvision flag as given: if it is true, the officer stays bound.
- (a)(2) names only "a bicycle", while (a)(1) names bicycles and pedicabs. I read it as excluding a pedicab on a Class I bikeway. I read (b)(1) the same way, so a pedicab operator is never exempt.
- The "his or her duties" and the three circumstances (emergency call, rescue, pursuit) are read as: on duty AND at least one of the three.
- The list of facts has no fact for a place that is both a highway and a Class I bikeway. The Place type makes them exclusive, which I accepted.
- On a Class I bikeway, whether `provisionInListedDivisions := false` together with `provisionIsSection20001 := true` matters: Section 20001 lies in Division 10, so those facts contradict each other, and the header says the field is not used for the bikeway rule. Left out.
- Whether a DUI provision reaches a rider on a Class I bikeway that is not a highway: (a)(2) brings in only Section 20001, and nothing says DUI provisions are added there. Left out.
- Whether the (b)(1) exemption covers an officer operating a bicycle "in the course of duties" but riding somewhere that is neither a highway nor a Class I bikeway: (a) does not reach that place at all, so the exemption has nothing to remove. Covered only indirectly ("bicycle elsewhere").
-/

/-!
## Points a checker marked as unclear or missing

- whether the (b) exemption reaches (a)(2). 'Requirements of subdivision (a)' reads naturally as both paragraphs, and the code applies it to both. This is a fair reading.
- whether a pedicab on a Class I bikeway gets any rights or duties. The text of (a)(2) names only a bicycle, and the code follows that.
- Place is a single choice (highway | classIBikeway | elsewhere). If a Class I bikeway can also be a highway, (a)(1) and (a)(2) would both apply, and the person would get the full (a)(1) scope. The model can't express that overlap, so it would give only the §20001 scope if the user picked classIBikeway.
- P08's due-regard duty is not modelled. boundByDriverProvision returns false for an exempt officer even though the officer still owes due regard for the safety of all persons. The docstring says this is out of scope.
-/

namespace CaliforniaLaw.VEH.S21200

/-- What the person is riding or operating (P01, P02). -/
inductive Vehicle where
  /-- A bicycle (P01, P02, P04). -/
  | bicycle
  /-- A pedicab (P01). -/
  | pedicab
  /-- Anything else; the section does not apply. -/
  | other
  deriving DecidableEq, Repr

/-- Where the person is riding or operating (P01, P02). -/
inductive Place where
  /-- On a highway (P01). -/
  | highway
  /-- On a Class I bikeway, as defined in Streets and Highways Code 890.4(a), and not on a highway (P02, P03). -/
  | classIBikeway
  /-- Anywhere else (neither a highway nor a Class I bikeway). -/
  | elsewhere
  deriving DecidableEq, Repr

/-- The facts of one situation: who, where, and which driver provision is in question.
The conduct is assumed to fall on or after 2019-01-01, when this text is in force; no date field is kept on purpose, and earlier conduct is outside what these functions cover. -/
structure Case where
  /-- What is being ridden or operated (P01, P02). -/
  vehicle : Vehicle := Vehicle.bicycle
  /-- Where it is being ridden or operated (P01, P02). -/
  place : Place := Place.highway
  /-- The person is a peace officer as defined in Penal Code Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 (P04). Defined by another section: one yes/no. -/
  isPeaceOfficer : Bool := false
  /-- The officer is operating the bicycle during the course of his or her duties (P04). -/
  inCourseOfDuties : Bool := false
  /-- The bicycle is being operated in response to an emergency call (P05). -/
  emergencyCall : Bool := false
  /-- The bicycle is being operated while engaged in rescue operations (P06). -/
  rescueOperations : Bool := false
  /-- The bicycle is being operated in immediate pursuit of an actual or suspected violator of the law (P07). -/
  immediatePursuit : Bool := false
  /-- The provision in question lies within the set P01 brings in: the Vehicle Code division containing this section ("this division"), Division 10 (from Section 20000), Section 27400, Division 16.7 (from 39000), Division 17 (from 40000.1) or Division 18 (from 42000). False if it is in any other division or code (P01). Not used for the Class I bikeway rule, which reaches only Section 20001 (P03). -/
  provisionInListedDivisions : Bool := true
  /-- The provision in question is one that by its very nature can have NO application to a person riding a bicycle or operating a pedicab (P01, P03). False means it can apply (the ordinary case). -/
  provisionCannotApplyByNature : Bool := false
  /-- The provision in question concerns driving under the influence of alcoholic beverages or drugs (P01, P04). -/
  provisionIsDuiProvision : Bool := false
  /-- The provision in question is Section 20001 (P03). -/
  provisionIsSection20001 : Bool := false
  deriving DecidableEq, Repr

/-- True if, under subdivision (a), the person has the rights that the provision in question gives a vehicle driver (P01, P02, P03). The peace officer exemption in (b) removes only requirements, not rights (P04), so it does not change this answer. Does NOT say whether the person is bound by the provision (see `boundByDriverProvision`), or whether it was violated. -/
-- P01: "A person riding a bicycle or operating a pedicab upon a highway has all the rights and is
--   subject to all the provisions applicable to the driver of a vehicle by this division, ... and by
--   Division 10 ..., Section 27400, Division 16.7 ..., Division 17 ..., and Division 18 ...,
--   except those provisions which by their very nature can have no application."
-- P02/P03: "A person operating a bicycle on a Class I bikeway ... has all the rights and is subject
--   to all the provisions applicable to the driver of a vehicle pursuant to Section 20001, except
--   those provisions which by their very nature can have no application."
-- Reading: (a)(2) names only a bicycle, so a pedicab on a Class I bikeway is not covered (in the open points above).
def hasDriverRights (c : Case) : Bool :=
  match c.place with
  | Place.highway =>
      (c.vehicle == Vehicle.bicycle || c.vehicle == Vehicle.pedicab)
        && c.provisionInListedDivisions && !c.provisionCannotApplyByNature
  | Place.classIBikeway =>
      c.vehicle == Vehicle.bicycle
        && c.provisionIsSection20001 && !c.provisionCannotApplyByNature
  | Place.elsewhere => false

/-- Helper for P04 to P07.
"A peace officer ... operating a bicycle during the course of his or her duties is exempt from the
requirements of subdivision (a), except as those requirements relate to driving under the influence
of alcoholic beverages or drugs, if the bicycle is being operated ... (A) In response to an emergency
call. (B) While engaged in rescue operations. (C) In the immediate pursuit of an actual or suspected
violator of the law."
The three circumstances are alternatives ("any of the following"). The exemption is for a bicycle only.
Reading: it covers both (a)(1) and (a)(2) (in the open points above). -/
def isExempt (c : Case) : Bool :=
  c.isPeaceOfficer && c.inCourseOfDuties && c.vehicle == Vehicle.bicycle
    && (c.emergencyCall || c.rescueOperations || c.immediatePursuit)
    && !c.provisionIsDuiProvision

/-- True if, under subdivision (a) and after the peace officer exemption in (b), the person is subject to the requirements of the provision in question (P01 to P07). An exempt officer (on duty, and responding to an emergency call, in rescue operations or in immediate pursuit) is not bound, except by DUI provisions. Does NOT cover the officer's separate duty of due regard for the safety of all persons on the highway (P08), which applies regardless, nor whether the provision was violated. -/
-- Bound by the same scope as the rights in (a), unless the (b)(1) exemption applies.
def boundByDriverProvision (c : Case) : Bool :=
  hasDriverRights c && !isExempt c

-- Tests
#guard hasDriverRights {} = true
#guard boundByDriverProvision {} = true
#guard hasDriverRights { vehicle := Vehicle.pedicab } = true
#guard hasDriverRights { vehicle := Vehicle.other } = false
#guard hasDriverRights { place := Place.elsewhere } = false
#guard hasDriverRights { provisionInListedDivisions := false } = false
#guard hasDriverRights { provisionCannotApplyByNature := true } = false
#guard hasDriverRights { place := Place.classIBikeway, provisionIsSection20001 := true } = true
#guard hasDriverRights { place := Place.classIBikeway } = false
#guard hasDriverRights { place := Place.classIBikeway, vehicle := Vehicle.pedicab, provisionIsSection20001 := true } = false
#guard boundByDriverProvision { isPeaceOfficer := true, inCourseOfDuties := true, emergencyCall := true } = false
#guard boundByDriverProvision { isPeaceOfficer := true, inCourseOfDuties := true } = true
#guard boundByDriverProvision { isPeaceOfficer := true, inCourseOfDuties := true, immediatePursuit := true, provisionIsDuiProvision := true } = true
#guard boundByDriverProvision { isPeaceOfficer := true, emergencyCall := true } = true
#guard hasDriverRights { isPeaceOfficer := true, inCourseOfDuties := true, rescueOperations := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- bicycle on highway, ordinary provision: rights (P01): (a)(1): bicycle rider upon a highway has all the rights of a driver
#guard (hasDriverRights {vehicle := Vehicle.bicycle, place := Place.highway} == true)

-- bicycle on highway, ordinary provision: bound (P01): (a)(1): is subject to all the provisions
#guard (boundByDriverProvision {vehicle := Vehicle.bicycle, place := Place.highway} == true)

-- pedicab on highway: rights and bound (P01): (a)(1) covers a person operating a pedicab upon a highway
#guard (hasDriverRights {vehicle := Vehicle.pedicab, place := Place.highway} && boundByDriverProvision {vehicle := Vehicle.pedicab, place := Place.highway})

-- other vehicle on highway: section does not apply (P01): (a)(1) reaches only bicycles and pedicabs
#guard (hasDriverRights {vehicle := Vehicle.other, place := Place.highway} == false && boundByDriverProvision {vehicle := Vehicle.other, place := Place.highway} == false)

-- bicycle elsewhere: not covered (P01 P02): (a)(1) needs a highway, (a)(2) a Class I bikeway
#guard (hasDriverRights {place := Place.elsewhere} == false && boundByDriverProvision {place := Place.elsewhere} == false)

-- highway, provision outside listed divisions (P01): (a)(1) brings in only this division, Div 10, 27400, Div 16.7, 17, 18
#guard (hasDriverRights {provisionInListedDivisions := false} == false && boundByDriverProvision {provisionInListedDivisions := false} == false)

-- highway, provision cannot apply by nature (P01): (a)(1) except provisions which by their very nature can have no application
#guard (hasDriverRights {provisionCannotApplyByNature := true} == false && boundByDriverProvision {provisionCannotApplyByNature := true} == false)

-- highway, DUI provision, ordinary rider: bound (P01): (a)(1) expressly includes DUI provisions
#guard (boundByDriverProvision {provisionIsDuiProvision := true} == true)

-- Class I bikeway, bicycle, Section 20001: rights and bound (P02 P03): (a)(2) applies Section 20001 on a Class I bikeway
#guard (hasDriverRights {place := Place.classIBikeway, provisionIsSection20001 := true} && boundByDriverProvision {place := Place.classIBikeway, provisionIsSection20001 := true})

-- Class I bikeway, bicycle, provision not 20001 (P02 P03): (a)(2) reaches only Section 20001; (a)(1) needs a highway
#guard (hasDriverRights {place := Place.classIBikeway, provisionIsSection20001 := false} == false && boundByDriverProvision {place := Place.classIBikeway, provisionIsSection20001 := false} == false)

-- Class I bikeway, pedicab, Section 20001 (P02 P03): (a)(2) speaks only of a person operating a bicycle
#guard (hasDriverRights {vehicle := Vehicle.pedicab, place := Place.classIBikeway, provisionIsSection20001 := true} == false && boundByDriverProvision {vehicle := Vehicle.pedicab, place := Place.classIBikeway, provisionIsSection20001 := true} == false)

-- Class I bikeway, 20001, cannot apply by nature (P03): (a)(2) has the same by-nature exception
#guard (hasDriverRights {place := Place.classIBikeway, provisionIsSection20001 := true, provisionCannotApplyByNature := true} == false && boundByDriverProvision {place := Place.classIBikeway, provisionIsSection20001 := true, provisionCannotApplyByNature := true} == false)

-- officer on duty, emergency call: not bound (P04 P05): (b)(1)(A) exempts from requirements of (a)
#guard (boundByDriverProvision {isPeaceOfficer := true, inCourseOfDuties := true, emergencyCall := true} == false)

-- officer on duty, rescue operations: not bound (P04 P06): (b)(1)(B)
#guard (boundByDriverProvision {isPeaceOfficer := true, inCourseOfDuties := true, rescueOperations := true} == false)

-- officer on duty, immediate pursuit: not bound (P04 P07): (b)(1)(C)
#guard (boundByDriverProvision {isPeaceOfficer := true, inCourseOfDuties := true, immediatePursuit := true} == false)

-- officer on duty, all three circumstances: not bound (P04 P05 P06 P07): any of the circumstances suffices
#guard (boundByDriverProvision {isPeaceOfficer := true, inCourseOfDuties := true, emergencyCall := true, rescueOperations := true, immediatePursuit := true} == false)

-- officer on duty, no listed circumstance: bound (P04): (b)(1) exemption needs one of (A)-(C)
#guard (boundByDriverProvision {isPeaceOfficer := true, inCourseOfDuties := true} == true)

-- officer off duty, emergency call: bound (P04 P05): (b)(1) requires operating during the course of duties
#guard (boundByDriverProvision {isPeaceOfficer := true, inCourseOfDuties := false, emergencyCall := true} == true)

-- non-officer, on duty flag, emergency call: bound (P04 P05): (b)(1) exempts only peace officers
#guard (boundByDriverProvision {isPeaceOfficer := false, inCourseOfDuties := true, emergencyCall := true} == true)

-- exempt officer, DUI provision: still bound (P01 P04 P05): (b)(1) except as requirements relate to DUI
#guard (boundByDriverProvision {isPeaceOfficer := true, inCourseOfDuties := true, emergencyCall := true, provisionIsDuiProvision := true} == true)

-- exempt officer keeps rights (P01 P04 P05): (b) exempts from requirements only; rights under (a)(1) remain
#guard (hasDriverRights {isPeaceOfficer := true, inCourseOfDuties := true, emergencyCall := true} == true)

-- exempt officer on Class I bikeway, 20001: not bound but has rights (P02 P03 P04 P06): (b) exempts from the requirements of subdivision (a), which includes (a)(2)
#guard (boundByDriverProvision {place := Place.classIBikeway, provisionIsSection20001 := true, isPeaceOfficer := true, inCourseOfDuties := true, rescueOperations := true} == false && hasDriverRights {place := Place.classIBikeway, provisionIsSection20001 := true, isPeaceOfficer := true, inCourseOfDuties := true, rescueOperations := true} == true)

-- officer on pedicab, on duty, emergency: bound (P01 P04 P05): (b)(1) exempts only an officer operating a bicycle
#guard (boundByDriverProvision {vehicle := Vehicle.pedicab, isPeaceOfficer := true, inCourseOfDuties := true, emergencyCall := true} == true)

-- exempt officer, provision outside listed divisions: not bound (P01 P04 P07): (a)(1) does not reach it in the first place
#guard (boundByDriverProvision {provisionInListedDivisions := false, isPeaceOfficer := true, inCourseOfDuties := true, immediatePursuit := true} == false)

end CaliforniaLaw.VEH.S21200
