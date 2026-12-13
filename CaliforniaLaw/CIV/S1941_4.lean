/-!
# Civil Code § 1941.4

Status: **passed**

## The law

Stats. 2013, Ch. 183, Sec. 5 (SB 745, 2013-14 session). In force from 2014-01-01.

**P01** The lessor of a building intended for the residential occupation of human beings shall be responsible for installing at least one usable telephone jack and for placing and maintaining the inside telephone wiring in good working order, shall ensure that the inside telephone wiring meets the applicable standards of the most recent California Electrical Code, and shall make any required repairs.

**P02** The lessor shall not restrict or interfere with access by the telephone utility to its
telephone network facilities up to the demarcation point separating the inside wiring.
“Inside telephone wiring” for purposes of this section, means that portion of the telephone wire that connects the telephone equipment at the customer’s premises to the telephone network at a demarcation point determined by the telephone corporation in accordance with orders of the Public Utilities Commission.
-/

/-!
## Choices made where the text is open

- Does the duty to maintain wiring "in good working order" and to "ensure" it meets code mean a repair duty arises when either fails? I read "or".
- Does the P02 access rule apply only to lessors of residential buildings? I read "the lessor" as the lessor in P01.
- Is the duty to install a jack per building, per unit, or per tenancy? The header counts jacks in the unit, so I applied it per unit.
- Whether wiring "meets code" and where the demarcation point lies are decided outside this section; they are input flags.
-/

namespace CaliforniaLaw.CIV.S1941_4

/-- Facts about a residential lease and telephone wiring (Civil Code 1941.4). -/
structure Case where
  /-- The building is intended for residential occupation by human beings (P01). -/
  residentialBuilding : Bool := true
  /-- Number of usable telephone jacks already installed in the unit (P01). -/
  usableJacks : Nat := 0
  /-- The wiring in question is inside telephone wiring: from the customer's telephone equipment to the demarcation point set by the telephone corporation per Public Utilities Commission orders (P02). -/
  isInsideWiring : Bool := true
  /-- Inside wiring is in good working order (P01). -/
  wiringGoodWorking : Bool := true
  /-- Inside wiring meets the applicable standards of the most recent California Electrical Code (P01). -/
  wiringMeetsCode : Bool := true
  /-- The lessor restricts or interferes with the telephone utility's access to its network facilities up to the demarcation point (P02). -/
  lessorBlocksUtilityAccess : Bool := false
  deriving DecidableEq, Repr

/-- True if the lessor must make repairs to the inside telephone wiring (not in good working order or not meeting code, in a residential building). Does NOT cover jacks or utility access. -/
/- P01: "The lessor of a building intended for the residential occupation of human beings shall be responsible for ... placing and maintaining the inside telephone wiring in good working order, shall ensure that the inside telephone wiring meets the applicable standards of the most recent California Electrical Code, and shall make any required repairs."
   Reading: repair is required if the wiring is not in good order OR does not meet code. -/
def lessorMustRepairWiring (c : Case) : Bool :=
  c.residentialBuilding && c.isInsideWiring && (!c.wiringGoodWorking || !c.wiringMeetsCode)

/-- Number of additional usable telephone jacks the lessor must install: at least one in total, so 1 if a residential building has none, else 0. -/
/- P01: "shall be responsible for installing at least one usable telephone jack" -/
def jacksLessorMustInstall (c : Case) : Nat :=
  if c.residentialBuilding && c.usableJacks == 0 then 1 else 0

/-- True if the lessor is violating the rule against restricting or interfering with utility access (P02). -/
/- P02: "The lessor shall not restrict or interfere with access by the telephone utility to its telephone network facilities up to the demarcation point separating the inside wiring."
   Reading: "the lessor" is the lessor of the residential building in P01. -/
def lessorViolatesAccessRule (c : Case) : Bool :=
  c.residentialBuilding && c.lessorBlocksUtilityAccess

#guard lessorMustRepairWiring {} = false
#guard lessorMustRepairWiring { wiringGoodWorking := false } = true
#guard lessorMustRepairWiring { wiringMeetsCode := false } = true
#guard lessorMustRepairWiring { wiringGoodWorking := false, wiringMeetsCode := false } = true
#guard lessorMustRepairWiring { residentialBuilding := false, wiringGoodWorking := false } = false
#guard lessorMustRepairWiring { isInsideWiring := false, wiringGoodWorking := false } = false
#guard jacksLessorMustInstall {} = 1
#guard jacksLessorMustInstall { usableJacks := 1 } = 0
#guard jacksLessorMustInstall { usableJacks := 2 } = 0
#guard jacksLessorMustInstall { residentialBuilding := false } = 0
#guard lessorViolatesAccessRule {} = false
#guard lessorViolatesAccessRule { lessorBlocksUtilityAccess := true } = true
#guard lessorViolatesAccessRule { residentialBuilding := false, lessorBlocksUtilityAccess := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- wiring fine (P01): good working order and meets code
#guard (lessorMustRepairWiring {} == false)

-- wiring not working (P01): must maintain in good working order and make repairs
#guard (lessorMustRepairWiring {wiringGoodWorking := false} == true)

-- wiring not to code (P01): must ensure wiring meets the most recent California Electrical Code
#guard (lessorMustRepairWiring {wiringMeetsCode := false} == true)

-- both defects (P01): repairs required
#guard (lessorMustRepairWiring {wiringGoodWorking := false, wiringMeetsCode := false} == true)

-- non-residential, broken wiring (P01): duty applies to residential buildings
#guard (lessorMustRepairWiring {residentialBuilding := false, wiringGoodWorking := false} == false)

-- not inside wiring, broken (P01 P02): duty is for inside telephone wiring only
#guard (lessorMustRepairWiring {isInsideWiring := false, wiringGoodWorking := false} == false)

-- zero jacks (P01): at least one usable jack
#guard (jacksLessorMustInstall {usableJacks := 0} == 1)

-- one jack (P01): already at least one
#guard (jacksLessorMustInstall {usableJacks := 1} == 0)

-- two jacks (P01): already at least one
#guard (jacksLessorMustInstall {usableJacks := 2} == 0)

-- non-residential, zero jacks (P01): duty applies to residential buildings
#guard (jacksLessorMustInstall {residentialBuilding := false, usableJacks := 0} == 0)

-- zero jacks with bad wiring (P01): jack duty independent of wiring condition
#guard (jacksLessorMustInstall {usableJacks := 0, wiringGoodWorking := false} == 1)

-- lessor blocks access (P02): shall not restrict or interfere
#guard (lessorViolatesAccessRule {lessorBlocksUtilityAccess := true} == true)

-- lessor does not block (P02): no interference
#guard (lessorViolatesAccessRule {lessorBlocksUtilityAccess := false} == false)

-- non-residential lessor blocks (P01 P02): the lessor in P02 is the residential-building lessor
#guard (lessorViolatesAccessRule {residentialBuilding := false, lessorBlocksUtilityAccess := true} == false)

end CaliforniaLaw.CIV.S1941_4
