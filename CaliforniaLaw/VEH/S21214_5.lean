/-!
# Vehicle Code § 21214.5

Status: **passed**

## The law

Stats. 2024, Ch. 1005, Sec. 1 (AB 1778, 2023-24 session). In force from 2025-01-01.

**P01** (a) This section shall be known, and may be cited, as the Marin Electric Bicycle Safety Pilot Program.

**P02** (b) A local authority within the County of Marin, or the County of Marin in unincorporated areas, may, by ordinance or resolution, prohibit a person under 16 years of age from operating a class 2 electric bicycle.

**P03** (c) A local authority within the County of Marin, or the County of Marin in unincorporated areas, may, by ordinance or resolution, require a person operating a class 2 electric bicycle to wear a bicycle helmet, as described in subdivision (b) of Section 21213.

**P04** (d) (1) An ordinance or resolution adopted pursuant to this section shall make a violation punishable by warning notices for the first 60 days after the prohibition comes into effect.

**P05** (2) An ordinance or resolution prohibiting a person under 16 years of age from operating a class 2 electric bicycle shall make, after the first 60 days the prohibition has been in effect, a violation an infraction punishable by a fine of twenty-five dollars ($25).

**P06** A record of the action shall not be transmitted to the court and a fee shall not be imposed upon a citation of this infraction if the parent or legal guardian of the person who violated the prohibition delivers proof to the issuing
agency within 120 days after the citation was issued that the person has completed an electric bicycle safety and training course pursuant to Section 894 of the Streets and Highways Code.

**P07** (3) An ordinance or resolution requiring a person operating a class 2 electric bicycle to wear a bicycle helmet shall make, after the first 60 days the prohibition has been in effect, a violation an infraction punishable by a fine of twenty-five dollars ($25).

**P08** A record of the action shall not be transmitted to the court and a fee shall not be imposed upon a citation of this infraction if the person who violated the requirement, or if that person is an unemancipated minor, their parent or guardian, delivers proof to the issuing agency within 120 days after the citation was issued that the person has a helmet meeting the requirements specified in subdivision (a) of Section 21212 and the person has completed a local bicycle safety course or a related safety
course, if one is available, as prescribed by authorities in the local jurisdiction.

**P09** (4) If the person who violates an ordinance or resolution adopted pursuant to this section is an unemancipated minor, the parent or legal guardian having control or custody of the minor shall be jointly and severally liable with the minor for the amount of any fine imposed pursuant to this subdivision.

**P10** (e) (1) If an ordinance or resolution is adopted pursuant to this section, the county shall, by January 1, 2028, submit a report to the
Legislature that includes all of the following:

**P11** (A) The total number of traffic stops initiated for violations.

**P12** (B) The results of the traffic stops, including whether a warning or citation was issued, property was seized, or an arrest was made.

**P13** (C) The number of times a person was stopped for allegedly operating a class 2 electric bicycle while under 16 years of age but was found to be over the age limit.

**P14** (D) If a warning or citation was issued, a description of the warning or the violation cited.

**P15** (E) If an arrest or traffic stop
was made, the offense cited by the officer for the arrest
or traffic stop and the perceived race or ethnicity, gender, and approximate age of the person stopped, provided that the identification of these characteristics is solely based on the observation and perception of the peace officer who initiated the traffic stop.

**P16** (F) The actions taken by a peace officer during the traffic stops, including, but not limited to, all of the following:

**P17** (i) Whether the peace officer asked for consent to search the person, and, if so, whether consent was provided.

**P18** (ii) Whether the peace officer searched the person or any property, and, if so, the basis for the search and the type of contraband or evidence discovered.

**P19** (iii) Whether the peace officer seized any property and, if so, the type of property that was seized and the basis for seizing the property.

**P20** (G) The number of times that a person under 16 years of age was operating an electric bicycle and was involved in a crash that resulted in a permanent, serious injury, as defined in Section 20001, or a fatality in the six months prior to the adoption of the ordinance or resolution, the cause of the crash, and the class of the electric bicycle that was being operated at the time of the crash.

**P21** (H) The number of times that a person under 16 years of age was operating an electric bicycle and was involved in a crash that resulted in a permanent, serious injury, as defined in Section 20001, or a fatality after the adoption of the ordinance or
resolution, the cause of the crash, and the class of the electric bicycle that was being operated at the time of the crash.

