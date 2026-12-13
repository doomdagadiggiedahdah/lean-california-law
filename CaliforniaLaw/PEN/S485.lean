/-!
# Penal Code § 485

Status: **passed**

## The law

Stats. 1927, Ch. 619. In force from between 1927-01-01 and 1929-01-01 (exact day not in files).

**P01** One who finds lost property under circumstances which give him knowledge of or means of inquiry as to the true owner, and who appropriates such property to his own use, or to the use of another person not entitled thereto, without first making reasonable and just efforts to find the owner and to restore the property to him, is guilty of theft.
-/

/-!
## Choices made where the text is open

- "Without first making reasonable and just efforts": whether efforts were reasonable and just is a fact for the court; the header has a single yes/no flag for it.
- Header gap: the text says nothing about intent, but theft normally needs a mental state (intent to deprive). The header has no field for it and this section's text does not state it.
- If the finder made reasonable efforts but then appropriated the property anyway, I treat that as not theft under this section (efforts "first" were made). Confirm.
-/

namespace CaliforniaLaw.PEN.S485

/-- Someone who found lost property (PEN 485). -/
structure Case where
  /-- P01: the property was found lost. -/
  foundLostProperty : Bool := false
  /-- P01: circumstances gave the finder knowledge of, or means of inquiry as to, the true owner. -/
  hadKnowledgeOrMeansOfInquiry : Bool := false
  /-- P01: the finder appropriated the property to their own use or to the use of another person not entitled to it. -/
  appropriatedToOwnOrOtherUse : Bool := false
  /-- P01: before appropriating, the finder made reasonable and just efforts to find the owner and restore the property. -/
  madeReasonableEffortsToReturn : Bool := false
  deriving DecidableEq, Repr

/-- True if the finder is guilty of theft under P01. Does not cover degree or punishment. -/
-- P01: "One who finds lost property under circumstances which give him knowledge of or means of inquiry as to the true owner, and who appropriates such property to his own use, or to the use of another person not entitled thereto, without first making reasonable and just efforts to find the owner and to restore the property to him, is guilty of theft."
-- "without first making" attaches to the appropriating: all of the first three facts and NOT the efforts.
def isTheft (c : Case) : Bool :=
  c.foundLostProperty && c.hadKnowledgeOrMeansOfInquiry && c.appropriatedToOwnOrOtherUse
    && !c.madeReasonableEffortsToReturn

#guard isTheft { foundLostProperty := true, hadKnowledgeOrMeansOfInquiry := true, appropriatedToOwnOrOtherUse := true } = true
#guard isTheft { foundLostProperty := true, hadKnowledgeOrMeansOfInquiry := true, appropriatedToOwnOrOtherUse := true, madeReasonableEffortsToReturn := true } = false
#guard isTheft { hadKnowledgeOrMeansOfInquiry := true, appropriatedToOwnOrOtherUse := true } = false
#guard isTheft { foundLostProperty := true, appropriatedToOwnOrOtherUse := true } = false
#guard isTheft { foundLostProperty := true, hadKnowledgeOrMeansOfInquiry := true } = false
#guard isTheft {} = false
#guard isTheft { foundLostProperty := true, hadKnowledgeOrMeansOfInquiry := true, appropriatedToOwnOrOtherUse := false, madeReasonableEffortsToReturn := true } = false
#guard isTheft { foundLostProperty := true, hadKnowledgeOrMeansOfInquiry := false, appropriatedToOwnOrOtherUse := true, madeReasonableEffortsToReturn := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements, no efforts (P01): every element of theft
#guard (isTheft {foundLostProperty := true, hadKnowledgeOrMeansOfInquiry := true, appropriatedToOwnOrOtherUse := true, madeReasonableEffortsToReturn := false} == true)

-- made reasonable efforts first (P01): efforts made before appropriation
#guard (isTheft {foundLostProperty := true, hadKnowledgeOrMeansOfInquiry := true, appropriatedToOwnOrOtherUse := true, madeReasonableEffortsToReturn := true} == false)

-- no knowledge or means of inquiry (P01): circumstances must give knowledge or means of inquiry
#guard (isTheft {foundLostProperty := true, hadKnowledgeOrMeansOfInquiry := false, appropriatedToOwnOrOtherUse := true, madeReasonableEffortsToReturn := false} == false)

-- not appropriated (P01): no appropriation
#guard (isTheft {foundLostProperty := true, hadKnowledgeOrMeansOfInquiry := true, appropriatedToOwnOrOtherUse := false, madeReasonableEffortsToReturn := false} == false)

-- property not found lost (P01): section covers finders of lost property
#guard (isTheft {foundLostProperty := false, hadKnowledgeOrMeansOfInquiry := true, appropriatedToOwnOrOtherUse := true, madeReasonableEffortsToReturn := false} == false)

-- all false (P01): no elements
#guard (isTheft {foundLostProperty := false, hadKnowledgeOrMeansOfInquiry := false, appropriatedToOwnOrOtherUse := false, madeReasonableEffortsToReturn := false} == false)

-- no knowledge, efforts made (P01): two elements missing
#guard (isTheft {foundLostProperty := true, hadKnowledgeOrMeansOfInquiry := false, appropriatedToOwnOrOtherUse := true, madeReasonableEffortsToReturn := true} == false)

-- not appropriated, efforts made (P01): no appropriation
#guard (isTheft {foundLostProperty := true, hadKnowledgeOrMeansOfInquiry := true, appropriatedToOwnOrOtherUse := false, madeReasonableEffortsToReturn := true} == false)

-- not found, efforts made (P01): not lost property and efforts made
#guard (isTheft {foundLostProperty := false, hadKnowledgeOrMeansOfInquiry := true, appropriatedToOwnOrOtherUse := true, madeReasonableEffortsToReturn := true} == false)

-- found and appropriated only (P01): no means of inquiry
#guard (isTheft {foundLostProperty := true, hadKnowledgeOrMeansOfInquiry := false, appropriatedToOwnOrOtherUse := true, madeReasonableEffortsToReturn := false} == false)

-- all true (P01): efforts excuse
#guard (isTheft {foundLostProperty := true, hadKnowledgeOrMeansOfInquiry := true, appropriatedToOwnOrOtherUse := true, madeReasonableEffortsToReturn := true} == false)

-- default case (P01): nothing found
#guard (isTheft {} == false)

end CaliforniaLaw.PEN.S485
