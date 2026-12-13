/-!
# Code of Civil Procedure § 317

Status: **passed**

## The law

Amended by Code Amendments 1873-74, Ch. 383.. In force from between 0001-01-01 and 1990-01-01 (exact day not in files).

**P01** Section Three Hundred and Seventeen.

**P02** When letters patent or grants of real property issued or made by the people of this State, are declared void by the determination of a competent Court, an action for the recovery of the property so conveyed may be brought, either by the people of the State, or by any subsequent patentee or grantee of the property, his heirs or assigns, within five years after such determination, but not after that period.
-/

/-!
## Choices made where the text is open

- Is the last day to file the fifth anniversary of the determination (inclusive)? I assumed yes.
- If the determination was on 29 February, what is the last day in a non-leap year? My rule compares (year+5, 2, 29) as a date, so 1 March of that year is late.
- "Determination" by a competent court: when does it happen if there is an appeal (trial judgment vs final)? The header gives one date; I used it.
- "his heirs or assigns" applies to a subsequent patentee or grantee; the header folds them into subsequentGrantee.
- Does the people's own earlier patent count as "subsequent" for any other plaintiff? I allow only the two listed kinds.
- Filing exactly on the fifth anniversary of the determination: the section does not say how "within five years" is counted.
- Filing on the same day as the determination, or before it: "within five years after such determination" does not settle these.
- Determination on February 29: the fifth anniversary date is not defined by the section.
-/

/-!
## Points a checker marked as unclear or missing

- the fifth anniversary of the determination is treated as inclusive; the text does not settle the last day.
- filing before the determination is treated as not allowed ('after such determination'); fair reading.
- for a determination on Feb 29, the deadline date Feb 29 of a non-leap year does not exist; dateLe still gives a sensible cut-off (Feb 28 allowed, Mar 1 not).
-/

namespace CaliforniaLaw.CCP.S317

/-- A calendar date (P02). -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Who brings the action (P02). -/
inductive Plaintiff where
  /-- The people of the State. -/
  | people
  /-- A subsequent patentee or grantee of the property, or their heirs or assigns. -/
  | subsequentGrantee
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about an action to recover property after letters patent or grants were declared void. -/
structure Case where
  /-- The letters patent or grant of real property was issued or made by the people of this State (P02). -/
  issuedByState : Bool := true
  /-- A competent court determined the patent or grant void (P02). -/
  declaredVoidByCompetentCourt : Bool := true
  /-- Date of that determination (P02). -/
  determinationDate : Date := {}
  /-- Date the action for recovery of the property is brought (P02). -/
  filingDate : Date := {}
  /-- Who brings the action (P02). -/
  plaintiff : Plaintiff := .people
  deriving DecidableEq, Repr

/-- a is on or before b. -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year)
    || (a.year == b.year
        && (decide (a.month < b.month) || (a.month == b.month && decide (a.day ≤ b.day))))

/-- The date five years after the determination (same month and day). -/
def deadline (d : Date) : Date := { d with year := d.year + 5 }

/-- Whether the action is timely and brought by an eligible plaintiff: within five years after the determination, not after.
Does NOT cover the merits of recovery. -/
-- "an action for the recovery of the property so conveyed may be brought, either by the people of
-- the State, or by any subsequent patentee or grantee of the property, his heirs or assigns,
-- within five years after such determination, but not after that period."
-- Reading: the last day is the fifth anniversary of the determination (inclusive); filing before
-- the determination is not "after such determination", so not allowed.
def actionAllowed (c : Case) : Bool :=
  c.issuedByState && c.declaredVoidByCompetentCourt
    && (c.plaintiff == Plaintiff.people || c.plaintiff == Plaintiff.subsequentGrantee)
    && dateLe c.determinationDate c.filingDate
    && dateLe c.filingDate (deadline c.determinationDate)

