/-!
# Civil Code § 1689.12

Status: **passed**

## The law

Stats. 1973, Ch. 554. In force from between 1973-01-01 and 1975-01-01 (exact day not in files).

**P01** Any waiver or confession of judgment of the provisions of Sections 1689.5 to 1689.11, inclusive, shall be deemed contrary to public policy and shall be void and unenforceable.
-/

/-!
## Choices made where the text is open

- Sections numbered like 1689.5 to 1689.11 are read as consecutive whole numbers 5 to 11; the header's Nat field cannot express decimal sections such as 1689.5a, if any exist.
- hasWaiverOrConfession := false with sectionWaived in 5..11: there is no waiver to judge, so the result is not set by the text.
-/

/-!
## Points a checker marked as unclear or missing

- Only one waived section can be given. A single waiver covering several sections, some inside and some outside the range, cannot be expressed; for any part inside 5..11 it should be void.
- Section numbers with letter suffixes, or a waiver of 'all provisions' with no section number, cannot be encoded.
-/

namespace CaliforniaLaw.CIV.S1689_12

/-- Facts about a waiver (Civ. Code 1689.12). -/
structure Case where
  /-- The agreement contains a waiver, or a confession of judgment, of provisions of a section (P01). -/
  hasWaiverOrConfession : Bool := false
  /-- Number of the section waived, as the part after "1689." (for example 5 means Section 1689.5) (P01). -/
  sectionWaived : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the waiver or confession of judgment is valid and enforceable (P01): false (void) when it concerns Sections 1689.5 to 1689.11 inclusive. Waivers of other sections are not decided by this section; they count as true. -/
-- P01: "Any waiver or confession of judgment of the provisions of Sections 1689.5 to 1689.11, inclusive, shall be deemed contrary to public policy and shall be void and unenforceable."
def waiverEnforceable (c : Case) : Bool :=
  !(c.hasWaiverOrConfession && decide (5 ≤ c.sectionWaived) && decide (c.sectionWaived ≤ 11))

#guard waiverEnforceable { hasWaiverOrConfession := true, sectionWaived := 5 } == false
#guard waiverEnforceable { hasWaiverOrConfession := true, sectionWaived := 11 } == false
#guard waiverEnforceable { hasWaiverOrConfession := true, sectionWaived := 4 } == true
#guard waiverEnforceable { hasWaiverOrConfession := true, sectionWaived := 12 } == true
#guard waiverEnforceable { hasWaiverOrConfession := true, sectionWaived := 8 } == false
#guard waiverEnforceable { hasWaiverOrConfession := false, sectionWaived := 8 } == true
#guard waiverEnforceable {} == true
#guard waiverEnforceable { hasWaiverOrConfession := true, sectionWaived := 10 } == false
#guard waiverEnforceable { hasWaiverOrConfession := true, sectionWaived := 1 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- waiver of 1689.5 (low edge) (P01): 1689.5 is in range, void
#guard (waiverEnforceable {hasWaiverOrConfession := true, sectionWaived := 5} == false)

-- waiver of 1689.4 (one under) (P01): outside 1689.5-1689.11
#guard (waiverEnforceable {hasWaiverOrConfession := true, sectionWaived := 4} == true)

-- waiver of 1689.6 (P01): in range
#guard (waiverEnforceable {hasWaiverOrConfession := true, sectionWaived := 6} == false)

-- waiver of 1689.8 (P01): in range
#guard (waiverEnforceable {hasWaiverOrConfession := true, sectionWaived := 8} == false)

-- waiver of 1689.10 (P01): in range
#guard (waiverEnforceable {hasWaiverOrConfession := true, sectionWaived := 10} == false)

-- waiver of 1689.11 (high edge) (P01): inclusive upper bound
#guard (waiverEnforceable {hasWaiverOrConfession := true, sectionWaived := 11} == false)

-- waiver of 1689.12 (one over) (P01): outside range
#guard (waiverEnforceable {hasWaiverOrConfession := true, sectionWaived := 12} == true)

-- waiver of 1689.13 (P01): outside range
#guard (waiverEnforceable {hasWaiverOrConfession := true, sectionWaived := 13} == true)

-- waiver of 1689.1 (P01): outside range
#guard (waiverEnforceable {hasWaiverOrConfession := true, sectionWaived := 1} == true)

-- waiver of section 0 (P01): outside range
#guard (waiverEnforceable {hasWaiverOrConfession := true, sectionWaived := 0} == true)

-- waiver of 1689.50 (P01): outside range
#guard (waiverEnforceable {hasWaiverOrConfession := true, sectionWaived := 50} == true)

-- waiver of 1689.7 (P01): in range
#guard (waiverEnforceable {hasWaiverOrConfession := true, sectionWaived := 7} == false)

-- waiver of 1689.9 (P01): in range
#guard (waiverEnforceable {hasWaiverOrConfession := true, sectionWaived := 9} == false)

end CaliforniaLaw.CIV.S1689_12
