/-!
# Code of Civil Procedure § 422.30

Status: **passed**

## The law

Stats. 2002, Ch. 784, Sec. 60 (SB 1316, 2001-02 session). In force from 2003-01-01.

**P01** (a) Every pleading shall contain a caption setting forth:

**P02** (1) The name of the court and county in which the action is brought.

**P03** (2) The title of the action.

**P04** (b) In a limited civil case, the caption shall state that the case is a limited civil case, and the clerk shall classify the case accordingly.
-/

/-!
## Choices made where the text is open

- The clerk's duty to classify a limited civil case (P04) is not modelled because the header only covers caption items.
- Court name and county are counted as one item, as the header says; confirm if they should count as two.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'name of the court and county' is counted as one item; this is a fair reading of a single numbered paragraph.
- the code only counts required caption items; it cannot check whether a caption actually contains them, and it does not model the clerk's duty in P04 to classify a limited civil case accordingly.
-/

namespace CaliforniaLaw.CCP.S422_30

/-- Facts about a pleading. -/
structure Case where
  /-- The case is a limited civil case (P04). -/
  isLimitedCivilCase : Bool := false
  deriving DecidableEq, Repr

/-- Number of items the pleading's caption must set out: court name and county (1), action title (1), plus a statement that it is a limited civil case if so (1). Does not cover whether the caption actually contains them or the clerk's classification. -/
-- "Every pleading shall contain a caption setting forth: (1) The name of the court and county in
-- which the action is brought. (2) The title of the action." and "In a limited civil case, the
-- caption shall state that the case is a limited civil case".
def captionRequiredItems (c : Case) : Nat :=
  1 + 1 + (if c.isLimitedCivilCase then 1 else 0)

#guard captionRequiredItems {} = 2
#guard captionRequiredItems { isLimitedCivilCase := true } = 3
#guard captionRequiredItems { isLimitedCivilCase := false } = 2
#guard captionRequiredItems { isLimitedCivilCase := true } > captionRequiredItems {}
#guard captionRequiredItems { isLimitedCivilCase := true } - captionRequiredItems {} = 1
#guard captionRequiredItems {} ≥ 2
#guard captionRequiredItems { isLimitedCivilCase := true } ≤ 3
#guard captionRequiredItems { isLimitedCivilCase := false } ≠ 3

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary case: 2 items (P01 P02 P03): court and county, and title of the action
#guard (captionRequiredItems {} == 2)

-- limited civil case: 3 items (P01 P02 P03 P04): plus a statement that the case is a limited civil case
#guard (captionRequiredItems {isLimitedCivilCase := true} == 3)

-- explicitly not limited (P01 P02 P03): no limited-case statement needed
#guard (captionRequiredItems {isLimitedCivilCase := false} == 2)

-- ordinary via decide (P01): two required items
#guard (decide (captionRequiredItems {} = 2))

-- limited via decide (P04): three required items
#guard (decide (captionRequiredItems {isLimitedCivilCase := true} = 3))

-- ordinary is not 3 (P04): the limited statement applies only in a limited civil case
#guard (captionRequiredItems {isLimitedCivilCase := false} != 3)

-- limited is not 2 (P04): limited case adds an item
#guard (captionRequiredItems {isLimitedCivilCase := true} != 2)

-- difference is one (P04): only the limited-case statement differs
#guard (captionRequiredItems {isLimitedCivilCase := true} - captionRequiredItems {isLimitedCivilCase := false} == 1)

-- sum of both (P02 P03 P04): 3 + 2
#guard (captionRequiredItems {isLimitedCivilCase := true} + captionRequiredItems {isLimitedCivilCase := false} == 5)

-- ordinary not 1 (P02 P03): both court/county and title are required
#guard (captionRequiredItems {} != 1)

-- limited not 4 (P04): clerk's classification is not a caption item
#guard (captionRequiredItems {isLimitedCivilCase := true} != 4)

-- ordinary less than limited (P04): limited case requires an extra item
#guard (decide (captionRequiredItems {} < captionRequiredItems {isLimitedCivilCase := true}))

end CaliforniaLaw.CCP.S422_30
