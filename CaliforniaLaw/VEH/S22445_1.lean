/-!
# Vehicle Code § 22445.1

Status: **passed**

## The law

Stats. 2025, Ch. 684, Sec. 3 (AB 289, 2025-26 session). In force from 2026-01-01.

**P01** (a) Notwithstanding any other law, a violation of any speed law pursuant to this chapter that is recorded by a speed safety system authorized pursuant to Section 22445 shall be subject only to a civil penalty, as provided in subdivision (c), and shall not result in the Department of Motor Vehicles suspending or revoking the privilege of a violator to drive a motor vehicle or in a violation point being assessed against the violator.

**P02** (b) The speed safety system shall capture images of the rear license plate of vehicles that are traveling 11 miles per hour or more over the posted speed limit and notices of violation shall only be issued to registered owners of those
vehicles based on that evidence.

**P03** (c) A civil penalty shall be assessed as follows:

**P04** (1) Fifty dollars ($50) for driving at a speed of 11 to 15 miles per hour over the posted speed limit.

**P05** (2) One hundred dollars ($100) for driving at a speed of 16 to 25 miles per hour over the posted speed limit.

**P06** (3) Two hundred dollars ($200) for driving at a speed of 26 miles per hour or more over the posted speed limit, unless paragraph (4) applies.

**P07** (4) Five hundred dollars ($500) for driving at a speed of 100 miles per hour or more.

**P08** (d) A civil
penalty shall not be assessed against an authorized emergency vehicle.

**P09** (e) The notice of violation shall be in writing and issued to the registered owner of the vehicle within 15 calendar days of the date of the violation.

**P10** The notice of violation shall include all of the following information:

**P11** (1) The violation, including reference to the speed law that was violated, the speed of the vehicle, the speed limit for the road on which the violation occurred, and verification of the most recent calibration of the system in accordance with paragraph (3) of subdivision (c) of Section 22445.

**P12** (2) The date, approximate time, and location where the violation occurred.

**P13** (3) The vehicle license number and the name and address of the registered owner of the vehicle.

**P14** (4) A statement that payment is required to be made no later
than 30 calendar days from the date of mailing of the notice of violation, or that the violation may be contested pursuant to Section 22445.2.

**P15** (5) The amount of the civil penalty due for that violation and the procedures for the payment of the civil penalty or for contesting the notice of violation.

**P16** (6) An affidavit of nonliability, and information of what constitutes nonliability, information as to the effect of executing the affidavit, and instructions for returning the affidavit to the processor.

**P17** If the affidavit of nonliability is returned to the department within 30 calendar days of the mailing of the notice of violation, together with proof of a written lease or rental agreement between a bona fide rental company, as defined in Section 1939.01 of the Civil
Code, or a personal vehicle sharing program, as defined in Section 11580.24 of the Insurance Code, and its customer that identifies the renter or lessee, the department shall serve or mail a notice of violation to the renter or lessee identified in the affidavit of nonliability.

**P18** If the affidavit of nonliability is returned to the department within 30 calendar days of the mailing of the notice of violation, together with proof of a copy of a police report indicating the vehicle had been stolen at the time of the violation, the department shall not subject the registered owner to a civil violation.

**P19** (7) A phone number that the recipient may use to request additional information about the State Highway Work Zone Speed Safety Program.

**P20** (8) A proof of service consistent with Section
1013a of the Code of Civil Procedure.

**P21** (f) (1) Moneys generated from the issuance of citations pursuant to the state highway work zone speed safety program shall be deposited in the Safe Highway Work Zone Account, which is hereby created in the State Transportation Fund.

**P22** Moneys in the account shall be continuously appropriated to the department for the administration of this program.

**P23** Any remaining funds shall be used by the department for the Construction Zone Enhanced Enforcement Program and the Maintenance Zone Enhanced Enforcement Program.

