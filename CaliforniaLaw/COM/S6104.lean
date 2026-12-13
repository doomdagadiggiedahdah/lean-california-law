/-!
# Commercial Code § 6104

Status: **passed**

## The law

Stats. 1990, Ch. 1191, Sec. 3 (AB 3653, 1989-90 session). In force from 1991-01-01.

**P01** In a bulk sale as defined in subparagraph (ii) of paragraph (3) of subdivision (a) of Section 6102 the buyer shall do each of the following:

**P02** (a) Obtain from the seller a list of all business names and addresses used by the seller within three years before the date the list is sent or delivered to the buyer.

**P03** (b) Give notice of the bulk sale in accordance with Section 6105.

**P04** (c) Comply with Section 6106.2 if the bulk sale is within the scope of that section.
-/

/-!
## Points a checker marked as unclear or missing

- the three-year look-back window for the name list is folded into the obtainedNameList boolean.
-/

namespace CaliforniaLaw.COM.S6104

/-- A buyer in a bulk sale and what the buyer has done (P01-P04). -/
structure Case where
  /-- The sale is a bulk sale as defined in Section 6102(a)(3)(ii); a court/other-section question (P01). -/
  isCoveredBulkSale : Bool := false
  /-- The buyer obtained from the seller a list of all business names and addresses the seller used within three years before the list was sent or delivered (P02). -/
  obtainedNameList : Bool := false
  /-- The buyer gave notice of the bulk sale in accordance with Section 6105 (P03). -/
  gaveSection6105Notice : Bool := false
  /-- The bulk sale is within the scope of Section 6106.2 (P04). -/
  within6106_2 : Bool := false
  /-- The buyer complied with Section 6106.2 (P04). -/
  compliedWith6106_2 : Bool := false
  deriving DecidableEq, Repr

/-- Number of the buyer's duties under this section (P02, P03, P04) that the buyer has failed to meet. 0 if the sale is not a covered bulk sale. Does NOT judge the content of the notice or Section 6106.2 itself. -/
/-
"In a bulk sale as defined in subparagraph (ii) of paragraph (3) of subdivision (a) of Section
6102 the buyer shall do each of the following:
(a) Obtain from the seller a list of all business names and addresses used by the seller within
three years before the date the list is sent or delivered to the buyer.
(b) Give notice of the bulk sale in accordance with Section 6105.
(c) Comply with Section 6106.2 if the bulk sale is within the scope of that section."
Reading: three separate duties, one count each; (c) is a duty only if within scope.
-/
def unmetDuties (c : Case) : Nat :=
  if c.isCoveredBulkSale then
    (if c.obtainedNameList then 0 else 1) +
    (if c.gaveSection6105Notice then 0 else 1) +
    (if c.within6106_2 && !c.compliedWith6106_2 then 1 else 0)
  else 0

def covered : Case := { isCoveredBulkSale := true }

#guard unmetDuties ({} : Case) == 0
#guard unmetDuties covered == 2
#guard unmetDuties { covered with obtainedNameList := true } == 1
#guard unmetDuties { covered with gaveSection6105Notice := true } == 1
#guard unmetDuties { covered with obtainedNameList := true, gaveSection6105Notice := true } == 0
#guard unmetDuties { covered with within6106_2 := true } == 3
#guard unmetDuties { covered with within6106_2 := true, compliedWith6106_2 := true } == 2
#guard unmetDuties { covered with obtainedNameList := true, gaveSection6105Notice := true, within6106_2 := true } == 1
#guard unmetDuties { covered with obtainedNameList := true, gaveSection6105Notice := true, within6106_2 := true, compliedWith6106_2 := true } == 0
#guard unmetDuties { isCoveredBulkSale := false, within6106_2 := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not covered bulk sale (P01): section applies only to covered bulk sale
#guard (unmetDuties {isCoveredBulkSale := false, within6106_2 := true} == 0)

-- covered, nothing done, outside 6106.2 (P01 P02 P03 P04): list and notice missing; 6106.2 not in scope
#guard (unmetDuties {isCoveredBulkSale := true} == 2)

-- covered, nothing done, within 6106.2 (P01 P02 P03 P04): all three duties unmet
#guard (unmetDuties {isCoveredBulkSale := true, within6106_2 := true} == 3)

-- covered, all done, within 6106.2 (P02 P03 P04): all met
#guard (unmetDuties {isCoveredBulkSale := true, obtainedNameList := true, gaveSection6105Notice := true, within6106_2 := true, compliedWith6106_2 := true} == 0)

-- covered, list and notice, outside 6106.2 (P02 P03 P04): 6106.2 duty only if in scope
#guard (unmetDuties {isCoveredBulkSale := true, obtainedNameList := true, gaveSection6105Notice := true} == 0)

-- covered, list and notice, within but not complied (P04): 6106.2 duty unmet
#guard (unmetDuties {isCoveredBulkSale := true, obtainedNameList := true, gaveSection6105Notice := true, within6106_2 := true} == 1)

-- only list missing (P02): list not obtained
#guard (unmetDuties {isCoveredBulkSale := true, gaveSection6105Notice := true} == 1)

-- only notice missing (P03): notice not given
#guard (unmetDuties {isCoveredBulkSale := true, obtainedNameList := true, within6106_2 := true, compliedWith6106_2 := true} == 1)

-- list missing and 6106.2 unmet (P02 P04): two unmet
#guard (unmetDuties {isCoveredBulkSale := true, gaveSection6105Notice := true, within6106_2 := true} == 2)

-- notice missing and 6106.2 unmet (P03 P04): two unmet
#guard (unmetDuties {isCoveredBulkSale := true, obtainedNameList := true, within6106_2 := true} == 2)

-- complied flag without scope does not matter (P04): list and notice still missing; 6106.2 not a duty
#guard (unmetDuties {isCoveredBulkSale := true, compliedWith6106_2 := true} == 2)

-- not covered, nothing done (P01): not a covered sale
#guard (unmetDuties {} == 0)

end CaliforniaLaw.COM.S6104
