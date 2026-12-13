/-!
# Labor Code § 246.5

Status: **passed**

## The law

Stats. 2025, Ch. 148, Sec. 6 (AB 406, 2025-26 session). In force from 2025-10-01.

**P01** (a) Upon the oral or written request of an employee, an employer shall provide paid sick days for the following purposes:

**P02** (1) Diagnosis, care, or treatment of an existing health condition of, or preventive care for, an employee or an employee’s family member.

**P03** (2) (A) For leave taken or requested on or before December 31, 2024, for a purpose described in subdivision (c) of Section 230 or subdivision (a) of Section 230.1.

**P04** (B) For leave taken or requested on or after January 1, 2025, for a purpose described in paragraph (1), (2), or (3) of subdivision (a) of, or subdivision (b) of, Section 12945.8 of the Government
Code.

**P05** (C) For leave taken or requested on or after January 1, 2026, for a purpose described in paragraph (4) of subdivision (a) of Section 12945.8 of the Government Code.

**P06** (3) (A) For an employee who is an agricultural employee, as defined in Section 9110, who works outside and who is entitled to paid sick days under this article, to avoid smoke, heat, or flooding conditions created by a local or state emergency, including, but not limited to, when the employee’s worksite is closed due to the smoke, heat, or flooding conditions.

**P07** (B) For purposes of this paragraph, there are smoke, heat, or flood conditions created by a local or state emergency if the Governor proclaims a state of emergency pursuant to Section 8625 of the Government Code, or a local emergency is proclaimed
pursuant to Section 8630 of the Government Code, due to smoke, heat, or flooding conditions that prevent agricultural employees from working.

**P08** (b) An employer shall not require as a condition of using paid sick days that the employee search for or find a replacement worker to cover the days during which the employee uses paid sick days.

**P09** (c) (1) An employer shall not deny an employee the right to use accrued sick days, discharge, threaten to discharge, demote, suspend, or in any manner discriminate against an employee for using accrued sick days, attempting to exercise the right to use accrued sick days, filing a complaint with the department or alleging a violation of this article, cooperating in an investigation or prosecution of an alleged violation of this article, or opposing any policy or practice or act that is prohibited by this article.

**P10** (2) There shall be a rebuttable presumption of unlawful retaliation if an employer denies an employee the right to use accrued sick days, discharges, threatens to discharge, demotes, suspends, or in any manner discriminates against an employee within 30 days of any of the following:

**P11** (A) The filing of a complaint by the employee with the Labor Commissioner or alleging a violation of this article.

**P12** (B) The cooperation of an employee with an investigation or prosecution of an alleged violation of this article.

**P13** (C) Opposition by the employee to a policy, practice, or act that is prohibited by this article.

**P14** (d) Notwithstanding subdivision (a) of Section 245.5, for purposes of this section,
“employee” shall include an employee described in paragraph (1) of subdivision (a) of Section 245.5.
-/

/-!
## Choices made where the text is open

- P03-P05: the date that decides which period applies is read as the single leaveDate in the header (leave "taken or requested" is not split into two dates). Please confirm.
- P01 "or" in "oral or written request": modelled as one employeeRequested flag.
- P06-P07: the agricultural purpose is read as requiring all three facts (entitled outdoor agricultural employee, avoiding emergency conditions, proclamation preventing work).
- P10: "within 30 days of" is read as 0 to 30 days after the protected activity; an action before the activity is not representable in the header.
- P14: whether the extended meaning of "employee" changes entitlement is left outside these functions.
- Header: no fact for whether the leave was actually "accrued" (P09) or for the 12945.8 purposes beyond the flags given.
-/

/-!
## Points a checker marked as unclear or missing

- P03-P05 qualify leave 'taken or requested' on/before or on/after a date; the Case has a single leaveDate. Leave requested 2024-12-20 for a Section 230 purpose but taken 2025-01-05 qualifies under P03 by the request date, and leave requested in late 2025 but taken on/after 2026-01-01 for a 12945.8(a)(4) purpose qualifies under P05 by the taken date. The model can give only one of the two dates, so which date the user enters decides the answer.
- P10 'within 30 days of' is modeled only as days after the protected activity (Nat); an adverse action shortly before the activity can't be expressed.
- P08 (replacement-worker condition), P09 (general anti-retaliation prohibition) and P14 (employee definition) have fields or relevance but no decision function.
-/

