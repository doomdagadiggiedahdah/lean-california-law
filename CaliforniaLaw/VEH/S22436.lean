/-!
# Vehicle Code § 22436

Status: **passed**

## The law

Stats. 2024, Ch. 631, Sec. 3 (SB 1297, 2023-24 session). In force from 2025-01-01.

**P01** (a) Notwithstanding any other law, a violation of any speed law pursuant to this chapter that is recorded by a speed safety system authorized pursuant to Section 22435 shall be subject only to a civil penalty, as provided in subdivision (c), and shall not result in the department suspending or revoking the privilege of a violator to drive a motor vehicle or in a violation point being assessed against the violator.

**P02** (b) The speed safety system shall capture images of the rear license plate of vehicles that are traveling 11 miles per hour or more over the posted speed limit and notices of violation shall only be issued to registered owners of those vehicles based on that evidence.

**P03** (c) A civil penalty shall be assessed as follows:

**P04** (1) Fifty dollars ($50) for driving at a speed of 11 to 15 miles per hour over the posted speed limit.

**P05** (2) One hundred dollars ($100) for driving at a speed of 16 to 25 miles per hour over the posted speed limit.

**P06** (3) Two hundred dollars ($200) for driving at a speed of 26 miles per hour or more over the posted speed limit, unless paragraph (4) applies.

**P07** (4) Five hundred dollars ($500) for driving at a speed of 100 miles per hour or more.

**P08** (d) A civil penalty shall not be assessed against an
authorized emergency vehicle.

**P09** (e) The notice of violation shall be in writing and issued to the registered owner of the vehicle within 15 calendar days of the date of the violation.

**P10** The notice of violation shall include all of the following information:

**P11** (1) The violation, including reference to the speed law that was violated, the speed of the vehicle, the speed limit for the road on which the violation occurred, and verification of the most recent calibration of the system in accordance with paragraph (4) of subdivision (c) of Section 22435.

**P12** (2) The date, approximate time, and location where the violation occurred.

**P13** (3) The vehicle license number and
the name and address of the registered owner of the vehicle.

**P14** (4) A statement that payment is required to be made no later than 30 calendar days from the date of mailing of the notice of violation, or that the violation may be contested pursuant to Section 22437.

**P15** (5) The amount of the civil penalty due for that violation and the procedures for the payment of the civil penalty or for contesting the notice of violation.

**P16** (6) An affidavit of nonliability, and information of what constitutes nonliability, information as to the effect of executing the affidavit, and instructions for returning the affidavit to the processor.

**P17** If the affidavit of nonliability is returned to the processing agency within 30 calendar days of the
mailing of the notice of violation, together with proof of a written lease or rental agreement between a bona fide rental company, as defined in Section 1939.01 of the Civil Code, or a personal vehicle sharing program, as defined in Section 11580.24 of the Insurance Code, and its customer that identifies the renter or lessee, the processing agency shall serve or mail a notice of violation to the renter or lessee identified in the affidavit of nonliability.

**P18** If the affidavit of nonliability is returned to the processing agency within 30 calendar days of the mailing of the notice of violation, together with proof of a copy of a police report indicating the vehicle had been stolen at the time of the violation, the processing agency shall not subject the registered owner to a civil violation.

**P19** (7) A proof of service consistent with Section 1013a of
the Code of Civil Procedure.

**P20** (f) Mobile radar or laser systems shall not be used until at least two years after the installation of the first fixed radar or laser system unless the mobile radar or laser system is kept at a fixed location.

**P21** (g) (1) Revenues derived from any program utilizing a speed safety system for speed limit enforcement shall first be used to recover program costs.

**P22** Program costs include, but are not limited to, the installation of speed safety systems, the adjudication of violations, and reporting requirements as specified in this section.

**P23** (2) The designated jurisdiction shall maintain their existing commitment of local funds for traffic-calming measures in order to remain
authorized to participate in the pilot program, and shall annually expend not less than the annual average of expenditures for traffic-calming measures during the 2016–17, 2017–18, and 2018–19 fiscal years.

**P24** For purposes of this subdivision, in calculating average expenditures on traffic-calming measures, restricted funds that may not be available on an ongoing basis, including those from voter-approved bond issuances or tax measures, shall not be included.

**P25** The designated jurisdiction shall enter into an agreement with the Department of Transportation for the use of any excess revenue for traffic calming-measures on the Pacific Coast Highway, in the City of Malibu.

**P26** Excess revenue shall be used for traffic-calming measures within three years of the
end of the fiscal year in which the excess revenue was received.

