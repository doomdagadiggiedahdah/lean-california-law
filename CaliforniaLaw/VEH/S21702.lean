/-!
# Vehicle Code § 21702

Status: **passed with doubts**

## The law

Stats. 1983, Ch. 1092, Sec. 391. In force from 1984-01-01.

**P01** (a) No person shall drive upon any highway any vehicle designed or used for transporting persons for compensation for more than 10 consecutive hours nor for more than 10 hours spread over a total of 15 consecutive hours.

**P02** Thereafter, such person shall not drive any such vehicle until eight consecutive hours have elapsed.

**P03** Regardless of aggregate driving time, no driver shall drive for more than 10 hours in any 24-hour period unless eight consecutive hours off duty have elapsed.

**P04** (b) No person shall drive upon any highway any vehicle designed or used for transporting merchandise, freight, materials or other property for more than 12 consecutive hours nor for more than 12 hours spread over a total of 15 consecutive hours.

**P05** Thereafter, such person shall not drive any such vehicle until eight consecutive hours have elapsed.

**P06** Regardless of aggregate driving time, no driver shall drive for more than 12 hours in any 24-hour period unless eight consecutive hours off duty have elapsed.

**P07** (c) This section does not apply in any case of casualty or unavoidable accident or an act of God.

**P08** (d) In computing the number of hours under this section, any time spent by a person in driving such a vehicle outside this state shall, upon the vehicle entering this state, be included.

**P09** (e) Any person who violates any provision of this section is guilty of a misdemeanor and is punishable by a fine of not less than one hundred dollars ($100) nor more than one thousand dollars ($1,000) for each offense.

**P10** (f) This section shall not apply to the driver of a vehicle which is subject to the provisions of Section 34500.
-/

/-!
## Doubts

- P03/P06 limit driving in ANY 24-hour period, and P01/P04 limit driving spread over ANY 15 consecutive hours, so the test is the worst rolling window. The fields 'drivingMinutesIn24Hours' ('the 24-hour period') and 'drivingMinutesInFifteenHourSpan' ('a span') do not say which window to use. One careful reader would enter a calendar day or a shift; another would enter the maximum over all rolling windows. For example: A passenger-for-compensation driver drives 6 h from 18:00 to 24:00, takes a 2 h break, then drives 6 h from 02:00 to 08:00, with no 8 h off duty. Counting by calendar day gives 6 h per day, so no violation. Counting the rolling 24 h (and 15 h) window gives 12 h, which breaks the 10 h limit. The section says this is a violation.
-/

/-!
## Choices made where the text is open

- P09: is each limit exceeded a separate "offense" with its own fine, or is one course of driving a single offense? Assumed one offense per limit exceeded, as the header says.
- P01/P04: "more than 10 hours" is read as strictly over 600 minutes (or 720 for property).
- P01/P04: the two limits "more than 10 consecutive hours" and "more than 10 hours spread over 15 consecutive hours" are measured from the facts supplied in the header; how those windows are found is left to the caller.
- P03/P06: the "unless eight consecutive hours off duty have elapsed" is attached only to the 24-hour limit, not to the first two limits.
- P08: out-of-state time is counted whenever supplied in the window, as the header states.
- P02/P05: the eight-hour rest after reaching a limit is not modelled, as the header says.
- Whether exceeding two or three of the limits in the same stretch of driving is one offense or several for the fine ("for each offense").
-/

/-!
## Points a checker marked as unclear or missing

- Each limit exceeded is counted as a separate offense for P09's per-offense fine, so one long consecutive run that also breaks the 15-hour-span and 24-hour limits scores 3 offenses ($300-$3,000). The text does not say how offenses are counted.
- Out-of-state minutes are counted even if inStateMinutes is 0. P08 includes them 'upon the vehicle entering this state', and the field doc assumes entry happened. That is a fair reading.
- P03's 'unless eight consecutive hours off duty have elapsed' is attached only to the 24-hour limit, not to P01's consecutive/15-hour limits. That matches the sentence structure.
- P02/P05 (after reaching the limit, no driving until 8 consecutive hours have elapsed) is not modeled. The Case has no field for driving after the limit before an 8-hour rest, so a driver who resumes after a 7-hour break (and stays under the 10/12-hour window counts) has violated P02 but gets limitsExceeded = 0.
- A vehicle that is both designed/used for passengers for compensation and for property cannot be expressed, because VehicleKind is a single choice. Whether the 10-hour or the 12-hour limit applies changes the answer.
-/

