/-!
# Vehicle Code § 23576

Status: **passed**

## The law

Stats. 2025, Ch. 689, Sec. 27 (AB 366, 2025-26 session). In force from 2026-01-01.

**P01** (a) Notwithstanding Sections 13352, 13352.1, 13353.6, 13353.75, 23573, 23575, 23575.3, and 23700, if a person is required to operate a motor vehicle in the course and scope of their employment and if the vehicle is owned by the employer, the person may operate that vehicle without installation of a functioning, certified approved ignition interlock device if the employer has been notified by the person that the person’s driving privilege has been restricted pursuant to Section 13352, 13352.1, 13353.6, 13353.75, 23573, 23575, 23575.3, or 23700 and if the person has proof of that notification in
their possession, or if the notice, or a facsimile copy thereof, is with the vehicle.

**P02** (b) A motor vehicle owned by a business entity that is all or partly owned or controlled by a person otherwise subject to Section 13352, 13352.1, 13353.6, 13353.75, 23573, 23575, 23575.3, or 23700, is not a motor vehicle owned by the employer subject to the exemption in subdivision (a).

**P03** (c) This section shall become operative on January 1, 2019.

**P04** (d) This section shall remain in effect only until January 1, 2033, and as of that date is repealed, unless a later enacted statute, that is
enacted before January 1,
2033, deletes or extends that date.
-/

/-!
## Choices made where the text is open

- P01: "if the employer has been notified ... and if the person has proof of that notification in their possession, or if the notice ... is with the vehicle". I read it as notified AND (proof in possession OR notice with vehicle). The other reading is (notified AND proof) OR notice with vehicle, which would allow the exemption with the notice in the vehicle even when the employer was not notified. Which is intended?
- P04: the section is repealed "as of" 2033-01-01, so I treat 2033-01-01 as not covered and 2032-12-31 as covered. A later statute may extend the date; extensions are not modelled.
- "Operative January 1, 2019" is treated as in force on that day.
- The exemption lifts only the interlock installation requirement; other restrictions on the driving privilege are not modelled.
- P02 refers to a business entity "all or partly owned or controlled" by the restricted person; the single header field employerOwnedOrControlledByPerson stands for it.
- P01: "if the employer has been notified ... and if the person has proof ... in their possession, or if the notice ... is with the vehicle" — whether the notice-with-vehicle alternative also needs the employer to have been notified is unclear (employerNotified false, noticeIsWithVehicle true); left out.
- P01: a person whose privilege is not restricted under a listed section (restrictedUnderListedSection false) — whether the result is 1 (no device needed anyway) or 0 (exemption not applicable) is unclear; left out.
- P03 vs. enactment: this version was enacted in 2025 and in force from 2026-01-01, but (c) says operative January 1, 2019; whether it governs operation dates in 2019-2025 (e.g. exactly 2019-01-01) is unclear; left out.
-/

/-!
## Points a checker marked as unclear or missing

- In P01 the final 'or if the notice ... is with the vehicle' could be read as an alternative to the whole notification requirement. The code requires employer notification in all cases, with proof either in the person's possession or with the vehicle. 'The notice' presupposes that notice was given, so the code's reading is fair.
- P04 lets a later statute enacted before 2033-01-01 delete or extend the sunset date. The facts cannot express such a statute, so the code treats every date from 2033 on as outside the section.
-/

