/-!
# Civil Code § 1785.135

Status: **passed**

## The law

Stats. 1998, Ch. 779, Sec. 1 (SB 1759, 1997-98 session). In force from 1999-01-01.

**P01** No consumer credit reporting agency shall make any consumer credit report with respect to a document which acts as a lien or other encumbrance, including, but not limited to, a notice of lis pendens, but which has together with it a court order striking or releasing the lien or other encumbrance pursuant to Section 765.030 of the Code of Civil Procedure.
-/

/-!
## Choices made where the text is open

- "has together with it a court order": I treat this as a plain yes/no fact; whether an order must accompany the document physically or only be on file is for a person to decide.
- The order must be "pursuant to Section 765.030"; the header folds that into hasStrikingOrReleasingOrder, so I do not check it separately.
-/

/-!
## Points a checker marked as unclear or missing

- The requirement that the order be made 'pursuant to Section 765.030' is folded into hasStrikingOrReleasingOrder; an order under another statute cannot be expressed separately.
-/

namespace CaliforniaLaw.CIV.S1785_135

/-- Facts about one document a consumer credit reporting agency might report on. -/
structure Case where
  /-- True if the document acts as a lien or other encumbrance, e.g. a notice of lis pendens (P01). -/
  actsAsLienOrEncumbrance : Bool := false
  /-- True if the document has together with it a court order striking or releasing the lien or encumbrance pursuant to Code of Civil Procedure Section 765.030 (P01). -/
  hasStrikingOrReleasingOrder : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the agency is prohibited from making a consumer credit report with respect to this document, 0 if this section does not prohibit it. Does not cover other restrictions on credit reporting. -/
-- "No consumer credit reporting agency shall make any consumer credit report with respect to a
-- document which acts as a lien or other encumbrance, ... but which has together with it a court
-- order striking or releasing the lien or other encumbrance pursuant to Section 765.030"
-- Both conditions must hold.
def reportProhibited (c : Case) : Nat :=
  if c.actsAsLienOrEncumbrance && c.hasStrikingOrReleasingOrder then 1 else 0

#guard reportProhibited {} == 0
#guard reportProhibited { actsAsLienOrEncumbrance := true } == 0
#guard reportProhibited { hasStrikingOrReleasingOrder := true } == 0
#guard reportProhibited { actsAsLienOrEncumbrance := true, hasStrikingOrReleasingOrder := true } == 1
#guard reportProhibited { actsAsLienOrEncumbrance := false, hasStrikingOrReleasingOrder := false } == 0
#guard reportProhibited { actsAsLienOrEncumbrance := true, hasStrikingOrReleasingOrder := false } == 0
#guard reportProhibited { actsAsLienOrEncumbrance := false, hasStrikingOrReleasingOrder := true } == 0
#guard reportProhibited { hasStrikingOrReleasingOrder := true, actsAsLienOrEncumbrance := true } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- lien with striking order (P01): exactly the prohibited case
#guard (reportProhibited {actsAsLienOrEncumbrance := true, hasStrikingOrReleasingOrder := true} == 1)

-- lien without order (P01): no court order accompanying
#guard (reportProhibited {actsAsLienOrEncumbrance := true, hasStrikingOrReleasingOrder := false} == 0)

-- not a lien, with order (P01): only documents acting as a lien
#guard (reportProhibited {actsAsLienOrEncumbrance := false, hasStrikingOrReleasingOrder := true} == 0)

-- neither (P01): nothing applies
#guard (reportProhibited {actsAsLienOrEncumbrance := false, hasStrikingOrReleasingOrder := false} == 0)

-- defaults (P01): defaults are not a lien, no order
#guard (reportProhibited {} == 0)

-- lis pendens with release order, decide form (P01): lis pendens is a lien document; order present
#guard (decide (reportProhibited {actsAsLienOrEncumbrance := true, hasStrikingOrReleasingOrder := true} = 1))

-- lis pendens with release order is not 0 (P01): prohibited
#guard (reportProhibited {actsAsLienOrEncumbrance := true, hasStrikingOrReleasingOrder := true} != 0)

-- lien only, decide form (P01): no order
#guard (decide (reportProhibited {actsAsLienOrEncumbrance := true} = 0))

-- order only, decide form (P01): not a lien
#guard (decide (reportProhibited {hasStrikingOrReleasingOrder := true} = 0))

-- lien without order is not 1 (P01): not prohibited
#guard (reportProhibited {actsAsLienOrEncumbrance := true, hasStrikingOrReleasingOrder := false} != 1)

-- order only is not 1 (P01): not prohibited
#guard (reportProhibited {actsAsLienOrEncumbrance := false, hasStrikingOrReleasingOrder := true} != 1)

-- result at most 1 for prohibited case (P01): prohibited case returns exactly 1
#guard (decide (reportProhibited {actsAsLienOrEncumbrance := true, hasStrikingOrReleasingOrder := true} ≤ 1) && decide (reportProhibited {actsAsLienOrEncumbrance := true, hasStrikingOrReleasingOrder := true} ≥ 1))

end CaliforniaLaw.CIV.S1785_135
