/-!
# Code of Civil Procedure § 410.42

Status: **passed**

## The law

Stats. 2010, Ch. 697, Sec. 22 (SB 189, 2009-10 session). In force from 2012-07-01.

**P01** (a) The following provisions of a contract between the contractor and a subcontractor with principal offices in this state, for the construction of a public or private work of improvement in this state, shall be void and unenforceable:

**P02** (1) A provision which purports to require any dispute between the parties
to be litigated, arbitrated, or otherwise determined outside this state.

**P03** (2) A provision which purports to preclude a party from commencing such a proceeding or obtaining a judgment or other resolution in this state or the courts of this state.

**P04** (b) For purposes of this section, “construction” means any work or services performed on, or materials provided for, a work of improvement, as defined in Section 8050 of the Civil Code, and for which a lien may be claimed pursuant to Section 8400 of the Civil Code (whether or not a lien is in fact claimed) or for which such a lien could be claimed but for Section 8160 of the Civil Code.
-/

/-!
## Points a checker marked as unclear or missing

- the in-force date (2012-07-01) is not modeled. There is no date field.
- the lien-based definition of construction (P04) is folded into a single Bool, isConstruction.
-/

namespace CaliforniaLaw.CCP.S410_42

/-- Type of contract provision (P02, P03). -/
inductive ProvisionKind where
  /-- Requires any dispute to be litigated, arbitrated, or determined outside this state (P02). -/
  | requiresOutOfState
  /-- Purports to preclude a party from commencing a proceeding or getting a judgment in this state or its courts (P03). -/
  | precludesInState
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one contract provision. -/
structure Case where
  /-- P01: the contract is between a contractor and a subcontractor. -/
  contractorAndSubcontractor : Bool := true
  /-- P01: the subcontractor has principal offices in this state. -/
  subcontractorOfficesInState : Bool := false
  /-- P01: the contract is for construction of a public or private work of improvement in this state. -/
  workInState : Bool := false
  /-- P04: the work or materials are "construction": on a work of improvement (Civil Code 8050) for which a lien may be claimed under Civil Code 8400 (claimed or not), or could be but for Civil Code 8160. -/
  isConstruction : Bool := false
  /-- Kind of the provision. -/
  provision : ProvisionKind := ProvisionKind.other
  deriving DecidableEq, Repr

/-- Whether the provision is void and unenforceable under P01-P04. Does NOT cover other grounds of invalidity. -/
-- (a) "The following provisions of a contract between the contractor and a subcontractor with principal offices in this state, for the construction of a public or private work of improvement in this state, shall be void and unenforceable: (1) A provision which purports to require any dispute between the parties to be litigated, arbitrated, or otherwise determined outside this state. (2) A provision which purports to preclude a party from commencing such a proceeding or obtaining a judgment ... in this state..."
-- (b) "'construction' means any work or services performed on, or materials provided for, a work of improvement ..."
def provisionVoid (c : Case) : Bool :=
  c.contractorAndSubcontractor
    && c.subcontractorOfficesInState
    && c.workInState
    && c.isConstruction
    && (c.provision == ProvisionKind.requiresOutOfState || c.provision == ProvisionKind.precludesInState)

def voidBase : Case :=
  { subcontractorOfficesInState := true, workInState := true, isConstruction := true,
    provision := ProvisionKind.requiresOutOfState }

#guard provisionVoid voidBase
#guard provisionVoid { voidBase with provision := ProvisionKind.precludesInState }
#guard !provisionVoid { voidBase with provision := ProvisionKind.other }
#guard !provisionVoid { voidBase with subcontractorOfficesInState := false }
#guard !provisionVoid { voidBase with workInState := false }
#guard !provisionVoid { voidBase with isConstruction := false }
#guard !provisionVoid { voidBase with contractorAndSubcontractor := false }
#guard !provisionVoid {}

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- out-of-state forum clause, all conditions (P01 P02): requires dispute determined outside state
#guard (provisionVoid {subcontractorOfficesInState := true, workInState := true, isConstruction := true, provision := ProvisionKind.requiresOutOfState} == true)

-- preclusion clause, all conditions (P01 P03): precludes proceeding in this state
#guard (provisionVoid {subcontractorOfficesInState := true, workInState := true, isConstruction := true, provision := ProvisionKind.precludesInState} == true)

-- other provision (P01): only P02/P03 provisions void
#guard (provisionVoid {subcontractorOfficesInState := true, workInState := true, isConstruction := true, provision := ProvisionKind.other} == false)

-- subcontractor offices out of state (P01): requires principal offices in this state
#guard (provisionVoid {subcontractorOfficesInState := false, workInState := true, isConstruction := true, provision := ProvisionKind.requiresOutOfState} == false)

-- work out of state (P01): work of improvement must be in this state
#guard (provisionVoid {subcontractorOfficesInState := true, workInState := false, isConstruction := true, provision := ProvisionKind.requiresOutOfState} == false)

-- not construction (P01 P04): must be construction as defined
#guard (provisionVoid {subcontractorOfficesInState := true, workInState := true, isConstruction := false, provision := ProvisionKind.requiresOutOfState} == false)

-- not contractor-subcontractor (P01): only contracts between contractor and subcontractor
#guard (provisionVoid {contractorAndSubcontractor := false, subcontractorOfficesInState := true, workInState := true, isConstruction := true, provision := ProvisionKind.precludesInState} == false)

-- preclusion clause, offices out of state (P01 P03): requires principal offices in this state
#guard (provisionVoid {subcontractorOfficesInState := false, workInState := true, isConstruction := true, provision := ProvisionKind.precludesInState} == false)

-- preclusion clause, work out of state (P01 P03): work must be in this state
#guard (provisionVoid {subcontractorOfficesInState := true, workInState := false, isConstruction := true, provision := ProvisionKind.precludesInState} == false)

-- defaults (P01): no conditions met
#guard (provisionVoid {} == false)

-- preclusion clause, not construction (P03 P04): must be construction
#guard (provisionVoid {subcontractorOfficesInState := true, workInState := true, isConstruction := false, provision := ProvisionKind.precludesInState} == false)

-- out-of-state clause, not contractor-subcontractor (P01 P02): only contractor-subcontractor contracts
#guard (provisionVoid {contractorAndSubcontractor := false, subcontractorOfficesInState := true, workInState := true, isConstruction := true, provision := ProvisionKind.requiresOutOfState} == false)

end CaliforniaLaw.CCP.S410_42
