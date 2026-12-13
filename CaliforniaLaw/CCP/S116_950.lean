/-!
# Code of Civil Procedure § 116.950

Status: **passed**

## The law

Stats. 2002, Ch. 784, Sec. 32 (SB 1316, 2001-02 session). In force from 2003-01-01.

**P01** (a) This section shall become operative only if the Department of Consumer Affairs determines that sufficient private or public funds are available in addition to the funds available in the department’s current budget to cover the costs of implementing this
section.

**P02** (b) There shall be established an advisory committee, constituted as set forth in this section, to study small claims practice and procedure, with particular attention given to the improvement of procedures for the enforcement of judgments.

**P03** (c) The members of the advisory committee shall serve without compensation, but shall be reimbursed for expenses actually and necessarily incurred by them in the performance of their duties.

**P04** (d) The advisory committee shall be composed as follows:

**P05** (1) The Attorney General or a representative.

**P06** (2) Two consumer representatives from consumer groups or agencies, appointed by the Secretary of the State and Consumer Services Agency.

**P07** (3) One representative appointed by the Speaker of the Assembly and one representative appointed by the President pro Tempore of the Senate.

**P08** (4) Two representatives appointed by the Board of Governors of the State Bar.

**P09** (5) Two representatives of the business community, appointed by the Secretary of Technology, Trade, and Commerce.

**P10** (6) Six judicial officers who have extensive experience presiding in small claims court, appointed by the Judicial Council.

**P11** Judicial officers appointed under this subdivision may include judicial officers of the superior court, judges of the appellate courts, retired judicial officers, and temporary judges.

**P12** (7) One representative appointed by the Governor.

**P13** (8) Two clerks of the court appointed by the Judicial Council.

**P14** (e) Staff assistance to the advisory committee shall be provided by the Department of Consumer Affairs, with the assistance of the Judicial Council, as needed.
-/

/-!
## Choices made where the text is open

- Who decides whether funds are "sufficient", and is the determination reviewable? Taken as the department's own determination (a given fact).
- Does the "operative only if" condition apply to the whole section including funding and staff duties? Assumed yes.
-/

/-!
## Points a checker marked as unclear or missing

- Only operativeness (P01) is modeled. Committee purpose (P02), compensation/reimbursement of actually and necessarily incurred expenses (P03), the 18-member composition and appointing authorities (P04-P13, incl. P11 eligible judicial officers), and staff assistance (P14) have no facts or functions, so questions about them cannot be answered.
-/

namespace CaliforniaLaw.CCP.S116_950

/-- Facts about the advisory committee provision. -/
structure Case where
  /-- The Department of Consumer Affairs determined that sufficient private or public funds are available, in addition to its current budget, to cover the costs of implementing this section. (P01) -/
  deptDeterminedFundsSufficient : Bool := false
  deriving DecidableEq, Repr

-- "This section shall become operative only if the Department of Consumer Affairs determines
-- that sufficient private or public funds are available in addition to the funds available in
-- the department's current budget to cover the costs of implementing this section."
/-- True if the section is operative (the small claims advisory committee is to be established). Does NOT cover committee membership or compensation. -/
def isOperative (c : Case) : Bool :=
  c.deptDeterminedFundsSufficient

#guard isOperative {} == false
#guard isOperative { deptDeterminedFundsSufficient := true } == true
#guard isOperative { deptDeterminedFundsSufficient := false } == false
#guard (isOperative { deptDeterminedFundsSufficient := true } && !isOperative {}) == true
#guard isOperative ({} : Case) == false
#guard isOperative { deptDeterminedFundsSufficient := !false } == true
#guard (!isOperative {}) == true
#guard (isOperative { deptDeterminedFundsSufficient := true } || false) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default: no determination (P01): operative only if department determines funds sufficient
#guard (isOperative {} == false)

-- determination made (P01): condition met
#guard (isOperative {deptDeterminedFundsSufficient := true} == true)

-- explicit no determination (P01): condition not met
#guard (isOperative {deptDeterminedFundsSufficient := false} == false)

-- anonymous true (P01): condition met
#guard (isOperative ⟨true⟩ == true)

-- anonymous false (P01): condition not met
#guard (isOperative ⟨false⟩ == false)

-- negated false case (P01): condition not met
#guard (!isOperative ⟨false⟩)

-- true case directly (P01): condition met
#guard (isOperative {deptDeterminedFundsSufficient := true})

-- the two cases differ (P01): only the determination decides
#guard (isOperative ⟨true⟩ != isOperative ⟨false⟩)

-- decide true (P01): condition met
#guard (decide (isOperative {deptDeterminedFundsSufficient := true} = true))

-- decide false (P01): condition not met
#guard (decide (isOperative {deptDeterminedFundsSufficient := false} = false))

-- both together (P01): operative exactly when determined
#guard (isOperative ⟨true⟩ && !isOperative ⟨false⟩)

-- equals the determination (P01): result matches the determination
#guard (isOperative ⟨true⟩ == true && isOperative ⟨false⟩ == false && isOperative {} == false)

end CaliforniaLaw.CCP.S116_950