namespace CaliforniaLaw.VEH.S23576

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2026
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a driver whose driving privilege is restricted to require an ignition interlock device. -/
structure Case where
  /-- Date the vehicle is operated (P03, P04: section operative 2019-01-01 and repealed 2033-01-01 unless extended). -/
  operationDate : Date := {}
  /-- The driving privilege is restricted under Veh. Code 13352, 13352.1, 13353.6, 13353.75, 23573, 23575, 23575.3 or 23700 (P01). -/
  restrictedUnderListedSection : Bool := true
  /-- The person is required to operate a motor vehicle in the course and scope of their employment (P01). -/
  requiredToDriveForEmployment : Bool := false
  /-- The vehicle is owned by the employer (P01). -/
  ownedByEmployer : Bool := false
  /-- The employer is a business entity that is all or partly owned or controlled by the restricted person; the vehicle is then not an employer-owned vehicle for this exemption (P02). -/
  employerOwnedOrControlledByPerson : Bool := false
  /-- The employer has been notified by the person that the driving privilege is restricted (P01). -/
  employerNotified : Bool := false
  /-- The person has proof of that notification in their possession (P01). -/
  personHasProofOfNotice : Bool := false
  /-- The notice, or a facsimile copy, is with the vehicle (P01). -/
  noticeIsWithVehicle : Bool := false
  deriving DecidableEq, Repr

-- Helper: in force.
-- "(c) This section shall become operative on January 1, 2019." "(d) This section shall remain
-- in effect only until January 1, 2033, and as of that date is repealed, unless a later enacted
-- statute ... deletes or extends that date."
-- Reading: 2019-01-01 is in force; 2033-01-01 is repealed (year < 2033). Extensions are not modelled.
def inForce (d : Date) : Bool :=
  decide (2019 ≤ d.year) && decide (d.year < 2033)

/-- 1 if the person may operate the vehicle without a functioning certified ignition interlock device under this exemption, else 0. Does NOT cover other restrictions on the person's driving privilege. -/
-- "(a) ... if a person is required to operate a motor vehicle in the course and scope of their
-- employment and if the vehicle is owned by the employer, the person may operate that vehicle
-- without installation of a functioning, certified approved ignition interlock device if the
-- employer has been notified by the person that the person's driving privilege has been
-- restricted ... and if the person has proof of that notification in their possession, or if the
-- notice, or a facsimile copy thereof, is with the vehicle."
-- Reading: employer notified AND (proof in possession OR notice with vehicle); see the open points above.
-- "(b) A motor vehicle owned by a business entity that is all or partly owned or controlled by a
-- person otherwise subject to [the listed sections], is not a motor vehicle owned by the
-- employer subject to the exemption in subdivision (a)."
def mayOperateWithoutInterlock (c : Case) : Nat :=
  if inForce c.operationDate &&
     c.restrictedUnderListedSection &&
     c.requiredToDriveForEmployment &&
     c.ownedByEmployer &&
     !c.employerOwnedOrControlledByPerson &&
     c.employerNotified &&
     (c.personHasProofOfNotice || c.noticeIsWithVehicle)
  then 1 else 0

-- Tests
def okExemption : Case :=
  { operationDate := { year := 2026, month := 6, day := 1 }, requiredToDriveForEmployment := true,
    ownedByEmployer := true, employerNotified := true, personHasProofOfNotice := true }

#guard mayOperateWithoutInterlock okExemption == 1
#guard mayOperateWithoutInterlock { okExemption with operationDate := { year := 2018, month := 12, day := 31 } } == 0
#guard mayOperateWithoutInterlock { okExemption with operationDate := { year := 2019, month := 1, day := 1 } } == 1
#guard mayOperateWithoutInterlock { okExemption with operationDate := { year := 2032, month := 12, day := 31 } } == 1
#guard mayOperateWithoutInterlock { okExemption with operationDate := { year := 2033, month := 1, day := 1 } } == 0
#guard mayOperateWithoutInterlock { okExemption with employerOwnedOrControlledByPerson := true } == 0
#guard mayOperateWithoutInterlock { okExemption with personHasProofOfNotice := false,
                                                     noticeIsWithVehicle := true } == 1
#guard mayOperateWithoutInterlock { okExemption with personHasProofOfNotice := false } == 0
#guard mayOperateWithoutInterlock { okExemption with employerNotified := false } == 0
#guard mayOperateWithoutInterlock { okExemption with ownedByEmployer := false } == 0
#guard mayOperateWithoutInterlock { okExemption with requiredToDriveForEmployment := false } == 0
#guard mayOperateWithoutInterlock { okExemption with restrictedUnderListedSection := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met, proof in possession (P01): exemption conditions met
#guard (mayOperateWithoutInterlock {requiredToDriveForEmployment := true, ownedByEmployer := true, employerNotified := true, personHasProofOfNotice := true} == 1)

