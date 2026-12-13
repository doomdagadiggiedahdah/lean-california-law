/-!
# Vehicle Code § 23123

Status: **passed**

## The law

Stats. 2007, Ch. 214, Sec. 3 (SB 33, 2007-08 session). In force from 2011-07-01.

**P01** (a) A person shall not drive a motor vehicle while using a wireless telephone unless that telephone is specifically designed and configured to allow hands-free listening and talking, and is used in that manner while driving.

**P02** (b) A violation of this section is an infraction punishable by a base fine of twenty dollars ($20) for a first offense and fifty dollars ($50) for each subsequent offense.

**P03** (c) This section does not apply to a person using a wireless telephone for emergency purposes, including, but not limited to, an emergency call to a law enforcement agency, health care provider, fire department, or other emergency services agency or entity.

**P04** (d) This section does not apply to an emergency services professional using a wireless telephone while operating an authorized emergency vehicle, as defined in Section 165, in the course and scope of his or her duties.

**P05** (e) This section does not apply to a person driving a schoolbus or transit vehicle that is subject to Section 23125.

**P06** (f) This section does not apply to a person while driving a motor vehicle on private property.

**P07** (g) This section shall become operative on July 1, 2011.
-/

/-!
## Choices made where the text is open

- P02 "first offense" / "each subsequent offense": the header gives priorOffenses; I treat any count above 0 as subsequent. The text does not say whether older prior offenses stop counting.
- P05 exempts a driver of a schoolbus or transit vehicle "that is subject to Section 23125"; whether the vehicle is subject to it is taken from the header flag.
- P04 "in the course and scope of his or her duties" and "emergency services professional" are taken from the header flag as one yes/no.
- P01 the hands-free exception is read as requiring both that the phone is designed/configured for hands-free AND is used that way.
-/

namespace CaliforniaLaw.VEH.S23123

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2011
  /-- Month, 1-12. -/
  month : Nat := 7
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a person's use of a wireless phone while driving. -/
structure Case where
  /-- The date of the driving (P07: operative July 1, 2011). -/
  date : Date := {}
  /-- P01: the person was driving a motor vehicle. -/
  driving : Bool := true
  /-- P01: the person was using a wireless telephone while driving. -/
  usingWirelessPhone : Bool := false
  /-- P01: the phone is specifically designed and configured for hands-free listening and talking. -/
  phoneHandsFreeCapable : Bool := false
  /-- P01: the phone was used in hands-free manner while driving. -/
  usedHandsFree : Bool := false
  /-- P03: the use was for emergency purposes (e.g. a call to law enforcement, health care provider, fire department or other emergency agency). -/
  emergencyPurpose : Bool := false
  /-- P04: the person is an emergency services professional operating an authorized emergency vehicle (Section 165) in the course and scope of duties. -/
  emergencyProfessionalInAuthorizedVehicle : Bool := false
  /-- P05: the person was driving a schoolbus or transit vehicle subject to Section 23125. -/
  schoolbusOrTransitSubjectTo23125 : Bool := false
  /-- P06: the person was driving on private property. -/
  onPrivateProperty : Bool := false
  /-- P02: number of prior offenses of this section by the person (0 means this is a first offense). -/
  priorOffenses : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: the date is on or after July 1, 2011 (the operative date). -/
-- (g) "This section shall become operative on July 1, 2011."
def operative (d : Date) : Bool :=
  decide (2011 < d.year)
    || (decide (d.year = 2011)
        && (decide (7 < d.month) || (decide (d.month = 7) && decide (1 ≤ d.day))))

/-- True if the driving is a violation of this section (P01, P03-P07). -/
-- (a) "A person shall not drive a motor vehicle while using a wireless telephone unless that telephone is
-- specifically designed and configured to allow hands-free listening and talking, and is used in that
-- manner while driving."  The exception needs BOTH capable AND used hands-free.
-- (c)-(f): "This section does not apply to" emergency purposes; an emergency services professional in an
-- authorized emergency vehicle; a schoolbus or transit vehicle driver subject to Section 23125; driving on
-- private property. Each is a separate exemption.
-- (g): operative July 1, 2011; earlier dates are not violations.
def isViolation (c : Case) : Bool :=
  operative c.date
    && c.driving
    && c.usingWirelessPhone
    && !(c.phoneHandsFreeCapable && c.usedHandsFree)
    && !c.emergencyPurpose
    && !c.emergencyProfessionalInAuthorizedVehicle
    && !c.schoolbusOrTransitSubjectTo23125
    && !c.onPrivateProperty

/-- The base fine in cents (P02): 2000 for a first offense, 5000 for a subsequent one; 0 if there is no violation. Does NOT include penalty assessments, fees or surcharges. -/
-- "(b) A violation of this section is an infraction punishable by a base fine of twenty dollars ($20) for
-- a first offense and fifty dollars ($50) for each subsequent offense."
def baseFineCents (c : Case) : Nat :=
  if isViolation c then (if c.priorOffenses = 0 then 2000 else 5000) else 0

