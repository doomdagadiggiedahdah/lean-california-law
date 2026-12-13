/-!
# Vehicle Code § 22426

Status: **passed**

## The law

Stats. 2023, Ch. 808, Sec. 4 (AB 645, 2023-24 session). In force from 2024-01-01.

**P01** (a) Notwithstanding any other law, a violation of any speed law pursuant to this chapter that is recorded by a speed safety system authorized pursuant to Section 22425 shall be subject only to a civil penalty, as provided in subdivision (c), and shall not result in the department suspending or revoking the privilege of a violator to drive a motor vehicle or in a violation point being assessed against the violator.

**P02** (b) The speed safety system shall capture images of the
rear license plate of vehicles that are traveling 11 miles per hour or more over the posted speed limit and notices of violation shall only be issued to registered owners of those vehicles based on that evidence.

**P03** (c) A civil penalty shall be assessed as follows:

**P04** (1) Fifty dollars ($50) for driving at a speed of 11 to 15 miles per hour over the posted speed limit.

**P05** (2) One hundred dollars ($100) for
driving at a speed of 16 to 25 miles per hour over the posted speed limit.

**P06** (3) Two hundred dollars ($200) for driving at a speed of 26 miles per hour or more over the posted speed limit, unless paragraph (4) applies.

**P07** (4) Five hundred dollars ($500) for driving at a speed of 100 miles per hour or
more.

**P08** (d) A civil penalty shall not be assessed against an authorized emergency vehicle.

**P09** (e) The notice of violation shall be in writing and issued to the registered owner of the vehicle within 15 calendar days of the date of the violation.

**P10** The notice of violation shall include all of the following information:

**P11** (1) The violation, including reference to the speed law that was violated, the speed of the vehicle, the speed limit for the road on which the violation occurred, and verification of the most recent
calibration of the system in accordance with paragraph (3) of subdivision (d) of Section 22425.

**P12** (2) The date, approximate time, and location where the violation occurred.

**P13** (3) The vehicle license number and the name and address of the registered owner of the vehicle.

**P14** (4) A statement that payment is required to be made no later than 30 calendar days from the date of mailing of the notice of violation, or that the violation may be contested pursuant to Section 22427.

**P15** (5) The amount of the civil penalty due for that violation and the procedures for the payment of the civil penalty or for contesting the notice of violation.

**P16** (6) An affidavit of nonliability, and information of what constitutes nonliability, information as to the effect of executing the affidavit, and instructions for returning the affidavit to the processor.

**P17** If the affidavit of nonliability is returned to the processing agency within 30 calendar days of the mailing of the notice of violation, together with proof of a written lease or rental agreement between a bona fide rental
company, as defined in Section 1939.01 of the Civil Code, or a personal vehicle sharing program, as defined in Section 11580.24 of the Insurance Code, and its customer that identifies the renter or lessee, the processing agency shall serve or mail a notice of violation to the renter or lessee identified in the affidavit of nonliability.

**P18** If the affidavit of nonliability is returned to the processing agency within 30 calendar days of the mailing of the notice of violation, together with proof of a copy of a police report
indicating the vehicle had been stolen at the time of the violation, the processing agency shall not subject the registered owner to a civil violation.

**P19** (7) A proof of service consistent with Section 1013a of the Code of Civil Procedure.

**P20** (f) Mobile radar or laser systems shall not be used until at least two years after the installation of the first fixed radar or laser system unless the mobile radar or laser system is kept at a fixed location.

**P21** (g) (1) Revenues derived from any program utilizing a speed safety system for speed limit enforcement shall first be used to recover program costs.

**P22** Program costs include, but are
not limited to, the construction of traffic-calming measures for the purposes of complying with subdivision (p) of Section 22425, the installation of speed safety systems, the adjudication of violations, and reporting requirements as specified in this section.

**P23** (2) Jurisdictions shall maintain their existing commitment of local funds for traffic-calming measures in order to remain authorized to participate in the pilot program, and shall annually expend not less than the annual average of expenditures for traffic-calming measures during the 2016–17, 2017–18, and 2018–19 fiscal years.

**P24** For purposes of this subdivision, in
calculating average expenditures on traffic-calming measures, restricted funds that may not be available on an ongoing basis, including those from voter-approved bond issuances or tax measures, shall not be included.

**P25** Any excess revenue shall be used for traffic-calming measures within three years of the end of the fiscal year in which the excess revenue was received.

**P26** If traffic-calming measures are not planned or constructed after the third year, excess revenue shall revert to the Active Transportation Program established pursuant to Chapter 8 (commencing with Section 2380) of the Streets and Highways Code, to be allocated by the California Transportation Commission pursuant to Section 2381 of the Streets and
Highways Code.

