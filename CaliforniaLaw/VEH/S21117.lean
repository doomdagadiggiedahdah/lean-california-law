/-!
# Vehicle Code § 21117

Status: **passed**

## The law

Stats. 1991, Ch. 541, Sec. 1 (SB 1153, 1991-92 session). In force from 1992-01-01.

**P01** (a) Local authorities may, notwithstanding Section 21101 or 21101.6, by written agreement approved by their legislative bodies, transfer among themselves the responsibility for maintaining, operating, or controlling public access to any highway under their respective jurisdictions located in or adjacent to an ecological reserve or an environmentally sensitive area within their respective jurisdictions.

**P02** (b) An agreement entered into pursuant to subdivision (a) may authorize the local authority having responsibility for the highway under the agreement to do all of the following:

**P03** (1) Limit access by motor vehicles to the highway during certain hours of the day or certain days of the week.

**P04** (2) Prohibit access by motor vehicles during certain hours of the day or certain days of the week.

**P05** (3) Provide for the construction or erection of barricades or other devices designed or intended to separate pedestrians from vehicles or motor vehicles.

**P06** (4) Establish and operate a program by which vehicular access is permitted only in conjunction with specified educational programs or for disabled persons, or both.

**P07** (5) Issue temporary permits for special events valid for less than one day.

**P08** (c) As used in this section, the term “ecological reserve” has the same meaning as defined in Section 1584 of the Fish and Game Code, and “environmentally sensitive area” has the same meaning as defined in Section 30107.5 of the Public Resources Code.
-/

/-!
## Points a checker marked as unclear or missing

- P01/P08 'ecological reserve or environmentally sensitive area' and 'in or adjacent to' are collapsed into one Bool; the definitions are in other codes, so this is a fair simplification.
- permit duration for P07 is not a fact; the shortEventPermits constructor is defined as 'less than one day', so a permit of one day or more must be encoded as Power.other by the user.
-/

namespace CaliforniaLaw.VEH.S21117

/-- Kind of power an agreement might give the local authority (P03-P07). -/
inductive Power where
  /-- P03: limit motor vehicle access during certain hours or days. -/
  | limitAccess
  /-- P04: prohibit motor vehicle access during certain hours or days. -/
  | prohibitAccess
  /-- P05: build barricades or devices separating pedestrians from vehicles. -/
  | barricades
  /-- P06: run a program allowing vehicular access only with educational programs or for disabled persons. -/
  | accessProgram
  /-- P07: issue temporary special event permits valid for less than one day. -/
  | shortEventPermits
  /-- Any other power not listed. -/
  | other
  deriving DecidableEq, Repr

/-- One proposed transfer agreement between local authorities (VEH 21117). -/
structure Case where
  /-- P01: all parties are local authorities. -/
  allPartiesLocalAuthorities : Bool := false
  /-- P01: the agreement is in writing. -/
  inWriting : Bool := false
  /-- P01: the agreement was approved by each party's legislative body. -/
  approvedByLegislativeBodies : Bool := false
  /-- P01: the highway is under the respective jurisdictions of the parties. -/
  highwayUnderTheirJurisdictions : Bool := false
  /-- P01, P08: the highway is in or adjacent to an ecological reserve (Fish and Game Code 1584) or an environmentally sensitive area (Public Resources Code 30107.5). One yes/no field since the definitions are in other sections. -/
  nearReserveOrSensitiveArea : Bool := false
  /-- P02-P07: the power the agreement is asked to give the responsible authority. -/
  power : Power := Power.other
  deriving DecidableEq, Repr

/-- Whether the agreement validly transfers responsibility for maintaining, operating or controlling public access to the highway (P01). 1 = yes, 0 = no. -/
-- "Local authorities may, notwithstanding Section 21101 or 21101.6, by written
-- agreement approved by their legislative bodies, transfer among themselves the
-- responsibility for maintaining, operating, or controlling public access to any
-- highway under their respective jurisdictions located in or adjacent to an ecological
-- reserve or an environmentally sensitive area ..."
-- All five conditions are required.
def transferAuthorized (c : Case) : Nat :=
  if c.allPartiesLocalAuthorities && c.inWriting && c.approvedByLegislativeBodies
      && c.highwayUnderTheirJurisdictions && c.nearReserveOrSensitiveArea then 1 else 0

