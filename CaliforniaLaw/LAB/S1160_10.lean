/-!
# Labor Code § 1160.10

Status: **passed**

## The law

Stats. 2022, Ch. 673, Sec. 4 (AB 2183, 2021-22 session). In force from 2023-01-01.

**P01** (a) (1) Any employer who commits an unfair labor practice shall, in addition to any remedy ordered by the board, be subject to a civil penalty in an amount not to exceed ten thousand dollars ($10,000) for each violation.

**P02** (2) In cases involving violations of subdivision (c) or (d) of Section 1153, or involving any violation of Section 1153 that results in the discharge of an employee or other serious economic harm to an employee, the board shall double the amount of the penalty to an amount not to exceed twenty-five thousand dollars ($25,000).

**P03** (b) In determining the amount of any civil
penalty to be imposed under this section, the board shall consider the following:

**P04** (1) The gravity of the unfair labor practice.

**P05** (2) The impact of the unfair labor practice on the charging party, on other persons seeking to exercise rights guaranteed by this part, and on the public interest.

**P06** (3) The financial circumstances of the employer.

**P07** (c) If the board determines, based on the particular facts and circumstances of a case, that imposing personal liability on a director or officer of an employer, a civil penalty pursuant to this section may also be assessed against a director or officer of the employer who directed or committed the violation, had established a
policy that led to the violation, or had actual or constructive knowledge of, and the authority to prevent, the violation and failed to do so.
-/

/-!
## Choices made where the text is open

- "Double the amount of the penalty to an amount not to exceed $25,000": doubling $10,000 would be $20,000, but the text says $25,000. The explicit $25,000 cap is used.
- Whether the doubling in (a)(2) is mandatory per se or only raises the ceiling: modelled as raising the ceiling.
- (c) personal liability of directors or officers is left to the board and not modelled; the header has no facts for it.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says 'double the amount of the penalty to an amount not to exceed $25,000'. Doubling a $10,000-capped base yields at most $20,000, but the stated ceiling is $25,000; the code uses $25,000, which follows the express text.
- Director/officer personal liability (P07) and the mandatory considerations (P03-P06) are not modeled; the model also does not compute the doubled amount from an actual base penalty, only the maximum.
-/

namespace CaliforniaLaw.LAB.S1160_10

/-- Facts about one unfair labor practice violation. -/
structure Case where
  /-- The violator is an employer who committed an unfair labor practice (P01). -/
  employerCommittedULP : Bool := true
  /-- The violation is of subdivision (c) or (d) of Section 1153 (P02). -/
  violates1153cOr1153d : Bool := false
  /-- The violation is of any part of Section 1153 and resulted in discharge of an employee or other serious economic harm to an employee (P02). -/
  violates1153WithDischargeOrSeriousHarm : Bool := false
  deriving DecidableEq, Repr

/-- Maximum civil penalty, in cents, the board may impose on the employer for this one violation (P01, P02): 1,000,000 normally, 2,500,000 in the doubled cases; 0 if no employer ULP. Does not cover the amount actually chosen under (b), remedies ordered by the board, or liability of directors or officers under (c). -/
-- "(a)(1) ... a civil penalty in an amount not to exceed ten thousand dollars ($10,000) for each
-- violation. (2) In cases involving violations of subdivision (c) or (d) of Section 1153, or
-- involving any violation of Section 1153 that results in the discharge of an employee or other
-- serious economic harm to an employee, the board shall double the amount of the penalty to an
-- amount not to exceed twenty-five thousand dollars ($25,000)."
-- The cap is $25,000 (not $20,000) in the doubled cases, as the text says.
def maxPenaltyCents (c : Case) : Nat :=
  if c.employerCommittedULP then
    if c.violates1153cOr1153d || c.violates1153WithDischargeOrSeriousHarm then 2500000 else 1000000
  else 0

#guard maxPenaltyCents {} = 1000000
#guard maxPenaltyCents { violates1153cOr1153d := true } = 2500000
#guard maxPenaltyCents { violates1153WithDischargeOrSeriousHarm := true } = 2500000
#guard maxPenaltyCents { violates1153cOr1153d := true, violates1153WithDischargeOrSeriousHarm := true } = 2500000
#guard maxPenaltyCents { employerCommittedULP := false } = 0
#guard maxPenaltyCents { employerCommittedULP := false, violates1153cOr1153d := true } = 0
#guard maxPenaltyCents {} < 1000001
#guard maxPenaltyCents { violates1153cOr1153d := true } > 1000000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary violation (P01): up to $10,000 per violation
#guard (maxPenaltyCents {} == 1000000)

-- 1153(c)/(d) violation (P01 P02): doubled, capped at $25,000
#guard (maxPenaltyCents {violates1153cOr1153d := true} == 2500000)

-- discharge or serious harm (P01 P02): doubled, capped at $25,000
#guard (maxPenaltyCents {violates1153WithDischargeOrSeriousHarm := true} == 2500000)

-- both aggravating (P01 P02): still capped at $25,000
#guard (maxPenaltyCents {violates1153cOr1153d := true, violates1153WithDischargeOrSeriousHarm := true} == 2500000)

-- no employer ULP (P01): no employer unfair labor practice
#guard (maxPenaltyCents {employerCommittedULP := false} == 0)

-- no ULP, 1153(c) flag (P01): no employer ULP
#guard (maxPenaltyCents {employerCommittedULP := false, violates1153cOr1153d := true} == 0)

-- no ULP, discharge flag (P01): no employer ULP
#guard (maxPenaltyCents {employerCommittedULP := false, violates1153WithDischargeOrSeriousHarm := true} == 0)

-- no ULP, both flags (P01): no employer ULP
#guard (maxPenaltyCents {employerCommittedULP := false, violates1153cOr1153d := true, violates1153WithDischargeOrSeriousHarm := true} == 0)

-- ordinary cap not 2,000,000 (P01 P02): doubling capped at $25,000, not literal 2x10,000
#guard (maxPenaltyCents {violates1153cOr1153d := true} != 2000000)

-- ordinary cap decide (P01): $10,000
#guard (decide (maxPenaltyCents {employerCommittedULP := true} = 1000000))

-- aggravated exceeds ordinary (P01 P02): doubled case higher
#guard (decide (maxPenaltyCents {violates1153WithDischargeOrSeriousHarm := true} > maxPenaltyCents {}))

-- aggravated difference (P01 P02): 25,000 - 10,000 = 15,000 dollars
#guard (maxPenaltyCents {violates1153cOr1153d := true} - maxPenaltyCents {} == 1500000)

end CaliforniaLaw.LAB.S1160_10
