/-!
# Civil Code § 1739.3

Status: **passed**

## The law

Stats. 1977, Ch. 69. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** No political item which is labeled “copy” or “reproduction” at the time of sale, advertising for sale, or offering for sale shall violate Section 1739.
-/

/-!
## Choices made where the text is open

- Does the label alone protect the item, or must the label be conspicuous or accurate? Plainest reading: the label alone, at the time of the activity.
- "Political item" is defined elsewhere in the chapter; taken as an input fact.
- Does "labeled" at the time of the activity include labels that are removable or not visible to the buyer? Not addressed.
-/

/-!
## Points a checker marked as unclear or missing

- what counts as a violation of Section 1739, and what a 'political item' is, are defined outside this file.
-/

namespace CaliforniaLaw.CIV.S1739_3

/-- The activity in question (P01). -/
inductive Activity where
  /-- A sale. -/
  | sale
  /-- Advertising for sale. -/
  | advertising
  /-- Offering for sale. -/
  | offering
  deriving DecidableEq, Repr

/-- Facts about one political item and one commercial activity. -/
structure Case where
  /-- The item is a political item within the meaning of the chapter (P01). -/
  isPoliticalItem : Bool := false
  /-- The activity (P01). -/
  activity : Activity := Activity.sale
  /-- At the time of that activity the item was labeled "copy" or "reproduction" (P01). -/
  labeledCopyOrReproduction : Bool := false
  deriving DecidableEq, Repr

/-- Whether the activity, because of the label, cannot violate Section 1739 (P01). False means this section
gives no protection; it does NOT say that Section 1739 is violated. -/
-- P01: "No political item which is labeled "copy" or "reproduction" at the time of sale, advertising for
-- sale, or offering for sale shall violate Section 1739."
-- Reading: the label must be present at the time of the activity in question; all three activities count.
def cannotViolate1739 (c : Case) : Bool :=
  c.isPoliticalItem && c.labeledCopyOrReproduction &&
    (match c.activity with
     | Activity.sale => true
     | Activity.advertising => true
     | Activity.offering => true)

#guard cannotViolate1739 { isPoliticalItem := true, labeledCopyOrReproduction := true } = true
#guard cannotViolate1739 { isPoliticalItem := true, labeledCopyOrReproduction := true, activity := Activity.advertising } = true
#guard cannotViolate1739 { isPoliticalItem := true, labeledCopyOrReproduction := true, activity := Activity.offering } = true
#guard cannotViolate1739 { isPoliticalItem := true, labeledCopyOrReproduction := false } = false
#guard cannotViolate1739 { isPoliticalItem := false, labeledCopyOrReproduction := true } = false
#guard cannotViolate1739 { } = false
#guard cannotViolate1739 { isPoliticalItem := true, activity := Activity.offering } = false
#guard cannotViolate1739 { isPoliticalItem := false, labeledCopyOrReproduction := true, activity := Activity.advertising } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- political, labeled, sale (P01): labeled political item at time of sale
#guard (cannotViolate1739 {isPoliticalItem := true, activity := Activity.sale, labeledCopyOrReproduction := true} == true)

-- political, labeled, advertising (P01): labeled at time of advertising for sale
#guard (cannotViolate1739 {isPoliticalItem := true, activity := Activity.advertising, labeledCopyOrReproduction := true} == true)

-- political, labeled, offering (P01): labeled at time of offering for sale
#guard (cannotViolate1739 {isPoliticalItem := true, activity := Activity.offering, labeledCopyOrReproduction := true} == true)

-- political, unlabeled, sale (P01): no label, no protection
#guard (cannotViolate1739 {isPoliticalItem := true, activity := Activity.sale, labeledCopyOrReproduction := false} == false)

-- political, unlabeled, advertising (P01): no label, no protection
#guard (cannotViolate1739 {isPoliticalItem := true, activity := Activity.advertising, labeledCopyOrReproduction := false} == false)

-- political, unlabeled, offering (P01): no label, no protection
#guard (cannotViolate1739 {isPoliticalItem := true, activity := Activity.offering, labeledCopyOrReproduction := false} == false)

-- non-political, labeled, sale (P01): section covers only political items
#guard (cannotViolate1739 {isPoliticalItem := false, activity := Activity.sale, labeledCopyOrReproduction := true} == false)

-- non-political, labeled, advertising (P01): section covers only political items
#guard (cannotViolate1739 {isPoliticalItem := false, activity := Activity.advertising, labeledCopyOrReproduction := true} == false)

-- non-political, labeled, offering (P01): section covers only political items
#guard (cannotViolate1739 {isPoliticalItem := false, activity := Activity.offering, labeledCopyOrReproduction := true} == false)

-- non-political, unlabeled, sale (P01): neither condition met
#guard (cannotViolate1739 {isPoliticalItem := false, activity := Activity.sale, labeledCopyOrReproduction := false} == false)

-- non-political, unlabeled, advertising (P01): neither condition met
#guard (cannotViolate1739 {isPoliticalItem := false, activity := Activity.advertising, labeledCopyOrReproduction := false} == false)

-- non-political, unlabeled, offering (P01): neither condition met
#guard (cannotViolate1739 {isPoliticalItem := false, activity := Activity.offering, labeledCopyOrReproduction := false} == false)

end CaliforniaLaw.CIV.S1739_3