**P24** (2) It is the intent of the Legislature that speed safety systems complement traffic enforcement by the Department of the California Highway Patrol, and that the program authorized by Section 22445 shall
supplement, and not supplant, existing traffic enforcement efforts in highway construction and maintenance zones, including the Construction Zone Enhanced Enforcement Program and the Maintenance Zone Enhanced Enforcement Program.

**P25** (3) It is the intent of the Legislature that the department expend for purposes of enhanced traffic enforcement in construction and maintenance zones an amount not less than its expenditures for the Construction Zone Enhanced Enforcement Program and the Maintenance Zone Enhanced Enforcement Program in the 2023–24 fiscal year.

**P26** (g) A person shall not be assessed a civil penalty if they are subject to criminal penalties for the same act.

**P27** (h) A speed safety system may only be in operation for
five years, or until January 1, 2032, whichever date is sooner.
-/

/-!
## Choices made where the text is open

- (h) "five years, or until January 1, 2032, whichever date is sooner": I read it as the system running from its start date up to, but not including, the fifth anniversary and not including January 1, 2032. Please confirm both end dates are exclusive.
- (c)(4) "100 miles per hour or more" is read as the recorded speed (speedMph), and only when the 11 mph over threshold in (b) is also met. Please confirm that a 100+ mph vehicle under the 11 mph threshold gets no penalty.
- (c)(3) "unless paragraph (4) applies" is read as attaching only to the 26+ mph tier, so (4) is the top tier.
- penaltyCents ignores the 15-day notice deadline and the affidavit rules, since the header lists only P01-P08, P26 and P27 for it. Does a late notice void the penalty?
- "Within 15 calendar days" and "within 30 calendar days" are read as at most 15 and at most 30 days.
- The header has no fact for whether the system's five years or the 2032 cutoff apply to the date the notice is issued rather than the violation date. I use the violation date.
- Notice contents (P10-P16, P19, P20) and fund rules (P21-P25) are not modelled because the header has no facts or signatures for them.
- Speed 100 mph or more but only 11-25 mph over the limit: paragraph (4) conflicts with (1)/(2), and only (3) says "unless paragraph (4) applies".
- Speed 100 mph or more but under 11 mph over: whether a penalty can be assessed given images are captured only at 11+ over.
- Violation exactly on the fifth anniversary of start, or exactly on January 1, 2032: whether the system is still "in operation".
- Violation before the system start date.
- Stolen-vehicle affidavit or rental affidavit with no return day stated (none) combined with proof.
-/

/-!
## Points a checker marked as unclear or missing

- P07 ($500 at 100 mph or more) is applied whenever the vehicle is at least 11 mph over, not only in the 26+ tier. A vehicle doing 100+ mph but less than 11 over (e.g. limit 95) gets $0, consistent with P02's 11 mph capture threshold. This is a fair reading.
- P27 'five years ... or until January 1, 2032, whichever is sooner' is modeled as a violation strictly before start+5 years and strictly before 2032-01-01. This is a fair reading.
- penaltyCents does not account for the owner's release under P18 (stolen-vehicle affidavit) or the shift to the renter under P17. Those are modeled separately. The notice contents (P10-P20) are not modeled.
-/

namespace CaliforniaLaw.VEH.S22445_1

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2026
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Proof returned with an affidavit of nonliability (P17, P18). -/
inductive AffidavitProof where
  /-- No affidavit returned, or returned without qualifying proof. -/
  | none
  /-- Written lease/rental agreement with a bona fide rental company or personal vehicle sharing program identifying the renter (P17). -/
  | rentalAgreement
  /-- Copy of police report that the vehicle was stolen at the time of the violation (P18). -/
  | stolenReport
  deriving DecidableEq, Repr

