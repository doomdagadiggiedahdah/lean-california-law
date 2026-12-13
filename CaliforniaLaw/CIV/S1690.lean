/-!
# Civil Code § 1690

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** A stipulation that errors of description shall not avoid a contract, or shall be the subject of compensation, or both, does not take away the right of rescission for fraud, nor for mistake, where such mistake is in a matter essential to the inducement of the contract, and is not capable of exact and entire compensation.
-/

/-!
## Choices made where the text is open

- The rule ignores whether a stipulation actually exists, as the header describes; without a stipulation the section is arguably irrelevant. Please confirm.
- "Fraud" and "mistake ... essential to the inducement" are given as facts; what counts as fraud or as exact and entire compensation is left to a court.
- Contracts with no stipulation on errors of description: the section only speaks of what such a stipulation does, so the function's value there is not fixed.
- Essential / non-compensable flags set while mistake is false: inconsistent facts.
-/

/-!
## Points a checker marked as unclear or missing

- `stipulationOnDescriptionErrors` is ignored. With no stipulation, the section says nothing, yet the function still answers. For example, it returns false for a non-essential mistake, which could be misread as 'the right is lost'. The section only addresses the case where such a stipulation exists.
- The section only says which rescission rights the stipulation does not take away. It does not say that the stipulation does take away rescission for other mistakes. Reading false as 'not preserved by this section' is fair.
-/

namespace CaliforniaLaw.CIV.S1690

/-- Facts about one contract containing a stipulation about errors of description (CIV 1690). -/
structure Case where
  /-- True if the contract stipulates that errors of description shall not avoid it, or shall be the subject of compensation, or both (P01). -/
  stipulationOnDescriptionErrors : Bool := false
  /-- True if there was fraud (P01). -/
  fraud : Bool := false
  /-- True if there was a mistake (P01). -/
  mistake : Bool := false
  /-- True if the mistake is in a matter essential to the inducement of the contract (P01). -/
  mistakeEssentialToInducement : Bool := false
  /-- True if the mistake is capable of exact and entire compensation (P01). -/
  mistakeCompensableExactlyAndEntirely : Bool := false
  deriving DecidableEq, Repr

/-- True if the stipulation does NOT take away the right of rescission: there is fraud, or a mistake that is essential to inducement and not capable of exact and entire compensation (P01). Does not decide whether rescission is otherwise available or its other requirements. -/
/- "A stipulation that errors of description shall not avoid a contract, or shall be the subject of compensation, or both, does not take away the right of rescission for fraud, nor for mistake, where such mistake is in a matter essential to the inducement of the contract, and is not capable of exact and entire compensation."
   "essential ... and not capable" are both required for mistake. The stipulation field is not tested (see the open points above). -/
def rescissionRightPreserved (c : Case) : Bool :=
  c.fraud || (c.mistake && c.mistakeEssentialToInducement && !c.mistakeCompensableExactlyAndEntirely)

#guard rescissionRightPreserved { fraud := true } == true
#guard rescissionRightPreserved {} == false
#guard rescissionRightPreserved { mistake := true, mistakeEssentialToInducement := true } == true
#guard rescissionRightPreserved { mistake := true, mistakeEssentialToInducement := true, mistakeCompensableExactlyAndEntirely := true } == false
#guard rescissionRightPreserved { mistake := true, mistakeEssentialToInducement := false } == false
#guard rescissionRightPreserved { mistake := false, mistakeEssentialToInducement := true } == false
#guard rescissionRightPreserved { fraud := true, mistake := true, mistakeEssentialToInducement := true, mistakeCompensableExactlyAndEntirely := true } == true
#guard rescissionRightPreserved { stipulationOnDescriptionErrors := true, fraud := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fraud (P01): stipulation does not take away rescission for fraud
#guard (rescissionRightPreserved {stipulationOnDescriptionErrors := true, fraud := true} == true)

-- essential, not compensable mistake (P01): both mistake conditions met
#guard (rescissionRightPreserved {stipulationOnDescriptionErrors := true, mistake := true, mistakeEssentialToInducement := true} == true)

-- essential but compensable mistake (P01): mistake must not be capable of exact and entire compensation
#guard (rescissionRightPreserved {stipulationOnDescriptionErrors := true, mistake := true, mistakeEssentialToInducement := true, mistakeCompensableExactlyAndEntirely := true} == false)

-- non-essential, not compensable mistake (P01): mistake must be essential to inducement
#guard (rescissionRightPreserved {stipulationOnDescriptionErrors := true, mistake := true} == false)

-- non-essential, compensable mistake (P01): neither mistake condition
#guard (rescissionRightPreserved {stipulationOnDescriptionErrors := true, mistake := true, mistakeCompensableExactlyAndEntirely := true} == false)

-- no fraud no mistake (P01): no ground preserved
#guard (rescissionRightPreserved {stipulationOnDescriptionErrors := true} == false)

-- fraud plus compensable essential mistake (P01): fraud alone suffices
#guard (rescissionRightPreserved {stipulationOnDescriptionErrors := true, fraud := true, mistake := true, mistakeEssentialToInducement := true, mistakeCompensableExactlyAndEntirely := true} == true)

-- fraud plus non-essential mistake (P01): fraud alone suffices
#guard (rescissionRightPreserved {stipulationOnDescriptionErrors := true, fraud := true, mistake := true} == true)

-- fraud plus qualifying mistake (P01): both grounds
#guard (rescissionRightPreserved {stipulationOnDescriptionErrors := true, fraud := true, mistake := true, mistakeEssentialToInducement := true} == true)

-- fraud plus non-essential compensable mistake (P01): fraud alone suffices
#guard (rescissionRightPreserved {stipulationOnDescriptionErrors := true, fraud := true, mistake := true, mistakeCompensableExactlyAndEntirely := true} == true)

-- no mistake, compensable flag set (P01): no fraud, no mistake
#guard (rescissionRightPreserved {stipulationOnDescriptionErrors := true, mistakeCompensableExactlyAndEntirely := true} == false)

-- fraud, compensable flag set, no mistake (P01): fraud suffices regardless of compensability
#guard (rescissionRightPreserved {stipulationOnDescriptionErrors := true, fraud := true, mistakeCompensableExactlyAndEntirely := true} == true)

end CaliforniaLaw.CIV.S1690
