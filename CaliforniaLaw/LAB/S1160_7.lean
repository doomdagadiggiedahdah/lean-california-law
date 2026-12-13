/-!
# Labor Code § 1160.7

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** Whenever it is charged that any person has engaged in an unfair labor practice within the meaning of subdivision (c) of Section 1153 or subdivision (b) of Section 1154, such charge shall be given priority over all other cases except cases of like character in the office where it is filed or to which it is referred and cases given priority under Section 1160.6.
-/

/-!
## Choices made where the text is open

- P01 "cases of like character in the office where it is filed or to which it is referred and cases given priority under Section 1160.6": I read the office limit as attaching only to like-character cases, so a like-character case in another office does NOT beat the charge, while a 1160.6 priority case beats it in any office. Please confirm.
- P01 "priority over all other cases" is modelled as a yes/no; how priority is ordered among equally excepted cases is not stated.
- The other case is in a different office: whether "in the office where it is filed" limits the priority to cases in that office, or only describes where the exceptions sit.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'except cases of like character in the office where it is filed or to which it is referred and cases given priority under Section 1160.6'. The phrase 'in the office ...' could limit only the like-character exception, which is the code's last-antecedent reading. Or it could say where the priority operates at all, meaning priority over cases in that office. Under the code, a charge outranks a like-character case in a different office (chargeHasPriority {chargeIs1153cOr1154b := true, otherCaseLikeCharacter := true, otherCaseInSameOffice := false} = true), and it outranks unrelated cases in other offices. Under the other reading, the section does not set priority against cases in another office. The grammar allows both, so this is not a counterexample.
-/

namespace CaliforniaLaw.LAB.S1160_7

/-- Facts about a charge and another pending case (P01). -/
structure Case where
  /-- The charge alleges an unfair labor practice under Section 1153(c) or Section 1154(b) (P01). -/
  chargeIs1153cOr1154b : Bool := false
  /-- The other case is in the office where the charge is filed or to which it is referred (P01). -/
  otherCaseInSameOffice : Bool := true
  /-- The other case is of like character (also such a charge) (P01). -/
  otherCaseLikeCharacter : Bool := false
  /-- The other case is given priority under Section 1160.6 (P01). -/
  otherCaseHasPriorityUnder1160_6 : Bool := false
  deriving DecidableEq, Repr

/-- True if the charge must be given priority over the other case (P01). -/
-- "such charge shall be given priority over all other cases except cases of like character in the
-- office where it is filed or to which it is referred and cases given priority under Section 1160.6."
-- Reading: the office limit attaches only to "cases of like character"; cases with priority under
-- 1160.6 are excepted wherever they are. Two exceptions, each separate.
def chargeHasPriority (c : Case) : Bool :=
  c.chargeIs1153cOr1154b
    && !(c.otherCaseLikeCharacter && c.otherCaseInSameOffice)
    && !c.otherCaseHasPriorityUnder1160_6

#guard chargeHasPriority { chargeIs1153cOr1154b := true } == true
#guard chargeHasPriority {} == false
#guard chargeHasPriority { chargeIs1153cOr1154b := true, otherCaseLikeCharacter := true } == false
#guard chargeHasPriority { chargeIs1153cOr1154b := true, otherCaseLikeCharacter := true, otherCaseInSameOffice := false } == true
#guard chargeHasPriority { chargeIs1153cOr1154b := true, otherCaseHasPriorityUnder1160_6 := true } == false
#guard chargeHasPriority { chargeIs1153cOr1154b := true, otherCaseHasPriorityUnder1160_6 := true, otherCaseInSameOffice := false } == false
#guard chargeHasPriority { chargeIs1153cOr1154b := true, otherCaseInSameOffice := false } == true
#guard chargeHasPriority { otherCaseLikeCharacter := true } == false
#guard chargeHasPriority { chargeIs1153cOr1154b := true, otherCaseLikeCharacter := false, otherCaseInSameOffice := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- qualifying charge vs ordinary case (P01): charge under 1153(c)/1154(b) gets priority over all other cases
#guard (chargeHasPriority {chargeIs1153cOr1154b := true} == true)

-- non-qualifying charge (P01): only 1153(c)/1154(b) charges get priority
#guard (chargeHasPriority {} == false)

-- other case of like character (P01): except cases of like character
#guard (chargeHasPriority {chargeIs1153cOr1154b := true, otherCaseLikeCharacter := true} == false)

-- other case has 1160.6 priority (P01): except cases given priority under 1160.6
#guard (chargeHasPriority {chargeIs1153cOr1154b := true, otherCaseHasPriorityUnder1160_6 := true} == false)

-- both exceptions (P01): either exception defeats priority
#guard (chargeHasPriority {chargeIs1153cOr1154b := true, otherCaseLikeCharacter := true, otherCaseHasPriorityUnder1160_6 := true} == false)

-- non-qualifying, like character (P01): charge does not qualify
#guard (chargeHasPriority {chargeIs1153cOr1154b := false, otherCaseLikeCharacter := true} == false)

-- non-qualifying, other has 1160.6 (P01): charge does not qualify
#guard (chargeHasPriority {chargeIs1153cOr1154b := false, otherCaseHasPriorityUnder1160_6 := true} == false)

-- qualifying, same office explicit (P01): no exception applies
#guard (chargeHasPriority {chargeIs1153cOr1154b := true, otherCaseInSameOffice := true, otherCaseLikeCharacter := false, otherCaseHasPriorityUnder1160_6 := false} == true)

-- non-qualifying, no exceptions (P01): charge does not qualify
#guard (chargeHasPriority {chargeIs1153cOr1154b := false, otherCaseInSameOffice := true} == false)

-- non-qualifying, both exceptions (P01): charge does not qualify
#guard (chargeHasPriority {chargeIs1153cOr1154b := false, otherCaseLikeCharacter := true, otherCaseHasPriorityUnder1160_6 := true} == false)

-- qualifying, like character, same office explicit (P01): like-character exception
#guard (chargeHasPriority {chargeIs1153cOr1154b := true, otherCaseInSameOffice := true, otherCaseLikeCharacter := true} == false)

-- qualifying, 1160.6, same office explicit (P01): 1160.6 exception
#guard (chargeHasPriority {chargeIs1153cOr1154b := true, otherCaseInSameOffice := true, otherCaseHasPriorityUnder1160_6 := true} == false)

end CaliforniaLaw.LAB.S1160_7
