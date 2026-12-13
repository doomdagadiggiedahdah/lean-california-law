/-!
# Code of Civil Procedure § 116.541

Status: **passed**

## The law

Stats. 1995, Ch. 366, Sec. 2 (AB 725, 1995-96 session). In force from 1996-01-01.

**P01** (a) Notwithstanding Section 116.540 or any other provision of law, the Department of Corrections or the Department of the Youth Authority may appear and participate in a small claims action through a regular employee, who is employed or appointed for purposes other than solely representing that department in small claims court.

**P02** (b) Where the Department of Corrections or the Department of the Youth Authority is named as a defendant in small claims court, the representative
of the department is not required to personally appear to challenge the plaintiff’s compliance with the pleading requirements and may submit pleadings or declarations to assert that challenge.

**P03** (c) At the hearing of a small claims action, the court shall require any individual who is appearing as a representative of the Department of Corrections or the Department of the Youth Authority under subdivision (a) to file a declaration stating (1) that the individual is authorized to appear for the party, (2) the basis for that authorization, and (3) that the individual is not employed solely to represent the party in small claims court.

**P04** (d) Nothing in this section shall operate or be construed to authorize an attorney to participate in a small claims action except as expressly provided in Section 116.530.

**P05** (e) For purposes
of this section, all references to the Department of Corrections or the Department of the Youth Authority include an employee thereof, against whom a claim has been filed under this chapter arising out of his or her duties as an employee of that department.
-/

/-!
## Choices made where the text is open

- Is the declaration in P03 a condition of the representative's right to appear, or only a duty the court enforces? Assumed: a condition.
- Does an attorney allowed by Section 116.530 also need the P03 declaration? Assumed: no, 116.530 alone governs attorneys.
- Qualified regular employee who has not (yet) filed the P03 declaration: P03 says the court shall require it at the hearing, but it is not clear whether lacking it bars appearance under this function.
- Attorney whom Section 116.530 expressly allows: P04 defers to 116.530, but whether that counts as appearing "through this person" under this section is unclear.
-/

/-!
## Points a checker marked as unclear or missing

- P03 makes the declaration something the court requires at the hearing. The code treats filing it as a condition of being allowed to appear, which is a fair reading.
- P02 says 'to challenge the plaintiff's compliance with the pleading requirements'. The code reads this as applying only when the appearance is solely for that challenge, which is reasonable.
- An attorney who is also a regular employee gets 0 unless 116.530 allows them. This follows P04.
-/

namespace CaliforniaLaw.CCP.S116_541

/-- Facts about a person who appears in small claims court for a state corrections or youth department (CCP 116.541). -/
structure Case where
  /-- The party is the Department of Corrections, the Department of the Youth Authority, or an employee of one sued over his or her duties (P01, P05). -/
  partyIsCoveredDepartment : Bool := false
  /-- The person appearing is a regular employee of the department (P01). -/
  isRegularEmployee : Bool := false
  /-- The person is employed or appointed solely to represent the department in small claims court (P01, P03). -/
  employedSolelyForSmallClaims : Bool := false
  /-- The person appearing is an attorney (P04). -/
  isAttorney : Bool := false
  /-- Section 116.530 expressly allows this attorney to take part (P04). -/
  attorneyAllowedBy116_530 : Bool := false
  /-- The department is the defendant (P02). -/
  departmentIsDefendant : Bool := false
  /-- The purpose is only to challenge the plaintiff's compliance with pleading requirements (P02). -/
  onlyChallengingPleadings : Bool := false
  /-- The person has filed a declaration of authority, its basis, and that they are not employed solely for small claims (P03). -/
  declarationFiled : Bool := false
  deriving DecidableEq, Repr

/-- Whether the department may appear and participate in the small claims hearing through this person (P01, P03, P04, P05).
1 = yes, 0 = no. Does not cover whether the claim itself succeeds. -/
/- P01: "may appear and participate in a small claims action through a regular employee, who is employed or appointed for purposes other than solely representing that department in small claims court."
   P03: "the court shall require any individual who is appearing as a representative ... to file a declaration"
   P04: "Nothing in this section shall ... authorize an attorney to participate in a small claims action except as expressly provided in Section 116.530."
   P05: references to the departments "include an employee thereof, against whom a claim has been filed".
   Reading: an attorney may take part only if 116.530 allows it; anyone else must be a regular employee,
   not employed solely for small claims, and have filed the declaration. -/
def may_appear_through_person (c : Case) : Nat :=
  if c.partyIsCoveredDepartment &&
     (if c.isAttorney then c.attorneyAllowedBy116_530
      else (c.isRegularEmployee && !c.employedSolelyForSmallClaims && c.declarationFiled))
  then 1 else 0

