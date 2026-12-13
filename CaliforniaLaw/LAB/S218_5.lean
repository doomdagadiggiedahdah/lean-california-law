/-!
# Labor Code § 218.5

Status: **passed**

## The law

Stats. 2013, Ch. 142, Sec. 1 (SB 462, 2013-14 session). In force from 2014-01-01.

**P01** (a) In any action brought for the nonpayment of wages, fringe benefits, or health and welfare or pension fund contributions, the court shall award reasonable attorney’s fees and costs to the prevailing party if any party to the action requests attorney’s fees and costs upon the initiation of the action.

**P02** However, if the prevailing party in the court action is not an employee, attorney’s fees and costs shall be awarded pursuant to this section only if the court finds that the employee brought the court action in bad faith.

**P03** This section shall not apply to an action brought by the Labor Commissioner.

**P04** This section shall not apply to a surety issuing a bond pursuant to Chapter 9 (commencing with Section 7000) of Division 3 of the Business and Professions Code or to an action to enforce a mechanics lien brought under Chapter 4 (commencing with Section 8400) of Title 2 of Part 6 of Division 4 of the Civil Code.

**P05** (b) This section
does not apply to any cause of action for which attorney’s fees are recoverable under Section 1194.
-/

/-!
## Choices made where the text is open

- If the employee prevails and the court finds the employee acted in bad faith, I still award fees to the employee (the bad-faith limit in P02 applies only when a non-employee prevails). Please confirm.
-/

/-!
## Points a checker marked as unclear or missing

- P04 says the section 'shall not apply to a surety issuing a bond'. That could exclude the whole action or only fee awards for or against the surety. The code excludes an action against such a surety entirely, which is a fair reading.
- P05 excludes a 'cause of action' for which fees are recoverable under 1194. The code works at the level of the whole case, so a mixed action with both 1194 and non-1194 causes cannot be split.
- Whether a party is an 'employee' is an input. The amount of 'reasonable' fees is not modeled.
-/

namespace CaliforniaLaw.LAB.S218_5

/-- Who the prevailing party in the court action is (P01, P02). -/
inductive Prevailing where
  /-- An employee prevailed. -/
  | employee
  /-- A party who is not an employee prevailed. -/
  | nonEmployee
  /-- No party prevailed. -/
  | none
  deriving DecidableEq, Repr

/-- A court action. -/
structure Case where
  /-- Action is for nonpayment of wages, fringe benefits, or health and welfare or pension fund contributions (P01). -/
  nonpaymentAction : Bool := true
  /-- Any party requested attorney's fees and costs upon initiation of the action (P01). -/
  feesRequestedAtInitiation : Bool := false
  /-- Who prevailed (P01, P02). -/
  prevailing : Prevailing := .none
  /-- The court finds the employee brought the action in bad faith (P02). -/
  employeeBadFaith : Bool := false
  /-- Action was brought by the Labor Commissioner (P03). -/
  broughtByLaborCommissioner : Bool := false
  /-- Action is against a surety issuing a bond under B&P Code Division 3 Chapter 9 (P04). -/
  suretyOnContractorBond : Bool := false
  /-- Action is to enforce a mechanics lien under Civil Code Title 2 of Part 6 of Division 4, Chapter 4 (P04). -/
  mechanicsLienAction : Bool := false
  /-- A cause of action for which attorney's fees are recoverable under Labor Code Section 1194 (P05). -/
  fees1194Recoverable : Bool := false
  deriving DecidableEq, Repr

/-- Whether the court must award reasonable attorney's fees and costs to the prevailing party under this section. 1 = must award, 0 = this section does not require an award. Does NOT cover the amount. -/
/- P01: "the court shall award reasonable attorney's fees and costs to the prevailing party if any
   party to the action requests attorney's fees and costs upon the initiation of the action."
   P02: "if the prevailing party in the court action is not an employee, attorney's fees and costs
   shall be awarded pursuant to this section only if the court finds that the employee brought the
   court action in bad faith."
   P03: "shall not apply to an action brought by the Labor Commissioner."
   P04: "shall not apply to a surety ... or to an action to enforce a mechanics lien"
   P05: "does not apply to any cause of action for which attorney's fees are recoverable under Section 1194." -/
def mustAwardFees (c : Case) : Nat :=
  let excluded := c.broughtByLaborCommissioner || c.suretyOnContractorBond
                  || c.mechanicsLienAction || c.fees1194Recoverable
  let prevailingOk :=
    match c.prevailing with
    | Prevailing.employee => true
    | Prevailing.nonEmployee => c.employeeBadFaith
    | Prevailing.none => false
  if c.nonpaymentAction && c.feesRequestedAtInitiation && !excluded && prevailingOk then 1 else 0

