/-!
# Vehicle Code § 21712

Status: **passed**

## The law

Stats. 2006, Ch. 900, Sec. 2 (AB 1850, 2005-06 session). In force from 2007-01-01.

**P01** (a) A person driving a motor vehicle shall not knowingly permit a person to ride on a vehicle or upon a portion of a vehicle that is not designed or intended for the use of passengers.

**P02** (b) A person shall not ride on a vehicle or upon a portion of a vehicle that is not designed or intended for the use of passengers.

**P03** (c) A person driving a motor vehicle shall not knowingly permit a person to ride in the trunk of that motor vehicle.

**P04** (d) A person shall not ride in the trunk of a motor vehicle.

**P05** (e) A person violating subdivision (c) or (d) shall be punished as follows:

**P06** (1) By a fine of one hundred dollars ($100).

**P07** (2) For a second violation occurring within one year of a prior violation that resulted in a conviction, a fine of two hundred dollars ($200).

**P08** (3) For a third or a subsequent violation occurring within one year of two or more prior violations that resulted in convictions, a fine of two hundred fifty dollars ($250).

**P09** (f) Subdivisions (a) and (b) do not apply to an employee engaged in the necessary discharge of his or her duty or in the case of persons riding completely within or upon vehicle bodies in the space intended for a load on the vehicle.

**P10** (g) A person shall not drive a motor vehicle that is towing a trailer coach, camp trailer, or trailer carrying a vessel, containing a passenger, except when a trailer carrying or designed to carry a vessel is engaged in the launching or recovery of the vessel.

**P11** (h) A person shall not knowingly drive a motor vehicle that is towing a person riding upon a motorcycle, motorized bicycle, bicycle, coaster, roller skates, sled, skis, or toy vehicle.

**P12** (i) Subdivision (g) does not apply to a trailer coach that is towed with a fifth-wheel device if the trailer coach is equipped with safety glazing materials wherever glazing materials are used in windows or doors, with an audible or visual signaling device that a passenger inside the trailer coach can use to gain the attention of the motor vehicle driver, and with at least one unobstructed exit capable of being opened from both the interior and exterior of the trailer coach.
-/

/-!
## Choices made where the text is open

- In (f), is "persons riding completely within or upon vehicle bodies in the space intended for a load" a separate exemption for any person, or limited to employees? I treated it as separate.
- Does the (f) exemption also protect a driver who permits such riding under (a)? I applied it via the rider's facts (employee or load space), so yes.
- Prior-conviction counting for (e)(2) and (e)(3) uses the header field as given (prior violations of (c) or (d) only, within one year, resulting in convictions). Exactly one prior gives $200; two or more give $250.
- A person riding in the trunk who is also flagged as ridingOnNonPassengerPart would violate both (b) and (d); I did not suppress either.
- Whether a trunk counts as "a portion of a vehicle not designed for passengers" is left to the facts supplied.
- Whether the (f) employee exception ("do not apply to an employee") excuses a driver who knowingly permits an employee rider under (a).
-/

/-!
## Points a checker marked as unclear or missing

- the 'second'/'third or subsequent' fines are keyed only on the count of prior convictions within one year (0 -> $100, 1 -> $200, 2+ -> $250), which matches P06-P08.
- the (f) exemptions are applied to both the rider (b) and the permitting driver (a) and not to trunk riding (c)/(d), consistent with P09.
- subdivisions (g), (h) and (i) (towing a trailer coach/camp trailer/vessel trailer with a passenger, the vessel launch/recovery exception, towing a person on a bicycle etc., and the fifth-wheel trailer coach exception with glazing + signaling device + exit) are not modeled at all; no facts or functions exist for them.
-/

namespace CaliforniaLaw.VEH.S21712

