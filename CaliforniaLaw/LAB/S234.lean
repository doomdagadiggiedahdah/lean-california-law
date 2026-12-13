/-!
# Labor Code § 234

Status: **passed**

## The law

Stats. 2002, Ch. 1107, Sec. 1 (SB 1471, 2001-02 session). In force from 2003-01-01.

**P01** An employer absence control policy that counts sick leave taken pursuant to Section 233 as an absence that may lead to or result in discipline, discharge, demotion, or suspension is a per se violation of Section 233.

**P02** An employee working under this policy is entitled to appropriate legal and equitable relief pursuant to Section 233.
-/

namespace CaliforniaLaw.LAB.S234

/-- Facts about an employer absence control policy under LAB 234. -/
structure Case where
  /-- The employer has an absence control policy (P01). -/
  hasAbsencePolicy : Bool := false
  /-- The policy counts sick leave taken pursuant to Section 233 as an absence (P01). -/
  countsSection233SickLeaveAsAbsence : Bool := false
  /-- Such an absence may lead to or result in discipline, discharge, demotion, or suspension (P01). -/
  absenceMayLeadToDiscipline : Bool := false
  deriving DecidableEq, Repr

/-- True if the policy is a per se violation of Section 233 (P01), entitling an employee under it to relief (P02). Does not cover the amount or type of relief. -/
-- P01: "An employer absence control policy that counts sick leave taken pursuant to Section 233 as an absence that may lead to or result in discipline, discharge, demotion, or suspension is a per se violation of Section 233."
-- P02: an employee working under this policy is entitled to relief; that is the same condition, relief itself is not modelled.
def isPerSeViolation (c : Case) : Bool :=
  c.hasAbsencePolicy && c.countsSection233SickLeaveAsAbsence && c.absenceMayLeadToDiscipline

#guard isPerSeViolation {} = false
#guard isPerSeViolation { hasAbsencePolicy := true, countsSection233SickLeaveAsAbsence := true, absenceMayLeadToDiscipline := true } = true
#guard isPerSeViolation { hasAbsencePolicy := false, countsSection233SickLeaveAsAbsence := true, absenceMayLeadToDiscipline := true } = false
#guard isPerSeViolation { hasAbsencePolicy := true, countsSection233SickLeaveAsAbsence := false, absenceMayLeadToDiscipline := true } = false
#guard isPerSeViolation { hasAbsencePolicy := true, countsSection233SickLeaveAsAbsence := true, absenceMayLeadToDiscipline := false } = false
#guard isPerSeViolation { hasAbsencePolicy := true } = false
#guard isPerSeViolation { countsSection233SickLeaveAsAbsence := true } = false
#guard isPerSeViolation { absenceMayLeadToDiscipline := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all three (P01 P02): per se violation
#guard (isPerSeViolation {hasAbsencePolicy := true, countsSection233SickLeaveAsAbsence := true, absenceMayLeadToDiscipline := true} == true)

-- no policy (P01): needs absence control policy
#guard (isPerSeViolation {hasAbsencePolicy := false, countsSection233SickLeaveAsAbsence := true, absenceMayLeadToDiscipline := true} == false)

-- does not count sick leave (P01): must count 233 sick leave
#guard (isPerSeViolation {hasAbsencePolicy := true, countsSection233SickLeaveAsAbsence := false, absenceMayLeadToDiscipline := true} == false)

-- no discipline consequence (P01): must possibly lead to discipline
#guard (isPerSeViolation {hasAbsencePolicy := true, countsSection233SickLeaveAsAbsence := true, absenceMayLeadToDiscipline := false} == false)

-- only policy (P01): missing two
#guard (isPerSeViolation {hasAbsencePolicy := true} == false)

-- only counting (P01): missing two
#guard (isPerSeViolation {countsSection233SickLeaveAsAbsence := true} == false)

-- only discipline (P01): missing two
#guard (isPerSeViolation {absenceMayLeadToDiscipline := true} == false)

-- nothing (P01): no elements
#guard (isPerSeViolation {} == false)

-- all three, decide form (P01 P02): per se violation
#guard (decide (isPerSeViolation {hasAbsencePolicy := true, countsSection233SickLeaveAsAbsence := true, absenceMayLeadToDiscipline := true} = true))

-- no policy, decide form (P01): needs policy
#guard (decide (isPerSeViolation {countsSection233SickLeaveAsAbsence := true, absenceMayLeadToDiscipline := true} = false))

-- no counting, decide form (P01): must count 233 leave
#guard (decide (isPerSeViolation {hasAbsencePolicy := true, absenceMayLeadToDiscipline := true} = false))

-- no discipline, decide form (P01): must possibly lead to discipline
#guard (decide (isPerSeViolation {hasAbsencePolicy := true, countsSection233SickLeaveAsAbsence := true} = false))

end CaliforniaLaw.LAB.S234
