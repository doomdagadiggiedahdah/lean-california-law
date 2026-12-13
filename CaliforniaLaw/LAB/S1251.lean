/-!
# Labor Code § 1251

Status: **passed**

## The law

Stats. 2024, Ch. 438, Sec. 1 (AB 3234, 2023-24 session). In force from 2025-01-01.

**P01** (a) An employer who has voluntarily subjected itself to a social compliance audit, whether the audit is conducted in part, or in whole, to determine if child labor is involved in the employer’s operations or practices, shall post a clear and conspicuous link on its internet website to a report detailing the findings of the employer’s compliance with child labor laws.

**P02** (b) A report described in subdivision (a) shall contain all of the following:

**P03** (1) The year, month, day, and time the audit was conducted, and whether the audit was conducted during a day shift or night shift.

**P04** (2) Whether the employer did or did not engage in, or support the use of, child labor.

**P05** (3) A copy of any written policies and procedures the employer has and had regarding child employees.

**P06** (4) Whether the employer exposed children to any workplace situations that were hazardous or unsafe to their physical and
mental health and development.

**P07** (5) Whether children worked within or outside regular school hours, or during night hours, for the employer.

**P08** (6) A statement that the auditing company is not a government agency and is not authorized to verify compliance with state and federal labor laws or other health and safety regulations.
-/

/-!
## Choices made where the text is open

- "Clear and conspicuous" link is not defined; I rely on the postedLink fact and do not use it in either function.
- (b)(1) is modelled as one item (date, time and shift together); a report with only part of it counts as missing that item.
- (b)(3) "policies the employer has and had": one flag, no separate check for past policies.
- The section sets no deadline for posting the link and no penalty; neither is modelled.
-/

/-!
## Points a checker marked as unclear or missing

- The section does not say what an employer with no internet website must do. mustPostLink returns true whenever there was a voluntary audit.
- P05 requires a copy of 'any' written policies and procedures the employer has and had about child employees. If the employer has no such written policies, there is nothing to copy and the item is satisfied. Case has no field for 'employer has written policies', so missingReportItems counts hasPolicies=false as missing even when no policies exist.
- voluntaryAudit folds two P01 conditions into one Bool: the audit was voluntary, and it was conducted at least in part to look at child labor. A voluntary social compliance audit with no child-labor purpose cannot be told apart from one that has that purpose.
-/

namespace CaliforniaLaw.LAB.S1251

/-- An employer and its audit report, from LAB 1251. -/
structure Case where
  /-- P01: the employer voluntarily subjected itself to a social compliance audit (in whole or part aimed at child labor). -/
  voluntaryAudit : Bool := false
  /-- P01: the employer posted a clear and conspicuous link on its website to the report. -/
  postedLink : Bool := false
  /-- (b)(1) P03: report gives the year, month, day, time of audit and day or night shift. -/
  hasDateTimeShift : Bool := false
  /-- (b)(2) P04: report states whether the employer did or did not engage in or support child labor. -/
  hasChildLaborStatement : Bool := false
  /-- (b)(3) P05: report includes a copy of written policies and procedures on child employees. -/
  hasPolicies : Bool := false
  /-- (b)(4) P06: report states whether children were exposed to hazardous or unsafe situations. -/
  hasHazardStatement : Bool := false
  /-- (b)(5) P07: report states whether children worked within or outside school hours or at night. -/
  hasHoursStatement : Bool := false
  /-- (b)(6) P08: report states the auditor is not a government agency and not authorized to verify compliance. -/
  hasAuditorDisclaimer : Bool := false
  deriving DecidableEq, Repr

/-- Count 1 for true, 0 for false. -/
def b2n (b : Bool) : Nat := if b then 1 else 0

/-- Whether the employer is required to post the link under (a). Does not cover whether it did. -/
-- (a) "An employer who has voluntarily subjected itself to a social compliance audit, whether the
-- audit is conducted in part, or in whole, to determine if child labor is involved ..., shall post
-- a clear and conspicuous link on its internet website to a report detailing the findings ..."
def mustPostLink (c : Case) : Bool :=
  c.voluntaryAudit