**P27** If traffic-calming measures are not planned or constructed after the third year, excess revenue shall revert to the Active Transportation Program established pursuant to Chapter 8 (commencing with Section 2380) of the Streets and Highways Code, to be allocated by the California Transportation Commission pursuant to Section 2381 of the Streets and Highways Code.

**P28** (h) A person shall not be assessed a civil penalty if they are subject to criminal penalties for the same act.

**P29** (i) A speed safety system may only be in operation for five years, or until January 1, 2032, whichever date is sooner.
-/

/-!
## Choices made where the text is open

- P29: I treat both end dates as exclusive (a violation on exactly five years after start, or on 2032-01-01, gets no penalty). I also treat violations before the start date as outside the period. Please confirm.
- P20: if no fixed system has ever been installed and the mobile system is not kept at a fixed location, I treat the mobile system as not allowed. "At least two years after" is read as allowing the exact two-year anniversary.
- liableParty follows the header note "Ignores the amount": it looks only at the affidavit. So an emergency vehicle or under-11-mph case with no affidavit still returns registeredOwner. Should it return nobody when no penalty can be assessed?
- P07 ($500 at 100 mph or more): I apply it only when the vehicle is also 11 or more over the limit, because P02 limits the system to those vehicles. P06 and P07 are otherwise in conflict at 100 mph.
- P09: "within 15 calendar days" is read as 15 days or fewer.
- P01/P17: rules on points, suspension and the notice to renters are not separate outputs in the header.
- The header has no fact for whether the affidavit was returned within 30 days apart from the AffidavitProof value; I rely on it.
- Speed of 100 mph or more but less than 11 mph over the limit (e.g. 100 in a 95 zone): P07 says $500 at 100+ mph, but P02 only captures vehicles 11+ over.
- Violation exactly five years after system start, or on January 1, 2032: whether the endpoint day is still within operation.
- Mobile system with no fixed system ever installed (firstFixedInstallDate = none): whether the two-year wait ever starts.
- Mobile system exactly two years after the first fixed installation.
- liableParty for a case with no penalty for other reasons (emergency vehicle, under 11 over, criminal penalties).
- Violation date before the system start date.
-/

/-!
## Points a checker marked as unclear or missing

- P07 ($500 at 100 mph or more) has no over-limit floor of its own. The code applies it only when the vehicle is 11+ over (P02 limits capture and notices to that). At 100 in a 90 zone the code gives 0. This is a fair combined reading.
- P09 sets a 15-day issuance requirement but no stated consequence. The code treats a late notice as giving no penalty.
- The P29 end points (5 years from start, 2032-01-01) are treated as exclusive.
- The 30-day return window for affidavits (P17/P18) is folded into the AffidavitProof enum, not computed from dates. The P11-P16/P19 notice contents, the P21-P27 revenue rules and the P01 ban on points and suspension are not modeled.
- addYears on Feb 29 gives an invalid date (for example, 2029-02-29). This changes only edge comparisons.
-/

namespace CaliforniaLaw.VEH.S22436

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2025. -/
  year : Nat := 2025
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- What a returned affidavit of nonliability is accompanied by (P17, P18). -/
inductive AffidavitProof where
  /-- No affidavit returned within 30 calendar days of mailing, or no qualifying proof (P17-P18). -/
  | none
  /-- Returned within 30 calendar days with proof of a written lease or rental agreement with a bona fide rental company or personal vehicle sharing program identifying the renter or lessee (P17). -/
  | rentalAgreement
  /-- Returned within 30 calendar days with a copy of a police report that the vehicle was stolen at the time of the violation (P18). -/
  | stolenPoliceReport
  deriving DecidableEq, Repr

/-- Who the penalty or notice ends up with (P17, P18). -/
inductive Liable where
  /-- Nobody is assessed a civil penalty. -/
  | nobody
  /-- The registered owner. -/
  | registeredOwner
  /-- The renter or lessee identified in the affidavit; a notice is sent to them (P17). -/
  | renterOrLessee
  deriving DecidableEq, Repr

