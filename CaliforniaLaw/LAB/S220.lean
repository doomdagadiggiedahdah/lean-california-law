/-!
# Labor Code § 220

Status: **passed**

## The law

Stats. 2020, Ch. 370, Sec. 222 (SB 1371, 2019-20 session). In force from 2021-01-01.

**P01** (a) Sections 201.3, 201.5, 201.6, 201.7, 201.8, 203.1, 203.5, 204, 204a, 204b, 204c, 204.1, 205, and 205.5 do not apply to the payment of wages of employees directly employed by the State of California.

**P02** Except as provided in subdivision (b), all other employment is subject to these provisions.

**P03** (b) Sections 200 to 211, inclusive, and Sections 215 to 219, inclusive, do not apply to the payment of wages of employees directly employed by any county, incorporated city, or town or other municipal corporation.

**P04** All other employments are subject to these provisions.
-/

/-!
## Choices made where the text is open

- Do the ranges "200 to 211" and "215 to 219" include sections with decimal or letter suffixes numbered between the ends (e.g. 201.3, 204a)? I read yes. A suffixed number just past an end (211.5, 219a) is treated as outside.
- P02 says "all other employment is subject to these provisions". I read it as: every employer kind other than state/local applies every section, and state/local employees are subject to every section not excluded.
- Section numbers are matched as plain text (e.g. "204a" vs "204A"); capital letters and spaces are not normalised.
- Whether decimal sections just past a range end (e.g. "211.5", "219.5") fall within "Sections 200 to 211, inclusive" or "215 to 219, inclusive" for local government employees.
- Whether letter-suffixed sections (e.g. "204a") are counted as within "200 to 211, inclusive" for local government employees.
- What happens with a section number string that is empty or not a section number.
-/

/-!
## Points a checker marked as unclear or missing

- The code treats sections numbered after the upper bound, such as '211.5' or '219.5', as outside 'Sections 200 to 211, inclusive'. Inserted sections like 200.5 or 204a are treated as inside. Both choices are fair readings.
- Section numbers are matched as exact strings for the State list. A differently formatted number (spaces, 'Sec.') would not match and would be treated as applying.
-/

namespace CaliforniaLaw.LAB.S220

/-- Kind of employer (LAB 220). -/
inductive EmployerKind where
  /-- P01: the State of California directly employs the employee. -/
  | state
  /-- P03: a county, incorporated city, town or other municipal corporation directly employs the employee. -/
  | localGovernment
  /-- P02, P04: any other employment. -/
  | other
  deriving DecidableEq, Repr

/-- One wage-provision question (LAB 220). -/
structure Case where
  /-- Who directly employs the employee. -/
  employer : EmployerKind := EmployerKind.other
  /-- The Labor Code section asked about, written without "Section", e.g. "201.3", "204a", "210". -/
  sectionNumber : String := ""
  deriving DecidableEq, Repr

/-- Sections excluded for State employees. -/
-- (a) "Sections 201.3, 201.5, 201.6, 201.7, 201.8, 203.1, 203.5, 204, 204a, 204b, 204c, 204.1,
-- 205, and 205.5 do not apply to the payment of wages of employees directly employed by the
-- State of California."
def stateExcludedSections : List String :=
  ["201.3", "201.5", "201.6", "201.7", "201.8", "203.1", "203.5", "204", "204a", "204b",
   "204c", "204.1", "205", "205.5"]

/-- Leading digits of a section number, as a number. -/
def sectionInt (s : String) : Nat :=
  (s.toList.takeWhile Char.isDigit).foldl (fun a ch => a * 10 + (ch.toNat - 48)) 0

/-- True when there is something after the leading digits (e.g. ".5" or "a"). -/
def sectionHasSuffix (s : String) : Bool :=
  !((s.toList.dropWhile Char.isDigit).isEmpty)

/-- Section lies in the inclusive range lo to hi. A suffixed number such as "211.5" or "219a"
    is past its integer and so beyond the end of the range; "200.5" or "204a" is inside. -/
def inSectionRange (s : String) (lo hi : Nat) : Bool :=
  let n := sectionInt s
  !((s.toList.takeWhile Char.isDigit).isEmpty) && decide (lo ≤ n)
    && (decide (n < hi) || (n == hi && !(sectionHasSuffix s)))

/-- True when the named Labor Code section applies to payment of wages of this employee under
    this section's exclusions (P01-P04). Only decides the exclusions listed here; does NOT
    cover whether the named section itself is otherwise satisfied. -/
-- (b) "Sections 200 to 211, inclusive, and Sections 215 to 219, inclusive, do not apply to the
-- payment of wages of employees directly employed by any county, incorporated city, or town or
-- other municipal corporation." P02/P04: "All other employment(s) [are] subject to these provisions."
-- Reading: a range includes decimal/lettered sections numbered between its ends.
def sectionApplies (c : Case) : Bool :=
  match c.employer with
  | EmployerKind.state => !(stateExcludedSections.contains c.sectionNumber)
  | EmployerKind.localGovernment =>
      !(inSectionRange c.sectionNumber 200 211 || inSectionRange c.sectionNumber 215 219)
  | EmployerKind.other => true