/-- Number of the six required report contents (b)(1)-(b)(6) that are missing. Range 0..6.
Returns 0 if no report is required (no voluntary audit). -/
-- (b) "A report described in subdivision (a) shall contain all of the following: (1) ... (6)"
def missingReportItems (c : Case) : Nat :=
  if c.voluntaryAudit then
    b2n (!c.hasDateTimeShift) + b2n (!c.hasChildLaborStatement) + b2n (!c.hasPolicies) +
    b2n (!c.hasHazardStatement) + b2n (!c.hasHoursStatement) + b2n (!c.hasAuditorDisclaimer)
  else 0

def fullReport : Case :=
  { voluntaryAudit := true, hasDateTimeShift := true, hasChildLaborStatement := true,
    hasPolicies := true, hasHazardStatement := true, hasHoursStatement := true,
    hasAuditorDisclaimer := true }

#guard mustPostLink {} == false
#guard mustPostLink { voluntaryAudit := true } == true
#guard mustPostLink { voluntaryAudit := true, postedLink := true } == true
#guard missingReportItems {} == 0
#guard missingReportItems { hasPolicies := true } == 0
#guard missingReportItems { voluntaryAudit := true } == 6
#guard missingReportItems fullReport == 0
#guard missingReportItems { fullReport with hasDateTimeShift := false } == 1
#guard missingReportItems { fullReport with hasAuditorDisclaimer := false, hasPolicies := false } == 2
#guard missingReportItems { voluntaryAudit := true, hasDateTimeShift := true, hasChildLaborStatement := true, hasPolicies := true } == 3

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no audit, no duty (P01): duty arises only from a voluntary audit
#guard (mustPostLink {} == false)

-- voluntary audit, duty (P01): voluntary social compliance audit triggers the link duty
#guard (mustPostLink {voluntaryAudit := true} == true)

-- voluntary audit and link posted (P01): the duty exists whether or not it was met
#guard (mustPostLink {voluntaryAudit := true, postedLink := true} == true)

-- link posted without audit (P01): posting voluntarily does not create the duty
#guard (mustPostLink {postedLink := true} == false)

-- no audit, nothing missing counted (P02): no report required without a voluntary audit
#guard (missingReportItems {} == 0)

-- audit, empty report (P02 P03 P04 P05 P06 P07 P08): all six items missing
#guard (missingReportItems {voluntaryAudit := true} == 6)

-- audit, complete report (P02 P03 P04 P05 P06 P07 P08): all six items present
#guard (missingReportItems {voluntaryAudit := true, hasDateTimeShift := true, hasChildLaborStatement := true, hasPolicies := true, hasHazardStatement := true, hasHoursStatement := true, hasAuditorDisclaimer := true} == 0)

-- audit, missing only disclaimer (P08): (b)(6) statement missing
#guard (missingReportItems {voluntaryAudit := true, hasDateTimeShift := true, hasChildLaborStatement := true, hasPolicies := true, hasHazardStatement := true, hasHoursStatement := true} == 1)

-- audit, missing only date/time/shift (P03): (b)(1) missing
#guard (missingReportItems {voluntaryAudit := true, hasChildLaborStatement := true, hasPolicies := true, hasHazardStatement := true, hasHoursStatement := true, hasAuditorDisclaimer := true} == 1)

-- audit, missing only policies (P05): (b)(3) missing
#guard (missingReportItems {voluntaryAudit := true, hasDateTimeShift := true, hasChildLaborStatement := true, hasHazardStatement := true, hasHoursStatement := true, hasAuditorDisclaimer := true} == 1)

-- audit, three present (P04 P06 P07): (b)(1), (b)(3), (b)(6) missing
#guard (missingReportItems {voluntaryAudit := true, hasChildLaborStatement := true, hasHazardStatement := true, hasHoursStatement := true} == 3)

-- audit, only date present (P03): five of six missing
#guard (missingReportItems {voluntaryAudit := true, hasDateTimeShift := true} == 5)

-- no audit, complete report fields (P01 P02): no report required
#guard (missingReportItems {hasDateTimeShift := true, hasChildLaborStatement := true, hasPolicies := true, hasHazardStatement := true, hasHoursStatement := true, hasAuditorDisclaimer := true} == 0)

end CaliforniaLaw.LAB.S1251