/-- Whether such an agreement may authorize the responsible authority to exercise the stated power (P02-P07). 1 = yes (a listed power under a valid transfer), 0 = no. -/
-- "An agreement entered into pursuant to subdivision (a) may authorize the local
-- authority having responsibility ... to do all of the following: (1) limit access ...
-- (2) prohibit access ... (3) barricades ... (4) program ... (5) temporary permits
-- valid for less than one day."
-- Reading: each listed power may be authorized; any unlisted power is not.
def powerMayBeAuthorized (c : Case) : Nat :=
  if transferAuthorized c == 1 && !(c.power == Power.other) then 1 else 0

#guard transferAuthorized ({ allPartiesLocalAuthorities := true, inWriting := true, approvedByLegislativeBodies := true, highwayUnderTheirJurisdictions := true, nearReserveOrSensitiveArea := true } : Case) == 1
#guard transferAuthorized ({ inWriting := true, approvedByLegislativeBodies := true, highwayUnderTheirJurisdictions := true, nearReserveOrSensitiveArea := true } : Case) == 0
#guard transferAuthorized ({ allPartiesLocalAuthorities := true, approvedByLegislativeBodies := true, highwayUnderTheirJurisdictions := true, nearReserveOrSensitiveArea := true } : Case) == 0
#guard transferAuthorized ({ allPartiesLocalAuthorities := true, inWriting := true, highwayUnderTheirJurisdictions := true, nearReserveOrSensitiveArea := true } : Case) == 0
#guard transferAuthorized ({ allPartiesLocalAuthorities := true, inWriting := true, approvedByLegislativeBodies := true, nearReserveOrSensitiveArea := true } : Case) == 0
#guard transferAuthorized ({ allPartiesLocalAuthorities := true, inWriting := true, approvedByLegislativeBodies := true, highwayUnderTheirJurisdictions := true } : Case) == 0
#guard powerMayBeAuthorized ({ allPartiesLocalAuthorities := true, inWriting := true, approvedByLegislativeBodies := true, highwayUnderTheirJurisdictions := true, nearReserveOrSensitiveArea := true, power := Power.barricades } : Case) == 1
#guard powerMayBeAuthorized ({ allPartiesLocalAuthorities := true, inWriting := true, approvedByLegislativeBodies := true, highwayUnderTheirJurisdictions := true, nearReserveOrSensitiveArea := true, power := Power.shortEventPermits } : Case) == 1
#guard powerMayBeAuthorized ({ allPartiesLocalAuthorities := true, inWriting := true, approvedByLegislativeBodies := true, highwayUnderTheirJurisdictions := true, nearReserveOrSensitiveArea := true, power := Power.other } : Case) == 0
#guard powerMayBeAuthorized ({ power := Power.limitAccess } : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met: transfer valid (P01): written, approved agreement among local authorities for a highway in their jurisdictions near a reserve or sensitive area
#guard (transferAuthorized {allPartiesLocalAuthorities := true, inWriting := true, approvedByLegislativeBodies := true, highwayUnderTheirJurisdictions := true, nearReserveOrSensitiveArea := true} == 1)

-- not all local authorities (P01): only local authorities may transfer among themselves
#guard (transferAuthorized {allPartiesLocalAuthorities := false, inWriting := true, approvedByLegislativeBodies := true, highwayUnderTheirJurisdictions := true, nearReserveOrSensitiveArea := true} == 0)

-- oral agreement (P01): must be a written agreement
#guard (transferAuthorized {allPartiesLocalAuthorities := true, inWriting := false, approvedByLegislativeBodies := true, highwayUnderTheirJurisdictions := true, nearReserveOrSensitiveArea := true} == 0)

-- not approved by legislative bodies (P01): agreement must be approved by their legislative bodies
#guard (transferAuthorized {allPartiesLocalAuthorities := true, inWriting := true, approvedByLegislativeBodies := false, highwayUnderTheirJurisdictions := true, nearReserveOrSensitiveArea := true} == 0)

-- highway outside their jurisdictions (P01): highway must be under their respective jurisdictions
#guard (transferAuthorized {allPartiesLocalAuthorities := true, inWriting := true, approvedByLegislativeBodies := true, highwayUnderTheirJurisdictions := false, nearReserveOrSensitiveArea := true} == 0)