/-- Facts about one person's alleged violation of Vehicle Code 21712. -/
structure Case where
  /-- P01, P03: the person is the driver of the motor vehicle (otherwise a rider). -/
  isDriver : Bool := false
  /-- P01, P03: the driver knowingly permitted the rider (driver conduct only). -/
  knowinglyPermitted : Bool := false
  /-- P01, P02: the rider was on a vehicle or a portion of it not designed or intended for passengers. -/
  ridingOnNonPassengerPart : Bool := false
  /-- P03, P04: the rider was in the trunk of a motor vehicle. -/
  ridingInTrunk : Bool := false
  /-- P09: the rider is an employee engaged in the necessary discharge of duty. -/
  employeeInNecessaryDuty : Bool := false
  /-- P09: the rider was completely within or upon the vehicle body in the space intended for a load. -/
  inLoadSpace : Bool := false
  /-- P07, P08: number of prior violations of subdivision (c) or (d) within one year before this violation that resulted in convictions. -/
  priorConvictionsWithinOneYear : Nat := 0
  deriving DecidableEq, Repr

/-
P09: "Subdivisions (a) and (b) do not apply to an employee engaged in the necessary
discharge of his or her duty or in the case of persons riding completely within or upon
vehicle bodies in the space intended for a load on the vehicle."
Reading chosen: two separate exemptions (employee on duty; any person in the load space).
-/
/-- Helper: the (f) exemptions apply to the rider. -/
def exemptUnderF (c : Case) : Bool := c.employeeInNecessaryDuty || c.inLoadSpace

/-
P01: "A person driving a motor vehicle shall not knowingly permit a person to ride on a
vehicle or upon a portion of a vehicle that is not designed or intended for the use of
passengers."
P02: "A person shall not ride on a vehicle or upon a portion of a vehicle that is not
designed or intended for the use of passengers."
-/
/-- True when the person violates subdivision (a) or (b) (driver permitting, or person riding, on a non-passenger part), after the exceptions in (f). Does not cover trunk riding or towing rules (g), (h). -/
def violatesNonPassengerRiding (c : Case) : Bool :=
  c.ridingOnNonPassengerPart && !exemptUnderF c && (!c.isDriver || c.knowinglyPermitted)

/-
P03: "A person driving a motor vehicle shall not knowingly permit a person to ride in the
trunk of that motor vehicle."
P04: "A person shall not ride in the trunk of a motor vehicle."
The (f) exemptions do not apply to (c) and (d).
-/
/-- Helper: a violation of subdivision (c) or (d). -/
def trunkViolation (c : Case) : Bool :=
  c.ridingInTrunk && (!c.isDriver || c.knowinglyPermitted)

/-
P05-P08: "(1) By a fine of one hundred dollars ($100). (2) For a second violation occurring
within one year of a prior violation that resulted in a conviction, a fine of two hundred
dollars ($200). (3) For a third or a subsequent violation occurring within one year of two
or more prior violations that resulted in convictions, a fine of two hundred fifty dollars
($250)."
-/
/-- Fine in cents for a violation of subdivision (c) or (d) (trunk riding or permitting it), per (e): 10000, 20000 or 25000. Returns 0 if there is no trunk violation. Does not cover other penalties. -/
def trunkFineCents (c : Case) : Nat :=
  if trunkViolation c then
    (if c.priorConvictionsWithinOneYear = 0 then 10000
     else if c.priorConvictionsWithinOneYear = 1 then 20000
     else 25000)
  else 0