namespace CaliforniaLaw.LAB.S246_5

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2025. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a paid sick day request or adverse action (LAB 246.5). -/
structure Case where
  /-- P01: the employee made an oral or written request for paid sick days. -/
  employeeRequested : Bool := false
  /-- P03-P05: the date the leave was taken or requested. -/
  leaveDate : Date := {}
  /-- P02: purpose is diagnosis, care or treatment of an existing health condition of, or preventive care for, the employee or a family member. -/
  forHealthCareOfEmployeeOrFamily : Bool := false
  /-- P03: purpose is one described in Labor Code 230(c) or 230.1(a). -/
  forSection230Purpose : Bool := false
  /-- P04: purpose is one described in Gov. Code 12945.8(a)(1), (a)(2), (a)(3) or (b). -/
  forGov12945_8_a1to3_or_b : Bool := false
  /-- P05: purpose is one described in Gov. Code 12945.8(a)(4). -/
  forGov12945_8_a4 : Bool := false
  /-- P06: the employee is an agricultural employee (Section 9110) who works outside and is entitled to paid sick days under this article. -/
  isOutdoorAgriculturalEmployeeEntitled : Bool := false
  /-- P06: the purpose is avoiding smoke, heat or flooding conditions created by a local or state emergency, including worksite closure. -/
  forAvoidingEmergencyConditions : Bool := false
  /-- P07: the Governor proclaimed a state of emergency (Gov. Code 8625) or a local emergency was proclaimed (Gov. Code 8630), due to smoke, heat or flooding that prevent agricultural employees from working. -/
  emergencyProclaimedPreventingWork : Bool := false
  /-- P08: the employer required the employee to find a replacement worker as a condition of using paid sick days. -/
  employerRequiredReplacement : Bool := false
  /-- P09: the employer denied use of accrued sick days, or discharged, threatened, demoted, suspended or otherwise discriminated against the employee. -/
  employerTookAdverseAction : Bool := false
  /-- P10-P13: the employee filed a complaint with the Labor Commissioner or alleged a violation, cooperated in an investigation or prosecution, or opposed a prohibited policy, practice or act. -/
  employeeEngagedInProtectedActivity : Bool := false
  /-- P10: days from that protected activity to the adverse action. -/
  daysFromProtectedActivityToAction : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: a date as a single comparable number yyyymmdd. -/