/-- Facts about one speed violation recorded by a speed safety system. -/
structure Case where
  /-- The violation was recorded by a speed safety system authorized under Section 22435 (P01). -/
  recordedByAuthorizedSystem : Bool := true
  /-- Vehicle speed in miles per hour (P04-P07). -/
  speedMph : Nat := 0
  /-- Posted speed limit in miles per hour (P02, P04-P06). -/
  limitMph : Nat := 0
  /-- The vehicle is an authorized emergency vehicle (P08). -/
  authorizedEmergencyVehicle : Bool := false
  /-- The person is subject to criminal penalties for the same act (P28). -/
  subjectToCriminalPenaltiesSameAct : Bool := false
  /-- Calendar days from the date of violation until the written notice of violation was issued to the registered owner (P09). -/
  daysToIssueNotice : Nat := 0
  /-- Proof returned with an affidavit of nonliability (P17, P18). -/
  affidavit : AffidavitProof := AffidavitProof.none
  /-- Date of the violation (P29). -/
  violationDate : Date := {}
  /-- Date the speed safety system began operation (P29). -/
  systemStartDate : Date := {}
  /-- The system is a mobile radar or laser system (P20). -/
  mobileSystem : Bool := false
  /-- The mobile system is kept at a fixed location (P20). -/
  mobileKeptAtFixedLocation : Bool := false
  /-- Date the first fixed radar or laser system was installed, if any (P20). -/
  firstFixedInstallDate : Option Date := none
  deriving DecidableEq, Repr

/-- Helper: strictly earlier date. -/
def dateLt (a b : Date) : Bool :=
  if a.year != b.year then Nat.blt a.year b.year
  else if a.month != b.month then Nat.blt a.month b.month
  else Nat.blt a.day b.day

/-- Helper: same date some years later. -/
def addYears (d : Date) (n : Nat) : Date := { d with year := d.year + n }

/-- Helper: violation falls in the operating period.
  P29: "A speed safety system may only be in operation for five years, or until January 1, 2032,
  whichever date is sooner." Both end dates are taken as exclusive. -/
def inOperatingPeriod (c : Case) : Bool :=
  !dateLt c.violationDate c.systemStartDate
    && dateLt c.violationDate (addYears c.systemStartDate 5)
    && dateLt c.violationDate { year := 2032, month := 1, day := 1 }

/-- Helper: mobile system use is allowed.
  P20: "Mobile radar or laser systems shall not be used until at least two years after the installation
  of the first fixed radar or laser system unless the mobile radar or laser system is kept at a fixed location."
  With no fixed system installed, a mobile system not at a fixed location is not allowed. -/
def mobileAllowed (c : Case) : Bool :=
  if !c.mobileSystem then true
  else if c.mobileKeptAtFixedLocation then true
  else match c.firstFixedInstallDate with
    | none => false
    | some d => !dateLt c.violationDate (addYears d 2)

/-- Civil penalty in cents under P03-P07 that may be assessed for this violation. 0 if none may be assessed (under 11 mph over, emergency vehicle, criminal penalties for same act, notice not issued within 15 days, system not authorized or outside its operating period of five years or until 2032-01-01 whichever is sooner, or mobile system used too early, or stolen-vehicle affidavit). The amount for a renter/lessee is the same. Does NOT cover license suspension or points (never allowed, P01). -/
-- P02: "traveling 11 miles per hour or more over the posted speed limit"
-- P04: "Fifty dollars ($50) for driving at a speed of 11 to 15 miles per hour over"
-- P05: "One hundred dollars ($100) ... 16 to 25 miles per hour over"
-- P06: "Two hundred dollars ($200) ... 26 miles per hour or more over the posted speed limit, unless paragraph (4) applies."
-- P07: "Five hundred dollars ($500) for driving at a speed of 100 miles per hour or more."
-- P08: "A civil penalty shall not be assessed against an authorized emergency vehicle."
-- P09: "issued to the registered owner of the vehicle within 15 calendar days of the date of the violation."
-- P18: stolen-vehicle report with affidavit: "shall not subject the registered owner to a civil violation."
-- P28: "A person shall not be assessed a civil penalty if they are subject to criminal penalties for the same act."
-- The $500 tier applies only to a vehicle already 11 or more over (P02).
def civilPenaltyCents (c : Case) : Nat :=
  if !c.recordedByAuthorizedSystem || c.authorizedEmergencyVehicle
      || c.subjectToCriminalPenaltiesSameAct || decide (c.daysToIssueNotice > 15)
      || !inOperatingPeriod c || !mobileAllowed c
      || decide (c.affidavit = AffidavitProof.stolenPoliceReport) then 0
  else if decide (c.speedMph < c.limitMph + 11) then 0
  else if decide (c.speedMph ≥ 100) then 50000
  else if decide (c.speedMph ≥ c.limitMph + 26) then 20000
  else if decide (c.speedMph ≥ c.limitMph + 16) then 10000
  else 5000