-- Tests
#guard violatesNonPassengerRiding { ridingOnNonPassengerPart := true } = true
#guard violatesNonPassengerRiding {} = false
#guard violatesNonPassengerRiding { ridingOnNonPassengerPart := true, employeeInNecessaryDuty := true } = false
#guard violatesNonPassengerRiding { ridingOnNonPassengerPart := true, inLoadSpace := true } = false
#guard violatesNonPassengerRiding { isDriver := true, ridingOnNonPassengerPart := true } = false
#guard violatesNonPassengerRiding { isDriver := true, knowinglyPermitted := true, ridingOnNonPassengerPart := true } = true
#guard violatesNonPassengerRiding { isDriver := true, knowinglyPermitted := true, ridingOnNonPassengerPart := true, inLoadSpace := true } = false
#guard trunkFineCents {} = 0
#guard trunkFineCents { ridingInTrunk := true } = 10000
#guard trunkFineCents { ridingInTrunk := true, priorConvictionsWithinOneYear := 1 } = 20000
#guard trunkFineCents { ridingInTrunk := true, priorConvictionsWithinOneYear := 2 } = 25000
#guard trunkFineCents { ridingInTrunk := true, priorConvictionsWithinOneYear := 5 } = 25000
#guard trunkFineCents { isDriver := true, ridingInTrunk := true } = 0
#guard trunkFineCents { isDriver := true, knowinglyPermitted := true, ridingInTrunk := true } = 10000
#guard trunkFineCents { ridingInTrunk := true, inLoadSpace := true } = 10000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- rider on non-passenger part (P02): (b) bars riding on a non-passenger part
#guard (violatesNonPassengerRiding {ridingOnNonPassengerPart := true} == true)

-- rider employee in necessary duty (P02 P09): (f) employee exception
#guard (violatesNonPassengerRiding {ridingOnNonPassengerPart := true, employeeInNecessaryDuty := true} == false)

-- rider in load space (P02 P09): (f) load space exception
#guard (violatesNonPassengerRiding {ridingOnNonPassengerPart := true, inLoadSpace := true} == false)

-- rider on passenger part (P02): no non-passenger riding
#guard (violatesNonPassengerRiding {} == false)

-- driver knowingly permits (P01): (a)
#guard (violatesNonPassengerRiding {isDriver := true, knowinglyPermitted := true, ridingOnNonPassengerPart := true} == true)

-- driver did not knowingly permit (P01): (a) requires knowingly
#guard (violatesNonPassengerRiding {isDriver := true, knowinglyPermitted := false, ridingOnNonPassengerPart := true} == false)

-- driver permits rider in load space (P01 P09): (f) persons riding in load space, (a) does not apply
#guard (violatesNonPassengerRiding {isDriver := true, knowinglyPermitted := true, ridingOnNonPassengerPart := true, inLoadSpace := true} == false)

-- trunk only is not (a)/(b) (P01 P02): function covers (a)/(b) only
#guard (violatesNonPassengerRiding {ridingInTrunk := true} == false)

-- trunk rider first violation (P04 P06): $100
#guard (trunkFineCents {ridingInTrunk := true} == 10000)

-- trunk rider one prior (P04 P07): second violation $200
#guard (trunkFineCents {ridingInTrunk := true, priorConvictionsWithinOneYear := 1} == 20000)

-- trunk rider two priors (P04 P08): third violation $250
#guard (trunkFineCents {ridingInTrunk := true, priorConvictionsWithinOneYear := 2} == 25000)

-- trunk rider five priors (P04 P08): subsequent violation $250
#guard (trunkFineCents {ridingInTrunk := true, priorConvictionsWithinOneYear := 5} == 25000)

-- no trunk riding (P05): no (c)/(d) violation
#guard (trunkFineCents {ridingOnNonPassengerPart := true} == 0)

-- driver knowingly permits trunk rider (P03 P06): (c) violation, $100
#guard (trunkFineCents {isDriver := true, knowinglyPermitted := true, ridingInTrunk := true} == 10000)

-- driver unknowingly, trunk (P03): (c) requires knowingly
#guard (trunkFineCents {isDriver := true, knowinglyPermitted := false, ridingInTrunk := true} == 0)

-- employee in trunk (P04 P06 P09): (f) exception covers only (a) and (b)
#guard (trunkFineCents {ridingInTrunk := true, employeeInNecessaryDuty := true} == 10000)

-- driver permits trunk, one prior (P03 P07): second violation $200
#guard (trunkFineCents {isDriver := true, knowinglyPermitted := true, ridingInTrunk := true, priorConvictionsWithinOneYear := 1} == 20000)

end CaliforniaLaw.VEH.S21712
