/-!
# Code of Civil Procedure § 457

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** In pleading the performance of conditions precedent in a contract, it is not necessary to state the facts showing such performance, but it may be stated generally that the party duly performed all the conditions on his part, and if such allegation be controverted, the party pleading must establish, on the trial, the facts showing such performance.
-/

/-!
## Choices made where the text is open

- If the pleader stated the facts in detail and the other side denies them, the text does not say who must prove what. I required proof at trial only when the general allegation was made and controverted, as the header comment says.
- Both functions return false when the pleading is not about conditions precedent in a contract; the text says nothing about other pleadings. Is that the right default?
- "duly performed all the conditions": a general allegation of only some conditions is not distinguished; allegedGenerally is taken to mean all of them.
- Facts stated in detail (no general allegation) and controverted: "such allegation" refers to the general allegation; the section does not say whether the trial-proof rule covers a detailed factual pleading.
- Pleadings not concerning conditions precedent (isConditionsPrecedentPleading false): the section says nothing.
-/

/-!
## Points a checker marked as unclear or missing

- The trial-proof burden is tied to 'such allegation', meaning the general allegation. When facts were pleaded in full and then controverted, this section does not itself impose the burden, and the code returns false.
-/

namespace CaliforniaLaw.CCP.S457

/-- Facts about a pleading of performance of conditions precedent in a contract (CCP 457, P01). -/
structure Case where
  /-- The pleading concerns performance of conditions precedent in a contract (P01). -/
  isConditionsPrecedentPleading : Bool := true
  /-- The pleader states the facts showing performance in detail (P01). -/
  factsStated : Bool := false
  /-- The pleader alleges generally that the party duly performed all conditions on their part (P01). -/
  allegedGenerally : Bool := false
  /-- The opposing party controverts (denies) the performance allegation (P01). -/
  controverted : Bool := false
  deriving DecidableEq, Repr

/-- Whether the pleading is sufficient as to the performance of conditions precedent: true if the facts are
stated or the general allegation is made. Does NOT cover other defects in the pleading. -/
-- Law: "it is not necessary to state the facts showing such performance, but it may be stated generally that the party duly performed all the conditions on his part".
-- Either way suffices ("or"). Only applies to a conditions-precedent pleading.
def pleadingSufficient (c : Case) : Bool :=
  c.isConditionsPrecedentPleading && (c.factsStated || c.allegedGenerally)

/-- Whether the pleader must establish at trial the facts showing performance (true when the general
allegation is controverted). Does NOT cover burden of proof for anything else. -/
-- Law: "if such allegation be controverted, the party pleading must establish, on the trial, the facts showing such performance."
def mustProveAtTrial (c : Case) : Bool :=
  c.isConditionsPrecedentPleading && c.allegedGenerally && c.controverted

#guard pleadingSufficient { factsStated := true }
#guard pleadingSufficient { allegedGenerally := true }
#guard pleadingSufficient { factsStated := true, allegedGenerally := true }
#guard !(pleadingSufficient {})
#guard !(pleadingSufficient { isConditionsPrecedentPleading := false, allegedGenerally := true })
#guard mustProveAtTrial { allegedGenerally := true, controverted := true }
#guard !(mustProveAtTrial { allegedGenerally := true })
#guard !(mustProveAtTrial { controverted := true })
#guard !(mustProveAtTrial { isConditionsPrecedentPleading := false, allegedGenerally := true, controverted := true })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing pleaded (P01): neither facts nor general allegation
#guard (pleadingSufficient {} == false)

-- facts stated (P01): stating facts suffices; general form optional
#guard (pleadingSufficient {factsStated := true} == true)

-- general allegation (P01): may be stated generally that party duly performed
#guard (pleadingSufficient {allegedGenerally := true} == true)

-- both (P01): either suffices
#guard (pleadingSufficient {factsStated := true, allegedGenerally := true} == true)

-- general allegation controverted still sufficient (P01): controverting affects proof, not sufficiency
#guard (pleadingSufficient {allegedGenerally := true, controverted := true} == true)

-- only controverted (P01): nothing pleaded
#guard (pleadingSufficient {controverted := true} == false)

-- general allegation controverted must prove (P01): must establish facts at trial if controverted
#guard (mustProveAtTrial {allegedGenerally := true, controverted := true} == true)

-- general allegation not controverted (P01): only if controverted
#guard (mustProveAtTrial {allegedGenerally := true} == false)

-- nothing (P01): no allegation
#guard (mustProveAtTrial {} == false)

-- controverted with no allegation (P01): no such allegation exists
#guard (mustProveAtTrial {controverted := true} == false)

-- both pleaded and controverted (P01): general allegation made and controverted
#guard (mustProveAtTrial {factsStated := true, allegedGenerally := true, controverted := true} == true)

-- facts only, not controverted (P01): nothing controverted
#guard (mustProveAtTrial {factsStated := true} == false)

end CaliforniaLaw.CCP.S457