/-- Who is liable for the penalty after the affidavit of nonliability rules (P17, P18). Ignores the amount. -/
-- P17: with a rental/lease agreement the processing agency "shall serve or mail a notice of violation to
-- the renter or lessee".
-- P18: with a police report of theft the agency "shall not subject the registered owner to a civil violation".
def liableParty (c : Case) : Liable :=
  match c.affidavit with
  | AffidavitProof.none => Liable.registeredOwner
  | AffidavitProof.rentalAgreement => Liable.renterOrLessee
  | AffidavitProof.stolenPoliceReport => Liable.nobody

#guard civilPenaltyCents ({ speedMph := 60, limitMph := 50 } : Case) == 0
#guard civilPenaltyCents ({ speedMph := 61, limitMph := 50 } : Case) == 5000
#guard civilPenaltyCents ({ speedMph := 65, limitMph := 50 } : Case) == 5000
#guard civilPenaltyCents ({ speedMph := 66, limitMph := 50 } : Case) == 10000
#guard civilPenaltyCents ({ speedMph := 75, limitMph := 50 } : Case) == 10000
#guard civilPenaltyCents ({ speedMph := 76, limitMph := 50 } : Case) == 20000
#guard civilPenaltyCents ({ speedMph := 99, limitMph := 50 } : Case) == 20000
#guard civilPenaltyCents ({ speedMph := 100, limitMph := 50 } : Case) == 50000
#guard civilPenaltyCents ({ speedMph := 100, limitMph := 90 } : Case) == 0
#guard civilPenaltyCents ({ speedMph := 61, limitMph := 50, authorizedEmergencyVehicle := true } : Case) == 0
#guard civilPenaltyCents ({ speedMph := 61, limitMph := 50, subjectToCriminalPenaltiesSameAct := true } : Case) == 0
#guard civilPenaltyCents ({ speedMph := 61, limitMph := 50, daysToIssueNotice := 15 } : Case) == 5000
#guard civilPenaltyCents ({ speedMph := 61, limitMph := 50, daysToIssueNotice := 16 } : Case) == 0
#guard civilPenaltyCents ({ speedMph := 61, limitMph := 50, recordedByAuthorizedSystem := false } : Case) == 0
#guard civilPenaltyCents ({ speedMph := 61, limitMph := 50, affidavit := AffidavitProof.stolenPoliceReport } : Case) == 0
#guard civilPenaltyCents ({ speedMph := 61, limitMph := 50, affidavit := AffidavitProof.rentalAgreement } : Case) == 5000
#guard civilPenaltyCents ({ speedMph := 61, limitMph := 50, violationDate := { year := 2029, month := 12, day := 31 } } : Case) == 5000
#guard civilPenaltyCents ({ speedMph := 61, limitMph := 50, violationDate := { year := 2030, month := 1, day := 1 } } : Case) == 0
#guard civilPenaltyCents ({ speedMph := 61, limitMph := 50, systemStartDate := { year := 2028 }, violationDate := { year := 2031, month := 12, day := 31 } } : Case) == 5000
#guard civilPenaltyCents ({ speedMph := 61, limitMph := 50, systemStartDate := { year := 2028 }, violationDate := { year := 2032, month := 1, day := 1 } } : Case) == 0
#guard civilPenaltyCents ({ speedMph := 61, limitMph := 50, mobileSystem := true } : Case) == 0
#guard civilPenaltyCents ({ speedMph := 61, limitMph := 50, mobileSystem := true, mobileKeptAtFixedLocation := true } : Case) == 5000
#guard civilPenaltyCents ({ speedMph := 61, limitMph := 50, mobileSystem := true, firstFixedInstallDate := some { year := 2025, month := 6, day := 1 }, violationDate := { year := 2027, month := 6, day := 1 } } : Case) == 5000
#guard civilPenaltyCents ({ speedMph := 61, limitMph := 50, mobileSystem := true, firstFixedInstallDate := some { year := 2025, month := 6, day := 1 }, violationDate := { year := 2027, month := 5, day := 31 } } : Case) == 0
#guard liableParty ({} : Case) == Liable.registeredOwner
#guard liableParty ({ affidavit := AffidavitProof.rentalAgreement } : Case) == Liable.renterOrLessee
#guard liableParty ({ affidavit := AffidavitProof.stolenPoliceReport } : Case) == Liable.nobody

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 10 over, no penalty (P02 P04): under 11 mph over: not in any penalty band
#guard (civilPenaltyCents {speedMph := 75, limitMph := 65} == 0)

-- 11 over (P04): 11 to 15 over: $50
#guard (civilPenaltyCents {speedMph := 76, limitMph := 65} == 5000)

-- 15 over (P04): 15 is top of the $50 band
#guard (civilPenaltyCents {speedMph := 80, limitMph := 65} == 5000)

