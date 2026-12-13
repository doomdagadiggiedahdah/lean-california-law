/-!
# Vehicle Code § 22511.57

Status: **passed**

## The law

Stats. 2011, Ch. 341, Sec. 3 (SB 565, 2011-12 session). In force from 2012-01-01.

**P01** A local authority may, by ordinance or resolution, prohibit or restrict the parking or standing of a vehicle on streets or highways or in a parking stall or space in a privately or publicly owned or operated offstreet parking facility within its jurisdiction when the vehicle displays, in order to obtain special parking privileges, a distinguishing placard or special license plate, issued pursuant to Section 5007, 22511.55, or
22511.59, and any of the following conditions are met:

**P02** (a) The records of the Department of Motor Vehicles for the identification number assigned to the placard or license plate indicate that the placard or license plate has been reported as lost, stolen, surrendered, canceled, revoked, or expired, or was issued to a person who has been reported as deceased for a period exceeding 60 days.

**P03** (b) The placard or license plate is displayed on a vehicle that is not being used to transport, and is not in the reasonable proximity of, the person to whom the license plate or placard was issued or a person who is authorized to be transported in the vehicle displaying that placard or license plate.

**P04** (c) The placard or license plate is counterfeit, forged, altered, or mutilated.
-/

/-!
## Choices made where the text is open

- In (a), does "for a period exceeding 60 days" apply only to the deceased clause, or to every reported status (lost, stolen, and so on)? I applied it to the deceased clause only. The header has no field for how long the other statuses have been reported.
- In (b), I read "is not being used to transport, and is not in the reasonable proximity of" as needing both to be absent. Please confirm.
- "Reasonable proximity" is left to the supplied fact, since a court would decide it.
-/

/-!
## Points a checker marked as unclear or missing

- In P02, 'for a period exceeding 60 days' could grammatically attach to every listed status (lost, stolen, etc.) and not only to the deceased clause. The code attaches it only to the deceased clause, which is the plainer reading.
- P02 'exceeding 60 days' is modelled as strictly greater than 60, so 60 days does not qualify and 61 does. That matches the words.
-/

namespace CaliforniaLaw.VEH.S22511_57

/-- Which section issued the placard or plate (P01). -/
inductive IssuingSection where
  /-- Vehicle Code 5007. -/
  | s5007
  /-- Vehicle Code 22511.55. -/
  | s22511_55
  /-- Vehicle Code 22511.59. -/
  | s22511_59
  /-- Any other source. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a vehicle displaying a disabled-type placard or special plate (VEH 22511.57). -/
structure Case where
  /-- P01: the vehicle displays the placard or plate in order to obtain special parking privileges. -/
  displaysToObtainSpecialPrivileges : Bool := false
  /-- P01: the section under which the placard or plate was issued. -/
  issuedUnder : IssuingSection := IssuingSection.other
  /-- P02: DMV records for the identification number show it reported lost. -/
  reportedLost : Bool := false
  /-- P02: DMV records show it reported stolen. -/
  reportedStolen : Bool := false
  /-- P02: DMV records show it surrendered. -/
  reportedSurrendered : Bool := false
  /-- P02: DMV records show it canceled. -/
  reportedCanceled : Bool := false
  /-- P02: DMV records show it revoked. -/
  reportedRevoked : Bool := false
  /-- P02: DMV records show it expired. -/
  reportedExpired : Bool := false
  /-- P02: DMV records show it was issued to a person reported as deceased. -/
  issuedToDeceasedPerson : Bool := false
  /-- P02: days since the holder was reported deceased (only meaningful if issuedToDeceasedPerson). -/
  daysSinceReportedDeceased : Nat := 0
  /-- P03: the vehicle is being used to transport the person the placard or plate was issued to, or a person authorized to be transported. -/
  transportingAuthorizedPerson : Bool := false
  /-- P03: the vehicle is in reasonable proximity of such a person. -/
  inReasonableProximityOfAuthorizedPerson : Bool := false
  /-- P04: the placard or plate is counterfeit. -/
  counterfeit : Bool := false
  /-- P04: forged. -/
  forged : Bool := false
  /-- P04: altered. -/
  altered : Bool := false
  /-- P04: mutilated. -/
  mutilated : Bool := false
  deriving DecidableEq, Repr