-- highway not near reserve or sensitive area (P01 P08): highway must be in or adjacent to an ecological reserve or environmentally sensitive area
#guard (transferAuthorized {allPartiesLocalAuthorities := true, inWriting := true, approvedByLegislativeBodies := true, highwayUnderTheirJurisdictions := true, nearReserveOrSensitiveArea := false} == 0)

-- nothing true (P01): no condition met
#guard (transferAuthorized {} == 0)

-- limit access power under valid transfer (P01 P02 P03): listed power (1)
#guard (powerMayBeAuthorized {allPartiesLocalAuthorities := true, inWriting := true, approvedByLegislativeBodies := true, highwayUnderTheirJurisdictions := true, nearReserveOrSensitiveArea := true, power := Power.limitAccess} == 1)

-- prohibit access power under valid transfer (P01 P02 P04): listed power (2)
#guard (powerMayBeAuthorized {allPartiesLocalAuthorities := true, inWriting := true, approvedByLegislativeBodies := true, highwayUnderTheirJurisdictions := true, nearReserveOrSensitiveArea := true, power := Power.prohibitAccess} == 1)

-- barricades power under valid transfer (P01 P02 P05): listed power (3)
#guard (powerMayBeAuthorized {allPartiesLocalAuthorities := true, inWriting := true, approvedByLegislativeBodies := true, highwayUnderTheirJurisdictions := true, nearReserveOrSensitiveArea := true, power := Power.barricades} == 1)

-- access program power under valid transfer (P01 P02 P06): listed power (4)
#guard (powerMayBeAuthorized {allPartiesLocalAuthorities := true, inWriting := true, approvedByLegislativeBodies := true, highwayUnderTheirJurisdictions := true, nearReserveOrSensitiveArea := true, power := Power.accessProgram} == 1)

-- short event permits under valid transfer (P01 P02 P07): listed power (5)
#guard (powerMayBeAuthorized {allPartiesLocalAuthorities := true, inWriting := true, approvedByLegislativeBodies := true, highwayUnderTheirJurisdictions := true, nearReserveOrSensitiveArea := true, power := Power.shortEventPermits} == 1)

-- unlisted power under valid transfer (P02): only the listed powers may be authorized
#guard (powerMayBeAuthorized {allPartiesLocalAuthorities := true, inWriting := true, approvedByLegislativeBodies := true, highwayUnderTheirJurisdictions := true, nearReserveOrSensitiveArea := true, power := Power.other} == 0)

-- listed power but oral agreement (P01 P02 P03): power comes only from an agreement entered into under subdivision (a)
#guard (powerMayBeAuthorized {allPartiesLocalAuthorities := true, inWriting := false, approvedByLegislativeBodies := true, highwayUnderTheirJurisdictions := true, nearReserveOrSensitiveArea := true, power := Power.limitAccess} == 0)

-- listed power but not near reserve (P01 P02 P05): no valid subdivision (a) agreement
#guard (powerMayBeAuthorized {allPartiesLocalAuthorities := true, inWriting := true, approvedByLegislativeBodies := true, highwayUnderTheirJurisdictions := true, nearReserveOrSensitiveArea := false, power := Power.barricades} == 0)

-- listed power but not approved (P01 P02 P07): no valid subdivision (a) agreement
#guard (powerMayBeAuthorized {allPartiesLocalAuthorities := true, inWriting := true, approvedByLegislativeBodies := false, highwayUnderTheirJurisdictions := true, nearReserveOrSensitiveArea := true, power := Power.shortEventPermits} == 0)

-- listed power, non-local party (P01 P02 P04): no valid subdivision (a) agreement
#guard (powerMayBeAuthorized {allPartiesLocalAuthorities := false, inWriting := true, approvedByLegislativeBodies := true, highwayUnderTheirJurisdictions := true, nearReserveOrSensitiveArea := true, power := Power.prohibitAccess} == 0)

-- listed power, highway outside jurisdiction (P01 P02 P06): no valid subdivision (a) agreement
#guard (powerMayBeAuthorized {allPartiesLocalAuthorities := true, inWriting := true, approvedByLegislativeBodies := true, highwayUnderTheirJurisdictions := false, nearReserveOrSensitiveArea := true, power := Power.accessProgram} == 0)

end CaliforniaLaw.VEH.S21117
