/-!
# Commercial Code § 2303

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** Where this division allocates a risk or a burden as between the parties “unless otherwise agreed,” the agreement may not only shift the allocation but may also divide the risk or burden.
-/

/-!
## Choices made where the text is open

- The section only confirms that agreements may shift or divide. For an allocation that is not "unless otherwise agreed" I return false, as the header says. This does not mean other law forbids such an agreement.
-/

/-!
## Points a checker marked as unclear or missing

- With no shifting or dividing agreement the function returns false; the section simply says nothing then, and 'false' as 'nothing displaced' is a fair reading.
- No field records whether the allocation comes from 'this division' (as opposed to some other law); allocationIsUnlessOtherwiseAgreed is taken to cover that implicitly.
-/

namespace CaliforniaLaw.COM.S2303

/-- An agreement about a risk or burden that this division allocates between parties (COM 2303). -/
structure Case where
  /-- The division's allocation of this risk or burden is stated to apply "unless otherwise agreed" (P01). -/
  allocationIsUnlessOtherwiseAgreed : Bool := false
  /-- The parties' agreement moves the whole risk or burden to the other party, changing the allocation (P01). -/
  agreementShiftsAllocation : Bool := false
  /-- The parties' agreement splits the risk or burden between them (P01). -/
  agreementDividesAllocation : Bool := false
  deriving DecidableEq, Repr

/-- True if the section allows the parties' agreement, whether shifting or dividing, to displace the division's allocation. False if the allocation is not an "unless otherwise agreed" one or there is no shifting or dividing agreement. Does NOT cover validity on other grounds (such as unconscionability). (P01) -/
-- "Where this division allocates a risk or a burden as between the parties 'unless otherwise agreed,' the
-- agreement may not only shift the allocation but may also divide the risk or burden."
def agreementMayAlterAllocation (c : Case) : Bool :=
  c.allocationIsUnlessOtherwiseAgreed && (c.agreementShiftsAllocation || c.agreementDividesAllocation)

#guard agreementMayAlterAllocation { allocationIsUnlessOtherwiseAgreed := true, agreementShiftsAllocation := true } = true
#guard agreementMayAlterAllocation { allocationIsUnlessOtherwiseAgreed := true, agreementDividesAllocation := true } = true
#guard agreementMayAlterAllocation { allocationIsUnlessOtherwiseAgreed := true, agreementShiftsAllocation := true, agreementDividesAllocation := true } = true
#guard agreementMayAlterAllocation { allocationIsUnlessOtherwiseAgreed := true } = false
#guard agreementMayAlterAllocation { agreementShiftsAllocation := true } = false
#guard agreementMayAlterAllocation { agreementDividesAllocation := true } = false
#guard agreementMayAlterAllocation { agreementShiftsAllocation := true, agreementDividesAllocation := true } = false
#guard agreementMayAlterAllocation {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- unless-otherwise-agreed, shift only (P01): agreement may shift the allocation
#guard (agreementMayAlterAllocation {allocationIsUnlessOtherwiseAgreed := true, agreementShiftsAllocation := true} == true)

-- unless-otherwise-agreed, divide only (P01): agreement may also divide the risk or burden
#guard (agreementMayAlterAllocation {allocationIsUnlessOtherwiseAgreed := true, agreementDividesAllocation := true} == true)

-- unless-otherwise-agreed, shift and divide (P01): either is permitted
#guard (agreementMayAlterAllocation {allocationIsUnlessOtherwiseAgreed := true, agreementShiftsAllocation := true, agreementDividesAllocation := true} == true)

-- unless-otherwise-agreed, no agreement (P01): no shifting or dividing agreement
#guard (agreementMayAlterAllocation {allocationIsUnlessOtherwiseAgreed := true} == false)

-- not unless-otherwise-agreed, shift (P01): section covers only unless-otherwise-agreed allocations
#guard (agreementMayAlterAllocation {agreementShiftsAllocation := true} == false)

-- not unless-otherwise-agreed, divide (P01): section covers only unless-otherwise-agreed allocations
#guard (agreementMayAlterAllocation {agreementDividesAllocation := true} == false)

-- not unless-otherwise-agreed, both (P01): section covers only unless-otherwise-agreed allocations
#guard (agreementMayAlterAllocation {agreementShiftsAllocation := true, agreementDividesAllocation := true} == false)

-- nothing (P01): no qualifying allocation or agreement
#guard (agreementMayAlterAllocation {} == false)

-- divide only, decide form (P01): dividing is expressly allowed
#guard (decide (agreementMayAlterAllocation {allocationIsUnlessOtherwiseAgreed := true, agreementShiftsAllocation := false, agreementDividesAllocation := true} = true))

-- shift only, decide form (P01): shifting is allowed
#guard (decide (agreementMayAlterAllocation {allocationIsUnlessOtherwiseAgreed := true, agreementShiftsAllocation := true, agreementDividesAllocation := false} = true))

-- all explicit false (P01): nothing to apply
#guard (agreementMayAlterAllocation {allocationIsUnlessOtherwiseAgreed := false, agreementShiftsAllocation := false, agreementDividesAllocation := false} == false)

-- divide without unless-otherwise-agreed, decide form (P01): section covers only unless-otherwise-agreed allocations
#guard (decide (agreementMayAlterAllocation {allocationIsUnlessOtherwiseAgreed := false, agreementDividesAllocation := true} = false))

end CaliforniaLaw.COM.S2303