#guard isViolation { usingWirelessPhone := true } == true
#guard isViolation { date := { year := 2011, month := 6, day := 30 }, usingWirelessPhone := true } == false
#guard isViolation { date := { year := 2011, month := 7, day := 2 }, usingWirelessPhone := true } == true
#guard isViolation { date := { year := 2012, month := 1, day := 1 }, usingWirelessPhone := true } == true
#guard isViolation { date := { year := 2010, month := 12, day := 31 }, usingWirelessPhone := true } == false
#guard isViolation {} == false
#guard isViolation { usingWirelessPhone := true, phoneHandsFreeCapable := true, usedHandsFree := true } == false
#guard isViolation { usingWirelessPhone := true, phoneHandsFreeCapable := true } == true
#guard isViolation { usingWirelessPhone := true, usedHandsFree := true } == true
#guard isViolation { usingWirelessPhone := true, emergencyPurpose := true } == false
#guard isViolation { usingWirelessPhone := true, emergencyProfessionalInAuthorizedVehicle := true } == false
#guard isViolation { usingWirelessPhone := true, schoolbusOrTransitSubjectTo23125 := true } == false
#guard isViolation { usingWirelessPhone := true, onPrivateProperty := true } == false
#guard isViolation { usingWirelessPhone := true, driving := false } == false
#guard baseFineCents { usingWirelessPhone := true } == 2000
#guard baseFineCents { usingWirelessPhone := true, priorOffenses := 1 } == 5000
#guard baseFineCents { usingWirelessPhone := true, priorOffenses := 5 } == 5000
#guard baseFineCents { priorOffenses := 1 } == 0
#guard baseFineCents { date := { year := 2011, month := 6, day := 30 }, usingWirelessPhone := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- handheld use on operative date (P01 P07): operative July 1, 2011; not hands-free
#guard (isViolation {usingWirelessPhone := true} == true)

-- not using phone (P01): no phone use
#guard (isViolation {} == false)

-- hands-free phone used hands-free (P01): designed and used hands-free
#guard (isViolation {usingWirelessPhone := true, phoneHandsFreeCapable := true, usedHandsFree := true} == false)

-- capable phone not used hands-free (P01): must also be used in that manner
#guard (isViolation {usingWirelessPhone := true, phoneHandsFreeCapable := true, usedHandsFree := false} == true)

-- used hands-free but phone not designed for it (P01): must be designed and configured for hands-free
#guard (isViolation {usingWirelessPhone := true, phoneHandsFreeCapable := false, usedHandsFree := true} == true)

-- emergency purpose (P03): emergency exemption
#guard (isViolation {usingWirelessPhone := true, emergencyPurpose := true} == false)

-- emergency professional in emergency vehicle (P04): exempt
#guard (isViolation {usingWirelessPhone := true, emergencyProfessionalInAuthorizedVehicle := true} == false)

-- schoolbus subject to 23125 (P05): exempt
#guard (isViolation {usingWirelessPhone := true, schoolbusOrTransitSubjectTo23125 := true} == false)

-- private property (P06): exempt
#guard (isViolation {usingWirelessPhone := true, onPrivateProperty := true} == false)

-- day before operative (P07): not yet operative
#guard (isViolation {usingWirelessPhone := true, date := {year := 2011, month := 6, day := 30}} == false)

-- day after operative (P07): operative
#guard (isViolation {usingWirelessPhone := true, date := {year := 2011, month := 7, day := 2}} == true)

-- prior year (P07): not yet operative
#guard (isViolation {usingWirelessPhone := true, date := {year := 2010, month := 12, day := 31}} == false)

-- later year early month (P07): operative
#guard (isViolation {usingWirelessPhone := true, date := {year := 2012, month := 1, day := 1}} == true)

-- not driving (P01): must be driving
#guard (isViolation {driving := false, usingWirelessPhone := true} == false)

-- first offense fine (P02): $20 first offense
#guard (baseFineCents {usingWirelessPhone := true} == 2000)

-- second offense fine (P02): $50 subsequent
#guard (baseFineCents {usingWirelessPhone := true, priorOffenses := 1} == 5000)

-- fourth offense fine (P02): $50 each subsequent
#guard (baseFineCents {usingWirelessPhone := true, priorOffenses := 3} == 5000)

-- no violation, priors (P02): no violation
#guard (baseFineCents {priorOffenses := 2} == 0)

-- emergency, fine zero (P02 P03): exempt
#guard (baseFineCents {usingWirelessPhone := true, emergencyPurpose := true} == 0)

-- before operative, fine zero (P02 P07): not operative
#guard (baseFineCents {usingWirelessPhone := true, date := {year := 2011, month := 6, day := 30}} == 0)

-- hands-free, fine zero (P01 P02): no violation
#guard (baseFineCents {usingWirelessPhone := true, phoneHandsFreeCapable := true, usedHandsFree := true, priorOffenses := 1} == 0)

-- private property subsequent, fine zero (P02 P06): exempt
#guard (baseFineCents {usingWirelessPhone := true, onPrivateProperty := true, priorOffenses := 1} == 0)

end CaliforniaLaw.VEH.S23123