**P22** (2) A report submitted pursuant to this section shall be submitted in compliance with Section 9795 of the Government Code.

**P23** (f) A local authority or the County of Marin shall administer a public information campaign for at least 30 calendar days prior to the enactment of an ordinance or resolution pursuant to this section, including public announcements in major media outlets and press releases.

**P24** (g) This section shall become inoperative on January 1, 2029, and as of that date is repealed.
-/

/-!
## Choices made where the text is open

- "First 60 days": daysInEffect below 60 is treated as warning-only and 60 or more as fined. Whether day 60 itself is still a warning day depends on how days are counted; please confirm.
- P07 says "the prohibition" in the helmet paragraph; read as the helmet requirement's own 60-day period.
- The record/fee waiver is modelled only for citations after the warning period (daysInEffect >= 60), since warnings are not citations.
- P08 "if one is available": when a local course is available, completing it is required; when none is available, only the helmet proof is needed.
- P06 refers only to parent or legal guardian delivering proof for the under-16 prohibition; modelled via proofDeliveredByProperPerson, which cannot distinguish minor vs adult violators.
- P23 "enactment ... at least 30 calendar days": the campaign must also include public announcements and press releases; the header provides only a day count.
- P24: enactment in 2029 or later is treated as not allowed. The start date (2025-01-01) is not used as a lower bound on enactmentYear.
- P09 (parent joint liability) and the reporting duties (P10-P22) have no header function and are not modelled.
- Violation when daysInEffect is exactly 60: whether that is still within "the first 60 days" or after it depends on how days are counted.
- Whether a waiver can apply when the violation happened during the warning-only period (no citation could issue).
- Whether enactment before 2025 (before the section was in force) is allowed.
-/

/-!
## Points a checker marked as unclear or missing

- P04/P05 'first 60 days' is coded as daysInEffect < 60 being the warning period. If daysInEffect counts elapsed days (0 = first day), this is correct; if it counts the day number, day 60 is wrongly fined.
- P08 'if one is available' read as making the course needed only when one is available; fair reading.
- If daysInEffect were meant to count from 1 (the effective day = 1), then '<= 60' would be right. But the type allows 0 and the code treats 0 as a real in-effect day, which is why the counterexamples above are given.
- The waiver in citationRecordAndFeeWaived does not check whether the citation was for an infraction issued after the 60-day warning period. Since citations only exist after that period, this is harmless.
- audit 2 case 0: Reading 1: after 60 full days in effect, the first 60 days are over, so the $25 fine applies. Reading 2: a violation on the 60th day still falls within the first 60 days, so only a warning applies. The section does not say how to count the boundary day.
- audit 2 case 1: The helmet rule uses the same 60-day wording. Reading 1: after 60 full days in effect, the warning period has ended, so the fine is $25. Reading 2: day 60 is still one of the first 60 days, so only a warning applies. The text does not settle the boundary day.
- P09 joint and several liability of the parent or legal guardian with an unemancipated minor for the fine is not modeled. violatorIsUnemancipatedMinor is never used by any definition.
- Who must deliver proof is collapsed into one Bool, proofDeliveredByProperPerson. P06 (age ban) requires delivery by the parent or legal guardian specifically. P08 (helmet) requires the violator, or the parent or guardian if the violator is an unemancipated minor. The code never checks this against violatorIsUnemancipatedMinor or the rule kind.
- The vehicle class (class 2 only, P02/P03) and the operator's age (under 16 strictly, P02) are not facts. So the code can't tell whether a violation exists at all, e.g. a 16-year-old or a class 1 or class 3 e-bike.
- The county's reporting duty (P10-P22: report to the Legislature by 2028-01-01 with contents A-H, filed under Gov. Code 9795) is not modeled.
- For P23, the campaign must include announcements in major media outlets and press releases. Only the number of days is modeled.
-/

namespace CaliforniaLaw.VEH.S21214_5

/-- Kind of local rule adopted under this section (P02, P03). -/
inductive RuleKind where
  /-- Prohibits a person under 16 from operating a class 2 electric bicycle (P02). -/
  | underSixteenProhibition
  /-- Requires a helmet for a person operating a class 2 electric bicycle (P03). -/
  | helmetRequirement
  deriving DecidableEq, Repr

