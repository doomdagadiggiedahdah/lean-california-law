/-!
# Civil Code § 1695.2

Status: **passed**

## The law

Stats. 1979, Ch. 1029. In force from between 1979-01-01 and 1981-01-01 (exact day not in files).

**P01** Every contract shall be written in letters of a size equal to 10-point bold type, in the same language principally used by the equity purchaser and equity seller to negotiate the sale of the residence in foreclosure and shall be fully completed and signed and dated by the equity seller and equity purchaser prior to the execution of any instrument of conveyance of the residence in foreclosure.
-/

/-!
## Choices made where the text is open

- "a size equal to 10-point bold type": does a larger size (11 point or more) satisfy it? I read it as at least 10 points, and bold required.
- Must the type be bold even at larger sizes? I required bold in all cases.
- "signed and dated by the equity seller and equity purchaser": I required both to sign and date.
- The exact in-force date of this version is not in the files.
- Type larger than 10 points (e.g. 11 or 12): the section says "equal to 10-point bold", not "at least".
-/

/-!
## Points a checker marked as unclear or missing

- P01 says 'a size equal to 10-point bold type'. The code reads this as at least 10 points, so 11 or 12 point complies. Read literally, only exactly 10 point qualifies. Treating it as a minimum is a common, fair reading.
-/

namespace CaliforniaLaw.CIV.S1695_2

/-- Facts about an equity purchase contract (P01). -/
structure Case where
  /-- Letter size of the contract, in points (P01). -/
  typeSizePoints : Nat := 10
  /-- The letters are bold (P01). -/
  isBold : Bool := true
  /-- The contract is in the language principally used by the equity purchaser and equity seller to negotiate the sale (P01). -/
  inNegotiationLanguage : Bool := true
  /-- The contract is fully completed (P01). -/
  fullyCompleted : Bool := true
  /-- The equity seller signed and dated the contract (P01). -/
  signedDatedBySeller : Bool := true
  /-- The equity purchaser signed and dated the contract (P01). -/
  signedDatedByPurchaser : Bool := true
  /-- All of the above was done before execution of any instrument of conveyance of the residence in foreclosure (P01). -/
  completedBeforeConveyance : Bool := true
  deriving DecidableEq, Repr

/-- Whether the contract meets every formal requirement of this section (size at least 10-point bold, language, completion, signatures and dates, timing). Does not cover other contract requirements or remedies. -/
/- "Every contract shall be written in letters of a size equal to 10-point bold type, in the same
   language principally used by the equity purchaser and equity seller to negotiate the sale of
   the residence in foreclosure and shall be fully completed and signed and dated by the equity
   seller and equity purchaser prior to the execution of any instrument of conveyance"
   All requirements are cumulative. "Equal to" 10-point is read as at least 10 points. -/
def contractCompliant (c : Case) : Bool :=
  decide (c.typeSizePoints ≥ 10) && c.isBold && c.inNegotiationLanguage && c.fullyCompleted
    && c.signedDatedBySeller && c.signedDatedByPurchaser && c.completedBeforeConveyance

-- Tests
#guard contractCompliant {} == true
#guard contractCompliant { typeSizePoints := 9 } == false
#guard contractCompliant { typeSizePoints := 10 } == true
#guard contractCompliant { typeSizePoints := 11 } == true
#guard contractCompliant { isBold := false } == false
#guard contractCompliant { inNegotiationLanguage := false } == false
#guard contractCompliant { fullyCompleted := false } == false
#guard contractCompliant { signedDatedBySeller := false } == false
#guard contractCompliant { signedDatedByPurchaser := false } == false
#guard contractCompliant { completedBeforeConveyance := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met at 10 point (P01): 10-point bold, all conditions
#guard (contractCompliant {} == true)

-- 9 point (P01): smaller than 10-point
#guard (contractCompliant {typeSizePoints := 9} == false)

-- 8 point (P01): smaller than 10-point
#guard (contractCompliant {typeSizePoints := 8} == false)

-- not bold (P01): must be bold
#guard (contractCompliant {isBold := false} == false)

-- wrong language (P01): same language as negotiation
#guard (contractCompliant {inNegotiationLanguage := false} == false)

-- incomplete (P01): fully completed
#guard (contractCompliant {fullyCompleted := false} == false)

-- seller did not sign (P01): signed and dated by seller
#guard (contractCompliant {signedDatedBySeller := false} == false)

-- purchaser did not sign (P01): signed and dated by purchaser
#guard (contractCompliant {signedDatedByPurchaser := false} == false)

-- after conveyance (P01): prior to instrument of conveyance
#guard (contractCompliant {completedBeforeConveyance := false} == false)

-- 9 point not bold (P01): two failures
#guard (contractCompliant {typeSizePoints := 9, isBold := false} == false)

-- neither signed, 10 point (P01): both signatures missing
#guard (contractCompliant {signedDatedBySeller := false, signedDatedByPurchaser := false} == false)

-- 0 point (P01): below 10-point
#guard (contractCompliant {typeSizePoints := 0} == false)

end CaliforniaLaw.CIV.S1695_2
