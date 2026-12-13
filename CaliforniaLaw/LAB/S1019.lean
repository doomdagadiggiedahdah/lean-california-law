/-!
# Labor Code § 1019

Status: **passed**

## The law

Stats. 2015, Ch. 303, Sec. 375 (AB 731, 2015-16 session). In force from 2016-01-01.

**P01** (a) It is unlawful for an employer or any other person or entity to engage in, or to direct another person or entity to engage in, unfair immigration-related practices against any person for the purpose of, or with the intent of, retaliating against any person for exercising any right protected under this code or by any local ordinance applicable to employees.

**P02** Exercising a right protected by this code or local ordinance includes the following:

**P03** (1) Filing a complaint or informing any person of an employer’s or other party’s alleged violation of this code or local ordinance, so long as the complaint or disclosure is made in good faith.

**P04** (2) Seeking information
regarding whether an employer or other party is in compliance with this code or local ordinance.

**P05** (3) Informing a person of his or her potential rights and remedies under this code or local ordinance, and assisting him or her in asserting those rights.

**P06** (b) (1) As used in this chapter, “unfair immigration-related practice” means any of the following practices, when undertaken for the retaliatory purposes prohibited by subdivision (a):

**P07** (A) Requesting more or different documents than are required under Section 1324a(b) of Title 8 of the United States Code, or a refusal to honor documents tendered pursuant to that section that on their face reasonably appear to be genuine.

**P08** (B) Using the federal E-Verify system to check the employment
authorization status of a person at a time or in a manner not required under Section 1324a(b) of Title 8 of the United States Code, or not authorized under any memorandum of understanding governing the use of the federal E-Verify system.

**P09** (C) Threatening to file or the filing of a false police report, or a false report or complaint with any state or federal agency.

**P10** (D) Threatening to contact or contacting immigration authorities.

**P11** (2) “Unfair immigration-related practice” does not include conduct undertaken at the express and specific direction or request of the federal government.

**P12** (c) Engaging in an unfair immigration-related practice against a person within 90 days of the person’s exercise of rights protected under this code or local ordinance
applicable to employees shall raise a rebuttable presumption of having done so in retaliation for the exercise of those rights.

**P13** (d) (1) An employee or other person who is the subject of an unfair immigration-related practice prohibited by this section, or a representative of that employee or person, may bring a civil action for equitable relief and any applicable damages or penalties.

**P14** (2) Upon a finding by a court of applicable jurisdiction of a violation of this section, upon application by a party or on its own motion, a court may do the following:

**P15** (A) For a first violation, order the appropriate government agencies to suspend all licenses that are held by the violating party for a period of up to 14 days.

**P16** On receipt of the court’s order and notwithstanding any other law, the appropriate
agencies shall suspend the licenses according to the court’s order.

**P17** (B) For a second violation, order the appropriate government agencies to suspend all licenses that are held by the violating party for a period of up to 30 days.

**P18** On receipt of the court’s order and notwithstanding any other law, the appropriate agencies shall immediately suspend the licenses.

**P19** (C) For a third or subsequent violation, order the appropriate government agencies to suspend for a period of up to 90 days all licenses that are held by the violating party.

**P20** On receipt of the court’s order and notwithstanding any other law, the appropriate agencies shall immediately suspend the licenses.

**P21** (3) In determining whether a suspension of all licenses is appropriate under this subdivision, the court shall consider whether the employer knowingly
committed an unfair immigration-related practice, the good faith efforts of the employer to resolve any alleged unfair immigration-related practice after receiving notice of the violations, as well as the harm other employees of the employer, or employees of other employers on a multiemployer job site, will suffer as a result of the suspension of all licenses.

**P22** (4) An employee or other person who is the subject of an unfair immigration-related practice prohibited by this section, and who prevails in an action authorized by this section, shall recover his or her reasonable attorney’s fees and costs, including any expert witness costs.

**P23** (e) As used in this chapter:

**P24** (1) “License” means any agency permit, certificate, approval, registration, or charter that is required by law and that is issued by any agency for the
purposes of operating a business in this state and that is specific to the business location or locations where the unfair immigration-related practice occurred. “License” does not include a professional license.

**P25** (2) “Violation” means each incident when an unfair immigration-related practice was committed, without reference to the number of employees involved in the incident.
-/

/-!
## Choices made where the text is open

- Whether the court actually orders a suspension is left to it (P21 factors); the function gives only the maximum.
- "First", "second" and "third" violation are counted from the incidents list (all qualifying incidents, including the one just found). A person should confirm that earlier violations count even if not found by a court earlier.
- The 90-day presumption (P12) and the list of protected acts (P02-P05) are assumed to be settled by the caller in retaliatoryPurpose.
- Header: licenses held are one yes/no; whether each license is specific to the business location where the practice occurred is assumed done by the caller.
- A court finding of violation but no incident in the list that qualifies: the facts contradict each other.
-/

/-!
## Points a checker marked as unclear or missing