/-- Facts about a violation of a Marin County local ordinance or resolution (Vehicle Code 21214.5). -/
structure Case where
  /-- Kind of rule violated (P02, P03). -/
  rule : RuleKind := RuleKind.underSixteenProhibition
  /-- Days the prohibition or requirement had been in effect when the violation occurred (P04, P05, P07). -/
  daysInEffect : Nat := 0
  /-- The violator is an unemancipated minor (P08, P09). -/
  violatorIsUnemancipatedMinor : Bool := false
  /-- Days from citation issuance until proof was delivered to the issuing agency; none if no proof delivered (P06, P08). -/
  daysToProof : Option Nat := none
  /-- The proof shows completion of an electric bicycle safety and training course under Streets and Highways Code 894 (P06). -/
  proofOfEbikeSafetyCourse : Bool := false
  /-- The proof shows a helmet meeting Section 21212(a) requirements (P08). -/
  proofOfCompliantHelmet : Bool := false
  /-- A local bicycle safety course or related safety course is available (P08). -/
  localSafetyCourseAvailable : Bool := false
  /-- The proof shows completion of the local safety course (P08). -/
  proofOfLocalSafetyCourse : Bool := false
  /-- The person delivering proof is the violator, or for an unemancipated minor, the parent or guardian (P06, P08). -/
  proofDeliveredByProperPerson : Bool := true
  /-- The local authority is within, or is, the County of Marin (P02, P03). -/
  inMarinCounty : Bool := true
  /-- Days of public information campaign (announcements and press releases) before enactment (P23). -/
  publicCampaignDays : Nat := 0
  /-- Year of enactment of the ordinance or resolution (P24). -/
  enactmentYear : Nat := 2025
  deriving DecidableEq, Repr

/-- Fine in cents for the violation: 0 during the first 60 days (warning only), 2500 afterward (P04, P05, P07). Does not cover waiver of fee or parent liability. -/
-- "shall make a violation punishable by warning notices for the first 60 days after the
-- prohibition comes into effect." / "after the first 60 days ... a violation an infraction
-- punishable by a fine of twenty-five dollars ($25)."
-- Reading: day count 60 or less is still in the first 60 days (warning); 61 or more is fined.
def fineCents (c : Case) : Nat :=
  if c.daysInEffect ≤ 60 then 0 else 2500

/-- True if no record is sent to the court and no fee is imposed on the citation, because timely qualifying proof was delivered (P06, P08). -/
-- P06: "A record of the action shall not be transmitted to the court and a fee shall not be
-- imposed upon a citation of this infraction if the parent or legal guardian ... delivers proof
-- to the issuing agency within 120 days after the citation was issued that the person has
-- completed an electric bicycle safety and training course".
-- P08: "... proof ... that the person has a helmet meeting the requirements ... and the person
-- has completed a local bicycle safety course or a related safety course, if one is available".
-- Reading: "if one is available" qualifies only the course; the helmet is always required.
-- "Within 120 days" includes day 120. Not gated on the 60-day warning period.
def citationRecordAndFeeWaived (c : Case) : Bool :=
  match c.daysToProof with
  | none => false
  | some d =>
    decide (d ≤ 120) && c.proofDeliveredByProperPerson &&
      (match c.rule with
       | RuleKind.underSixteenProhibition => c.proofOfEbikeSafetyCourse
       | RuleKind.helmetRequirement =>
           c.proofOfCompliantHelmet &&
             (!c.localSafetyCourseAvailable || c.proofOfLocalSafetyCourse))

/-- True if the local authority may validly enact such an ordinance or resolution (P02, P03, P23, P24). -/
-- P02/P03: "A local authority within the County of Marin, or the County of Marin in
-- unincorporated areas, may, by ordinance or resolution, prohibit ... / require ...".
-- P23: "shall administer a public information campaign for at least 30 calendar days prior to
-- the enactment".
-- P24: "shall become inoperative on January 1, 2029, and as of that date is repealed."
-- In force from 2025-01-01, so enactment year must be 2025 to 2028.
def mayEnact (c : Case) : Bool :=
  c.inMarinCounty && decide (30 ≤ c.publicCampaignDays) &&
    decide (2025 ≤ c.enactmentYear) && decide (c.enactmentYear < 2029)