**P27** (h) A person shall not be accessed a civil penalty if they are subject to criminal penalties for the same act.

**P28** (i) A speed safety system may only be in operation for five years, or until January 1, 2032, whichever date is sooner.
-/

/-!
## Choices made where the text is open

- Does the $500 tier for 100 mph or more apply when the vehicle is under 11 mph over the posted limit (for example a 90 mph zone)? I required 11+ mph over for any penalty (P02 captures images only at 11+ over).
- Is the system's five-year operating period inclusive of the fifth anniversary of its start date? I allowed that day, as the header's "more than five years after start" implies.
- P27 says "accessed" where "assessed" is meant; I read it as assessed.
- P01 and P08/P27 say no penalty is "assessed"; I treat that as a penalty of 0.
- The header has no field for whether the notice was issued to the registered owner, so the penalty ignores timely notice (noticeTimely is separate).
- Speed 100 mph or more but only 11 to 25 mph over the limit: paragraph (4) ($500) conflicts with paragraphs (1)/(2); only paragraph (3) says "unless paragraph (4) applies".
- Speed 100 mph or more but under 11 mph over: whether (4) applies when the system only captures 11+ over.
- Violation exactly on the five-year anniversary of system start, or on January 1, 2032: whether "for five years" / "until January 1, 2032" includes that day.
- Violation dated before the system start date.
-/

/-!
## Points a checker marked as unclear or missing

- P07 vs P04/P05 — at 100+ mph but only 11–25 over (for example, an 85 mph limit), the code gives $500. P06's 'unless paragraph (4) applies' links P07 explicitly only to P06, but P07's text is unconditional, so choosing $500 is a fair reading.
- P07 with less than 11 over (100+ mph, limit 90+) — the code gives $0, relying on P02 (cameras only capture 11+ over and notices are only issued on that evidence). Fair reading.
- P28 'five years' — the code treats the fifth anniversary of the start date as still within operation, and 2032-01-01 itself as outside it. Both are boundary choices the words leave open.
- P17 (rental or lease affidavit redirecting the notice to the renter) and P18 (stolen vehicle with police report → owner not subject to a civil violation) are not modelled. A stolen-vehicle affidavit returned within 30 days should remove the owner's penalty, but civilPenaltyCents has no fact for it.
- violations dated before systemStartDate are not excluded; the facts allow it, although such a case is not realistic.
-/

namespace CaliforniaLaw.VEH.S22426

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2000
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month, 1 to 31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one speed violation recorded by a speed safety system. -/
structure Case where
  /-- P01: the violation was recorded by a speed safety system authorized under Section 22425. -/
  recordedBySpeedSafetySystem : Bool := true
  /-- P04-P07: the vehicle's speed in miles per hour. -/
  vehicleSpeedMph : Nat := 0
  /-- P04-P06: miles per hour over the posted speed limit (0 if not over). -/
  mphOverLimit : Nat := 0
  /-- P08: the vehicle is an authorized emergency vehicle. -/
  isAuthorizedEmergencyVehicle : Bool := false
  /-- P27: the person is subject to criminal penalties for the same act. -/
  subjectToCriminalPenaltyForSameAct : Bool := false
  /-- Date of the violation (P28). -/
  violationDate : Date := {}
  /-- P28: date the speed safety system began operation. -/
  systemStartDate : Date := {}
  /-- P09: calendar days from the date of the violation until the written notice of violation was issued to the registered owner; `none` if never issued. -/
  daysToNoticeIssued : Option Nat := none
  deriving DecidableEq, Repr

/-- Civil penalty in cents for the violation under P03-P08, P27, P28: 5000 for 11-15 mph over, 10000 for 16-25, 20000 for 26 or more, 50000 for speed 100 mph or more; 0 if not recorded by a system, under 11 mph over, emergency vehicle, criminal penalties apply, or system operation was not allowed (more than five years after start or on/after 2032-01-01). Does NOT cover notice validity, affidavit of nonliability, or revenue use. -/
-- (b) "...vehicles that are traveling 11 miles per hour or more over the posted speed limit..."
-- (c)(1) "Fifty dollars ($50) for driving at a speed of 11 to 15 miles per hour over the posted speed limit."
-- (c)(2) "One hundred dollars ($100) for driving at a speed of 16 to 25 miles per hour over..."
-- (c)(3) "Two hundred dollars ($200) for ... 26 miles per hour or more over the posted speed limit, unless paragraph (4) applies."
-- (c)(4) "Five hundred dollars ($500) for driving at a speed of 100 miles per hour or more."
-- (d) "A civil penalty shall not be assessed against an authorized emergency vehicle."
-- (h) "A person shall not be [assessed] a civil penalty if they are subject to criminal penalties for the same act."
-- (i) "A speed safety system may only be in operation for five years, or until January 1, 2032, whichever date is sooner."
-- Readings: the 100 mph tier still needs 11+ mph over; the fifth anniversary of the start is still allowed.
def civilPenaltyCents (c : Case) : Nat :=
  let violationKey := c.violationDate.year * 10000 + c.violationDate.month * 100 + c.violationDate.day
  let fiveYearKey := (c.systemStartDate.year + 5) * 10000 + c.systemStartDate.month * 100 + c.systemStartDate.day
  let opAllowed := decide (violationKey ≤ fiveYearKey) && decide (violationKey < 20320101)
  if !c.recordedBySpeedSafetySystem || c.isAuthorizedEmergencyVehicle
      || c.subjectToCriminalPenaltyForSameAct || !opAllowed
      || decide (c.mphOverLimit < 11) then 0
  else if c.vehicleSpeedMph ≥ 100 then 50000
  else if c.mphOverLimit ≥ 26 then 20000
  else if c.mphOverLimit ≥ 16 then 10000
  else 5000