-- P01: "issued pursuant to Section 5007, 22511.55, or 22511.59"
def issuedUnderListed (c : Case) : Bool :=
  match c.issuedUnder with
  | IssuingSection.other => false
  | _ => true

-- P02: "reported as lost, stolen, surrendered, canceled, revoked, or expired, or was issued to a person who has
-- been reported as deceased for a period exceeding 60 days."
-- Plainest reading: "for a period exceeding 60 days" attaches only to the deceased clause (see the open points above).
def recordsCondition (c : Case) : Bool :=
  c.reportedLost || c.reportedStolen || c.reportedSurrendered || c.reportedCanceled ||
    c.reportedRevoked || c.reportedExpired ||
    (c.issuedToDeceasedPerson && decide (c.daysSinceReportedDeceased > 60))

-- P03: "not being used to transport, and is not in the reasonable proximity of, the person ... or a person who is
-- authorized to be transported": both must be absent.
def notWithAuthorizedPerson (c : Case) : Bool :=
  !c.transportingAuthorizedPerson && !c.inReasonableProximityOfAuthorizedPerson

-- P04: "counterfeit, forged, altered, or mutilated."
def tamperedCondition (c : Case) : Bool :=
  c.counterfeit || c.forged || c.altered || c.mutilated

-- P01: "A local authority may ... prohibit or restrict ... when the vehicle displays, in order to obtain special
-- parking privileges, a distinguishing placard or special license plate, issued pursuant to Section 5007,
-- 22511.55, or 22511.59, and any of the following conditions are met"
def localAuthorityMayRestrict (c : Case) : Bool :=
  c.displaysToObtainSpecialPrivileges && issuedUnderListed c &&
    (recordsCondition c || notWithAuthorizedPerson c || tamperedCondition c)

#guard localAuthorityMayRestrict { displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s5007, reportedLost := true, transportingAuthorizedPerson := true } == true
#guard localAuthorityMayRestrict { displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s5007, transportingAuthorizedPerson := true } == false
#guard localAuthorityMayRestrict { displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s22511_55, issuedToDeceasedPerson := true, daysSinceReportedDeceased := 60, transportingAuthorizedPerson := true } == false
#guard localAuthorityMayRestrict { displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s22511_59, issuedToDeceasedPerson := true, daysSinceReportedDeceased := 61, transportingAuthorizedPerson := true } == true
#guard localAuthorityMayRestrict { displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s5007 } == true
#guard localAuthorityMayRestrict { displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s5007, inReasonableProximityOfAuthorizedPerson := true } == false
#guard localAuthorityMayRestrict { displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s5007, inReasonableProximityOfAuthorizedPerson := true, mutilated := true } == true
#guard localAuthorityMayRestrict { displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.other, counterfeit := true } == false
#guard localAuthorityMayRestrict { displaysToObtainSpecialPrivileges := false, issuedUnder := IssuingSection.s5007, counterfeit := true } == false
#guard localAuthorityMayRestrict { displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s5007, transportingAuthorizedPerson := true, reportedExpired := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing shown (P01): not displayed for privileges, not issued under the listed sections, no condition
#guard (localAuthorityMayRestrict ({transportingAuthorizedPerson := true} : Case) == false)

-- 5007 placard reported lost (P01 P02): listed section, displayed for privileges, reported lost
#guard (localAuthorityMayRestrict ({displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s5007, reportedLost := true, transportingAuthorizedPerson := true} : Case) == true)

-- lost but not displayed for privileges (P01): P01 requires display in order to obtain special parking privileges
#guard (localAuthorityMayRestrict ({displaysToObtainSpecialPrivileges := false, issuedUnder := IssuingSection.s5007, reportedLost := true, transportingAuthorizedPerson := true} : Case) == false)