#guard fineCents { daysInEffect := 0 } = 0
#guard fineCents { daysInEffect := 60 } = 0
#guard fineCents { daysInEffect := 61 } = 2500
#guard fineCents { rule := RuleKind.helmetRequirement, daysInEffect := 59 } = 0
#guard fineCents { rule := RuleKind.helmetRequirement, daysInEffect := 100 } = 2500
#guard citationRecordAndFeeWaived { daysToProof := some 120, proofOfEbikeSafetyCourse := true } = true
#guard citationRecordAndFeeWaived { daysToProof := some 121, proofOfEbikeSafetyCourse := true } = false
#guard citationRecordAndFeeWaived { daysToProof := none, proofOfEbikeSafetyCourse := true } = false
#guard citationRecordAndFeeWaived { daysToProof := some 10 } = false
#guard citationRecordAndFeeWaived { rule := RuleKind.helmetRequirement, daysToProof := some 5, proofOfCompliantHelmet := true } = true
#guard citationRecordAndFeeWaived { rule := RuleKind.helmetRequirement, daysToProof := some 5, proofOfCompliantHelmet := true, localSafetyCourseAvailable := true } = false
#guard citationRecordAndFeeWaived { rule := RuleKind.helmetRequirement, daysToProof := some 5, proofOfCompliantHelmet := true, localSafetyCourseAvailable := true, proofOfLocalSafetyCourse := true } = true
#guard citationRecordAndFeeWaived { rule := RuleKind.helmetRequirement, daysToProof := some 5, localSafetyCourseAvailable := false } = false
#guard mayEnact { publicCampaignDays := 30 } = true
#guard mayEnact { publicCampaignDays := 29 } = false
#guard mayEnact { publicCampaignDays := 30, enactmentYear := 2028 } = true
#guard mayEnact { publicCampaignDays := 30, enactmentYear := 2029 } = false
#guard mayEnact { publicCampaignDays := 30, inMarinCounty := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- prohibition day 0 warning (P04): warning notices for first 60 days
#guard (fineCents {rule := RuleKind.underSixteenProhibition, daysInEffect := 0} == 0)

-- prohibition 59 days warning (P04): within first 60 days
#guard (fineCents {rule := RuleKind.underSixteenProhibition, daysInEffect := 59} == 0)

-- prohibition 61 days fine (P05): after first 60 days, $25 fine
#guard (fineCents {rule := RuleKind.underSixteenProhibition, daysInEffect := 61} == 2500)

-- helmet 59 days warning (P04): within first 60 days
#guard (fineCents {rule := RuleKind.helmetRequirement, daysInEffect := 59} == 0)

-- helmet 61 days fine (P07): after first 60 days, $25 fine
#guard (fineCents {rule := RuleKind.helmetRequirement, daysInEffect := 61} == 2500)

-- helmet 365 days fine (P07): fine is $25 regardless of how long after
#guard (fineCents {rule := RuleKind.helmetRequirement, daysInEffect := 365} == 2500)

-- prohibition proof at 120 days (P06): within 120 days, course completed
#guard (citationRecordAndFeeWaived {rule := RuleKind.underSixteenProhibition, daysInEffect := 100, violatorIsUnemancipatedMinor := true, daysToProof := some 120, proofOfEbikeSafetyCourse := true} == true)

-- prohibition proof at 121 days (P06): late proof
#guard (citationRecordAndFeeWaived {rule := RuleKind.underSixteenProhibition, daysInEffect := 100, violatorIsUnemancipatedMinor := true, daysToProof := some 121, proofOfEbikeSafetyCourse := true} == false)

-- prohibition proof at 119 days (P06): within 120 days
#guard (citationRecordAndFeeWaived {rule := RuleKind.underSixteenProhibition, daysInEffect := 100, violatorIsUnemancipatedMinor := true, daysToProof := some 119, proofOfEbikeSafetyCourse := true} == true)