#guard mustAwardFees { feesRequestedAtInitiation := true, prevailing := Prevailing.employee } = 1
#guard mustAwardFees { feesRequestedAtInitiation := true, prevailing := Prevailing.nonEmployee } = 0
#guard mustAwardFees { feesRequestedAtInitiation := true, prevailing := Prevailing.nonEmployee, employeeBadFaith := true } = 1
#guard mustAwardFees { feesRequestedAtInitiation := false, prevailing := Prevailing.employee } = 0
#guard mustAwardFees { feesRequestedAtInitiation := true, prevailing := Prevailing.none } = 0
#guard mustAwardFees { feesRequestedAtInitiation := true, prevailing := Prevailing.employee, broughtByLaborCommissioner := true } = 0
#guard mustAwardFees { feesRequestedAtInitiation := true, prevailing := Prevailing.employee, suretyOnContractorBond := true } = 0
#guard mustAwardFees { feesRequestedAtInitiation := true, prevailing := Prevailing.employee, mechanicsLienAction := true } = 0
#guard mustAwardFees { feesRequestedAtInitiation := true, prevailing := Prevailing.employee, fees1194Recoverable := true } = 0
#guard mustAwardFees { nonpaymentAction := false, feesRequestedAtInitiation := true, prevailing := Prevailing.employee } = 0
#guard mustAwardFees { feesRequestedAtInitiation := true, prevailing := Prevailing.employee, employeeBadFaith := true } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- employee prevails, fees requested (P01): basic rule
#guard (mustAwardFees {feesRequestedAtInitiation := true, prevailing := .employee} == 1)

-- employee prevails, no request (P01): fees must be requested at initiation
#guard (mustAwardFees {prevailing := .employee} == 0)

-- non-employee prevails, no bad faith (P01 P02): non-employee only gets fees on bad faith finding
#guard (mustAwardFees {feesRequestedAtInitiation := true, prevailing := .nonEmployee} == 0)

-- non-employee prevails, bad faith (P01 P02): bad faith finding allows award
#guard (mustAwardFees {feesRequestedAtInitiation := true, prevailing := .nonEmployee, employeeBadFaith := true} == 1)

-- non-employee, bad faith, no request (P01 P02): request still required
#guard (mustAwardFees {prevailing := .nonEmployee, employeeBadFaith := true} == 0)

-- employee prevails, bad faith flag set (P01 P02): bad faith limit applies only when prevailing party is not an employee
#guard (mustAwardFees {feesRequestedAtInitiation := true, prevailing := .employee, employeeBadFaith := true} == 1)

-- no prevailing party (P01): award goes to the prevailing party; none exists
#guard (mustAwardFees {feesRequestedAtInitiation := true, prevailing := .none} == 0)

-- not a nonpayment action (P01): section covers nonpayment actions only
#guard (mustAwardFees {nonpaymentAction := false, feesRequestedAtInitiation := true, prevailing := .employee} == 0)

-- Labor Commissioner action (P01 P03): does not apply to Labor Commissioner actions
#guard (mustAwardFees {feesRequestedAtInitiation := true, prevailing := .employee, broughtByLaborCommissioner := true} == 0)

-- Labor Commissioner, non-employee wins in bad faith (P02 P03): exclusion overrides
#guard (mustAwardFees {feesRequestedAtInitiation := true, prevailing := .nonEmployee, employeeBadFaith := true, broughtByLaborCommissioner := true} == 0)

-- surety on contractor bond (P04): does not apply to a surety issuing such bond
#guard (mustAwardFees {feesRequestedAtInitiation := true, prevailing := .employee, suretyOnContractorBond := true} == 0)

-- mechanics lien action (P04): does not apply to mechanics lien enforcement
#guard (mustAwardFees {feesRequestedAtInitiation := true, prevailing := .employee, mechanicsLienAction := true} == 0)

-- fees recoverable under 1194 (P05): (b) excludes 1194 causes of action
#guard (mustAwardFees {feesRequestedAtInitiation := true, prevailing := .employee, fees1194Recoverable := true} == 0)

-- 1194 with non-employee bad faith (P02 P05): (b) exclusion
#guard (mustAwardFees {feesRequestedAtInitiation := true, prevailing := .nonEmployee, employeeBadFaith := true, fees1194Recoverable := true} == 0)

-- default case (P01): no request, no prevailing party
#guard (mustAwardFees {} == 0)

end CaliforniaLaw.LAB.S218_5