#guard sectionApplies { employer := .state, sectionNumber := "201.3" } = false
#guard sectionApplies { employer := .state, sectionNumber := "204a" } = false
#guard sectionApplies { employer := .state, sectionNumber := "205.5" } = false
#guard sectionApplies { employer := .state, sectionNumber := "206" } = true
#guard sectionApplies { employer := .state, sectionNumber := "201" } = true
#guard sectionApplies { employer := .other, sectionNumber := "201.3" } = true
#guard sectionApplies { employer := .localGovernment, sectionNumber := "200" } = false
#guard sectionApplies { employer := .localGovernment, sectionNumber := "199" } = true
#guard sectionApplies { employer := .localGovernment, sectionNumber := "211" } = false
#guard sectionApplies { employer := .localGovernment, sectionNumber := "212" } = true
#guard sectionApplies { employer := .localGovernment, sectionNumber := "214" } = true
#guard sectionApplies { employer := .localGovernment, sectionNumber := "215" } = false
#guard sectionApplies { employer := .localGovernment, sectionNumber := "219" } = false
#guard sectionApplies { employer := .localGovernment, sectionNumber := "220" } = true
#guard sectionApplies { employer := .localGovernment, sectionNumber := "204a" } = false
#guard sectionApplies { employer := .localGovernment, sectionNumber := "201.3" } = false
#guard sectionApplies { employer := .localGovernment, sectionNumber := "211.5" } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- state, 201.3 (P01): listed in (a)
#guard (sectionApplies {employer := EmployerKind.state, sectionNumber := "201.3"} == false)

-- state, 204a (P01): listed in (a)
#guard (sectionApplies {employer := EmployerKind.state, sectionNumber := "204a"} == false)

-- state, 204.1 (P01): listed in (a)
#guard (sectionApplies {employer := EmployerKind.state, sectionNumber := "204.1"} == false)

-- state, 205.5 (P01): listed in (a)
#guard (sectionApplies {employer := EmployerKind.state, sectionNumber := "205.5"} == false)

-- state, 203.5 (P01): listed in (a)
#guard (sectionApplies {employer := EmployerKind.state, sectionNumber := "203.5"} == false)

-- state, 204c (P01): listed in (a)
#guard (sectionApplies {employer := EmployerKind.state, sectionNumber := "204c"} == false)

-- state, 203 (P01): not listed in (a); (b) does not cover the state
#guard (sectionApplies {employer := EmployerKind.state, sectionNumber := "203"} == true)

-- state, 210 (P01 P03): not listed in (a); (b) is only for local government
#guard (sectionApplies {employer := EmployerKind.state, sectionNumber := "210"} == true)

-- state, 201 (P01): 201 is not in the (a) list
#guard (sectionApplies {employer := EmployerKind.state, sectionNumber := "201"} == true)

-- local, 200 (P03): lower end of 200 to 211 inclusive
#guard (sectionApplies {employer := EmployerKind.localGovernment, sectionNumber := "200"} == false)

-- local, 211 (P03): upper end inclusive
#guard (sectionApplies {employer := EmployerKind.localGovernment, sectionNumber := "211"} == false)

-- local, 212 (P03 P04): outside both ranges
#guard (sectionApplies {employer := EmployerKind.localGovernment, sectionNumber := "212"} == true)

-- local, 214 (P03 P04): just below 215
#guard (sectionApplies {employer := EmployerKind.localGovernment, sectionNumber := "214"} == true)

-- local, 215 (P03): lower end of 215 to 219 inclusive
#guard (sectionApplies {employer := EmployerKind.localGovernment, sectionNumber := "215"} == false)

-- local, 219 (P03): upper end inclusive
#guard (sectionApplies {employer := EmployerKind.localGovernment, sectionNumber := "219"} == false)

-- local, 220 (P03 P04): above range
#guard (sectionApplies {employer := EmployerKind.localGovernment, sectionNumber := "220"} == true)

-- local, 199 (P03 P04): below range
#guard (sectionApplies {employer := EmployerKind.localGovernment, sectionNumber := "199"} == true)

-- local, 210 (P03): within 200 to 211
#guard (sectionApplies {employer := EmployerKind.localGovernment, sectionNumber := "210"} == false)

-- local, 201.3 (P03): 201.3 lies between 200 and 211
#guard (sectionApplies {employer := EmployerKind.localGovernment, sectionNumber := "201.3"} == false)

-- other, 201.3 (P02 P04): all other employment is subject
#guard (sectionApplies {employer := EmployerKind.other, sectionNumber := "201.3"} == true)

-- other, 210 (P02 P04): all other employment is subject
#guard (sectionApplies {employer := EmployerKind.other, sectionNumber := "210"} == true)

-- other, 216 (P04): all other employment is subject
#guard (sectionApplies {employer := EmployerKind.other, sectionNumber := "216"} == true)

end CaliforniaLaw.LAB.S220