-- lost but issued under other section (P01): only placards/plates issued under 5007, 22511.55 or 22511.59
#guard (localAuthorityMayRestrict ({displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.other, reportedLost := true, counterfeit := true} : Case) == false)

-- 22511.55 reported stolen (P01 P02): stolen is listed
#guard (localAuthorityMayRestrict ({displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s22511_55, reportedStolen := true, transportingAuthorizedPerson := true} : Case) == true)

-- 22511.59 reported expired (P01 P02): expired is listed
#guard (localAuthorityMayRestrict ({displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s22511_59, reportedExpired := true, transportingAuthorizedPerson := true} : Case) == true)

-- surrendered (P02): surrendered is listed
#guard (localAuthorityMayRestrict ({displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s5007, reportedSurrendered := true, transportingAuthorizedPerson := true} : Case) == true)

-- canceled (P02): canceled is listed
#guard (localAuthorityMayRestrict ({displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s5007, reportedCanceled := true, transportingAuthorizedPerson := true} : Case) == true)

-- revoked (P02): revoked is listed
#guard (localAuthorityMayRestrict ({displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s5007, reportedRevoked := true, transportingAuthorizedPerson := true} : Case) == true)

-- deceased 60 days (P02): must exceed 60 days; 60 does not exceed
#guard (localAuthorityMayRestrict ({displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s5007, issuedToDeceasedPerson := true, daysSinceReportedDeceased := 60, transportingAuthorizedPerson := true} : Case) == false)

-- deceased 61 days (P02): 61 exceeds 60
#guard (localAuthorityMayRestrict ({displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s5007, issuedToDeceasedPerson := true, daysSinceReportedDeceased := 61, transportingAuthorizedPerson := true} : Case) == true)

-- deceased 59 days (P02): 59 does not exceed 60
#guard (localAuthorityMayRestrict ({displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s22511_55, issuedToDeceasedPerson := true, daysSinceReportedDeceased := 59, inReasonableProximityOfAuthorizedPerson := true} : Case) == false)

-- no authorized person transported or nearby (P03): neither transporting nor near the authorized person
#guard (localAuthorityMayRestrict ({displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s5007, transportingAuthorizedPerson := false, inReasonableProximityOfAuthorizedPerson := false} : Case) == true)

-- transporting authorized person (P03): P03 needs both: not transporting and not near
#guard (localAuthorityMayRestrict ({displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s5007, transportingAuthorizedPerson := true, inReasonableProximityOfAuthorizedPerson := false} : Case) == false)

-- near authorized person only (P03): in reasonable proximity, so P03 not met
#guard (localAuthorityMayRestrict ({displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s22511_59, transportingAuthorizedPerson := false, inReasonableProximityOfAuthorizedPerson := true} : Case) == false)

-- counterfeit while transporting (P04): counterfeit is enough by itself
#guard (localAuthorityMayRestrict ({displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s5007, counterfeit := true, transportingAuthorizedPerson := true} : Case) == true)

-- forged (P04): forged is listed
#guard (localAuthorityMayRestrict ({displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s5007, forged := true, inReasonableProximityOfAuthorizedPerson := true} : Case) == true)

-- altered (P04): altered is listed
#guard (localAuthorityMayRestrict ({displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s22511_55, altered := true, transportingAuthorizedPerson := true} : Case) == true)

-- mutilated (P04): mutilated is listed
#guard (localAuthorityMayRestrict ({displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s22511_59, mutilated := true, transportingAuthorizedPerson := true} : Case) == true)

-- deceased 60 days but not near holder (P02 P03): P02 not met at 60 days, but P03 is (no authorized person transported or near)
#guard (localAuthorityMayRestrict ({displaysToObtainSpecialPrivileges := true, issuedUnder := IssuingSection.s5007, issuedToDeceasedPerson := true, daysSinceReportedDeceased := 60} : Case) == true)

end CaliforniaLaw.VEH.S22511_57
