/-!
# Vehicle Code § 23601

Status: **passed**

## The law

Stats. 1998, Ch. 118, Sec. 84 (SB 1186, 1997-98 session). In force from 1999-07-01.

**P01** (a) Except as provided in subdivision (c), an order to pay any fine, restitution, or assessment, imposed as a condition of the grant of probation or as part of a judgment of conditional sentence for a violation of Section 23152 or 23153, may be enforced in the same manner provided for the enforcement of money judgments.

**P02** (b) A willful failure to pay any fine, restitution, or assessment during the term of probation is a
violation of the terms and conditions of probation.

**P03** (c) If an order to pay a fine as a condition of probation is stayed, a writ of execution shall not be issued, and any failure to pay the fine is not willful, until the stay is removed.
-/

/-!
## Choices made where the text is open

- P01 says "except as provided in (c)", but (c) only bars a writ of execution. Should a stayed fine still be enforceable by other money-judgment methods? I followed the header and treated a stayed probation fine as not enforceable until the stay is removed.
- Does (b) apply only to orders under Sections 23152/23153? Its text doesn't say so. I did not require orderForQualifyingConviction for isProbationViolation.
- Whether a stay is "removed" for a failure that happened before removal: I followed the header, so such a failure is never willful.
- Whether a writ may issue on an order that is not for a Section 23152/23153 probation or conditional sentence: the section is silent and other law may govern.
- Whether P02 (willful failure is a probation violation) is limited to qualifying 23152/23153 orders; P02 says "any fine, restitution, or assessment" without repeating the qualifier.
- Whether failureOccurredWhileStayed affects willfulness when the stayed order is not a fine imposed as a condition of probation (P03 covers only fines).
-/

/-!
## Points a checker marked as unclear or missing

- isProbationViolation does not require that the order arose from a Section 23152 or 23153 violation. P02 does not repeat that limit itself. The code's choice is a fair reading.
- P03 says a failure to pay is not willful 'until the stay is removed'. The code treats a failure during the stay as never willful, even after the stay is lifted, and treats a failure after removal under the normal rules. This is a fair reading.
- the stay exception in P03 covers only fines imposed as a condition of probation. The code correctly keeps restitution, assessments and conditional-sentence fines enforceable while stayed. However, the section says nothing about the effect of a stay on those, so the model's answer there comes from silence, not from the words.
-/

namespace CaliforniaLaw.VEH.S23601

/-- A payment order in a Section 23152/23153 case (P01-P03). -/
structure Case where
  /-- The order to pay a fine, restitution or assessment was imposed as a condition of probation
      or part of a conditional sentence for a violation of Section 23152 or 23153 (P01). -/
  orderForQualifyingConviction : Bool := false
  /-- The order is an order to pay a fine imposed as a condition of probation (P03). -/
  isFineAsProbationCondition : Bool := false
  /-- That order is stayed (P03). -/
  orderStayed : Bool := false
  /-- The stay has been removed (P03). -/
  stayRemoved : Bool := false
  /-- The person failed to pay during the term of probation (P02). -/
  failedToPayDuringProbation : Bool := false
  /-- The failure to pay in question occurred while the stay was still in force, i.e. before any removal of the stay (P03). False if there was no stay or the failure occurred after the stay was removed. -/
  failureOccurredWhileStayed : Bool := false
  /-- The failure was willful as a matter of fact (P02), before applying the P03 rule that a failure to pay a stayed fine is not willful. -/
  failureWillful : Bool := false
  deriving DecidableEq, Repr

/-- Helper: a probation fine order whose stay is still in force. -/
def stayInForce (c : Case) : Bool :=
  c.isFineAsProbationCondition && c.orderStayed && !c.stayRemoved

/-- Whether the order may be enforced like a money judgment (P01, P03). A stayed fine as a
    probation condition falls under (c) until the stay is removed. -/
-- "Except as provided in subdivision (c), an order to pay any fine, restitution, or assessment,
-- imposed as a condition of the grant of probation or as part of a judgment of conditional
-- sentence for a violation of Section 23152 or 23153, may be enforced in the same manner
-- provided for the enforcement of money judgments."
def enforceableAsMoneyJudgment (c : Case) : Bool :=
  c.orderForQualifyingConviction && !stayInForce c

/-- Whether a writ of execution may be issued on the order (P01, P03). -/
-- "If an order to pay a fine as a condition of probation is stayed, a writ of execution shall
-- not be issued ... until the stay is removed."
def writMayIssue (c : Case) : Bool :=
  c.orderForQualifyingConviction && !stayInForce c

/-- Whether the failure to pay is a violation of the terms of probation (P02, P03): true only if the failure occurred during probation and was willful; a failure to pay a stayed probation fine while the stay was in force (failureOccurredWhileStayed) is never willful, even if the stay is later removed. -/
-- "A willful failure to pay any fine, restitution, or assessment during the term of probation
-- is a violation ..." and "any failure to pay the fine is not willful, until the stay is removed."
-- Reading: (b) is not limited to Section 23152/23153 orders in its own text; I did not require it.
def isProbationViolation (c : Case) : Bool :=
  c.failedToPayDuringProbation && c.failureWillful
    && !(c.isFineAsProbationCondition && c.orderStayed && c.failureOccurredWhileStayed)

