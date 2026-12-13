/-!
# Labor Code § 854

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** The provisions of this chapter shall not apply in any case of emergency.

**P02** The word “emergency” shall be construed as being accident, death, sickness or epidemic.
-/

/-!
## Choices made where the text is open

- "construed as being accident, death, sickness or epidemic" could be an exhaustive definition or only examples; read as exhaustive, any one item sufficient.
- Whether the accident, death, sickness or epidemic must relate to the person or matter the chapter governs is not stated; not required here.
-/

/-!
## Points a checker marked as unclear or missing

- 'shall be construed as being' is read as a closed list (accident, death, sickness, epidemic). Because only those four are facts, any other event is never an emergency in this model.
-/

namespace CaliforniaLaw.LAB.S854

/-- Facts about the situation in which the chapter might apply (Labor Code 854). -/
structure Case where
  /-- True if there is an accident (P02). -/
  accident : Bool := false
  /-- True if there is a death (P02). -/
  death : Bool := false
  /-- True if there is sickness (P02). -/
  sickness : Bool := false
  /-- True if there is an epidemic (P02). -/
  epidemic : Bool := false
  deriving DecidableEq, Repr

/-- Whether the chapter's provisions do not apply because the case is an emergency, meaning accident, death, sickness or epidemic (P01, P02). Does not say what the chapter requires otherwise. -/
-- "The provisions of this chapter shall not apply in any case of emergency."
-- "The word 'emergency' shall be construed as being accident, death, sickness or epidemic."
-- Reading: the list is exhaustive and any one item suffices.
def chapterExempt (c : Case) : Bool :=
  c.accident || c.death || c.sickness || c.epidemic

#guard chapterExempt {} == false
#guard chapterExempt { accident := true } == true
#guard chapterExempt { death := true } == true
#guard chapterExempt { sickness := true } == true
#guard chapterExempt { epidemic := true } == true
#guard chapterExempt { accident := true, death := true, sickness := true, epidemic := true } == true
#guard chapterExempt { accident := false, death := false, sickness := true } == true
#guard chapterExempt { accident := false, death := false, sickness := false, epidemic := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no emergency (P01 P02): none of the four events
#guard (chapterExempt {} == false)

-- accident (P02): accident is an emergency
#guard (chapterExempt {accident := true} == true)

-- death (P02): death is an emergency
#guard (chapterExempt {death := true} == true)

-- sickness (P02): sickness is an emergency
#guard (chapterExempt {sickness := true} == true)

-- epidemic (P02): epidemic is an emergency
#guard (chapterExempt {epidemic := true} == true)

-- all four (P01 P02): emergency
#guard (chapterExempt {accident := true, death := true, sickness := true, epidemic := true} == true)

-- sickness and epidemic (P02): emergency
#guard (chapterExempt {sickness := true, epidemic := true} == true)

-- accident and death (P02): emergency
#guard (chapterExempt {accident := true, death := true} == true)

-- death and sickness (P02): emergency
#guard (chapterExempt {death := true, sickness := true} == true)

-- accident and epidemic (P02): emergency
#guard (chapterExempt {accident := true, epidemic := true} == true)

-- death and epidemic (P02): emergency
#guard (chapterExempt {death := true, epidemic := true} == true)

-- accident, death, sickness (P02): emergency
#guard (chapterExempt {accident := true, death := true, sickness := true} == true)

end CaliforniaLaw.LAB.S854