/-- Whether the notice of violation was issued to the registered owner within 15 calendar days of the violation (P09). 1 = timely, 0 = not. Does NOT cover required contents of the notice. -/
-- (e) "The notice of violation shall be in writing and issued to the registered owner of the vehicle within 15 calendar days of the date of the violation."
def noticeTimely (c : Case) : Bool :=
  match c.daysToNoticeIssued with
  | some n => decide (n ≤ 15)
  | none => false

#guard civilPenaltyCents { mphOverLimit := 10 } == 0
#guard civilPenaltyCents { mphOverLimit := 11 } == 5000
#guard civilPenaltyCents { mphOverLimit := 15 } == 5000
#guard civilPenaltyCents { mphOverLimit := 16 } == 10000
#guard civilPenaltyCents { mphOverLimit := 25 } == 10000
#guard civilPenaltyCents { mphOverLimit := 26 } == 20000
#guard civilPenaltyCents { mphOverLimit := 30, vehicleSpeedMph := 99 } == 20000
#guard civilPenaltyCents { mphOverLimit := 30, vehicleSpeedMph := 100 } == 50000
#guard civilPenaltyCents { mphOverLimit := 20, isAuthorizedEmergencyVehicle := true } == 0
#guard civilPenaltyCents { mphOverLimit := 20, subjectToCriminalPenaltyForSameAct := true } == 0
#guard civilPenaltyCents { mphOverLimit := 20, recordedBySpeedSafetySystem := false } == 0
#guard civilPenaltyCents { mphOverLimit := 11, systemStartDate := { year := 2025, month := 1, day := 1 }, violationDate := { year := 2030, month := 1, day := 1 } } == 5000
#guard civilPenaltyCents { mphOverLimit := 11, systemStartDate := { year := 2025, month := 1, day := 1 }, violationDate := { year := 2030, month := 1, day := 2 } } == 0
#guard civilPenaltyCents { mphOverLimit := 11, systemStartDate := { year := 2028, month := 1, day := 1 }, violationDate := { year := 2031, month := 12, day := 31 } } == 5000
#guard civilPenaltyCents { mphOverLimit := 11, systemStartDate := { year := 2028, month := 1, day := 1 }, violationDate := { year := 2032, month := 1, day := 1 } } == 0
#guard noticeTimely { daysToNoticeIssued := some 15 }
#guard !noticeTimely { daysToNoticeIssued := some 16 }
#guard noticeTimely { daysToNoticeIssued := some 0 }
#guard !noticeTimely {}

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 10 over: no penalty (P02 P04): under 11 over
#guard (civilPenaltyCents {vehicleSpeedMph := 45, mphOverLimit := 10, systemStartDate := {year := 2025, month := 1, day := 1}, violationDate := {year := 2025, month := 6, day := 1}} == 0)

-- 11 over: $50 (P04): 11 to 15 over
#guard (civilPenaltyCents {vehicleSpeedMph := 46, mphOverLimit := 11, systemStartDate := {year := 2025, month := 1, day := 1}, violationDate := {year := 2025, month := 6, day := 1}} == 5000)

-- 15 over: $50 (P04): 11 to 15 over
#guard (civilPenaltyCents {vehicleSpeedMph := 50, mphOverLimit := 15, systemStartDate := {year := 2025, month := 1, day := 1}, violationDate := {year := 2025, month := 6, day := 1}} == 5000)

-- 16 over: $100 (P05): 16 to 25 over
#guard (civilPenaltyCents {vehicleSpeedMph := 51, mphOverLimit := 16, systemStartDate := {year := 2025, month := 1, day := 1}, violationDate := {year := 2025, month := 6, day := 1}} == 10000)