structure Case where
  /-- Miles per hour the vehicle was recorded over the posted speed limit (P02, P04-P06). -/
  mphOver : Nat := 0
  /-- Recorded actual speed in miles per hour (P07). -/
  speedMph : Nat := 0
  /-- Violation was recorded by a speed safety system authorized under Section 22445 (P01). -/
  recordedBySystem : Bool := true
  /-- Vehicle is an authorized emergency vehicle (P08). -/
  emergencyVehicle : Bool := false
  /-- Person is subject to criminal penalties for the same act (P26). -/
  criminalForSameAct : Bool := false
  /-- Date of the violation (P09, P27). -/
  violationDate : Date := {}
  /-- Date the system began operation (P27). -/
  systemStartDate : Date := {}
  /-- Calendar days from violation date until the written notice was issued to the registered owner; none if never issued (P09). -/
  daysToNotice : Option Nat := none
  /-- Notice was in writing and issued to the registered owner (P02, P09). -/
  noticeWrittenToOwner : Bool := true
  /-- Calendar days from mailing of notice until the affidavit of nonliability was returned to the department; none if not returned (P17, P18). -/
  affidavitReturnedAfterDays : Option Nat := none
  /-- Proof submitted with the affidavit (P17, P18). -/
  affidavitProof : AffidavitProof := .none
  deriving DecidableEq, Repr

/-- Strictly earlier date (year, then month, then day). -/
def dateBefore (a b : Date) : Bool :=
  decide (a.year < b.year)
  || (a.year == b.year && (decide (a.month < b.month) || (a.month == b.month && decide (a.day < b.day))))

/-- The system is in operation on the violation date: before five years after its start, and before January 1, 2032 (P27). -/
def systemInOperation (c : Case) : Bool :=
  dateBefore c.violationDate
    { year := c.systemStartDate.year + 5, month := c.systemStartDate.month, day := c.systemStartDate.day }
  && dateBefore c.violationDate { year := 2032, month := 1, day := 1 }

/-- Civil penalty in cents assessed for the violation: 0 if none may be assessed (P01-P08, P26, P27).
    Does NOT cover late fees or other charges; DMV points/suspension never apply (P01). -/
-- (b) the system captures vehicles "traveling 11 miles per hour or more over the posted speed limit".
-- (c) "(1) Fifty dollars ($50) for ... 11 to 15 ... (2) One hundred dollars ($100) for ... 16 to 25 ... (3) Two hundred dollars ($200) for ... 26 miles per hour or more over ..., unless paragraph (4) applies. (4) Five hundred dollars ($500) for driving at a speed of 100 miles per hour or more."
-- (d) "A civil penalty shall not be assessed against an authorized emergency vehicle."
-- (g) "A person shall not be assessed a civil penalty if they are subject to criminal penalties for the same act."
-- (h) "A speed safety system may only be in operation for five years, or until January 1, 2032, whichever date is sooner."
-- Reading: "unless paragraph (4) applies" attaches only to tier (3). A speed of 100 mph or more is the top tier only if the 11 mph threshold is also met.
def penaltyCents (c : Case) : Nat :=
  if !c.recordedBySystem || c.emergencyVehicle || c.criminalForSameAct || !systemInOperation c then 0
  else if c.mphOver < 11 then 0
  else if 100 ≤ c.speedMph then 50000
  else if 26 ≤ c.mphOver then 20000
  else if 16 ≤ c.mphOver then 10000
  else 5000

/-- Whether the notice of violation was issued in time: in writing to the registered owner within 15 calendar days of the violation (P09). -/
-- (e) "The notice of violation shall be in writing and issued to the registered owner of the vehicle within 15 calendar days of the date of the violation."
def noticeTimely (c : Case) : Bool :=
  c.noticeWrittenToOwner
  && (match c.daysToNotice with
      | some d => decide (d ≤ 15)
      | none => false)

/-- Whether the registered owner is relieved of the civil violation by the affidavit of nonliability: stolen-vehicle report
    returned within 30 days (P18). A rental/lease affidavit instead moves the notice to the renter (P17) and is not covered here. -/
-- "If the affidavit of nonliability is returned ... within 30 calendar days of the mailing ..., together with proof of a copy of a police report indicating the vehicle had been stolen ..., the department shall not subject the registered owner to a civil violation."
def ownerReleasedByAffidavit (c : Case) : Bool :=
  (match c.affidavitReturnedAfterDays with
   | some d => decide (d ≤ 30)
   | none => false)
  && c.affidavitProof == AffidavitProof.stolenReport

