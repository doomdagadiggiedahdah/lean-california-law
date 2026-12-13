/-!
# Code of Civil Procedure § 430.20

Status: **passed**

## The law

Stats. 1971, Ch. 244. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** A party against whom an answer has been filed may object, by demurrer as provided in Section 430.30, to the answer upon any one or more of the following grounds:

**P02** (a) The answer does not state facts sufficient to constitute a defense.

**P03** (b) The answer is uncertain.

**P04** As used in this subdivision, “uncertain” includes ambiguous and unintelligible.

**P05** (c) Where the answer pleads a contract, it cannot be ascertained from the answer whether the contract is written or oral.
-/

/-!
## Points a checker marked as unclear or missing

- Ambiguous and unintelligible (P04) are not separate fields. They are folded into answerUncertain, which is consistent with 'includes'.
-/

namespace CaliforniaLaw.CCP.S430_20

/-- Facts about an answer and a party who may object to it by demurrer (P01-P05). -/
structure Case where
  /-- An answer has been filed against the party who wants to demur (P01). -/
  answerFiledAgainstParty : Bool := false
  /-- The answer does not state facts sufficient to constitute a defense (P02). -/
  insufficientFactsForDefense : Bool := false
  /-- The answer is uncertain, meaning it is ambiguous or unintelligible or otherwise uncertain (P03, P04). -/
  answerUncertain : Bool := false
  /-- The answer pleads a contract (P05). -/
  pleadsContract : Bool := false
  /-- It can be ascertained from the answer whether the pleaded contract is written or oral (P05). Ignored if no contract is pleaded. -/
  writtenOrOralAscertainable : Bool := true
  deriving DecidableEq, Repr

/-- Whether the party against whom the answer was filed may demur to the answer under this section
(true if an answer was filed and at least one listed ground exists). It does NOT cover the
procedure of Section 430.30, timing, or whether the court sustains the demurrer. -/
-- "A party against whom an answer has been filed may object, by demurrer ..., to the answer upon any
-- one or more of the following grounds: (a) The answer does not state facts sufficient to constitute
-- a defense. (b) The answer is uncertain. ... (c) Where the answer pleads a contract, it cannot be
-- ascertained from the answer whether the contract is written or oral."
def mayDemurToAnswer (c : Case) : Bool :=
  c.answerFiledAgainstParty &&
    (c.insufficientFactsForDefense || c.answerUncertain ||
      (c.pleadsContract && !c.writtenOrOralAscertainable))

#guard mayDemurToAnswer {} == false
#guard mayDemurToAnswer { answerFiledAgainstParty := true } == false
#guard mayDemurToAnswer { answerFiledAgainstParty := true, insufficientFactsForDefense := true } == true
#guard mayDemurToAnswer { answerFiledAgainstParty := true, answerUncertain := true } == true
#guard mayDemurToAnswer { answerFiledAgainstParty := true, pleadsContract := true, writtenOrOralAscertainable := false } == true
#guard mayDemurToAnswer { answerFiledAgainstParty := true, pleadsContract := true, writtenOrOralAscertainable := true } == false
#guard mayDemurToAnswer { answerFiledAgainstParty := true, pleadsContract := false, writtenOrOralAscertainable := false } == false
#guard mayDemurToAnswer { answerFiledAgainstParty := false, insufficientFactsForDefense := true, answerUncertain := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- insufficient facts (P01 P02): ground (a)
#guard (mayDemurToAnswer {answerFiledAgainstParty := true, insufficientFactsForDefense := true} == true)

-- uncertain (P01 P03 P04): ground (b)
#guard (mayDemurToAnswer {answerFiledAgainstParty := true, answerUncertain := true} == true)

-- contract form unascertainable (P01 P05): ground (c)
#guard (mayDemurToAnswer {answerFiledAgainstParty := true, pleadsContract := true, writtenOrOralAscertainable := false} == true)

-- contract form ascertainable (P05): no ground
#guard (mayDemurToAnswer {answerFiledAgainstParty := true, pleadsContract := true, writtenOrOralAscertainable := true} == false)

-- no contract, flag false (P05): (c) only where answer pleads a contract
#guard (mayDemurToAnswer {answerFiledAgainstParty := true, pleadsContract := false, writtenOrOralAscertainable := false} == false)

-- no grounds (P01): no ground
#guard (mayDemurToAnswer {answerFiledAgainstParty := true} == false)

-- no answer filed (P01): party must have answer filed against it
#guard (mayDemurToAnswer {answerFiledAgainstParty := false, insufficientFactsForDefense := true} == false)

-- no answer filed all grounds (P01): party must have answer filed against it
#guard (mayDemurToAnswer {answerFiledAgainstParty := false, insufficientFactsForDefense := true, answerUncertain := true, pleadsContract := true, writtenOrOralAscertainable := false} == false)

-- all grounds (P01 P02 P03 P05): one or more grounds
#guard (mayDemurToAnswer {answerFiledAgainstParty := true, insufficientFactsForDefense := true, answerUncertain := true, pleadsContract := true, writtenOrOralAscertainable := false} == true)

-- insufficient and uncertain (P01 P02 P03): one or more grounds
#guard (mayDemurToAnswer {answerFiledAgainstParty := true, insufficientFactsForDefense := true, answerUncertain := true} == true)

-- uncertain with ascertainable contract (P03 P05): ground (b) suffices
#guard (mayDemurToAnswer {answerFiledAgainstParty := true, answerUncertain := true, pleadsContract := true, writtenOrOralAscertainable := true} == true)

-- defaults (P01): no answer filed
#guard (mayDemurToAnswer {} == false)

end CaliforniaLaw.CCP.S430_20
