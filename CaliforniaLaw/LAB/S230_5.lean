/-!
# Labor Code § 230.5

Status: **passed**

## The law

Stats. 2025, Ch. 148, Sec. 5 (AB 406, 2025-26 session). In force from 2025-10-01.

**P01** (a) (1) An employer shall not discharge or in any manner discriminate or retaliate against an employee who is a victim of an offense listed in paragraph (2) for taking time off from work, upon the victim’s request, to appear in court to be heard at any proceeding, including any delinquency proceeding, involving a postarrest release decision, plea, sentencing, postconviction release decision, or any proceeding in which a right of the victim is at issue.

**P02** (2) The offenses include all of the following:

**P03** (A) Vehicular manslaughter while intoxicated, as defined in subdivision (b) of Section 191.5 of the Penal Code.

**P04** (B) Felony child abuse likely to produce great bodily harm or a death, as defined in Section 273a of the Penal Code.

**P05** (C) Assault resulting in the death of a child under eight years of age, as defined in Section 273ab of the Penal Code.

**P06** (D) Felony domestic violence, as defined in Section 273.5 of the Penal Code.

**P07** (E) Felony physical abuse of an elder or dependent adult, as defined in subdivision (b) of Section 368 of the Penal Code.

**P08** (F) Felony stalking, as defined in Section 646.9 of the Penal Code.

**P09** (G) Solicitation for murder, as defined in subdivision (b) of Section 653f of the Penal Code.

**P10** (H) A serious felony,
as defined in subdivision (c) of Section 1192.7 of the Penal Code.

**P11** (I) Hit-and-run causing death or injury, as defined in Section 20001 of the Vehicle Code.

**P12** (J) Felony driving under the influence causing injury, as defined in Section 23153 of the Vehicle Code.

**P13** (K) Sexual assault as set forth in Section 261, 261.5, 262, 265, 266, 266a, 266b, 266c, 266g, 266j, 267, 269, 273.4, 285, 286, 287, 288, 288.5, 289, or 311.4 of, or former Section 288a of, the Penal Code.

**P14** (b) (1) As a condition of taking time off for a purpose set forth in subdivision (a), the employee shall give the employer reasonable advance notice of the employee’s intention to take time off, unless the advance notice is not feasible.

**P15** (2) When an unscheduled absence occurs, the employer shall not take any action against the employee if the employee, within a reasonable time after the absence, provides a certification to the employer.

**P16** Certification shall be sufficient in the form of any of the following:

**P17** (A) A police report indicating that the employee was a victim of an offense specified in subdivision (a).

**P18** (B) A court order protecting or separating the employee from the perpetrator of an offense specified in subdivision (a), or other evidence from the court or prosecuting attorney that the employee has appeared in court.

**P19** (C) Documentation from a medical professional, domestic violence advocate or advocate for victims of sexual assault, health care provider, or counselor that the
employee was undergoing treatment for physical or mental injuries or abuse resulting in victimization from an offense specified in subdivision (a).

**P20** (3) To the extent allowed by law, the employer shall maintain the confidentiality of any employee requesting leave under subdivision (a).

**P21** (c) An employee who is discharged, threatened with discharge, demoted, suspended, or in any other manner discriminated or retaliated against in the terms and conditions of employment by their employer because the employee has taken time off for a purpose set forth in subdivision (a) shall be entitled to reinstatement and reimbursement for lost wages and work benefits caused by the acts of the employer.

**P22** Any employer who willfully refuses to rehire, promote, or otherwise restore an employee or former employee who has been determined to be eligible for rehiring or promotion by a grievance procedure or
hearing authorized by law is guilty of a misdemeanor.

**P23** (d) (1) An employee who is discharged, threatened with discharge, demoted, suspended, or in any other manner discriminated or retaliated against in the terms and conditions of employment by their employer because the employee has exercised their rights as set forth in subdivision (a) may file a complaint with the Division of Labor Standards Enforcement of the Department of Industrial Relations pursuant to Section 98.7.

**P24** (2) Notwithstanding any time limitation in Section 98.7, an employee may file a complaint with the division based upon a violation of subdivision (a) within one year from the date of occurrence of the violation.

**P25** (e) An employee may use vacation, personal leave, or compensatory time off that is otherwise available to the
employee under the applicable terms of employment, unless otherwise provided by a collective bargaining agreement, for time taken off for a purpose specified in this section.

**P26** The entitlement of any employee under this section shall not be diminished by any collective bargaining agreement term or condition.

**P27** (f) For purposes of this section, “victim” means any person who suffers direct or threatened physical, psychological, or financial harm as a result of the commission or attempted commission of a crime or delinquent act.

**P28** The term “victim” also includes the person’s spouse, parent, child, sibling, or guardian.

**P29** (g) This section shall apply only to alleged actions or inactions occurring on or before December 31, 2025.