namespace CaliforniaLaw.VEH.S21702

/-- Kind of vehicle being driven (P01, P04). -/
inductive VehicleKind where
  /-- Designed or used for transporting persons for compensation (P01). -/
  | passengerForCompensation
  /-- Designed or used for transporting merchandise, freight, materials or other property (P04). -/
  | property
  /-- Any other vehicle; the limits do not apply. -/
  | other
  deriving DecidableEq, Repr

/-- Driving time in a window, split by where it happened (P08). -/
structure DrivingTime where
  /-- Minutes driven in California. -/
  inStateMinutes : Nat := 0
  /-- Minutes driven outside California in the same window before the vehicle entered California; counted once the vehicle enters the state (P08). -/
  outOfStateMinutes : Nat := 0
  deriving DecidableEq, Repr

/-- One driver's recent driving. -/
structure Case where
  /-- Kind of vehicle (P01, P04). -/
  vehicle : VehicleKind := VehicleKind.other
  /-- P07: the driving happened in a case of casualty, unavoidable accident or act of God. -/
  casualtyOrActOfGod : Bool := false
  /-- P10: the vehicle is subject to Vehicle Code Section 34500. -/
  subjectToSection34500 : Bool := false
  /-- P01/P04: driving time in the current run of consecutive hours of driving, with no break. -/
  consecutiveDriving : DrivingTime := {}
  /-- P01/P04: total driving time within the current span of 15 consecutive hours. -/
  drivingInFifteenHourSpan : DrivingTime := {}
  /-- P03/P06: total driving time in the current 24-hour period. -/
  drivingInTwentyFourHours : DrivingTime := {}
  /-- P03/P06: eight consecutive hours off duty have elapsed. -/
  eightHoursOffDutyElapsed : Bool := false
  deriving DecidableEq, Repr

/-- Number of the three limits exceeded (0 to 3): consecutive driving over 10 hours (passenger) or 12 (property); driving over that many hours within a 15-hour span; driving over that many hours in 24 hours without eight consecutive hours off duty. Out-of-state time included (P08). 0 if exempt (P07, P10) or other vehicle. Does not cover the eight-hour rest.  -/
/- "No person shall drive ... any vehicle designed or used for transporting persons for compensation for more than 10 consecutive hours nor for more than 10 hours spread over a total of 15 consecutive hours."
   "Regardless of aggregate driving time, no driver shall drive for more than 10 hours in any 24-hour period unless eight consecutive hours off duty have elapsed." (the "unless" attaches only to the 24-hour limit)
   Property vehicles: the same with 12 hours.
   "This section does not apply in any case of casualty or unavoidable accident or an act of God."
   "any time spent ... outside this state shall, upon the vehicle entering this state, be included."
   "This section shall not apply to the driver of a vehicle which is subject to the provisions of Section 34500."
   "More than" is read as strictly over the limit (600 or 720 minutes). -/
def limitsExceeded (c : Case) : Nat :=
  let limitMin : Nat :=
    match c.vehicle with
    | VehicleKind.passengerForCompensation => 600
    | VehicleKind.property => 720
    | VehicleKind.other => 0
  let total := fun (d : DrivingTime) => d.inStateMinutes + d.outOfStateMinutes
  if c.vehicle = VehicleKind.other || c.casualtyOrActOfGod || c.subjectToSection34500 then 0
  else
    (if total c.consecutiveDriving > limitMin then 1 else 0)
    + (if total c.drivingInFifteenHourSpan > limitMin then 1 else 0)
    + (if total c.drivingInTwentyFourHours > limitMin && !c.eightHoursOffDutyElapsed then 1 else 0)

/-- Minimum fine in cents for the offense(s) (P09): 10000 per limit exceeded, 0 if none. Does not cover imprisonment. -/
/- "punishable by a fine of not less than one hundred dollars ($100) ... for each offense." Each limit exceeded is read as one offense. -/
def minFineCents (c : Case) : Nat :=
  10000 * limitsExceeded c

/-- Maximum fine in cents (P09): 100000 per limit exceeded, 0 if none. -/
/- "nor more than one thousand dollars ($1,000) for each offense." -/
def maxFineCents (c : Case) : Nat :=
  100000 * limitsExceeded c

