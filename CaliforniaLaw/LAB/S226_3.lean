/-!
# Labor Code § 226.3

Status: **passed**

## The law

Stats. 1992, Ch. 424, Sec. 1 (AB 3123, 1991-92 session). In force from 1993-01-01.

**P01** Any employer who violates subdivision (a) of Section 226 shall be subject to a civil penalty in the amount of two hundred fifty dollars ($250) per employee per violation in an initial citation and one thousand dollars ($1,000) per employee for each violation in a subsequent citation, for which the employer fails to provide the employee a wage deduction statement or fails to keep the records required in subdivision (a) of Section 226.

**P02** The civil penalties provided for in this section are in addition to any other penalty provided by law.

**P03** In enforcing this section, the Labor Commissioner shall take into consideration whether the violation was inadvertent, and in his or her discretion, may decide not to penalize an employer for a first violation when that violation was due to a clerical error or inadvertent mistake.
-/

/-!
## Choices made where the text is open

- Is "first violation" (P03) the same as "initial citation" (P01)? I treated them as separate facts. A subsequent citation can in principle concern a first violation; I let the Commissioner decline only when firstViolation, clericalOrInadvertent and commissionerDeclines are all true.
- "Per employee per violation" versus "per employee for each violation": I treated both the same, one count per employee-violation pair, from the header.
- P01's closing phrase "for which the employer fails to provide the employee a wage deduction statement or fails to keep the records" is read as describing the violation of 226(a), already in the violated226a fact.
- Whether the Commissioner can reduce rather than fully waive the penalty is not stated; I model only all or nothing.
- P03 says the Commissioner "shall take into consideration" inadvertence; that consideration is not a rule outcome and is not modelled beyond the decline flag.
- A subsequent citation marked as the employer's first violation: inconsistent facts; whether the P03 decline can apply.
-/

/-!
## Points a checker marked as unclear or missing

- P03 discretion is modeled as an input commissionerDeclines that zeroes the penalty only for a first, clerical/inadvertent violation; fair reading of 'may decide not to penalize'.
- the facts allow firstViolation = true together with subsequentCitation = true, an inconsistent combination the section does not address; the code would then allow the waiver at the $1,000 rate.
- P02 (cumulative with other penalties) is outside the computed amount by design.
-/

namespace CaliforniaLaw.LAB.S226_3

/-- Facts about one employer's wage-statement violations in one citation. -/
structure Case where
  /-- P01: the employer violated Section 226(a) (failed to provide a wage deduction statement or keep required records). -/
  violated226a : Bool := false
  /-- P01: this is a subsequent citation (not the initial citation). -/
  subsequentCitation : Bool := false
  /-- P01: number of employee-violation pairs cited (each employee for each violation counts once). -/
  employeeViolations : Nat := 0
  /-- P03: this is the employer's first violation. -/
  firstViolation : Bool := false
  /-- P03: the violation was due to clerical error or inadvertent mistake. -/
  clericalOrInadvertent : Bool := false
  /-- P03: the Labor Commissioner, in discretion, decides not to penalize. -/
  commissionerDeclines : Bool := false
  deriving DecidableEq, Repr

-- Helper (not part of the header).
/-- P03: the Commissioner may decline only for a first violation due to clerical error or inadvertent mistake, and chooses to. -/
def properlyDeclined (c : Case) : Bool :=
  c.firstViolation && c.clericalOrInadvertent && c.commissionerDeclines

/-- Civil penalty in cents under this section ($250 per employee per violation in an initial citation, $1,000 in a subsequent one; zero if the Commissioner properly declines under P03).
Does not cover other penalties provided by law (P02). -/
/- P01: "Any employer who violates subdivision (a) of Section 226 shall be subject to a civil penalty in
   the amount of two hundred fifty dollars ($250) per employee per violation in an initial citation and
   one thousand dollars ($1,000) per employee for each violation in a subsequent citation ..."
   P03: "the Labor Commissioner shall take into consideration whether the violation was inadvertent, and
   in his or her discretion, may decide not to penalize an employer for a first violation when that
   violation was due to a clerical error or inadvertent mistake."
   Amounts are in cents: 25000 and 100000. -/