**P30** (h) This section shall remain in effect only until January 1, 2035, and as of that date
is repealed.
-/

/-!
## Choices made where the text is open

- If the employee gave advance notice, must a certification still be given for an unscheduled absence? I read the two as alternatives: notice (or notice not feasible), or an unscheduled absence with certification.
- Must the employee be the victim of the listed offense, or is a family member's victimisation enough? Subdivision (f) says "victim" includes family, so I allowed both.
- "Upon the victim's request" (a)(1) when the employee is a family member: the header has no fact for it; I did not model it.
- Subdivision (g) limits the section to actions on or before 2025-12-31, and the section took effect 2025-10-01. I set only the upper bound. The header has no fact for actions before 2025-10-01 and the earlier version of the section is not in the files.
- "Within one year from the date of occurrence": I read the anniversary date itself as in time, and Feb 29 as ending on Feb 28 the next year. Complaints dated before the violation are not timely.
- Whether the two-year-or-longer effect of the (h) repeal on the one-year complaint window matters is not addressed; repeal on 2035-01-01 might cut off complaints about 2025 acts after that date. Not modelled.
- Whether "reasonable advance notice" and "reasonable time" for certification are met is left to a court; supplied as facts.
- Remedies, confidentiality, criminal penalty and use of vacation or leave are not modelled.
- Complaint filed exactly on the one-year anniversary of the violation: whether that is "within one year".
- Unscheduled absence where advance notice was feasible but not given, yet a certification was provided afterwards: (b)(1) condition fails but (b)(2) says the employer shall not take action.
- Unscheduled absence where advance notice was not feasible but no certification was provided.
- Employer actions dated before the section's 2025-10-01 operative date.
-/

/-!
## Points a checker marked as unclear or missing

- an unscheduled absence where advance notice was not feasible but no certification was given is treated as protected, because (b)(1) is satisfied. One could read (b)(2) as making certification mandatory for every unscheduled absence. Both readings are fair.
- the complaint deadline is the same calendar date one year later, with Feb 29 mapped to Feb 28. That is a fair reading of 'within one year'.
- the offense list (P03-P13), the qualifying proceeding types (P01), and the sufficiency of certification (P16-P19) are single flags. The felony/misdemeanor distinction cannot be tested.
- remedies (P21 reinstatement and wages, P22 misdemeanor), confidentiality (P20), leave use and CBA rules (P25-P26), and repeal on 2035-01-01 (P30) are not modeled.
-/

namespace CaliforniaLaw.LAB.S230_5

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- The employee's relationship to the crime victim (P27, P28). -/
inductive VictimRole where
  /-- Suffered direct or threatened physical, psychological, or financial harm from the crime or attempted crime (P27). -/
  | directVictim
  /-- Spouse, parent, child, sibling, or guardian of a victim (P28). -/
  | familyOfVictim
  /-- Not a victim under the section. -/
  | notVictim
  deriving DecidableEq, Repr

/-- An employee's time off to attend court as a crime victim, and the employer's response. -/
structure Case where
  /-- Employee's role relative to the crime (P27, P28). -/
  role : VictimRole := VictimRole.notVictim
  /-- The crime is one of the paragraph (2) offenses (vehicular manslaughter while intoxicated; felony child abuse; assault killing child under 8; felony domestic violence; felony elder/dependent abuse; felony stalking; solicitation for murder; serious felony; hit-and-run; felony DUI causing injury; listed sexual assaults), as defined in the cited Penal and Vehicle Code sections (P02-P13). -/
  offenseListed : Bool := false
  /-- Employee took time off, at the victim's request, to appear in court to be heard at a proceeding (including delinquency) on postarrest release, plea, sentencing, postconviction release, or where a victim right is at issue (P01). -/
  courtAppearanceQualifies : Bool := false
  /-- The employee gave the employer reasonable advance notice of intent to take time off (P14). -/
  gaveAdvanceNotice : Bool := false
  /-- Advance notice was not feasible (P14). -/
  advanceNoticeNotFeasible : Bool := false
  /-- The absence was unscheduled (P15). -/
  unscheduledAbsence : Bool := false
  /-- Within a reasonable time after the absence the employee gave the employer a certification (police report, protective order or court/prosecutor evidence, or documentation from a medical professional/advocate/counselor) (P15-P19). -/
  certificationProvided : Bool := false
  /-- Date of the employer's alleged action or inaction (P29). The section applies only on or before 2025-12-31. -/
  actionDate : Date := ⟨2025, 10, 1⟩
  /-- Date the employee filed a complaint with the Division of Labor Standards Enforcement (P24). -/
  complaintDate : Date := ⟨2025, 10, 1⟩
  deriving DecidableEq, Repr