- The violation count (first/second/third) uses every qualifying incident before the court, not only earlier adjudicated violations. Under P25 ('each incident'), that is a fair reading.
- The P12 90-day presumption and its rebuttal are folded into the caller-supplied retaliatoryPurpose flag. The P21 factors, the P22 fees and the P13 relief are not modelled.
-/

namespace CaliforniaLaw.LAB.S1019

/-- Kind of practice in one incident (P06-P10). -/
inductive Practice where
  /-- Requesting more or different documents than 8 USC 1324a(b) requires, or refusing genuine-looking tendered documents (P07). -/
  | excessDocuments
  /-- Using E-Verify at a time or in a manner not required or not authorized (P08). -/
  | improperEVerify
  /-- Threatening to file, or filing, a false police report or false report/complaint to a state or federal agency (P09). -/
  | falseReport
  /-- Threatening to contact, or contacting, immigration authorities (P10). -/
  | immigrationContact
  /-- Any other conduct; not an unfair immigration-related practice. -/
  | other
  deriving DecidableEq, Repr

/-- One incident of conduct against a person (P25: each incident is one violation, regardless of number of employees involved). -/
structure Incident where
  /-- Which kind of practice the incident was (P06-P10). -/
  practice : Practice := Practice.other
  /-- The conduct was undertaken for the purpose/intent of retaliating against a person for exercising a right protected under the Labor Code or a local ordinance for employees (P01, P06). Treat as true if retaliation is established, including via the 90-day presumption (P12) not rebutted. -/
  retaliatoryPurpose : Bool := false
  /-- The conduct was at the express and specific direction or request of the federal government (P11). -/
  atFederalDirection : Bool := false
  deriving DecidableEq, Repr

/-- Facts about a party found by a court to have committed incidents. -/
structure Case where
  /-- All incidents by the violating party that the court has before it, in order of occurrence, including earlier ones already found to be violations (P25). -/
  incidents : List Incident := []
  /-- A court of applicable jurisdiction found a violation of this section (P14). -/
  courtFoundViolation : Bool := false
  /-- The violating party holds at least one "license": a required agency permit, certificate, approval, registration or charter for operating a business in California, specific to the business location(s) where the practice occurred; professional licenses do not count (P24). -/
  holdsQualifyingLicense : Bool := false
  deriving DecidableEq, Repr

-- (b)(1) "'unfair immigration-related practice' means any of the following practices,
-- when undertaken for the retaliatory purposes prohibited by subdivision (a)": (A)-(D).
-- (b)(2) "... does not include conduct undertaken at the express and specific direction
-- or request of the federal government."
def isUnfairPractice (i : Incident) : Bool :=
  (match i.practice with
    | Practice.other => false
    | _ => true)
  && i.retaliatoryPurpose && !i.atFederalDirection

-- (e)(2) "'Violation' means each incident when an unfair immigration-related practice
-- was committed, without reference to the number of employees involved in the incident."
def unfairIncidentCount (c : Case) : Nat :=
  (c.incidents.filter isUnfairPractice).length

/-- Maximum number of days (inclusive upper limit, in days) the court may order all qualifying licenses suspended: 14 for a first violation, 30 for a second, 90 for a third or later (P15-P19). Violations are counted as incidents that are unfair immigration-related practices (right kind, retaliatory purpose, not at federal direction). Returns 0 if no violation was found or no qualifying license is held. Does NOT cover whether the court chooses to suspend (P21 factors), damages, equitable relief, or attorney's fees. -/
-- "(A) For a first violation, ... suspend all licenses ... for a period of up to 14 days.
-- (B) For a second violation, ... up to 30 days. (C) For a third or subsequent
-- violation, ... up to 90 days." "License" excludes a professional license (e)(1).
def maxSuspensionDays (c : Case) : Nat :=
  let n := unfairIncidentCount c
  if !c.courtFoundViolation || !c.holdsQualifyingLicense || n == 0 then 0
  else if n == 1 then 14
  else if n == 2 then 30
  else 90

def unfairInc : Incident :=
  { practice := Practice.immigrationContact, retaliatoryPurpose := true }

#guard maxSuspensionDays {} == 0
#guard maxSuspensionDays { incidents := [unfairInc], courtFoundViolation := true, holdsQualifyingLicense := true } == 14
#guard maxSuspensionDays { incidents := [unfairInc, unfairInc], courtFoundViolation := true, holdsQualifyingLicense := true } == 30
#guard maxSuspensionDays { incidents := [unfairInc, unfairInc, unfairInc], courtFoundViolation := true, holdsQualifyingLicense := true } == 90
#guard maxSuspensionDays { incidents := [unfairInc, unfairInc, unfairInc, unfairInc], courtFoundViolation := true, holdsQualifyingLicense := true } == 90
#guard maxSuspensionDays { incidents := [unfairInc], courtFoundViolation := false, holdsQualifyingLicense := true } == 0
#guard maxSuspensionDays { incidents := [unfairInc], courtFoundViolation := true, holdsQualifyingLicense := false } == 0
#guard maxSuspensionDays { incidents := [{ practice := Practice.other, retaliatoryPurpose := true }], courtFoundViolation := true, holdsQualifyingLicense := true } == 0
#guard maxSuspensionDays { incidents := [{ practice := Practice.falseReport }], courtFoundViolation := true, holdsQualifyingLicense := true } == 0
#guard maxSuspensionDays { incidents := [unfairInc, { unfairInc with atFederalDirection := true }], courtFoundViolation := true, holdsQualifyingLicense := true } == 14

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- first violation (P15): up to 14 days
#guard (maxSuspensionDays {incidents := [{practice := Practice.excessDocuments, retaliatoryPurpose := true}], courtFoundViolation := true, holdsQualifyingLicense := true} == 14)