-- 16 over (P05): 16 to 25 over: $100
#guard (civilPenaltyCents {speedMph := 81, limitMph := 65} == 10000)

-- 25 over (P05): 25 is top of the $100 band
#guard (civilPenaltyCents {speedMph := 90, limitMph := 65} == 10000)

-- 26 over (P06): 26 or more over: $200
#guard (civilPenaltyCents {speedMph := 91, limitMph := 65} == 20000)

-- 99 mph, 34 over (P06 P07): under 100 mph so paragraph (4) does not apply
#guard (civilPenaltyCents {speedMph := 99, limitMph := 65} == 20000)

-- 100 mph (P06 P07): 100 mph or more: $500 instead of $200
#guard (civilPenaltyCents {speedMph := 100, limitMph := 65} == 50000)

-- 120 mph (P07): 100 mph or more: $500
#guard (civilPenaltyCents {speedMph := 120, limitMph := 65} == 50000)

-- emergency vehicle (P08): no penalty against authorized emergency vehicle
#guard (civilPenaltyCents {speedMph := 80, limitMph := 65, authorizedEmergencyVehicle := true} == 0)

-- criminal penalties same act (P28): no civil penalty if subject to criminal penalties for the same act
#guard (civilPenaltyCents {speedMph := 100, limitMph := 65, subjectToCriminalPenaltiesSameAct := true} == 0)

-- notice issued day 15 (P09 P04): within 15 calendar days
#guard (civilPenaltyCents {speedMph := 80, limitMph := 65, daysToIssueNotice := 15} == 5000)

-- notice issued day 16 (P09): notice must be issued within 15 calendar days
#guard (civilPenaltyCents {speedMph := 80, limitMph := 65, daysToIssueNotice := 16} == 0)

-- system not authorized (P01): civil penalty applies only to violations recorded by an authorized system
#guard (civilPenaltyCents {speedMph := 80, limitMph := 65, recordedByAuthorizedSystem := false} == 0)

-- stolen vehicle affidavit (P18): registered owner not subject to civil violation
#guard (civilPenaltyCents {speedMph := 80, limitMph := 65, affidavit := AffidavitProof.stolenPoliceReport} == 0)

-- rental affidavit same amount (P17 P05): 20 over: $100, notice goes to renter
#guard (civilPenaltyCents {speedMph := 85, limitMph := 65, affidavit := AffidavitProof.rentalAgreement} == 10000)

-- more than five years after start (P29): system may only operate five years
#guard (civilPenaltyCents {speedMph := 80, limitMph := 65, systemStartDate := {year := 2025, month := 1, day := 1}, violationDate := {year := 2030, month := 6, day := 1}} == 0)

-- after Jan 1 2032 within five years (P29): January 1, 2032 is sooner than five years
#guard (civilPenaltyCents {speedMph := 80, limitMph := 65, systemStartDate := {year := 2028, month := 1, day := 1}, violationDate := {year := 2032, month := 6, day := 1}} == 0)

-- mobile used under two years after first fixed (P20): mobile systems not used until two years after first fixed installation
#guard (civilPenaltyCents {speedMph := 80, limitMph := 65, mobileSystem := true, firstFixedInstallDate := some ({year := 2025, month := 1, day := 1} : Date), violationDate := {year := 2025, month := 6, day := 1}} == 0)

-- mobile kept at fixed location (P20 P04): exception for mobile system kept at fixed location
#guard (civilPenaltyCents {speedMph := 80, limitMph := 65, mobileSystem := true, mobileKeptAtFixedLocation := true, firstFixedInstallDate := some ({year := 2025, month := 1, day := 1} : Date), violationDate := {year := 2025, month := 6, day := 1}} == 5000)

-- mobile three years after first fixed (P20 P04): more than two years after first fixed installation
#guard (civilPenaltyCents {speedMph := 80, limitMph := 65, mobileSystem := true, firstFixedInstallDate := some ({year := 2025, month := 1, day := 1} : Date), violationDate := {year := 2028, month := 1, day := 1}} == 5000)

-- liable: no affidavit (P02 P09): notice issued to registered owner
#guard (liableParty {speedMph := 80, limitMph := 65} == Liable.registeredOwner)

-- liable: rental affidavit (P17): notice served on renter or lessee
#guard (liableParty {speedMph := 80, limitMph := 65, affidavit := AffidavitProof.rentalAgreement} == Liable.renterOrLessee)

-- liable: stolen affidavit (P18): registered owner not subject to civil violation
#guard (liableParty {speedMph := 80, limitMph := 65, affidavit := AffidavitProof.stolenPoliceReport} == Liable.nobody)

end CaliforniaLaw.VEH.S22436