#guard limitsExceeded { vehicle := VehicleKind.other, consecutiveDriving := { inStateMinutes := 2000 } } = 0
#guard limitsExceeded { vehicle := VehicleKind.passengerForCompensation, consecutiveDriving := { inStateMinutes := 600 } } = 0
#guard limitsExceeded { vehicle := VehicleKind.passengerForCompensation, consecutiveDriving := { inStateMinutes := 601 } } = 1
#guard limitsExceeded { vehicle := VehicleKind.property, consecutiveDriving := { inStateMinutes := 720 } } = 0
#guard limitsExceeded { vehicle := VehicleKind.property, consecutiveDriving := { inStateMinutes := 721 } } = 1
#guard limitsExceeded { vehicle := VehicleKind.passengerForCompensation, consecutiveDriving := { inStateMinutes := 300, outOfStateMinutes := 301 } } = 1
#guard limitsExceeded { vehicle := VehicleKind.passengerForCompensation, drivingInFifteenHourSpan := { inStateMinutes := 601 } } = 1
#guard limitsExceeded { vehicle := VehicleKind.passengerForCompensation, drivingInTwentyFourHours := { inStateMinutes := 601 } } = 1
#guard limitsExceeded { vehicle := VehicleKind.passengerForCompensation, drivingInTwentyFourHours := { inStateMinutes := 601 }, eightHoursOffDutyElapsed := true } = 0
#guard limitsExceeded { vehicle := VehicleKind.property, consecutiveDriving := { inStateMinutes := 800 }, drivingInFifteenHourSpan := { inStateMinutes := 800 }, drivingInTwentyFourHours := { inStateMinutes := 800 } } = 3
#guard limitsExceeded { vehicle := VehicleKind.property, casualtyOrActOfGod := true, consecutiveDriving := { inStateMinutes := 800 } } = 0
#guard limitsExceeded { vehicle := VehicleKind.property, subjectToSection34500 := true, consecutiveDriving := { inStateMinutes := 800 } } = 0
#guard minFineCents { vehicle := VehicleKind.property, consecutiveDriving := { inStateMinutes := 800 }, drivingInFifteenHourSpan := { inStateMinutes := 800 } } = 20000
#guard maxFineCents { vehicle := VehicleKind.property, consecutiveDriving := { inStateMinutes := 800 } } = 100000
#guard maxFineCents {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- passenger exactly 10 hours everywhere (P01 P03): not more than 10 hours
#guard (limitsExceeded {vehicle := VehicleKind.passengerForCompensation, consecutiveDriving := {inStateMinutes := 600}, drivingInFifteenHourSpan := {inStateMinutes := 600}, drivingInTwentyFourHours := {inStateMinutes := 600}} == 0)

-- passenger 10h01 everywhere, no rest (P01 P03): all three limits exceeded
#guard (limitsExceeded {vehicle := VehicleKind.passengerForCompensation, consecutiveDriving := {inStateMinutes := 601}, drivingInFifteenHourSpan := {inStateMinutes := 601}, drivingInTwentyFourHours := {inStateMinutes := 601}} == 3)

-- passenger 10h01 everywhere, eight hours off (P01 P03): 24-hour limit lifted by eight hours off
#guard (limitsExceeded {vehicle := VehicleKind.passengerForCompensation, consecutiveDriving := {inStateMinutes := 601}, drivingInFifteenHourSpan := {inStateMinutes := 601}, drivingInTwentyFourHours := {inStateMinutes := 601}, eightHoursOffDutyElapsed := true} == 2)

-- passenger, 15-hour span only (P01): over 10 hours within 15
#guard (limitsExceeded {vehicle := VehicleKind.passengerForCompensation, consecutiveDriving := {inStateMinutes := 300}, drivingInFifteenHourSpan := {inStateMinutes := 601}, drivingInTwentyFourHours := {inStateMinutes := 601}, eightHoursOffDutyElapsed := true} == 1)

-- passenger, 24-hour only (P03): over 10 in 24 hours without rest
#guard (limitsExceeded {vehicle := VehicleKind.passengerForCompensation, consecutiveDriving := {inStateMinutes := 300}, drivingInFifteenHourSpan := {inStateMinutes := 600}, drivingInTwentyFourHours := {inStateMinutes := 601}} == 1)