/-- Whether the department must serve or mail a new notice of violation to a renter/lessee because a rental or lease affidavit
    with proof was returned within 30 calendar days (P17). -/
-- "If the affidavit of nonliability is returned ... within 30 calendar days ..., together with proof of a written lease or rental agreement ... that identifies the renter or lessee, the department shall serve or mail a notice of violation to the renter or lessee"
def noticeMovesToRenter (c : Case) : Bool :=
  (match c.affidavitReturnedAfterDays with
   | some d => decide (d ≤ 30)
   | none => false)
  && c.affidavitProof == AffidavitProof.rentalAgreement

#guard penaltyCents { mphOver := 10 } = 0
#guard penaltyCents { mphOver := 11 } = 5000
#guard penaltyCents { mphOver := 15 } = 5000
#guard penaltyCents { mphOver := 16 } = 10000
#guard penaltyCents { mphOver := 25 } = 10000
#guard penaltyCents { mphOver := 26 } = 20000
#guard penaltyCents { mphOver := 40, speedMph := 99 } = 20000
#guard penaltyCents { mphOver := 40, speedMph := 100 } = 50000
#guard penaltyCents { mphOver := 11, speedMph := 100 } = 50000
#guard penaltyCents { mphOver := 20, emergencyVehicle := true } = 0
#guard penaltyCents { mphOver := 20, criminalForSameAct := true } = 0
#guard penaltyCents { mphOver := 20, recordedBySystem := false } = 0
#guard penaltyCents { mphOver := 20, violationDate := { year := 2030, month := 12, day := 31 } } = 10000
#guard penaltyCents { mphOver := 20, violationDate := { year := 2031, month := 1, day := 1 } } = 0
#guard penaltyCents { mphOver := 20, systemStartDate := { year := 2028 }, violationDate := { year := 2031, month := 12, day := 31 } } = 10000
#guard penaltyCents { mphOver := 20, systemStartDate := { year := 2028 }, violationDate := { year := 2032, month := 1, day := 1 } } = 0
#guard noticeTimely { daysToNotice := some 15 } = true
#guard noticeTimely { daysToNotice := some 16 } = false
#guard noticeTimely { daysToNotice := some 0 } = true
#guard noticeTimely { daysToNotice := none } = false
#guard noticeTimely { daysToNotice := some 5, noticeWrittenToOwner := false } = false
#guard ownerReleasedByAffidavit { affidavitReturnedAfterDays := some 30, affidavitProof := .stolenReport } = true
#guard ownerReleasedByAffidavit { affidavitReturnedAfterDays := some 31, affidavitProof := .stolenReport } = false
#guard ownerReleasedByAffidavit { affidavitReturnedAfterDays := some 10, affidavitProof := .rentalAgreement } = false
#guard ownerReleasedByAffidavit { affidavitProof := .stolenReport } = false
#guard noticeMovesToRenter { affidavitReturnedAfterDays := some 30, affidavitProof := .rentalAgreement } = true
#guard noticeMovesToRenter { affidavitReturnedAfterDays := some 31, affidavitProof := .rentalAgreement } = false
#guard noticeMovesToRenter { affidavitReturnedAfterDays := some 10, affidavitProof := .stolenReport } = false
#guard noticeMovesToRenter { affidavitReturnedAfterDays := some 10, affidavitProof := .none } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 10 over, under threshold (P02 P04): under 11 mph over; no tier
#guard (penaltyCents {mphOver := 10, speedMph := 45, daysToNotice := some 5} == 0)

-- 11 over (P04): $50 for 11-15
#guard (penaltyCents {mphOver := 11, speedMph := 46, daysToNotice := some 5} == 5000)

-- 15 over (P04): $50 for 11-15
#guard (penaltyCents {mphOver := 15, speedMph := 50, daysToNotice := some 5} == 5000)

-- 16 over (P05): $100 for 16-25
#guard (penaltyCents {mphOver := 16, speedMph := 51, daysToNotice := some 5} == 10000)