/-- Whether the employee is protected by subdivision (a) from discharge, discrimination or retaliation for this time off
(victim status, listed offense, qualifying appearance, notice or certification condition, and date limit of (g)).
Does NOT cover remedies or complaint timing. -/
/- (a)(1) "An employer shall not discharge or in any manner discriminate or retaliate against an employee who
   is a victim of an offense listed in paragraph (2) for taking time off from work, upon the victim's request,
   to appear in court to be heard at any proceeding ..." (b)(1) "As a condition of taking time off ... the
   employee shall give the employer reasonable advance notice ... unless the advance notice is not
   feasible." (b)(2) "When an unscheduled absence occurs, the employer shall not take any action against the
   employee if the employee, within a reasonable time after the absence, provides a certification".
   (f) "victim" includes the spouse, parent, child, sibling, or guardian. (g) "shall apply only to alleged
   actions or inactions occurring on or before December 31, 2025."
   Reading: protected if a victim (direct or family), listed offense, qualifying appearance, AND (notice given
   or not feasible, OR unscheduled absence with certification), AND the action is on or before 2025-12-31. -/
def isProtected (c : Case) : Bool :=
  (match c.role with
    | VictimRole.notVictim => false
    | _ => true)
  && c.offenseListed && c.courtAppearanceQualifies
  && (c.gaveAdvanceNotice || c.advanceNoticeNotFeasible
      || (c.unscheduledAbsence && c.certificationProvided))
  && decide (c.actionDate.year ≤ 2025)

/-- Helper: a is on or before b. -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year) || (a.year == b.year &&
    (decide (a.month < b.month) || (a.month == b.month && decide (a.day ≤ b.day))))

/-- Whether a complaint to the Division of Labor Standards Enforcement was filed within one year from the date the violation occurred (P24).
Does NOT decide whether a violation occurred. -/
/- (d)(2) "Notwithstanding any time limitation in Section 98.7, an employee may file a complaint with the
   division based upon a violation of subdivision (a) within one year from the date of occurrence of the
   violation." Reading: filed on or after the violation date and on or before the same calendar date one year
   later (Feb 29 becomes Feb 28). -/
def complaintTimely (c : Case) : Bool :=
  let a := c.actionDate
  let deadline : Date :=
    { year := a.year + 1, month := a.month, day := if a.month == 2 && a.day == 29 then 28 else a.day }
  dateLe a c.complaintDate && dateLe c.complaintDate deadline

def okProt : Case :=
  { role := VictimRole.directVictim, offenseListed := true, courtAppearanceQualifies := true,
    gaveAdvanceNotice := true }

#guard isProtected okProt == true
#guard isProtected { okProt with role := VictimRole.familyOfVictim } == true
#guard isProtected { okProt with role := VictimRole.notVictim } == false
#guard isProtected { okProt with offenseListed := false } == false
#guard isProtected { okProt with courtAppearanceQualifies := false } == false
#guard isProtected { okProt with gaveAdvanceNotice := false } == false
#guard isProtected { okProt with gaveAdvanceNotice := false, advanceNoticeNotFeasible := true } == true
#guard isProtected { okProt with gaveAdvanceNotice := false, unscheduledAbsence := true, certificationProvided := true } == true
#guard isProtected { okProt with gaveAdvanceNotice := false, unscheduledAbsence := true } == false
#guard isProtected { okProt with gaveAdvanceNotice := false, certificationProvided := true } == false
#guard isProtected { okProt with actionDate := Date.mk 2025 12 31 } == true
#guard isProtected { okProt with actionDate := Date.mk 2026 1 1 } == false
#guard complaintTimely { actionDate := Date.mk 2025 10 15, complaintDate := Date.mk 2026 10 15 } == true
#guard complaintTimely { actionDate := Date.mk 2025 10 15, complaintDate := Date.mk 2026 10 16 } == false
#guard complaintTimely { actionDate := Date.mk 2025 10 15, complaintDate := Date.mk 2026 10 14 } == true
#guard complaintTimely { actionDate := Date.mk 2025 10 15, complaintDate := Date.mk 2025 10 14 } == false
#guard complaintTimely { actionDate := Date.mk 2025 10 15, complaintDate := Date.mk 2025 10 15 } == true
#guard complaintTimely { actionDate := Date.mk 2025 12 31, complaintDate := Date.mk 2026 12 31 } == true
#guard complaintTimely { actionDate := Date.mk 2025 12 31, complaintDate := Date.mk 2027 1 1 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- direct victim, advance notice (P01 P14 P27 P29): all conditions met
#guard (isProtected ({role := VictimRole.directVictim, offenseListed := true, courtAppearanceQualifies := true, gaveAdvanceNotice := true, actionDate := ⟨2025, 11, 15⟩} : Case) == true)