-- property exactly 12 hours (P04 P06): not more than 12
#guard (limitsExceeded {vehicle := VehicleKind.property, consecutiveDriving := {inStateMinutes := 720}, drivingInFifteenHourSpan := {inStateMinutes := 720}, drivingInTwentyFourHours := {inStateMinutes := 720}} == 0)

-- property 12h01, no rest (P04 P06): all three over 12
#guard (limitsExceeded {vehicle := VehicleKind.property, consecutiveDriving := {inStateMinutes := 721}, drivingInFifteenHourSpan := {inStateMinutes := 721}, drivingInTwentyFourHours := {inStateMinutes := 721}} == 3)

-- property 10h50 (P04): property limit is 12 not 10
#guard (limitsExceeded {vehicle := VehicleKind.property, consecutiveDriving := {inStateMinutes := 650}, drivingInFifteenHourSpan := {inStateMinutes := 650}, drivingInTwentyFourHours := {inStateMinutes := 650}} == 0)

-- property 15-hour span only (P04): over 12 in 15-hour span
#guard (limitsExceeded {vehicle := VehicleKind.property, consecutiveDriving := {inStateMinutes := 600}, drivingInFifteenHourSpan := {inStateMinutes := 721}, drivingInTwentyFourHours := {inStateMinutes := 721}, eightHoursOffDutyElapsed := true} == 1)

-- passenger with out-of-state time (P01 P08): 601 minutes including out-of-state
#guard (limitsExceeded {vehicle := VehicleKind.passengerForCompensation, consecutiveDriving := {inStateMinutes := 300, outOfStateMinutes := 301}, drivingInFifteenHourSpan := {inStateMinutes := 300, outOfStateMinutes := 301}, drivingInTwentyFourHours := {inStateMinutes := 300, outOfStateMinutes := 301}, eightHoursOffDutyElapsed := true} == 2)

-- act of God (P07): section does not apply
#guard (limitsExceeded {vehicle := VehicleKind.passengerForCompensation, casualtyOrActOfGod := true, consecutiveDriving := {inStateMinutes := 601}, drivingInFifteenHourSpan := {inStateMinutes := 601}, drivingInTwentyFourHours := {inStateMinutes := 601}} == 0)

-- subject to 34500 (P10): section does not apply
#guard (limitsExceeded {vehicle := VehicleKind.property, subjectToSection34500 := true, consecutiveDriving := {inStateMinutes := 800}, drivingInFifteenHourSpan := {inStateMinutes := 800}, drivingInTwentyFourHours := {inStateMinutes := 800}} == 0)

-- other vehicle (P01 P04): limits only for passenger or property vehicles
#guard (limitsExceeded {vehicle := VehicleKind.other, consecutiveDriving := {inStateMinutes := 900}, drivingInFifteenHourSpan := {inStateMinutes := 900}, drivingInTwentyFourHours := {inStateMinutes := 900}} == 0)

-- min fine one offense (P09): not less than $100
#guard (minFineCents {vehicle := VehicleKind.passengerForCompensation, consecutiveDriving := {inStateMinutes := 300}, drivingInFifteenHourSpan := {inStateMinutes := 601}, drivingInTwentyFourHours := {inStateMinutes := 601}, eightHoursOffDutyElapsed := true} == 10000)

-- max fine one offense (P09): not more than $1,000
#guard (maxFineCents {vehicle := VehicleKind.passengerForCompensation, consecutiveDriving := {inStateMinutes := 300}, drivingInFifteenHourSpan := {inStateMinutes := 601}, drivingInTwentyFourHours := {inStateMinutes := 601}, eightHoursOffDutyElapsed := true} == 100000)

-- min fine none (P09): no violation
#guard (minFineCents {vehicle := VehicleKind.passengerForCompensation, consecutiveDriving := {inStateMinutes := 600}, drivingInFifteenHourSpan := {inStateMinutes := 600}, drivingInTwentyFourHours := {inStateMinutes := 600}} == 0)

-- max fine exempt (P07 P09): section does not apply
#guard (maxFineCents {vehicle := VehicleKind.passengerForCompensation, casualtyOrActOfGod := true, consecutiveDriving := {inStateMinutes := 601}, drivingInFifteenHourSpan := {inStateMinutes := 601}, drivingInTwentyFourHours := {inStateMinutes := 601}} == 0)

end CaliforniaLaw.VEH.S21702