def civilPenaltyCents (c : Case) : Nat :=
  if !c.violated226a || properlyDeclined c then 0
  else c.employeeViolations * (if c.subsequentCitation then 100000 else 25000)

#guard civilPenaltyCents { violated226a := true, employeeViolations := 1 } == 25000
#guard civilPenaltyCents { violated226a := true, employeeViolations := 3 } == 75000
#guard civilPenaltyCents { violated226a := true, subsequentCitation := true, employeeViolations := 1 } == 100000
#guard civilPenaltyCents { violated226a := true, subsequentCitation := true, employeeViolations := 3 } == 300000
#guard civilPenaltyCents { violated226a := true, employeeViolations := 0 } == 0
#guard civilPenaltyCents { violated226a := false, employeeViolations := 3 } == 0
#guard civilPenaltyCents { violated226a := true, employeeViolations := 2, firstViolation := true, clericalOrInadvertent := true, commissionerDeclines := true } == 0
#guard civilPenaltyCents { violated226a := true, employeeViolations := 2, firstViolation := false, clericalOrInadvertent := true, commissionerDeclines := true } == 50000
#guard civilPenaltyCents { violated226a := true, employeeViolations := 2, firstViolation := true, clericalOrInadvertent := false, commissionerDeclines := true } == 50000
#guard civilPenaltyCents { violated226a := true, employeeViolations := 2, firstViolation := true, clericalOrInadvertent := true, commissionerDeclines := false } == 50000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- initial one (P01): $250 per employee per violation, initial
#guard (civilPenaltyCents {violated226a := true, employeeViolations := 1} == 25000)

-- initial four (P01): 4 x $250 = $1,000
#guard (civilPenaltyCents {violated226a := true, employeeViolations := 4} == 100000)

-- initial ten (P01): 10 x $250 = $2,500
#guard (civilPenaltyCents {violated226a := true, employeeViolations := 10} == 250000)

-- subsequent one (P01): $1,000 per employee per violation, subsequent
#guard (civilPenaltyCents {violated226a := true, subsequentCitation := true, employeeViolations := 1} == 100000)

-- subsequent three (P01): 3 x $1,000
#guard (civilPenaltyCents {violated226a := true, subsequentCitation := true, employeeViolations := 3} == 300000)

-- no violation (P01): penalty only for violating 226(a)
#guard (civilPenaltyCents {violated226a := false, employeeViolations := 3} == 0)

-- initial zero (P01): no employee-violations
#guard (civilPenaltyCents {violated226a := true, employeeViolations := 0} == 0)

-- subsequent zero (P01): no employee-violations
#guard (civilPenaltyCents {violated226a := true, subsequentCitation := true, employeeViolations := 0} == 0)

-- proper decline (P03): first violation, clerical, commissioner declines
#guard (civilPenaltyCents {violated226a := true, employeeViolations := 2, firstViolation := true, clericalOrInadvertent := true, commissionerDeclines := true} == 0)

-- clerical but not declined (P01 P03): decline is discretionary
#guard (civilPenaltyCents {violated226a := true, employeeViolations := 2, firstViolation := true, clericalOrInadvertent := true, commissionerDeclines := false} == 50000)

-- declined but not clerical (P01 P03): discretion only for clerical/inadvertent
#guard (civilPenaltyCents {violated226a := true, employeeViolations := 2, firstViolation := true, clericalOrInadvertent := false, commissionerDeclines := true} == 50000)

-- declined but not first (P01 P03): discretion only for first violation
#guard (civilPenaltyCents {violated226a := true, employeeViolations := 2, firstViolation := false, clericalOrInadvertent := true, commissionerDeclines := true} == 50000)

-- subsequent declined not first (P01 P03): not a first violation; 2 x $1,000
#guard (civilPenaltyCents {violated226a := true, subsequentCitation := true, employeeViolations := 2, firstViolation := false, clericalOrInadvertent := true, commissionerDeclines := true} == 200000)

end CaliforniaLaw.LAB.S226_3