-- 25 over (P05): $100 for 16-25
#guard (penaltyCents {mphOver := 25, speedMph := 60, daysToNotice := some 5} == 10000)

-- 26 over (P06): $200 for 26+
#guard (penaltyCents {mphOver := 26, speedMph := 61, daysToNotice := some 5} == 20000)

-- 99 mph, 34 over (P06 P07): under 100 mph so (4) does not apply
#guard (penaltyCents {mphOver := 34, speedMph := 99, daysToNotice := some 5} == 20000)

-- 100 mph, 35 over (P06 P07): $500 for 100 mph or more
#guard (penaltyCents {mphOver := 35, speedMph := 100, daysToNotice := some 5} == 50000)

-- 101 mph, 36 over (P07): $500
#guard (penaltyCents {mphOver := 36, speedMph := 101, daysToNotice := some 5} == 50000)

-- emergency vehicle (P08): no penalty against emergency vehicle
#guard (penaltyCents {mphOver := 30, speedMph := 95, emergencyVehicle := true, daysToNotice := some 5} == 0)

-- subject to criminal penalties (P26): no civil penalty if criminal
#guard (penaltyCents {mphOver := 20, speedMph := 55, criminalForSameAct := true, daysToNotice := some 5} == 0)

-- not recorded by system (P01): section covers system-recorded violations
#guard (penaltyCents {mphOver := 20, speedMph := 55, recordedBySystem := false, daysToNotice := some 5} == 0)

-- past five years of operation (P27): five years ended 2031-03-01, sooner than 2032
#guard (penaltyCents {mphOver := 20, speedMph := 55, systemStartDate := {year := 2026, month := 3, day := 1}, violationDate := {year := 2031, month := 8, day := 1}, daysToNotice := some 5} == 0)

-- after January 1, 2032 (P27): 2032-01-01 is sooner than 5 years
#guard (penaltyCents {mphOver := 20, speedMph := 55, systemStartDate := {year := 2027, month := 6, day := 1}, violationDate := {year := 2032, month := 1, day := 5}, daysToNotice := some 5} == 0)

-- within operation period (P27 P05): system still operating; $100
#guard (penaltyCents {mphOver := 20, speedMph := 55, systemStartDate := {year := 2026, month := 1, day := 1}, violationDate := {year := 2027, month := 6, day := 15}, daysToNotice := some 5} == 10000)

-- notice on day 15 (P09): within 15 calendar days
#guard (noticeTimely {daysToNotice := some 15} == true)

-- notice on day 16 (P09): beyond 15 days
#guard (noticeTimely {daysToNotice := some 16} == false)

-- notice never issued (P09): not issued
#guard (noticeTimely {daysToNotice := none} == false)

-- notice not written to owner (P09): must be in writing to the registered owner
#guard (noticeTimely {daysToNotice := some 3, noticeWrittenToOwner := false} == false)

-- stolen report on day 30 (P18): within 30 days
#guard (ownerReleasedByAffidavit {affidavitReturnedAfterDays := some 30, affidavitProof := AffidavitProof.stolenReport} == true)

-- stolen report on day 31 (P18): too late
#guard (ownerReleasedByAffidavit {affidavitReturnedAfterDays := some 31, affidavitProof := AffidavitProof.stolenReport} == false)

-- rental affidavit does not release under P18 (P17 P18): rental moves notice instead
#guard (ownerReleasedByAffidavit {affidavitReturnedAfterDays := some 10, affidavitProof := AffidavitProof.rentalAgreement} == false)

-- rental affidavit on day 30 (P17): within 30 days
#guard (noticeMovesToRenter {affidavitReturnedAfterDays := some 30, affidavitProof := AffidavitProof.rentalAgreement} == true)

-- rental affidavit on day 31 (P17): too late
#guard (noticeMovesToRenter {affidavitReturnedAfterDays := some 31, affidavitProof := AffidavitProof.rentalAgreement} == false)

end CaliforniaLaw.VEH.S22445_1
