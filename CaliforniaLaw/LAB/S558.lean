/-!
# Labor Code § 558

Status: **passed**

## The law

Stats. 2015, Ch. 783, Sec. 1 (AB 970, 2015-16 session). In force from 2016-01-01.

**P01** (a) Any employer or other person acting on behalf of an employer who violates, or causes to be violated, a section of this chapter or any provision regulating hours and days of work in any order of the Industrial Welfare Commission shall be subject to a civil penalty as follows:

**P02** (1) For any initial violation, fifty dollars ($50) for each underpaid employee for each pay period for which the employee was underpaid in addition to an amount sufficient to recover underpaid wages.

**P03** (2) For each subsequent violation, one hundred dollars ($100) for each underpaid employee for each pay period for which
the employee was underpaid in addition to an amount sufficient to
recover underpaid wages.

**P04** (3) Wages recovered pursuant to this section shall be paid to the affected employee.

**P05** (b) If upon inspection or investigation the Labor Commissioner determines that a person had paid or caused to be paid a wage for overtime work in violation of any provision of this chapter, any provision regulating hours and days of work in any order of the Industrial Welfare Commission, or any applicable local overtime law, the Labor Commissioner may issue a citation.

**P06** The procedures for issuing, contesting, and enforcing judgments for citations or civil penalties issued by the Labor Commissioner for a violation of this chapter shall be the same as those set out in Section 1197.1.

**P07** (c) In a
jurisdiction where a local entity has the legal authority to issue a citation against an employer for a violation of any applicable local overtime law, the Labor Commissioner, pursuant to a request from the local entity, may issue a citation against an employer for a violation of any applicable local overtime law if the local entity has not cited the employer for the same violation.

**P08** If the Labor Commissioner issues a citation, the local entity shall not cite the employer for the same violation.

**P09** (d) The civil penalties provided for in this section are in addition to any other civil or criminal penalty provided by law.

**P10** (e) This
section
does not change the applicability of local overtime wage laws to any entity.
-/

/-!
## Choices made where the text is open

- Does the wage-recovery amount also apply to violations covered only by local overtime law? I limited it to subdivision (a) violations.
- The text does not define "initial" and "subsequent" violation. I rely on the isSubsequent flag in the header.
- Missing fact: whether penalties are counted per violation or capped when one pay period involves several violations. I add them up.
- Whether underpaid wages are counted under this section for a violation that falls only under a local overtime law (not covered by subdivision (a)).
-/

/-!
## Points a checker marked as unclear or missing

- P01 covers violations of the chapter even where no employee was underpaid. The code then gives a $0 penalty, because the amount is tied to underpaid employees and pay periods. That follows the text.
- The citation rules are not modeled. These are the Labor Commissioner's discretionary citation (P05), the local-entity request and no-prior-citation conditions (P07) and the local bar after an LC citation (P08).
- Whether a violation is 'subsequent' is an input. The code does not check whether an initial violation came before it in the list.
-/

namespace CaliforniaLaw.LAB.S558

/-- One violation by an employer (LAB 558). -/
structure Violation where
  /-- The violation is of a section of this chapter or of an IWC order provision regulating hours and days of work (subdivision (a)); false if only of a local overtime law. P01 -/
  coveredBySubdivisionA : Bool := true
  /-- This is a subsequent violation (not the initial one). P02, P03 -/
  isSubsequent : Bool := false
  /-- Number of (underpaid employee, pay period) pairs: each underpaid employee counted once for each pay period underpaid. P02, P03 -/
  employeePayPeriodsUnderpaid : Nat := 0
  /-- Total underpaid wages in cents for this violation. P02 -/
  underpaidWagesCents : Nat := 0
  deriving DecidableEq, Repr

/-- Facts: all violations by one employer. -/
structure Case where
  /-- The violations considered together. P01-P03 -/
  violations : List Violation := []
  deriving DecidableEq, Repr

/-- Penalty of one violation in cents. -/
/-
"(1) For any initial violation, fifty dollars ($50) for each underpaid employee for each pay period..."
"(2) For each subsequent violation, one hundred dollars ($100) for each underpaid employee for each pay period..."
Only violations covered by subdivision (a) count.
-/
def penaltyOf (v : Violation) : Nat :=
  if v.coveredBySubdivisionA then
    v.employeePayPeriodsUnderpaid * (if v.isSubsequent then 10000 else 5000)
  else 0