/-- Whether the department's representative must personally appear (1) or may instead submit pleadings or declarations (0) (P02).
Only meaningful when the department is a defendant and the challenge is only to the plaintiff's pleading compliance; otherwise 1. -/
/- P02: "Where the Department ... is named as a defendant in small claims court, the representative of the department is not required to personally appear to challenge the plaintiff's compliance with the pleading requirements and may submit pleadings or declarations to assert that challenge." -/
def must_personally_appear (c : Case) : Nat :=
  if c.partyIsCoveredDepartment && c.departmentIsDefendant && c.onlyChallengingPleadings then 0 else 1

#guard may_appear_through_person { partyIsCoveredDepartment := true, isRegularEmployee := true, declarationFiled := true } = 1
#guard may_appear_through_person { isRegularEmployee := true, declarationFiled := true } = 0
#guard may_appear_through_person { partyIsCoveredDepartment := true, isRegularEmployee := true, employedSolelyForSmallClaims := true, declarationFiled := true } = 0
#guard may_appear_through_person { partyIsCoveredDepartment := true, isRegularEmployee := true } = 0
#guard may_appear_through_person { partyIsCoveredDepartment := true, declarationFiled := true } = 0
#guard may_appear_through_person { partyIsCoveredDepartment := true, isRegularEmployee := true, isAttorney := true, declarationFiled := true } = 0
#guard may_appear_through_person { partyIsCoveredDepartment := true, isAttorney := true, attorneyAllowedBy116_530 := true } = 1
#guard must_personally_appear { partyIsCoveredDepartment := true, departmentIsDefendant := true, onlyChallengingPleadings := true } = 0
#guard must_personally_appear { partyIsCoveredDepartment := true, departmentIsDefendant := true } = 1
#guard must_personally_appear { partyIsCoveredDepartment := true, onlyChallengingPleadings := true } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- regular employee, not solely for small claims, declaration filed (P01 P03): P01 allows appearance through a regular employee not employed solely for small claims
#guard (may_appear_through_person {partyIsCoveredDepartment := true, isRegularEmployee := true, declarationFiled := true} == 1)

-- regular employee as defendant's representative (P01 P03): P01 applies whether plaintiff or defendant
#guard (may_appear_through_person {partyIsCoveredDepartment := true, isRegularEmployee := true, declarationFiled := true, departmentIsDefendant := true} == 1)

-- employed solely for small claims (P01 P03): P01 requires employment for purposes other than solely representing the department
#guard (may_appear_through_person {partyIsCoveredDepartment := true, isRegularEmployee := true, employedSolelyForSmallClaims := true, declarationFiled := true} == 0)

-- not a regular employee (P01): P01 requires a regular employee
#guard (may_appear_through_person {partyIsCoveredDepartment := true, isRegularEmployee := false, declarationFiled := true} == 0)

-- not regular and solely for small claims (P01): fails both P01 requirements
#guard (may_appear_through_person {partyIsCoveredDepartment := true, isRegularEmployee := false, employedSolelyForSmallClaims := true, declarationFiled := true} == 0)

-- party not a covered department (P01 P05): the section only authorizes the two departments (and their sued employees)
#guard (may_appear_through_person {partyIsCoveredDepartment := false, isRegularEmployee := true, declarationFiled := true} == 0)

-- attorney not allowed by 116.530 (P01 P04): P04: nothing in the section authorizes an attorney to participate except per 116.530
#guard (may_appear_through_person {partyIsCoveredDepartment := true, isRegularEmployee := true, declarationFiled := true, isAttorney := true, attorneyAllowedBy116_530 := false} == 0)

-- defendant, only pleading challenge (P02): P02: representative need not personally appear and may submit pleadings or declarations
#guard (must_personally_appear {partyIsCoveredDepartment := true, departmentIsDefendant := true, onlyChallengingPleadings := true} == 0)

-- sued employee, only pleading challenge (P02 P05): P05 includes sued employee in the department; P02 applies
#guard (must_personally_appear {partyIsCoveredDepartment := true, isRegularEmployee := true, departmentIsDefendant := true, onlyChallengingPleadings := true, declarationFiled := true} == 0)

-- defendant, challenge not limited to pleadings (P02): P02 excuses appearance only for the pleading-compliance challenge
#guard (must_personally_appear {partyIsCoveredDepartment := true, departmentIsDefendant := true, onlyChallengingPleadings := false} == 1)

-- department is plaintiff, pleading challenge (P02): P02 applies only where department is named as defendant
#guard (must_personally_appear {partyIsCoveredDepartment := true, departmentIsDefendant := false, onlyChallengingPleadings := true} == 1)

-- not a covered department, defendant pleading challenge (P02): P02 applies only to the two departments
#guard (must_personally_appear {partyIsCoveredDepartment := false, departmentIsDefendant := true, onlyChallengingPleadings := true} == 1)

-- all defaults (P02): no P02 conditions met
#guard (must_personally_appear {} == 1)

-- all defaults may appear (P01): no covered party, no regular employee
#guard (may_appear_through_person {} == 0)

end CaliforniaLaw.CCP.S116_541