def dateNum (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- True if the employer must provide paid sick days for the request: there was a request (P01) and the purpose is covered: health care (P02); a Section 230 purpose for leave on or before December 31, 2024 (P03); a Gov. Code 12945.8(a)(1)-(3) or (b) purpose for leave on or after January 1, 2025 (P04); a 12945.8(a)(4) purpose on or after January 1, 2026 (P05); or the agricultural emergency purpose (P06-P07). Does NOT check whether the worker is entitled to paid sick days or the amount of days. -/
-- (a) "Upon the oral or written request of an employee, an employer shall provide paid sick days for the following purposes:"
-- (1) "Diagnosis, care, or treatment of an existing health condition of, or preventive care for, an employee or an employee's family member."
-- (2)(A) "For leave taken or requested on or before December 31, 2024, for a purpose described in subdivision (c) of Section 230 or subdivision (a) of Section 230.1."
-- (B) "on or after January 1, 2025 ... paragraph (1), (2), or (3) of subdivision (a) of, or subdivision (b) of, Section 12945.8"
-- (C) "on or after January 1, 2026 ... paragraph (4) of subdivision (a) of Section 12945.8"
-- (3) agricultural employee who works outside, to avoid smoke, heat, or flooding conditions created by a local or state emergency;
--     conditions exist "if the Governor proclaims a state of emergency ... or a local emergency is proclaimed ..."
-- Reading: one leaveDate decides the period; the agricultural purpose needs all three facts.
def mustProvidePaidSickDays (c : Case) : Bool :=
  c.employeeRequested &&
  (c.forHealthCareOfEmployeeOrFamily ||
   (c.forSection230Purpose && decide (dateNum c.leaveDate ≤ 20241231)) ||
   (c.forGov12945_8_a1to3_or_b && decide (20250101 ≤ dateNum c.leaveDate)) ||
   (c.forGov12945_8_a4 && decide (20260101 ≤ dateNum c.leaveDate)) ||
   (c.isOutdoorAgriculturalEmployeeEntitled && c.forAvoidingEmergencyConditions &&
     c.emergencyProclaimedPreventingWork))

/-- True if there is a rebuttable presumption of unlawful retaliation (P10): an adverse action within 30 days of protected activity (30 days itself counts as within). Does NOT say whether the employer rebuts it. -/
-- (c)(2) "There shall be a rebuttable presumption of unlawful retaliation if an employer denies an employee the right to use accrued sick days, discharges, ... within 30 days of any of the following:" (A) complaint (B) cooperation (C) opposition.
def retaliationPresumed (c : Case) : Bool :=
  c.employerTookAdverseAction && c.employeeEngagedInProtectedActivity &&
  decide (c.daysFromProtectedActivityToAction ≤ 30)

#guard mustProvidePaidSickDays { employeeRequested := true, forHealthCareOfEmployeeOrFamily := true } = true
#guard mustProvidePaidSickDays { forHealthCareOfEmployeeOrFamily := true } = false
#guard mustProvidePaidSickDays { employeeRequested := true, forSection230Purpose := true, leaveDate := { year := 2024, month := 12, day := 31 } } = true
#guard mustProvidePaidSickDays { employeeRequested := true, forSection230Purpose := true, leaveDate := { year := 2025, month := 1, day := 1 } } = false
#guard mustProvidePaidSickDays { employeeRequested := true, forGov12945_8_a1to3_or_b := true, leaveDate := { year := 2024, month := 12, day := 31 } } = false
#guard mustProvidePaidSickDays { employeeRequested := true, forGov12945_8_a1to3_or_b := true, leaveDate := { year := 2025, month := 1, day := 1 } } = true
#guard mustProvidePaidSickDays { employeeRequested := true, forGov12945_8_a4 := true, leaveDate := { year := 2025, month := 12, day := 31 } } = false
#guard mustProvidePaidSickDays { employeeRequested := true, forGov12945_8_a4 := true, leaveDate := { year := 2026, month := 1, day := 1 } } = true
#guard mustProvidePaidSickDays { employeeRequested := true, isOutdoorAgriculturalEmployeeEntitled := true, forAvoidingEmergencyConditions := true, emergencyProclaimedPreventingWork := true } = true
#guard mustProvidePaidSickDays { employeeRequested := true, isOutdoorAgriculturalEmployeeEntitled := true, forAvoidingEmergencyConditions := true } = false
#guard retaliationPresumed { employerTookAdverseAction := true, employeeEngagedInProtectedActivity := true, daysFromProtectedActivityToAction := 30 } = true
#guard retaliationPresumed { employerTookAdverseAction := true, employeeEngagedInProtectedActivity := true, daysFromProtectedActivityToAction := 31 } = false
#guard retaliationPresumed { employerTookAdverseAction := true, employeeEngagedInProtectedActivity := true, daysFromProtectedActivityToAction := 0 } = true
#guard retaliationPresumed { employerTookAdverseAction := true, daysFromProtectedActivityToAction := 5 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- health care request (P01 P02): covered purpose with request
#guard (mustProvidePaidSickDays {employeeRequested := true, forHealthCareOfEmployeeOrFamily := true, leaveDate := {year := 2025, month := 6, day := 1}} == true)

-- health care without request (P01 P02): request required
#guard (mustProvidePaidSickDays {employeeRequested := false, forHealthCareOfEmployeeOrFamily := true, leaveDate := {year := 2025, month := 6, day := 1}} == false)

-- Section 230 on Dec 31, 2024 (P03): on or before Dec 31, 2024
#guard (mustProvidePaidSickDays {employeeRequested := true, forSection230Purpose := true, leaveDate := {year := 2024, month := 12, day := 31}} == true)

-- Section 230 on Jan 1, 2025 (P03): after the cutoff
#guard (mustProvidePaidSickDays {employeeRequested := true, forSection230Purpose := true, leaveDate := {year := 2025, month := 1, day := 1}} == false)

-- Gov 12945.8(a)(1)-(3) on Jan 1, 2025 (P04): on or after Jan 1, 2025
#guard (mustProvidePaidSickDays {employeeRequested := true, forGov12945_8_a1to3_or_b := true, leaveDate := {year := 2025, month := 1, day := 1}} == true)

-- Gov 12945.8(a)(1)-(3) on Dec 31, 2024 (P04): before start
#guard (mustProvidePaidSickDays {employeeRequested := true, forGov12945_8_a1to3_or_b := true, leaveDate := {year := 2024, month := 12, day := 31}} == false)

-- Gov 12945.8(a)(4) on Jan 1, 2026 (P05): on or after Jan 1, 2026
#guard (mustProvidePaidSickDays {employeeRequested := true, forGov12945_8_a4 := true, leaveDate := {year := 2026, month := 1, day := 1}} == true)

-- Gov 12945.8(a)(4) on Dec 31, 2025 (P05): before start
#guard (mustProvidePaidSickDays {employeeRequested := true, forGov12945_8_a4 := true, leaveDate := {year := 2025, month := 12, day := 31}} == false)

-- agricultural emergency (P06 P07): all agricultural conditions met
#guard (mustProvidePaidSickDays {employeeRequested := true, isOutdoorAgriculturalEmployeeEntitled := true, forAvoidingEmergencyConditions := true, emergencyProclaimedPreventingWork := true, leaveDate := {year := 2025, month := 8, day := 1}} == true)

-- agricultural, no proclamation (P06 P07): conditions must be from proclaimed emergency
#guard (mustProvidePaidSickDays {employeeRequested := true, isOutdoorAgriculturalEmployeeEntitled := true, forAvoidingEmergencyConditions := true, leaveDate := {year := 2025, month := 8, day := 1}} == false)

-- non-agricultural employee avoiding smoke (P06): only outdoor agricultural employees
#guard (mustProvidePaidSickDays {employeeRequested := true, forAvoidingEmergencyConditions := true, emergencyProclaimedPreventingWork := true, leaveDate := {year := 2025, month := 8, day := 1}} == false)

-- request with no covered purpose (P01): no listed purpose
#guard (mustProvidePaidSickDays {employeeRequested := true, leaveDate := {year := 2025, month := 8, day := 1}} == false)

-- retaliation at 30 days (P10): within 30 days
#guard (retaliationPresumed {employerTookAdverseAction := true, employeeEngagedInProtectedActivity := true, daysFromProtectedActivityToAction := 30} == true)

-- retaliation at 29 days (P10): within 30 days
#guard (retaliationPresumed {employerTookAdverseAction := true, employeeEngagedInProtectedActivity := true, daysFromProtectedActivityToAction := 29} == true)

-- retaliation at 31 days (P10): outside 30 days
#guard (retaliationPresumed {employerTookAdverseAction := true, employeeEngagedInProtectedActivity := true, daysFromProtectedActivityToAction := 31} == false)

-- same day (P10): within 30 days
#guard (retaliationPresumed {employerTookAdverseAction := true, employeeEngagedInProtectedActivity := true, daysFromProtectedActivityToAction := 0} == true)

-- no adverse action (P10): requires adverse action
#guard (retaliationPresumed {employeeEngagedInProtectedActivity := true, daysFromProtectedActivityToAction := 5} == false)

-- no protected activity (P10): requires protected activity
#guard (retaliationPresumed {employerTookAdverseAction := true, daysFromProtectedActivityToAction := 5} == false)

end CaliforniaLaw.LAB.S246_5