-- all met, notice with vehicle (P01): alternative: notice with vehicle
#guard (mayOperateWithoutInterlock {requiredToDriveForEmployment := true, ownedByEmployer := true, employerNotified := true, noticeIsWithVehicle := true} == 1)

-- both proof and notice (P01): either suffices
#guard (mayOperateWithoutInterlock {requiredToDriveForEmployment := true, ownedByEmployer := true, employerNotified := true, personHasProofOfNotice := true, noticeIsWithVehicle := true} == 1)

-- notified but no proof, no notice in vehicle (P01): proof or notice with vehicle needed
#guard (mayOperateWithoutInterlock {requiredToDriveForEmployment := true, ownedByEmployer := true, employerNotified := true} == 0)

-- not notified, no notice in vehicle (P01): employer not notified
#guard (mayOperateWithoutInterlock {requiredToDriveForEmployment := true, ownedByEmployer := true, employerNotified := false, personHasProofOfNotice := true} == 0)

-- not required to drive for work (P01): must be required in course of employment
#guard (mayOperateWithoutInterlock {requiredToDriveForEmployment := false, ownedByEmployer := true, employerNotified := true, personHasProofOfNotice := true} == 0)

-- vehicle not employer-owned (P01): vehicle must be owned by employer
#guard (mayOperateWithoutInterlock {requiredToDriveForEmployment := true, ownedByEmployer := false, employerNotified := true, personHasProofOfNotice := true} == 0)

-- employer owned by the person (P01 P02): (b) excludes entity owned/controlled by person
#guard (mayOperateWithoutInterlock {requiredToDriveForEmployment := true, ownedByEmployer := true, employerOwnedOrControlledByPerson := true, employerNotified := true, personHasProofOfNotice := true} == 0)

-- owned by person, notice in vehicle (P01 P02): (b) excludes regardless of notice
#guard (mayOperateWithoutInterlock {requiredToDriveForEmployment := true, ownedByEmployer := true, employerOwnedOrControlledByPerson := true, employerNotified := true, noticeIsWithVehicle := true} == 0)

-- day before repeal (P01 P04): still in effect
#guard (mayOperateWithoutInterlock {operationDate := {year := 2032, month := 12, day := 31}, requiredToDriveForEmployment := true, ownedByEmployer := true, employerNotified := true, personHasProofOfNotice := true} == 1)

-- repeal date (P04): in effect only until Jan 1 2033
#guard (mayOperateWithoutInterlock {operationDate := {year := 2033, month := 1, day := 1}, requiredToDriveForEmployment := true, ownedByEmployer := true, employerNotified := true, personHasProofOfNotice := true} == 0)

-- day after repeal (P04): repealed
#guard (mayOperateWithoutInterlock {operationDate := {year := 2033, month := 1, day := 2}, requiredToDriveForEmployment := true, ownedByEmployer := true, employerNotified := true, noticeIsWithVehicle := true} == 0)

-- before operative date (P03): operative Jan 1 2019
#guard (mayOperateWithoutInterlock {operationDate := {year := 2018, month := 12, day := 31}, requiredToDriveForEmployment := true, ownedByEmployer := true, employerNotified := true, personHasProofOfNotice := true} == 0)

-- mid 2030, notice in vehicle (P01 P04): in effect, conditions met
#guard (mayOperateWithoutInterlock {operationDate := {year := 2030, month := 6, day := 15}, requiredToDriveForEmployment := true, ownedByEmployer := true, employerNotified := true, noticeIsWithVehicle := true} == 1)

-- defaults (P01): no conditions met
#guard (mayOperateWithoutInterlock {} == 0)

end CaliforniaLaw.VEH.S23576