/-- Total civil penalty in cents under subdivision (a): $50 (5000) per employee-pay-period for an initial violation, $100 (10000) for a subsequent one. Does NOT include recovered wages, citations, or other penalties. -/
def civilPenaltyCents (c : Case) : Nat :=
  c.violations.foldl (fun acc v => acc + penaltyOf v) 0

/-- Total amount in cents to recover for underpaid wages, in addition to the penalty, payable to the affected employees (subdivision (a)(2)-(3)). -/
/-
"in addition to an amount sufficient to recover underpaid wages." "Wages recovered pursuant to this section shall be paid to the affected employee."
Only violations covered by subdivision (a) count.
-/
def wagesToRecoverCents (c : Case) : Nat :=
  c.violations.foldl
    (fun acc v => acc + (if v.coveredBySubdivisionA then v.underpaidWagesCents else 0)) 0

#guard civilPenaltyCents {} = 0
#guard civilPenaltyCents { violations := [{ employeePayPeriodsUnderpaid := 1 }] } = 5000
#guard civilPenaltyCents { violations := [{ employeePayPeriodsUnderpaid := 0 }] } = 0
#guard civilPenaltyCents { violations := [{ isSubsequent := true, employeePayPeriodsUnderpaid := 1 }] } = 10000
#guard civilPenaltyCents { violations := [{ employeePayPeriodsUnderpaid := 3 }, { isSubsequent := true, employeePayPeriodsUnderpaid := 2 }] } = 35000
#guard civilPenaltyCents { violations := [{ coveredBySubdivisionA := false, employeePayPeriodsUnderpaid := 4 }] } = 0
#guard wagesToRecoverCents {} = 0
#guard wagesToRecoverCents { violations := [{ underpaidWagesCents := 12345 }] } = 12345
#guard wagesToRecoverCents { violations := [{ underpaidWagesCents := 100 }, { isSubsequent := true, underpaidWagesCents := 250 }] } = 350
#guard wagesToRecoverCents { violations := [{ coveredBySubdivisionA := false, underpaidWagesCents := 100 }] } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no violations (P01): nothing
#guard (civilPenaltyCents {violations := []} == 0)

-- initial one pair (P02): $50
#guard (civilPenaltyCents {violations := [{employeePayPeriodsUnderpaid := 1}]} == 5000)

-- initial three pairs (P02): 3 x 5000
#guard (civilPenaltyCents {violations := [{employeePayPeriodsUnderpaid := 3}]} == 15000)

-- subsequent three pairs (P03): 3 x 10000
#guard (civilPenaltyCents {violations := [{isSubsequent := true, employeePayPeriodsUnderpaid := 3}]} == 30000)

-- initial plus subsequent (P02 P03): 10000 + 40000
#guard (civilPenaltyCents {violations := [{employeePayPeriodsUnderpaid := 2}, {isSubsequent := true, employeePayPeriodsUnderpaid := 4}]} == 50000)

-- zero pairs (P02): no underpaid employee-periods
#guard (civilPenaltyCents {violations := [{employeePayPeriodsUnderpaid := 0, underpaidWagesCents := 1000}]} == 0)

-- not covered by (a) (P01): only (a) violations
#guard (civilPenaltyCents {violations := [{coveredBySubdivisionA := false, employeePayPeriodsUnderpaid := 5}]} == 0)

-- covered and not covered (P01 P03): only the covered one counts
#guard (civilPenaltyCents {violations := [{coveredBySubdivisionA := false, employeePayPeriodsUnderpaid := 5}, {isSubsequent := true, employeePayPeriodsUnderpaid := 1}]} == 10000)

-- subsequent one pair (P03): $100
#guard (civilPenaltyCents {violations := [{isSubsequent := true, employeePayPeriodsUnderpaid := 1}]} == 10000)

-- wages one violation (P02 P04): underpaid wages
#guard (wagesToRecoverCents {violations := [{employeePayPeriodsUnderpaid := 2, underpaidWagesCents := 12345}]} == 12345)

-- wages two violations (P02 P03): 1000 + 2500
#guard (wagesToRecoverCents {violations := [{employeePayPeriodsUnderpaid := 1, underpaidWagesCents := 1000}, {isSubsequent := true, employeePayPeriodsUnderpaid := 1, underpaidWagesCents := 2500}]} == 3500)

-- wages none (P02): nothing
#guard (wagesToRecoverCents {violations := []} == 0)

-- wages subsequent (P03): underpaid wages
#guard (wagesToRecoverCents {violations := [{isSubsequent := true, employeePayPeriodsUnderpaid := 4, underpaidWagesCents := 80000}]} == 80000)

end CaliforniaLaw.LAB.S558