-- family member of victim (P28): victim includes spouse, parent, child, sibling, guardian
#guard (isProtected ({role := VictimRole.familyOfVictim, offenseListed := true, courtAppearanceQualifies := true, gaveAdvanceNotice := true, actionDate := ⟨2025, 11, 15⟩} : Case) == true)

-- not a victim (P01 P27): only victims protected
#guard (isProtected ({role := VictimRole.notVictim, offenseListed := true, courtAppearanceQualifies := true, gaveAdvanceNotice := true, actionDate := ⟨2025, 11, 15⟩} : Case) == false)

-- offense not listed (P01 P02): offense must be in paragraph (2)
#guard (isProtected ({role := VictimRole.directVictim, offenseListed := false, courtAppearanceQualifies := true, gaveAdvanceNotice := true, actionDate := ⟨2025, 11, 15⟩} : Case) == false)

-- appearance does not qualify (P01): time off must be to appear at a listed proceeding
#guard (isProtected ({role := VictimRole.directVictim, offenseListed := true, courtAppearanceQualifies := false, gaveAdvanceNotice := true, actionDate := ⟨2025, 11, 15⟩} : Case) == false)

-- no notice though feasible, scheduled, no certification (P14): advance notice is a condition
#guard (isProtected ({role := VictimRole.directVictim, offenseListed := true, courtAppearanceQualifies := true, gaveAdvanceNotice := false, advanceNoticeNotFeasible := false, unscheduledAbsence := false, certificationProvided := false, actionDate := ⟨2025, 11, 15⟩} : Case) == false)

-- notice not feasible, unscheduled, certification given (P14 P15): notice excused; certification provided for unscheduled absence
#guard (isProtected ({role := VictimRole.directVictim, offenseListed := true, courtAppearanceQualifies := true, gaveAdvanceNotice := false, advanceNoticeNotFeasible := true, unscheduledAbsence := true, certificationProvided := true, actionDate := ⟨2025, 11, 15⟩} : Case) == true)

-- action on 2025-12-31 (P29): on or before December 31, 2025
#guard (isProtected ({role := VictimRole.directVictim, offenseListed := true, courtAppearanceQualifies := true, gaveAdvanceNotice := true, actionDate := ⟨2025, 12, 31⟩} : Case) == true)

-- action on 2025-12-30 (P29): before the cutoff
#guard (isProtected ({role := VictimRole.directVictim, offenseListed := true, courtAppearanceQualifies := true, gaveAdvanceNotice := true, actionDate := ⟨2025, 12, 30⟩} : Case) == true)

-- action on 2026-01-01 (P29): after December 31, 2025
#guard (isProtected ({role := VictimRole.directVictim, offenseListed := true, courtAppearanceQualifies := true, gaveAdvanceNotice := true, actionDate := ⟨2026, 1, 1⟩} : Case) == false)

-- action in March 2026 (P29): after cutoff
#guard (isProtected ({role := VictimRole.directVictim, offenseListed := true, courtAppearanceQualifies := true, gaveAdvanceNotice := true, actionDate := ⟨2026, 3, 1⟩} : Case) == false)

-- family, unscheduled with certification, last day (P15 P28 P29): combination of family victim, excused notice, certification, last applicable day
#guard (isProtected ({role := VictimRole.familyOfVictim, offenseListed := true, courtAppearanceQualifies := true, gaveAdvanceNotice := false, advanceNoticeNotFeasible := true, unscheduledAbsence := true, certificationProvided := true, actionDate := ⟨2025, 12, 31⟩} : Case) == true)

-- complaint same day (P24): within one year
#guard (complaintTimely ({actionDate := ⟨2025, 11, 15⟩, complaintDate := ⟨2025, 11, 15⟩} : Case) == true)

-- complaint one day before anniversary (P24): within one year
#guard (complaintTimely ({actionDate := ⟨2025, 11, 15⟩, complaintDate := ⟨2026, 11, 14⟩} : Case) == true)

-- complaint one day after anniversary (P24): more than one year
#guard (complaintTimely ({actionDate := ⟨2025, 11, 15⟩, complaintDate := ⟨2026, 11, 16⟩} : Case) == false)

-- complaint two years later (P24): more than one year
#guard (complaintTimely ({actionDate := ⟨2025, 11, 15⟩, complaintDate := ⟨2027, 11, 15⟩} : Case) == false)

-- year-end violation, complaint 2026-12-30 (P24): within one year
#guard (complaintTimely ({actionDate := ⟨2025, 12, 31⟩, complaintDate := ⟨2026, 12, 30⟩} : Case) == true)

-- year-end violation, complaint 2027-01-01 (P24): more than one year
#guard (complaintTimely ({actionDate := ⟨2025, 12, 31⟩, complaintDate := ⟨2027, 1, 1⟩} : Case) == false)

end CaliforniaLaw.LAB.S230_5
