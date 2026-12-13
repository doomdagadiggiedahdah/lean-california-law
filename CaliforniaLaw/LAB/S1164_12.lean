/-!
# Labor Code § 1164.12

Status: **passed**

## The law

Stats. 2003, Ch. 870, Sec. 3 (SB 75, 2003-04 session). In force from 2004-01-01.

**P01** To ensure an orderly implementation of the mediation process ordered by this chapter, a party may not file a total of more than 75 declarations with the board prior to January 1, 2008.

**P02** In calculating the number of declarations so filed, the identity of the other party with respect to whom the declaration is filed, shall be irrelevant.
-/

/-!
## Choices made where the text is open

- P01: "prior to January 1, 2008" is applied to the filing date; it could instead mean the declarations counted are only those filed before 2008. Header treats it as the filing date.
- P01: "a total of more than 75" read as a cap of 75 (the 75th filing is allowed, the 76th is not).
- Header does not say whether declarations filed before the law took effect (2004-01-01) count; the caller supplies the total.
-/

/-!
## Points a checker marked as unclear or missing

- the Case does not say whether declarationsAlreadyFiled counts only filings made before 2008. When filingDate is before 2008 this cannot matter, because no later filings can exist yet.
-/

namespace CaliforniaLaw.LAB.S1164_12

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2004
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one party's declarations filed with the board (LAB 1164.12). -/
structure Case where
  /-- Number of declarations this party has already filed with the board in total, counting all, regardless of the identity of the other party (P01, P02). -/
  declarationsAlreadyFiled : Nat := 0
  /-- The date on which the party wants to file another declaration (P01). -/
  filingDate : Date := {}
  deriving DecidableEq, Repr

/-- How many more declarations the party may file under this section's limit of 75 total before January 1, 2008. `none` means this limit does not apply (filing date on or after 2008-01-01). Does NOT cover any other limit. -/
-- P01: "a party may not file a total of more than 75 declarations with the board prior to January 1, 2008."
-- P02: "the identity of the other party ... shall be irrelevant."
-- Plain reading: a filing dated before 2008-01-01 is limited; the year being below 2008 is enough.
def remainingDeclarations (c : Case) : Option Nat :=
  if c.filingDate.year < 2008 then some (75 - c.declarationsAlreadyFiled) else none

#guard remainingDeclarations {} == some 75
#guard remainingDeclarations { declarationsAlreadyFiled := 74 } == some 1
#guard remainingDeclarations { declarationsAlreadyFiled := 75 } == some 0
#guard remainingDeclarations { declarationsAlreadyFiled := 76 } == some 0
#guard remainingDeclarations { declarationsAlreadyFiled := 10, filingDate := { year := 2007, month := 12, day := 31 } } == some 65
#guard remainingDeclarations { declarationsAlreadyFiled := 10, filingDate := { year := 2008, month := 1, day := 1 } } == none
#guard remainingDeclarations { declarationsAlreadyFiled := 100, filingDate := { year := 2009, month := 6, day := 1 } } == none
#guard remainingDeclarations { declarationsAlreadyFiled := 0, filingDate := { year := 2008, month := 1, day := 1 } } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- none filed, 2007-12-31 (P01): before 2008, 75 left
#guard (remainingDeclarations {declarationsAlreadyFiled := 0, filingDate := {year := 2007, month := 12, day := 31}} == (some 75 : Option Nat))

-- 74 filed (P01): 75 - 74
#guard (remainingDeclarations {declarationsAlreadyFiled := 74, filingDate := {year := 2007, month := 12, day := 31}} == (some 1 : Option Nat))

-- 75 filed (P01): limit reached
#guard (remainingDeclarations {declarationsAlreadyFiled := 75, filingDate := {year := 2007, month := 6, day := 1}} == (some 0 : Option Nat))

-- 76 filed (P01): no more allowed
#guard (remainingDeclarations {declarationsAlreadyFiled := 76, filingDate := {year := 2006, month := 6, day := 1}} == (some 0 : Option Nat))

-- 10 filed in 2005 (P01 P02): 75 - 10
#guard (remainingDeclarations {declarationsAlreadyFiled := 10, filingDate := {year := 2005, month := 3, day := 15}} == (some 65 : Option Nat))

-- default date 2004-01-01 (P01): before 2008
#guard (remainingDeclarations {} == (some 75 : Option Nat))

-- on 2008-01-01 (P01): not prior to January 1, 2008
#guard (remainingDeclarations {declarationsAlreadyFiled := 10, filingDate := {year := 2008, month := 1, day := 1}} == (none : Option Nat))

-- on 2008-01-02 (P01): after cutoff
#guard (remainingDeclarations {declarationsAlreadyFiled := 80, filingDate := {year := 2008, month := 1, day := 2}} == (none : Option Nat))

-- in 2009 (P01): after cutoff
#guard (remainingDeclarations {declarationsAlreadyFiled := 0, filingDate := {year := 2009, month := 7, day := 4}} == (none : Option Nat))

-- 2007-12-01 (P01): 75 - 50
#guard (remainingDeclarations {declarationsAlreadyFiled := 50, filingDate := {year := 2007, month := 12, day := 1}} == (some 25 : Option Nat))

-- 2007-01-31 (P01): 75 - 1
#guard (remainingDeclarations {declarationsAlreadyFiled := 1, filingDate := {year := 2007, month := 1, day := 31}} == (some 74 : Option Nat))

-- 2008-12-31 (P01): after cutoff
#guard (remainingDeclarations {declarationsAlreadyFiled := 1, filingDate := {year := 2008, month := 12, day := 31}} == (none : Option Nat))

end CaliforniaLaw.LAB.S1164_12
