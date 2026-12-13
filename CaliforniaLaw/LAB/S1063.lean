/-!
# Labor Code § 1063

Status: **passed**

## The law

Stats. 2001, Ch. 795, Sec. 1 (SB 20, 2001-02 session). In force from 2002-01-01.

**P01** (a) This chapter only applies to contracts entered into on or after January 1, 2002.

**P02** (b) Except for the obligations specified in subdivisions (a) and (b) of Section 1061, nothing in this chapter changes or increases the relationship or duties of a property owner or an awarding authority, or their agents, with respect to contractors, subcontractors, or their employees.

**P03** (c) Nothing in this chapter limits the right of a property owner or an awarding authority to terminate a service contract or to replace a contractor with another contractor or with the property owner’s or awarding authority’s own employees.
-/

/-!
## Points a checker marked as unclear or missing

- P02 is not modelled: apart from Section 1061(a)/(b), the chapter does not change or increase owner or awarding-authority duties. P03 is not modelled either: the right to terminate or replace a contractor stays intact. Neither changes whether the chapter applies, but questions about duties or termination cannot be answered.
- Date does not reject invalid dates such as month 13 or day 40. This does not flip any result near the 2002-01-01 boundary.
-/

namespace CaliforniaLaw.LAB.S1063

/-- A calendar date. -/
structure Date where
  year : Nat := 2002
  month : Nat := 1
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one contract. -/
structure Case where
  /-- Date the contract was entered into (P01). -/
  contractDate : Date := {}
  deriving DecidableEq, Repr

/-- Helper: sortable number for a date. -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- True if the chapter applies to the contract: it was entered into on or after January 1, 2002 (P01). Does not cover the content of the chapter's duties or the limits in P02 and P03. -/
/- "This chapter only applies to contracts entered into on or after January 1, 2002." -/
def chapterApplies (c : Case) : Bool :=
  decide (dateKey c.contractDate ≥ dateKey { year := 2002, month := 1, day := 1 })

#guard chapterApplies { contractDate := { year := 2002, month := 1, day := 1 } } == true
#guard chapterApplies { contractDate := { year := 2001, month := 12, day := 31 } } == false
#guard chapterApplies { contractDate := { year := 2002, month := 1, day := 2 } } == true
#guard chapterApplies {} == true
#guard chapterApplies { contractDate := { year := 1999, month := 6, day := 1 } } == false
#guard chapterApplies { contractDate := { year := 2025, month := 3, day := 5 } } == true
#guard chapterApplies { contractDate := { year := 2001, month := 1, day := 1 } } == false
#guard chapterApplies { contractDate := { year := 2003, month := 1, day := 1 } } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 2002-01-01 (P01): on January 1, 2002
#guard (chapterApplies {contractDate := ⟨2002, 1, 1⟩} == true)

-- 2001-12-31 (P01): day before
#guard (chapterApplies {contractDate := ⟨2001, 12, 31⟩} == false)

-- 2002-01-02 (P01): day after
#guard (chapterApplies {contractDate := ⟨2002, 1, 2⟩} == true)

-- 2001-01-01 (P01): before
#guard (chapterApplies {contractDate := ⟨2001, 1, 1⟩} == false)

-- 2001-12-01 (P01): before
#guard (chapterApplies {contractDate := ⟨2001, 12, 1⟩} == false)

-- 2010-06-15 (P01): after
#guard (chapterApplies {contractDate := ⟨2010, 6, 15⟩} == true)

-- 2002-02-01 (P01): after
#guard (chapterApplies {contractDate := ⟨2002, 2, 1⟩} == true)

-- 2003-01-01 (P01): after
#guard (chapterApplies {contractDate := ⟨2003, 1, 1⟩} == true)

-- 2001-06-30 (P01): before
#guard (chapterApplies {contractDate := ⟨2001, 6, 30⟩} == false)

-- 2002-12-31 (P01): after
#guard (chapterApplies {contractDate := ⟨2002, 12, 31⟩} == true)

-- 2000-01-01 (P01): before
#guard (chapterApplies {contractDate := ⟨2000, 1, 1⟩} == false)

-- 1999-12-31 (P01): before
#guard (chapterApplies {contractDate := ⟨1999, 12, 31⟩} == false)

end CaliforniaLaw.LAB.S1063