-- second violation (P17 P25): up to 30 days
#guard (maxSuspensionDays {incidents := [{practice := Practice.excessDocuments, retaliatoryPurpose := true}, {practice := Practice.excessDocuments, retaliatoryPurpose := true}], courtFoundViolation := true, holdsQualifyingLicense := true} == 30)

-- third violation (P19): up to 90 days
#guard (maxSuspensionDays {incidents := [{practice := Practice.excessDocuments, retaliatoryPurpose := true}, {practice := Practice.falseReport, retaliatoryPurpose := true}, {practice := Practice.immigrationContact, retaliatoryPurpose := true}], courtFoundViolation := true, holdsQualifyingLicense := true} == 90)

-- fifth violation (P19): third or subsequent
#guard (maxSuspensionDays {incidents := [{practice := Practice.excessDocuments, retaliatoryPurpose := true}, {practice := Practice.excessDocuments, retaliatoryPurpose := true}, {practice := Practice.excessDocuments, retaliatoryPurpose := true}, {practice := Practice.excessDocuments, retaliatoryPurpose := true}, {practice := Practice.excessDocuments, retaliatoryPurpose := true}], courtFoundViolation := true, holdsQualifyingLicense := true} == 90)

-- no qualifying license (P24): nothing to suspend
#guard (maxSuspensionDays {incidents := [{practice := Practice.excessDocuments, retaliatoryPurpose := true}], courtFoundViolation := true, holdsQualifyingLicense := false} == 0)

-- no court finding (P14): suspension follows a court finding
#guard (maxSuspensionDays {incidents := [{practice := Practice.excessDocuments, retaliatoryPurpose := true}], courtFoundViolation := false, holdsQualifyingLicense := true} == 0)

-- E-Verify misuse (P08 P15): listed practice, first
#guard (maxSuspensionDays {incidents := [{practice := Practice.improperEVerify, retaliatoryPurpose := true}], courtFoundViolation := true, holdsQualifyingLicense := true} == 14)

-- false report (P09 P15): listed practice, first
#guard (maxSuspensionDays {incidents := [{practice := Practice.falseReport, retaliatoryPurpose := true}], courtFoundViolation := true, holdsQualifyingLicense := true} == 14)

-- immigration contact (P10 P15): listed practice, first
#guard (maxSuspensionDays {incidents := [{practice := Practice.immigrationContact, retaliatoryPurpose := true}], courtFoundViolation := true, holdsQualifyingLicense := true} == 14)

-- other conduct not counted (P06): other conduct is not an unfair immigration-related practice
#guard (maxSuspensionDays {incidents := [{practice := Practice.excessDocuments, retaliatoryPurpose := true}, {practice := Practice.other, retaliatoryPurpose := true}], courtFoundViolation := true, holdsQualifyingLicense := true} == 14)

-- non-retaliatory incident not counted (P06): practice only counts when retaliatory
#guard (maxSuspensionDays {incidents := [{practice := Practice.excessDocuments, retaliatoryPurpose := true}, {practice := Practice.immigrationContact, retaliatoryPurpose := false}], courtFoundViolation := true, holdsQualifyingLicense := true} == 14)

-- federal direction not counted (P11): conduct at federal direction excluded; two violations
#guard (maxSuspensionDays {incidents := [{practice := Practice.excessDocuments, retaliatoryPurpose := true}, {practice := Practice.excessDocuments, retaliatoryPurpose := true}, {practice := Practice.improperEVerify, retaliatoryPurpose := true, atFederalDirection := true}], courtFoundViolation := true, holdsQualifyingLicense := true} == 30)

-- two mixed practices (P09 P10 P17): second violation
#guard (maxSuspensionDays {incidents := [{practice := Practice.falseReport, retaliatoryPurpose := true}, {practice := Practice.immigrationContact, retaliatoryPurpose := true}], courtFoundViolation := true, holdsQualifyingLicense := true} == 30)

-- three incidents, one federal (P11 P17): only two count
#guard (maxSuspensionDays {incidents := [{practice := Practice.falseReport, retaliatoryPurpose := true, atFederalDirection := true}, {practice := Practice.excessDocuments, retaliatoryPurpose := true}, {practice := Practice.immigrationContact, retaliatoryPurpose := true}], courtFoundViolation := true, holdsQualifyingLicense := true} == 30)

end CaliforniaLaw.LAB.S1019
