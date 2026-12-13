/-!
# Civil Code § 1580

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** Consent is not mutual, unless the parties all agree upon the same thing in the same sense.

**P02** But in certain cases defined by the Chapter on Interpretation, they are to be deemed so to agree without regard to the fact.
-/

/-!
## Choices made where the text is open

- Which cases the Chapter on Interpretation deems to be agreement is not in this section; the model takes it as a given yes/no fact.
- "the parties all agree" is read as requiring every party to agree; the model has a single boolean for this.
-/

/-!
## Points a checker marked as unclear or missing

- the 'certain cases' of the Chapter on Interpretation are outside this section and come in as a single flag.
-/

namespace CaliforniaLaw.CIV.S1580

/-- Facts about consent (CIV 1580). -/
structure Case where
  /-- P01: all the parties agree upon the same thing in the same sense. -/
  agreeSameThingSameSense : Bool := false
  /-- P02: the Chapter on Interpretation deems the parties to agree regardless of fact (yes/no, decided elsewhere). -/
  deemedToAgreeByInterpretation : Bool := false
  deriving DecidableEq, Repr

/-- True if consent is mutual (P01-P02). -/
-- "Consent is not mutual, unless the parties all agree upon the same thing in the same sense.
-- But in certain cases defined by the Chapter on Interpretation, they are to be deemed so to
-- agree without regard to the fact."
-- Mutual if actual agreement, or if deemed to agree (the "But" exception overrides the fact).
def consentIsMutual (c : Case) : Bool :=
  c.agreeSameThingSameSense || c.deemedToAgreeByInterpretation

#guard consentIsMutual { agreeSameThingSameSense := true } = true
#guard consentIsMutual { deemedToAgreeByInterpretation := true } = true
#guard consentIsMutual { agreeSameThingSameSense := true, deemedToAgreeByInterpretation := true } = true
#guard consentIsMutual {} = false
#guard consentIsMutual { agreeSameThingSameSense := false, deemedToAgreeByInterpretation := false } = false
#guard consentIsMutual { agreeSameThingSameSense := false, deemedToAgreeByInterpretation := true } = true
#guard consentIsMutual { agreeSameThingSameSense := true, deemedToAgreeByInterpretation := false } = true
#guard (consentIsMutual {} == consentIsMutual { agreeSameThingSameSense := false }) = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all agree same sense (P01): parties agree upon same thing in same sense
#guard (consentIsMutual {agreeSameThingSameSense := true} == true)

-- no agreement, not deemed (P01): not mutual unless they all agree
#guard (consentIsMutual {} == false)

-- deemed to agree (P02): deemed to agree without regard to the fact
#guard (consentIsMutual {deemedToAgreeByInterpretation := true} == true)

-- both (P01 P02): either suffices
#guard (consentIsMutual {agreeSameThingSameSense := true, deemedToAgreeByInterpretation := true} == true)

-- agree, explicitly not deemed (P01): actual agreement suffices
#guard (consentIsMutual {agreeSameThingSameSense := true, deemedToAgreeByInterpretation := false} == true)

-- deemed despite actual disagreement (P02): without regard to the fact
#guard (consentIsMutual {agreeSameThingSameSense := false, deemedToAgreeByInterpretation := true} == true)

-- explicitly neither (P01): no agreement and not deemed
#guard (consentIsMutual {agreeSameThingSameSense := false, deemedToAgreeByInterpretation := false} == false)

-- decide form: no agreement (P01): not mutual
#guard (decide (consentIsMutual {} = false))

-- decide form: deemed (P02): deemed to agree
#guard (decide (consentIsMutual {deemedToAgreeByInterpretation := true} = true))

-- decide form: agree (P01): agree
#guard (decide (consentIsMutual {agreeSameThingSameSense := true} = true))

-- deemed equals actual (P01 P02): both routes give mutual consent
#guard (consentIsMutual {deemedToAgreeByInterpretation := true} == consentIsMutual {agreeSameThingSameSense := true})

-- neither differs from both (P01 P02): false vs true
#guard (consentIsMutual {} != consentIsMutual {agreeSameThingSameSense := true, deemedToAgreeByInterpretation := true})

end CaliforniaLaw.CIV.S1580