-- 25 over: $100 (P05): 16 to 25 over
#guard (civilPenaltyCents {vehicleSpeedMph := 60, mphOverLimit := 25, systemStartDate := {year := 2025, month := 1, day := 1}, violationDate := {year := 2025, month := 6, day := 1}} == 10000)

-- 26 over: $200 (P06): 26 or more over
#guard (civilPenaltyCents {vehicleSpeedMph := 61, mphOverLimit := 26, systemStartDate := {year := 2025, month := 1, day := 1}, violationDate := {year := 2025, month := 6, day := 1}} == 20000)

-- 99 mph, 44 over: $200 (P06 P07): under 100 mph
#guard (civilPenaltyCents {vehicleSpeedMph := 99, mphOverLimit := 44, systemStartDate := {year := 2025, month := 1, day := 1}, violationDate := {year := 2025, month := 6, day := 1}} == 20000)

-- 100 mph, 45 over: $500 (P06 P07): 100 mph or more
#guard (civilPenaltyCents {vehicleSpeedMph := 100, mphOverLimit := 45, systemStartDate := {year := 2025, month := 1, day := 1}, violationDate := {year := 2025, month := 6, day := 1}} == 50000)

-- 101 mph, 46 over: $500 (P07): 100 mph or more
#guard (civilPenaltyCents {vehicleSpeedMph := 101, mphOverLimit := 46, systemStartDate := {year := 2025, month := 1, day := 1}, violationDate := {year := 2025, month := 6, day := 1}} == 50000)

-- emergency vehicle (P08): no penalty against authorized emergency vehicle
#guard (civilPenaltyCents {vehicleSpeedMph := 65, mphOverLimit := 30, isAuthorizedEmergencyVehicle := true, systemStartDate := {year := 2025, month := 1, day := 1}, violationDate := {year := 2025, month := 6, day := 1}} == 0)

-- emergency vehicle at 110 mph (P07 P08): no penalty against authorized emergency vehicle
#guard (civilPenaltyCents {vehicleSpeedMph := 110, mphOverLimit := 45, isAuthorizedEmergencyVehicle := true, systemStartDate := {year := 2025, month := 1, day := 1}, violationDate := {year := 2025, month := 6, day := 1}} == 0)

-- criminal penalties for same act (P27): no civil penalty if criminal penalties
#guard (civilPenaltyCents {vehicleSpeedMph := 65, mphOverLimit := 30, subjectToCriminalPenaltyForSameAct := true, systemStartDate := {year := 2025, month := 1, day := 1}, violationDate := {year := 2025, month := 6, day := 1}} == 0)

-- not recorded by system (P01): section covers system-recorded violations only
#guard (civilPenaltyCents {recordedBySpeedSafetySystem := false, vehicleSpeedMph := 65, mphOverLimit := 30, systemStartDate := {year := 2025, month := 1, day := 1}, violationDate := {year := 2025, month := 6, day := 1}} == 0)

-- just under five years of operation (P28): within five years
#guard (civilPenaltyCents {vehicleSpeedMph := 55, mphOverLimit := 20, systemStartDate := {year := 2025, month := 3, day := 1}, violationDate := {year := 2030, month := 2, day := 28}} == 10000)

-- just over five years of operation (P28): beyond five years
#guard (civilPenaltyCents {vehicleSpeedMph := 55, mphOverLimit := 20, systemStartDate := {year := 2025, month := 3, day := 1}, violationDate := {year := 2030, month := 3, day := 2}} == 0)

-- day before 2032 cutoff (P28): before January 1, 2032 and within five years
#guard (civilPenaltyCents {vehicleSpeedMph := 55, mphOverLimit := 20, systemStartDate := {year := 2028, month := 1, day := 1}, violationDate := {year := 2031, month := 12, day := 31}} == 10000)

-- after 2032 cutoff (P28): January 1, 2032 is sooner than five years
#guard (civilPenaltyCents {vehicleSpeedMph := 55, mphOverLimit := 20, systemStartDate := {year := 2028, month := 1, day := 1}, violationDate := {year := 2032, month := 1, day := 2}} == 0)

-- notice day 14 (P09): within 15 days
#guard (noticeTimely {daysToNoticeIssued := some 14} == true)

-- notice day 15 (P09): within 15 calendar days
#guard (noticeTimely {daysToNoticeIssued := some 15} == true)

-- notice day 16 (P09): over 15 days
#guard (noticeTimely {daysToNoticeIssued := some 16} == false)

-- notice same day (P09): within 15 days
#guard (noticeTimely {daysToNoticeIssued := some 0} == true)

-- notice never issued (P09): not issued
#guard (noticeTimely {daysToNoticeIssued := (none : Option Nat)} == false)

end CaliforniaLaw.VEH.S22426
