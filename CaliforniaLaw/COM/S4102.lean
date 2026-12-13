/-!
# Commercial Code § 4102

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 8 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) To the extent that items within this division are also within Divisions 3 (commencing with Section 3101) and 8 (commencing with Section 8101), they are subject to those divisions.

**P02** If there is conflict, this division governs Division 3 (commencing with Section 3101), but Division 8 (commencing with Section 8101) governs this division.

**P03** (b) The liability of a bank for action or nonaction with respect to an item handled by it for purposes of presentment, payment, or collection is
governed by the law of the place where the bank is located.

**P04** In the case of action or nonaction by or at a branch or separate office of a bank, its liability is governed by the law of the place where the branch or separate office is located.
-/

/-!
## Choices made where the text is open

- Possible missing fact: the header has a single "conflict" flag, but the section sets different winners for a conflict with Division 3 and a conflict with Division 8. If an item is also in Division 8, a conflict only with Division 3 would still return Division 8 here. Separate flags would be needed.
- Where an item is also within Division 3 or 8 but there is no conflict, P01 says both apply; the header function returns only Division 4 in that case.
- Whether Division 8 still wins over Division 3 when the item is within both and conflicts with both is not stated; I return Division 8 because it beats Division 4, which beats Division 3.
- Which "place" governs when the branch place is empty or unknown is not stated; the rule returns the branch place as given.
- "Law of the place" is returned as a plain place name, with no choice-of-law analysis.
- Item within Division 3 or 8 but no conflict: P01 says the item is "subject to" those divisions too; the section does not say which single division "governs".
- Item within both Division 3 and Division 8 with a conflict: it is not stated which divisions conflict, so the governing one is not forced.
-/

/-!
## Points a checker marked as unclear or missing

- without a conflict, P01 makes the item subject to Divisions 3/8 as well, but governingDivision returns div4. That is a fair simplification for 'which division prevails', not a statement that the others do not apply.
- a single 'conflict' flag cannot express which pair of divisions conflicts. For example, a conflict only between Divisions 3 and 8, or a Division 8 provision that agrees with Division 4 while Division 3 conflicts, cannot be represented.
-/

namespace CaliforniaLaw.COM.S4102

/-- Which division governs when an item is within more than one division (P01, P02). -/
inductive Division where
  /-- Division 3 (commencing with Section 3101). -/
  | div3
  /-- This division (Division 4). -/
  | div4
  /-- Division 8 (commencing with Section 8101). -/
  | div8
  deriving DecidableEq, Repr

/-- Facts about conflicts between divisions and about bank liability (P01-P04). -/
structure Case where
  /-- The item is also within Division 3 (P01, P02). -/
  alsoWithinDivision3 : Bool := false
  /-- The item is also within Division 8 (P01, P02). -/
  alsoWithinDivision8 : Bool := false
  /-- The divisions actually conflict on the point (P02). -/
  conflict : Bool := false
  /-- The bank's action or nonaction was by or at a branch or separate office (P04). -/
  atBranchOrSeparateOffice : Bool := false
  /-- Place where the bank (head office) is located, e.g. a state name (P03). -/
  bankPlace : String := ""
  /-- Place where the branch or separate office is located (P04). -/
  branchPlace : String := ""
  deriving DecidableEq, Repr

/-- Which division governs the point: Division 8 over this division if both apply and conflict;
this division over Division 3 if both apply and conflict; otherwise this division (P01, P02). -/
/- P01: "To the extent that items within this division are also within Divisions 3 ... and 8 ..., they are
subject to those divisions."
P02: "If there is conflict, this division governs Division 3 ..., but Division 8 ... governs this division."
Reading: with a conflict and Division 8 also applying, Division 8; otherwise this division (Division 4);
Division 3 never wins. -/
def governingDivision (c : Case) : Division :=
  if c.alsoWithinDivision8 && c.conflict then Division.div8 else Division.div4

/-- The place whose law governs the bank's liability for action or nonaction on an item for
presentment, payment or collection: the branch place if the act was by or at a branch or separate
office, else the bank's place (P03, P04). -/
/- P03: "The liability of a bank ... is governed by the law of the place where the bank is located."
P04: "In the case of action or nonaction by or at a branch or separate office of a bank, its liability is
governed by the law of the place where the branch or separate office is located." -/
def governingPlace (c : Case) : String :=
  if c.atBranchOrSeparateOffice then c.branchPlace else c.bankPlace

#guard governingDivision {} == Division.div4
#guard governingDivision { alsoWithinDivision3 := true } == Division.div4
#guard governingDivision { alsoWithinDivision3 := true, conflict := true } == Division.div4
#guard governingDivision { alsoWithinDivision8 := true } == Division.div4
#guard governingDivision { alsoWithinDivision8 := true, conflict := true } == Division.div8
#guard governingDivision { alsoWithinDivision3 := true, alsoWithinDivision8 := true, conflict := true } == Division.div8
#guard governingDivision { conflict := true } == Division.div4
#guard governingPlace { bankPlace := "CA", branchPlace := "NV" } == "CA"
#guard governingPlace { atBranchOrSeparateOffice := true, bankPlace := "CA", branchPlace := "NV" } == "NV"
#guard governingPlace { atBranchOrSeparateOffice := true, bankPlace := "CA" } == ""

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- within Div 3, conflict (P01 P02): this division governs Division 3
#guard (governingDivision {alsoWithinDivision3 := true, conflict := true} == Division.div4)

-- within Div 8, conflict (P01 P02): Division 8 governs this division
#guard (governingDivision {alsoWithinDivision8 := true, conflict := true} == Division.div8)

-- only this division (P01): no other division involved
#guard (governingDivision {} == Division.div4)

-- head office action (P03): law where bank is located
#guard (governingPlace {bankPlace := "New York", branchPlace := "California"} == "New York")

-- branch action (P04): law where branch is located
#guard (governingPlace {atBranchOrSeparateOffice := true, bankPlace := "New York", branchPlace := "California"} == "California")

-- separate office action, different states (P04): branch or separate office place
#guard (governingPlace {atBranchOrSeparateOffice := true, bankPlace := "Texas", branchPlace := "Oregon"} == "Oregon")

-- not branch, branch place given (P03): bank place
#guard (governingPlace {atBranchOrSeparateOffice := false, bankPlace := "Texas", branchPlace := "Oregon"} == "Texas")

-- branch in same place (P04): same place
#guard (governingPlace {atBranchOrSeparateOffice := true, bankPlace := "Nevada", branchPlace := "Nevada"} == "Nevada")

-- head office, no branch place (P03): bank place
#guard (governingPlace {bankPlace := "Arizona"} == "Arizona")

-- branch, not equal to bank place (P04): branch place governs, not head office
#guard (governingPlace {atBranchOrSeparateOffice := true, bankPlace := "Ohio", branchPlace := "Utah"} != "Ohio")

-- Div 3 conflict with branch facts irrelevant (P02): branch facts don't affect division
#guard (governingDivision {alsoWithinDivision3 := true, conflict := true, atBranchOrSeparateOffice := true} == Division.div4)

-- Div 8 conflict not div4 (P02): Division 8 governs
#guard (governingDivision {alsoWithinDivision8 := true, conflict := true} != Division.div4)

end CaliforniaLaw.COM.S4102