#guard enforceableAsMoneyJudgment { orderForQualifyingConviction := true } == true
#guard enforceableAsMoneyJudgment {} == false
#guard enforceableAsMoneyJudgment { orderForQualifyingConviction := true, isFineAsProbationCondition := true, orderStayed := true } == false
#guard enforceableAsMoneyJudgment { orderForQualifyingConviction := true, isFineAsProbationCondition := true, orderStayed := true, stayRemoved := true } == true
#guard enforceableAsMoneyJudgment { orderForQualifyingConviction := true, orderStayed := true } == true
#guard writMayIssue { orderForQualifyingConviction := true, isFineAsProbationCondition := true, orderStayed := true } == false
#guard writMayIssue { orderForQualifyingConviction := true, isFineAsProbationCondition := true, orderStayed := true, stayRemoved := true } == true
#guard isProbationViolation { failedToPayDuringProbation := true, failureWillful := true } == true
#guard isProbationViolation { failedToPayDuringProbation := true } == false
#guard isProbationViolation { failureWillful := true } == false
#guard isProbationViolation { failedToPayDuringProbation := true, failureWillful := true, isFineAsProbationCondition := true, orderStayed := true, failureOccurredWhileStayed := true, stayRemoved := true } == false
#guard isProbationViolation { failedToPayDuringProbation := true, failureWillful := true, isFineAsProbationCondition := true, orderStayed := true, stayRemoved := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- qualifying order, no stay: enforceable (P01): P01 allows enforcement as a money judgment
#guard (enforceableAsMoneyJudgment {orderForQualifyingConviction := true} == true)

-- non-qualifying order: not enforceable under section (P01): P01 only covers orders for 23152/23153 probation or conditional sentence
#guard (enforceableAsMoneyJudgment {orderForQualifyingConviction := false} == false)

-- stayed probation fine: not enforceable (P01 P03): P01 is subject to (c); no writ until stay removed
#guard (enforceableAsMoneyJudgment {orderForQualifyingConviction := true, isFineAsProbationCondition := true, orderStayed := true} == false)

-- stayed probation fine, stay removed: enforceable (P01 P03): (c) only applies until the stay is removed
#guard (enforceableAsMoneyJudgment {orderForQualifyingConviction := true, isFineAsProbationCondition := true, orderStayed := true, stayRemoved := true} == true)

-- stayed order that is not a probation fine: enforceable (P01 P03): (c) applies only to an order to pay a fine as a condition of probation
#guard (enforceableAsMoneyJudgment {orderForQualifyingConviction := true, isFineAsProbationCondition := false, orderStayed := true} == true)

-- probation fine not stayed: enforceable (P01 P03): no stay, so (c) does not apply
#guard (enforceableAsMoneyJudgment {orderForQualifyingConviction := true, isFineAsProbationCondition := true} == true)

-- writ: qualifying, no stay (P01): enforceable in the same manner as money judgments
#guard (writMayIssue {orderForQualifyingConviction := true} == true)

-- writ: stayed probation fine (P03): writ of execution shall not be issued until stay removed
#guard (writMayIssue {orderForQualifyingConviction := true, isFineAsProbationCondition := true, orderStayed := true} == false)

-- writ: stay removed (P01 P03): stay removed, P01 enforcement available
#guard (writMayIssue {orderForQualifyingConviction := true, isFineAsProbationCondition := true, orderStayed := true, stayRemoved := true} == true)

-- writ: stayed restitution order (not a fine) (P01 P03): (c) limited to fines as probation conditions
#guard (writMayIssue {orderForQualifyingConviction := true, orderStayed := true} == true)

-- willful failure during probation: violation (P02): P02
#guard (isProbationViolation {orderForQualifyingConviction := true, failedToPayDuringProbation := true, failureWillful := true} == true)

-- non-willful failure: no violation (P02): P02 requires willful
#guard (isProbationViolation {orderForQualifyingConviction := true, failedToPayDuringProbation := true, failureWillful := false} == false)

-- no failure during probation: no violation (P02): P02 requires failure during term of probation
#guard (isProbationViolation {orderForQualifyingConviction := true, failedToPayDuringProbation := false, failureWillful := true} == false)

-- willful-in-fact failure while fine stayed: no violation (P02 P03): failure to pay stayed fine is not willful until stay removed
#guard (isProbationViolation {orderForQualifyingConviction := true, isFineAsProbationCondition := true, orderStayed := true, failedToPayDuringProbation := true, failureOccurredWhileStayed := true, failureWillful := true} == false)

-- failure while stayed, stay later removed: still no violation (P02 P03): the failure happened before the stay was removed, so it was not willful
#guard (isProbationViolation {orderForQualifyingConviction := true, isFineAsProbationCondition := true, orderStayed := true, stayRemoved := true, failedToPayDuringProbation := true, failureOccurredWhileStayed := true, failureWillful := true} == false)

-- willful failure after stay removed: violation (P02 P03): after removal the P03 rule no longer applies
#guard (isProbationViolation {orderForQualifyingConviction := true, isFineAsProbationCondition := true, orderStayed := true, stayRemoved := true, failedToPayDuringProbation := true, failureOccurredWhileStayed := false, failureWillful := true} == true)

-- stayed fine, failure not willful in fact: no violation (P02 P03): not willful on either ground
#guard (isProbationViolation {orderForQualifyingConviction := true, isFineAsProbationCondition := true, orderStayed := true, failedToPayDuringProbation := true, failureOccurredWhileStayed := true, failureWillful := false} == false)

end CaliforniaLaw.VEH.S23601