-- prohibition no proof (P06): no proof delivered
#guard (citationRecordAndFeeWaived {rule := RuleKind.underSixteenProhibition, daysInEffect := 100, violatorIsUnemancipatedMinor := true, daysToProof := none, proofOfEbikeSafetyCourse := true} == false)

-- prohibition helmet proof only (P06): prohibition waiver needs e-bike safety course under S&H 894
#guard (citationRecordAndFeeWaived {rule := RuleKind.underSixteenProhibition, daysInEffect := 100, violatorIsUnemancipatedMinor := true, daysToProof := some 30, proofOfEbikeSafetyCourse := false, proofOfCompliantHelmet := true, proofOfLocalSafetyCourse := true} == false)

-- prohibition wrong person delivers (P06): parent or legal guardian must deliver
#guard (citationRecordAndFeeWaived {rule := RuleKind.underSixteenProhibition, daysInEffect := 100, violatorIsUnemancipatedMinor := true, daysToProof := some 30, proofOfEbikeSafetyCourse := true, proofDeliveredByProperPerson := false} == false)

-- helmet proof, no course available (P08): course required only if one is available
#guard (citationRecordAndFeeWaived {rule := RuleKind.helmetRequirement, daysInEffect := 100, daysToProof := some 30, proofOfCompliantHelmet := true, localSafetyCourseAvailable := false} == true)

-- helmet proof and course completed (P08): helmet and available course, within 120 days
#guard (citationRecordAndFeeWaived {rule := RuleKind.helmetRequirement, daysInEffect := 100, daysToProof := some 120, proofOfCompliantHelmet := true, localSafetyCourseAvailable := true, proofOfLocalSafetyCourse := true} == true)

-- helmet proof, available course not completed (P08): available course must be completed
#guard (citationRecordAndFeeWaived {rule := RuleKind.helmetRequirement, daysInEffect := 100, daysToProof := some 30, proofOfCompliantHelmet := true, localSafetyCourseAvailable := true, proofOfLocalSafetyCourse := false} == false)

-- course but no helmet (P08): helmet proof required
#guard (citationRecordAndFeeWaived {rule := RuleKind.helmetRequirement, daysInEffect := 100, daysToProof := some 30, proofOfCompliantHelmet := false, localSafetyCourseAvailable := true, proofOfLocalSafetyCourse := true} == false)

-- helmet rule late proof (P08): more than 120 days
#guard (citationRecordAndFeeWaived {rule := RuleKind.helmetRequirement, daysInEffect := 100, daysToProof := some 121, proofOfCompliantHelmet := true, localSafetyCourseAvailable := false} == false)

-- helmet rule e-bike course only (P08): helmet proof required for helmet violation
#guard (citationRecordAndFeeWaived {rule := RuleKind.helmetRequirement, daysInEffect := 100, daysToProof := some 30, proofOfEbikeSafetyCourse := true, proofOfCompliantHelmet := false} == false)

-- campaign 30 days (P23): at least 30 calendar days
#guard (mayEnact {publicCampaignDays := 30, enactmentYear := 2025} == true)

-- campaign 29 days (P23): less than 30 days
#guard (mayEnact {publicCampaignDays := 29, enactmentYear := 2025} == false)

-- campaign 31 days in 2028 (P23 P24): before inoperative date
#guard (mayEnact {publicCampaignDays := 31, enactmentYear := 2028} == true)

-- enacted 2029 (P24): inoperative and repealed January 1, 2029
#guard (mayEnact {publicCampaignDays := 30, enactmentYear := 2029} == false)

-- outside Marin (P02 P03): only Marin authorities
#guard (mayEnact {inMarinCounty := false, publicCampaignDays := 30, enactmentYear := 2025} == false)

-- no campaign (P23): 0 days of campaign
#guard (mayEnact {} == false)

-- audit 1 case 0 (whole section): The power to enact comes only from this section, which was not in force until 2025-01-01, so no ordinance could be validly enacted under it in 2024. The 30-day campaign is met, but the section did not yet grant the power, so mayEnact is false. The other side's best argument is that the enabling text names no start date and only sets the 2029 end date. That is weak, because the section cannot authorize anything before it is in force.
#guard (mayEnact ({ publicCampaignDays := 30, enactmentYear := 2024 } : Case) == false)

end CaliforniaLaw.VEH.S21214_5
