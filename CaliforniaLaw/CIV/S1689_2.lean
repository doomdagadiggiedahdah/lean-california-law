/-!
# Civil Code § 1689.2

Status: **passed**

## The law

Stats. 1989, Ch. 436, Sec. 1 (SB 82, 1989-90 session). In force from 1990-01-01.

**P01** A participant in an endless chain scheme, as defined in Section 327 of the Penal Code, may rescind the contract upon which the scheme is based, and may recover all consideration paid pursuant to the scheme, less any amounts paid or consideration provided to the participant pursuant to the scheme.

**P02** In addition, the court may, upon motion, award reasonable attorney’s fees to a prevailing plaintiff.
-/

/-!
## Choices made where the text is open

- Fees: the text does not say the fee award requires an endless chain scheme to be proved; the header only has prevailing plaintiff and motion, so I follow it. Please confirm.
- "less any amounts paid or consideration provided to the participant": I treat this as subtracting considerationReceived, floored at 0.
- Rescission itself (right to rescind) is not computed; only the money recoverable.
- Whether fees may be awarded to a prevailing plaintiff who is not a participant in an endless chain scheme (the section does not tie P02 to P01 expressly).
-/

/-!
## Points a checker marked as unclear or missing

- net recovery is floored at 0 when the participant received more than they paid; the section does not address that case directly, and flooring is a fair reading.
- rescission itself (as distinct from the money recovery) is not a separate output.
-/

namespace CaliforniaLaw.CIV.S1689_2

/-- Facts about a participant in a possible endless chain scheme (CIV 1689.2). Money in cents. -/
structure Case where
  /-- The scheme is an endless chain scheme as defined in Penal Code Section 327 (P01). One yes/no. -/
  isEndlessChain : Bool := false
  /-- The person is a participant in the scheme (P01). -/
  isParticipant : Bool := false
  /-- Total consideration in cents the participant paid under the scheme (P01). -/
  considerationPaid : Nat := 0
  /-- Total amounts and value of consideration in cents the participant received under the scheme (P01). -/
  considerationReceived : Nat := 0
  /-- The participant is a prevailing plaintiff in a suit on this (P02). -/
  prevailingPlaintiff : Bool := false
  /-- The participant moved for attorney's fees (P02). -/
  movedForFees : Bool := false
  deriving DecidableEq, Repr

/-- Cents the participant may recover on rescission: consideration paid less amounts received, never below 0; 0 if not a participant in an endless chain scheme (P01). Does NOT cover attorney's fees. -/
-- "A participant in an endless chain scheme ... may rescind the contract ... and may recover all
-- consideration paid pursuant to the scheme, less any amounts paid or consideration provided to
-- the participant pursuant to the scheme."
def recoverableCents (c : Case) : Nat :=
  if c.isEndlessChain && c.isParticipant then c.considerationPaid - c.considerationReceived else 0

/-- True if the court may (not must) award reasonable attorney's fees: a prevailing plaintiff has moved for them (P02). Does NOT say the amount. -/
-- "In addition, the court may, upon motion, award reasonable attorney's fees to a prevailing plaintiff."
def courtMayAwardFees (c : Case) : Bool :=
  c.prevailingPlaintiff && c.movedForFees

#guard recoverableCents { isEndlessChain := true, isParticipant := true, considerationPaid := 1000, considerationReceived := 400 } == 600
#guard recoverableCents { isEndlessChain := true, isParticipant := true, considerationPaid := 1000, considerationReceived := 1000 } == 0
#guard recoverableCents { isEndlessChain := true, isParticipant := true, considerationPaid := 1000, considerationReceived := 1001 } == 0
#guard recoverableCents { isEndlessChain := true, isParticipant := true, considerationPaid := 1000, considerationReceived := 999 } == 1
#guard recoverableCents { isEndlessChain := false, isParticipant := true, considerationPaid := 1000 } == 0
#guard recoverableCents { isEndlessChain := true, isParticipant := false, considerationPaid := 1000 } == 0
#guard courtMayAwardFees { prevailingPlaintiff := true, movedForFees := true } == true
#guard courtMayAwardFees { prevailingPlaintiff := true } == false
#guard courtMayAwardFees { movedForFees := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- paid less received (P01): 100000-30000
#guard (recoverableCents {isEndlessChain := true, isParticipant := true, considerationPaid := 100000, considerationReceived := 30000} == 70000)

-- nothing received (P01): all consideration paid
#guard (recoverableCents {isEndlessChain := true, isParticipant := true, considerationPaid := 100000} == 100000)

-- received equals paid (P01): 100000-100000
#guard (recoverableCents {isEndlessChain := true, isParticipant := true, considerationPaid := 100000, considerationReceived := 100000} == 0)

-- received one less than paid (P01): 100000-99999
#guard (recoverableCents {isEndlessChain := true, isParticipant := true, considerationPaid := 100000, considerationReceived := 99999} == 1)

-- received more than paid (P01): never below zero
#guard (recoverableCents {isEndlessChain := true, isParticipant := true, considerationPaid := 100000, considerationReceived := 100001} == 0)

-- not endless chain (P01): only endless chain schemes
#guard (recoverableCents {isEndlessChain := false, isParticipant := true, considerationPaid := 100000} == 0)

-- not participant (P01): only participants
#guard (recoverableCents {isEndlessChain := true, isParticipant := false, considerationPaid := 100000} == 0)

-- fees not affecting recovery (P01 P02): 50000-20000; fees separate
#guard (recoverableCents {isEndlessChain := true, isParticipant := true, considerationPaid := 50000, considerationReceived := 20000, prevailingPlaintiff := true, movedForFees := true} == 30000)

-- fees: prevailing and moved (P02): upon motion, prevailing plaintiff
#guard (courtMayAwardFees {isEndlessChain := true, isParticipant := true, prevailingPlaintiff := true, movedForFees := true} == true)

-- fees: no motion (P02): award is upon motion
#guard (courtMayAwardFees {isEndlessChain := true, isParticipant := true, prevailingPlaintiff := true, movedForFees := false} == false)

-- fees: not prevailing (P02): only prevailing plaintiff
#guard (courtMayAwardFees {isEndlessChain := true, isParticipant := true, prevailingPlaintiff := false, movedForFees := true} == false)

-- fees: neither (P02): no motion, not prevailing
#guard (courtMayAwardFees {isEndlessChain := true, isParticipant := true} == false)

end CaliforniaLaw.CIV.S1689_2
