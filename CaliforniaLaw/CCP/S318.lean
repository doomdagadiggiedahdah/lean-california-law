/-!
# Code of Civil Procedure § 318

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** No action for the recovery of real property, or for the recovery of the possession thereof, can be maintained, unless it appear that the plaintiff, his ancestor, predecessor, or grantor, was seized or possessed of the property in question, within five years before the commencement of the action.
-/

/-!
## Choices made where the text is open

- "within five years before the commencement": the exact five-year anniversary date is treated as within (inclusive). Confirm.
- A seizure or possession dated after commencement is treated as not "before" commencement, so the action is barred. Confirm.
- The section says "unless it appear" (who must show it, and by what evidence) is not modelled; the header collapses it to a single latest-seizure date.
- Header: the plaintiff's own and the ancestor's/predecessor's/grantor's dates are merged into one latest date; fine only if the caller picks the latest of them.
- Possession exactly five years to the day before commencement (e.g. 2015-06-15 for a 2020-06-15 action): whether "within five years before" includes that day.
- Possession on or after the commencement date itself.
- Leap-day dates (Feb 29) and how five years is counted from them.
-/

/-!
## Points a checker marked as unclear or missing

- When the commencement date is Feb 29, the start of the window is taken as after Feb 28 five years earlier. The text does not resolve this.
- Only the latest seisin or possession date is an input. If the plaintiff possessed continuously through the window and past commencement (latest date after commencement), the model returns false, even though they were possessed within five years before commencement. The facts cannot say that possession also existed earlier.
-/

namespace CaliforniaLaw.CCP.S318

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2000
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about an action to recover real property (CCP 318). -/
structure Case where
  /-- The action is for recovery of real property or of its possession (P01). -/
  isRealPropertyRecoveryAction : Bool := true
  /-- Date the action was commenced (P01). -/
  commencementDate : Date := {}
  /-- The latest date on which the plaintiff, or the plaintiff's ancestor, predecessor, or grantor, was seized or possessed of the property; none if never (P01). -/
  lastSeizedOrPossessed : Option Date := none
  deriving DecidableEq, Repr

/-- Sortable key for a date (month 1-12, day 1-31). -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

-- "was seized or possessed of the property in question, within five years before the
-- commencement of the action."
-- Plainest reading: the seizure date lies from the same calendar date five years earlier up to
-- the commencement date, both ends inclusive.
def withinFiveYearsBefore (commence seized : Date) : Bool :=
  Nat.ble ((commence.year - 5) * 10000 + commence.month * 100 + commence.day) (dateKey seized) &&
  Nat.ble (dateKey seized) (dateKey commence)

/-- True when the action may be maintained under this section: the plaintiff or an ancestor, predecessor, or grantor was seized or possessed within five years before commencement. For actions that are not real property recovery, true (not barred by this section). It does NOT cover other defenses. -/
-- "No action for the recovery of real property, or for the recovery of the possession thereof, can
-- be maintained, unless it appear that the plaintiff, his ancestor, predecessor, or grantor, was
-- seized or possessed of the property in question, within five years before the commencement of
-- the action."
def maintainable (c : Case) : Bool :=
  if c.isRealPropertyRecoveryAction then
    match c.lastSeizedOrPossessed with
    | none => false
    | some d => withinFiveYearsBefore c.commencementDate d
  else true

def testBase : Case := { commencementDate := { year := 2024, month := 6, day := 1 } }

#guard maintainable { testBase with lastSeizedOrPossessed := some { year := 2019, month := 6, day := 1 } } == true
#guard maintainable { testBase with lastSeizedOrPossessed := some { year := 2019, month := 5, day := 31 } } == false
#guard maintainable { testBase with lastSeizedOrPossessed := some { year := 2019, month := 6, day := 2 } } == true
#guard maintainable { testBase with lastSeizedOrPossessed := none } == false
#guard maintainable { testBase with lastSeizedOrPossessed := some { year := 2024, month := 6, day := 1 } } == true
#guard maintainable { testBase with lastSeizedOrPossessed := some { year := 2024, month := 6, day := 2 } } == false
#guard maintainable { testBase with isRealPropertyRecoveryAction := false } == true
#guard maintainable { commencementDate := { year := 2024, month := 2, day := 29 }, lastSeizedOrPossessed := some { year := 2019, month := 2, day := 28 } } == false
#guard maintainable { commencementDate := { year := 2024, month := 2, day := 29 }, lastSeizedOrPossessed := some { year := 2019, month := 3, day := 1 } } == true
#guard maintainable { testBase with lastSeizedOrPossessed := some { year := 1990, month := 1, day := 1 } } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- possessed 5 years less a day (P01): within five years before commencement
#guard (maintainable {commencementDate := {year := 2020, month := 6, day := 15}, lastSeizedOrPossessed := some ({year := 2015, month := 6, day := 16} : Date)} == true)

-- possessed 5 years plus a day (P01): more than five years before commencement
#guard (maintainable {commencementDate := {year := 2020, month := 6, day := 15}, lastSeizedOrPossessed := some ({year := 2015, month := 6, day := 14} : Date)} == false)

-- possessed 2 years before (P01): well within five years
#guard (maintainable {commencementDate := {year := 2020, month := 6, day := 15}, lastSeizedOrPossessed := some ({year := 2018, month := 1, day := 1} : Date)} == true)

-- possessed 10 years before (P01): well outside five years
#guard (maintainable {commencementDate := {year := 2020, month := 6, day := 15}, lastSeizedOrPossessed := some ({year := 2010, month := 1, day := 1} : Date)} == false)

-- never possessed (P01): seizin or possession within five years must appear
#guard (maintainable {commencementDate := {year := 2020, month := 6, day := 15}, lastSeizedOrPossessed := (none : Option Date)} == false)

-- not a real property action (P01): section limits only actions to recover real property or its possession
#guard (maintainable {isRealPropertyRecoveryAction := false, commencementDate := {year := 2020, month := 6, day := 15}, lastSeizedOrPossessed := (none : Option Date)} == true)

-- month later in boundary year (P01): July 2015 is less than five years before June 15, 2020
#guard (maintainable {commencementDate := {year := 2020, month := 6, day := 15}, lastSeizedOrPossessed := some ({year := 2015, month := 7, day := 1} : Date)} == true)

-- month earlier in boundary year (P01): May 31, 2015 is more than five years before June 15, 2020
#guard (maintainable {commencementDate := {year := 2020, month := 6, day := 15}, lastSeizedOrPossessed := some ({year := 2015, month := 5, day := 31} : Date)} == false)

-- day before commencement (P01): one day before is within five years
#guard (maintainable {commencementDate := {year := 2020, month := 6, day := 15}, lastSeizedOrPossessed := some ({year := 2020, month := 6, day := 14} : Date)} == true)

-- year-end boundary inside (P01): five years less a day
#guard (maintainable {commencementDate := {year := 2020, month := 1, day := 1}, lastSeizedOrPossessed := some ({year := 2015, month := 1, day := 2} : Date)} == true)

-- year-end boundary outside (P01): five years and a day
#guard (maintainable {commencementDate := {year := 2020, month := 1, day := 1}, lastSeizedOrPossessed := some ({year := 2014, month := 12, day := 31} : Date)} == false)

-- previous year inside (P01): one day before commencement
#guard (maintainable {commencementDate := {year := 2020, month := 1, day := 1}, lastSeizedOrPossessed := some ({year := 2019, month := 12, day := 31} : Date)} == true)

end CaliforniaLaw.CCP.S318
