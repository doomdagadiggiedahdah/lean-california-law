/-!
# Commercial Code § 2306

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) A term which measures the quantity by the output of the seller or the requirements of the buyer means such actual output or requirements as may occur in good faith, except that no quantity unreasonably disproportionate to any stated estimate or in the absence of a stated estimate to any normal or otherwise comparable prior output or requirements may be tendered or demanded.

**P02** (2) A lawful agreement by either the seller or the buyer for exclusive dealing in the kind of goods concerned imposes unless otherwise agreed an obligation by the seller to use best efforts to supply the goods and by the buyer to use best efforts to promote their sale.
-/

/-!
## Choices made where the text is open

- "Unreasonably disproportionate" and "good faith" are left to a court; the function takes them as given yes/no facts.
- P02 "unless otherwise agreed": I read it as removing both best-efforts duties together when the parties otherwise agreed. It could be read as applying to each duty separately.
- If a term is not an output or requirements term, quantityPermitted returns false (the header says so), which does not mean the quantity is unlawful.
-/

/-!
## Points a checker marked as unclear or missing

- unreasonablyDisproportionate is one yes/no fact that already folds in which benchmark to use: the stated estimate if there is one, otherwise normal or comparable prior output or requirements. The code itself does not apply that priority.
- 'lawful' is folded into exclusiveDealingAgreement, and the two best-efforts duties (seller supplies, buyer promotes) are combined into one Bool.
-/

namespace CaliforniaLaw.COM.S2306

structure Case where
  /-- The quantity term is measured by the seller's output or the buyer's requirements (P01). -/
  outputOrRequirementsTerm : Bool := false
  /-- The actual output or requirements occurred in good faith (P01). -/
  goodFaith : Bool := true
  /-- The quantity tendered or demanded is unreasonably disproportionate to the stated estimate, or if none, to normal or comparable prior output or requirements. A yes/no question left to the court (P01). -/
  unreasonablyDisproportionate : Bool := false
  /-- There is a lawful agreement by either party for exclusive dealing in the kind of goods (P02). -/
  exclusiveDealingAgreement : Bool := false
  /-- The parties otherwise agreed to displace the best-efforts obligations (P02). -/
  otherwiseAgreed : Bool := false
  deriving DecidableEq, Repr

/-- Whether the quantity tendered or demanded under an output/requirements term is permitted: true only if the term applies, quantity occurs in good faith and is not unreasonably disproportionate (P01). Returns false if there is no output/requirements term (the section does not apply). -/
-- "(1) A term which measures the quantity by the output of the seller or the requirements of the buyer means such
-- actual output or requirements as may occur in good faith, except that no quantity unreasonably disproportionate to
-- any stated estimate or in the absence of a stated estimate to any normal or otherwise comparable prior output or
-- requirements may be tendered or demanded."
def quantityPermitted (c : Case) : Bool :=
  c.outputOrRequirementsTerm && c.goodFaith && !c.unreasonablyDisproportionate

/-- Whether an exclusive dealing agreement imposes best-efforts obligations (seller to supply, buyer to promote sales) (P02). Does NOT cover what best efforts requires. -/
-- "(2) A lawful agreement by either the seller or the buyer for exclusive dealing in the kind of goods concerned imposes
-- unless otherwise agreed an obligation by the seller to use best efforts to supply the goods and by the buyer to use
-- best efforts to promote their sale."
def bestEffortsObligation (c : Case) : Bool :=
  c.exclusiveDealingAgreement && !c.otherwiseAgreed

#guard quantityPermitted { outputOrRequirementsTerm := true } == true
#guard quantityPermitted {} == false
#guard quantityPermitted { outputOrRequirementsTerm := true, goodFaith := false } == false
#guard quantityPermitted { outputOrRequirementsTerm := true, unreasonablyDisproportionate := true } == false
#guard quantityPermitted { outputOrRequirementsTerm := true, goodFaith := false, unreasonablyDisproportionate := true } == false
#guard bestEffortsObligation { exclusiveDealingAgreement := true } == true
#guard bestEffortsObligation { exclusiveDealingAgreement := true, otherwiseAgreed := true } == false
#guard bestEffortsObligation {} == false
#guard bestEffortsObligation { otherwiseAgreed := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- good faith, proportionate (P01): actual output in good faith, not disproportionate
#guard (quantityPermitted ({ outputOrRequirementsTerm := true, goodFaith := true, unreasonablyDisproportionate := false } : Case) == true)

-- bad faith (P01): only quantities occurring in good faith
#guard (quantityPermitted ({ outputOrRequirementsTerm := true, goodFaith := false, unreasonablyDisproportionate := false } : Case) == false)

-- unreasonably disproportionate (P01): no unreasonably disproportionate quantity may be tendered or demanded
#guard (quantityPermitted ({ outputOrRequirementsTerm := true, goodFaith := true, unreasonablyDisproportionate := true } : Case) == false)

-- bad faith and disproportionate (P01): both defects
#guard (quantityPermitted ({ outputOrRequirementsTerm := true, goodFaith := false, unreasonablyDisproportionate := true } : Case) == false)

-- no output/requirements term (P01): per header, false when the term is absent
#guard (quantityPermitted ({ outputOrRequirementsTerm := false, goodFaith := true, unreasonablyDisproportionate := false } : Case) == false)

-- defaults (P01): no term by default
#guard (quantityPermitted ({} : Case) == false)

-- exclusive dealing, no contrary agreement (P02): imposes best-efforts obligation
#guard (bestEffortsObligation ({ exclusiveDealingAgreement := true, otherwiseAgreed := false } : Case) == true)

-- exclusive dealing, otherwise agreed (P02): unless otherwise agreed
#guard (bestEffortsObligation ({ exclusiveDealingAgreement := true, otherwiseAgreed := true } : Case) == false)

-- no exclusive dealing (P02): obligation arises from exclusive dealing
#guard (bestEffortsObligation ({ exclusiveDealingAgreement := false, otherwiseAgreed := false } : Case) == false)

-- no exclusive dealing, otherwise agreed (P02): no exclusive dealing
#guard (bestEffortsObligation ({ exclusiveDealingAgreement := false, otherwiseAgreed := true } : Case) == false)

-- exclusive dealing with requirements term too (P01 P02): both subsections apply independently
#guard (bestEffortsObligation ({ outputOrRequirementsTerm := true, exclusiveDealingAgreement := true } : Case) == true && quantityPermitted ({ outputOrRequirementsTerm := true, exclusiveDealingAgreement := true } : Case) == true)

-- best efforts independent of bad-faith quantity (P01 P02): P02 does not depend on P01 facts
#guard (bestEffortsObligation ({ outputOrRequirementsTerm := true, goodFaith := false, unreasonablyDisproportionate := true, exclusiveDealingAgreement := true } : Case) == true)

-- exclusive dealing does not rescue disproportion (P01 P02): P01 limit still applies
#guard (quantityPermitted ({ outputOrRequirementsTerm := true, unreasonablyDisproportionate := true, exclusiveDealingAgreement := true } : Case) == false)

end CaliforniaLaw.COM.S2306
