/-!
# Civil Code § 1633.14

Status: **passed**

## The law

Stats. 1999, Ch. 428, Sec. 1 (SB 820, 1999-00 session). In force from 2000-01-01.

**P01** (a) In an automated transaction, the following rules apply:

**P02** (1) A contract may be formed by the interaction of electronic agents of the parties, even if no individual was aware of or reviewed the electronic agents’ actions or the resulting terms and agreements.

**P03** (2) A contract may be formed by the interaction of an electronic agent and an individual, acting on the individual’s own behalf or for another person,
including by an interaction in which the individual performs actions that the individual is free to refuse to perform and which the individual knows or has reason to know will cause the electronic agent to complete the transaction or performance.

**P04** (b) The terms of the contract are determined by the substantive law applicable to it.
-/

/-!
## Choices made where the text is open

- In P03, does "including by an interaction in which the individual performs actions [they are] free to refuse and know will cause the agent to complete the transaction" only give an example (any agent-and-individual interaction can form a contract), or is it a condition? The rule reads it as an example, so the two individual facts do not change the result.
- If the transaction is not automated, the section gives no answer; the rule returns false ("not by this section"), which does not mean no contract can form.
- Parties.other (for example two individuals) is returned as false because subdivision (a) covers only the two listed interactions.
-/

/-!
## Points a checker marked as unclear or missing

- P03 'including by an interaction in which...' is read as illustrative, so free-to-refuse/knowledge facts are not required for agent-individual formation. This matches the ordinary meaning of 'including'.
-/

namespace CaliforniaLaw.CIV.S1633_14

/-- Who interacted in the transaction (P02, P03). -/
inductive Parties where
  /-- Electronic agents of both parties interacted (P02). -/
  | agentsOnly
  /-- An electronic agent and an individual interacted (P03). -/
  | agentAndIndividual
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a transaction (CIV 1633.14). -/
structure Case where
  /-- The transaction is an automated transaction (P01). -/
  isAutomatedTransaction : Bool := false
  /-- Who interacted (P02, P03). -/
  parties : Parties := Parties.other
  /-- Individual performed actions he or she was free to refuse (P03). -/
  individualFreeToRefuse : Bool := false
  /-- Individual knew or had reason to know the actions would cause the electronic agent to complete the transaction (P03). -/
  individualKnewOrHadReasonToKnow : Bool := false
  deriving DecidableEq, Repr

/-- Whether a contract may be formed by this interaction under (a)(1)-(2). Does NOT cover the contract's terms, which come from other substantive law (P04), or other validity requirements. -/
-- "(1) A contract may be formed by the interaction of electronic agents of the parties ...
-- (2) A contract may be formed by the interaction of an electronic agent and an individual ...,
-- including by an interaction in which the individual performs actions that the individual is
-- free to refuse to perform and which the individual knows or has reason to know will cause the
-- electronic agent to complete the transaction or performance."
-- Reading: "including" introduces an example, so any agent-and-individual interaction in an
-- automated transaction may form a contract; the free-to-refuse / knowledge facts are not required.
def contractMayBeFormed (c : Case) : Bool :=
  c.isAutomatedTransaction &&
    (match c.parties with
     | Parties.agentsOnly => true
     | Parties.agentAndIndividual => true
     | Parties.other => false)

#guard contractMayBeFormed { isAutomatedTransaction := true, parties := Parties.agentsOnly } == true
#guard contractMayBeFormed { isAutomatedTransaction := false, parties := Parties.agentsOnly } == false
#guard contractMayBeFormed { isAutomatedTransaction := true, parties := Parties.other } == false
#guard contractMayBeFormed { isAutomatedTransaction := true, parties := Parties.agentAndIndividual } == true
#guard contractMayBeFormed { isAutomatedTransaction := true, parties := Parties.agentAndIndividual, individualFreeToRefuse := true, individualKnewOrHadReasonToKnow := true } == true
#guard contractMayBeFormed { isAutomatedTransaction := true, parties := Parties.agentAndIndividual, individualFreeToRefuse := true } == true
#guard contractMayBeFormed { isAutomatedTransaction := false, parties := Parties.agentAndIndividual, individualFreeToRefuse := true, individualKnewOrHadReasonToKnow := true } == false
#guard contractMayBeFormed {} == false
#guard contractMayBeFormed { isAutomatedTransaction := true, parties := Parties.other, individualFreeToRefuse := true, individualKnewOrHadReasonToKnow := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- agents only, automated (P01 P02): interaction of electronic agents, no individual aware needed
#guard (contractMayBeFormed {isAutomatedTransaction := true, parties := Parties.agentsOnly} == true)

-- agents only, flags set (P01 P02): flags irrelevant to agents-only
#guard (contractMayBeFormed {isAutomatedTransaction := true, parties := Parties.agentsOnly, individualFreeToRefuse := true, individualKnewOrHadReasonToKnow := true} == true)

-- agents only, not automated (P01): rules apply only in automated transaction
#guard (contractMayBeFormed {isAutomatedTransaction := false, parties := Parties.agentsOnly} == false)

-- agent and individual, both flags (P01 P03): the included example
#guard (contractMayBeFormed {isAutomatedTransaction := true, parties := Parties.agentAndIndividual, individualFreeToRefuse := true, individualKnewOrHadReasonToKnow := true} == true)

-- agent and individual, no flags (P01 P03): 'including' is an example, not a requirement
#guard (contractMayBeFormed {isAutomatedTransaction := true, parties := Parties.agentAndIndividual} == true)

-- agent and individual, free only (P01 P03): agent-individual interaction suffices
#guard (contractMayBeFormed {isAutomatedTransaction := true, parties := Parties.agentAndIndividual, individualFreeToRefuse := true} == true)

-- agent and individual, knew only (P01 P03): agent-individual interaction suffices
#guard (contractMayBeFormed {isAutomatedTransaction := true, parties := Parties.agentAndIndividual, individualKnewOrHadReasonToKnow := true} == true)

-- agent and individual, not automated (P01): not an automated transaction
#guard (contractMayBeFormed {isAutomatedTransaction := false, parties := Parties.agentAndIndividual, individualFreeToRefuse := true, individualKnewOrHadReasonToKnow := true} == false)

-- other parties, automated (P02 P03): neither (a)(1) nor (a)(2)
#guard (contractMayBeFormed {isAutomatedTransaction := true, parties := Parties.other} == false)

-- other parties, flags set (P02 P03): neither (a)(1) nor (a)(2)
#guard (contractMayBeFormed {isAutomatedTransaction := true, parties := Parties.other, individualFreeToRefuse := true, individualKnewOrHadReasonToKnow := true} == false)

-- other parties, not automated (P01): nothing applies
#guard (contractMayBeFormed {isAutomatedTransaction := false, parties := Parties.other} == false)

-- agents only, not automated, flags (P01): not automated
#guard (contractMayBeFormed {isAutomatedTransaction := false, parties := Parties.agentsOnly, individualFreeToRefuse := true, individualKnewOrHadReasonToKnow := true} == false)

end CaliforniaLaw.CIV.S1633_14