#guard actionAllowed { determinationDate := { year := 1900, month := 3, day := 1 }, filingDate := { year := 1905, month := 3, day := 1 } } = true
#guard actionAllowed { determinationDate := { year := 1900, month := 3, day := 1 }, filingDate := { year := 1905, month := 3, day := 2 } } = false
#guard actionAllowed { determinationDate := { year := 1900, month := 3, day := 1 }, filingDate := { year := 1905, month := 2, day := 28 } } = true
#guard actionAllowed { determinationDate := { year := 1900, month := 3, day := 1 }, filingDate := { year := 1906, month := 1, day := 1 } } = false
#guard actionAllowed { determinationDate := { year := 1900, month := 3, day := 1 }, filingDate := { year := 1900, month := 3, day := 1 } } = true
#guard actionAllowed { determinationDate := { year := 1900, month := 3, day := 1 }, filingDate := { year := 1900, month := 2, day := 28 } } = false
#guard actionAllowed { determinationDate := { year := 1900, month := 3, day := 1 }, filingDate := { year := 1902, month := 6, day := 1 }, plaintiff := Plaintiff.subsequentGrantee } = true
#guard actionAllowed { determinationDate := { year := 1900, month := 3, day := 1 }, filingDate := { year := 1902, month := 6, day := 1 }, plaintiff := Plaintiff.other } = false
#guard actionAllowed { determinationDate := { year := 1900, month := 3, day := 1 }, filingDate := { year := 1902, month := 6, day := 1 }, declaredVoidByCompetentCourt := false } = false
#guard actionAllowed { determinationDate := { year := 1900, month := 3, day := 1 }, filingDate := { year := 1902, month := 6, day := 1 }, issuedByState := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- people, about 3 years after (P02): within five years
#guard (actionAllowed {determinationDate := {year := 2000, month := 3, day := 15}, filingDate := {year := 2003, month := 6, day := 1}, plaintiff := Plaintiff.people} == true)

-- subsequent grantee, about 3 years after (P02): subsequent grantee may sue
#guard (actionAllowed {determinationDate := {year := 2000, month := 3, day := 15}, filingDate := {year := 2003, month := 6, day := 1}, plaintiff := Plaintiff.subsequentGrantee} == true)

-- other plaintiff (P02): only people or subsequent grantee
#guard (actionAllowed {determinationDate := {year := 2000, month := 3, day := 15}, filingDate := {year := 2003, month := 6, day := 1}, plaintiff := Plaintiff.other} == false)

-- one day before five years (P02): still within five years
#guard (actionAllowed {determinationDate := {year := 2000, month := 3, day := 15}, filingDate := {year := 2005, month := 3, day := 14}, plaintiff := Plaintiff.people} == true)

-- one day after five years (P02): after that period
#guard (actionAllowed {determinationDate := {year := 2000, month := 3, day := 15}, filingDate := {year := 2005, month := 3, day := 16}, plaintiff := Plaintiff.people} == false)

-- grantee one day after five years (P02): after that period
#guard (actionAllowed {determinationDate := {year := 2000, month := 3, day := 15}, filingDate := {year := 2005, month := 3, day := 16}, plaintiff := Plaintiff.subsequentGrantee} == false)

-- month after five years (P02): after five years
#guard (actionAllowed {determinationDate := {year := 2000, month := 3, day := 15}, filingDate := {year := 2005, month := 4, day := 15}, plaintiff := Plaintiff.people} == false)

-- month before five years (P02): within five years
#guard (actionAllowed {determinationDate := {year := 2000, month := 3, day := 15}, filingDate := {year := 2005, month := 2, day := 15}, plaintiff := Plaintiff.people} == true)

-- year-end before fifth anniversary (P02): within five years
#guard (actionAllowed {determinationDate := {year := 2000, month := 3, day := 15}, filingDate := {year := 2004, month := 12, day := 31}, plaintiff := Plaintiff.people} == true)

-- six years after (P02): after five years
#guard (actionAllowed {determinationDate := {year := 2000, month := 3, day := 15}, filingDate := {year := 2006, month := 1, day := 1}, plaintiff := Plaintiff.people} == false)

-- one day after determination (P02): within five years after
#guard (actionAllowed {determinationDate := {year := 2000, month := 3, day := 15}, filingDate := {year := 2000, month := 3, day := 16}, plaintiff := Plaintiff.people} == true)

-- not issued by State (P02): patent must be issued by the people of this State
#guard (actionAllowed {issuedByState := false, determinationDate := {year := 2000, month := 3, day := 15}, filingDate := {year := 2003, month := 6, day := 1}, plaintiff := Plaintiff.people} == false)

-- not declared void by court (P02): requires determination of a competent court
#guard (actionAllowed {declaredVoidByCompetentCourt := false, determinationDate := {year := 2000, month := 3, day := 15}, filingDate := {year := 2003, month := 6, day := 1}, plaintiff := Plaintiff.people} == false)

end CaliforniaLaw.CCP.S317
