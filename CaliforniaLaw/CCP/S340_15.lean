/-!
# Code of Civil Procedure § 340.15

Status: **passed**

## The law

Stats. 1998, Ch. 123, Sec. 1 (SB 1939, 1997-98 session). In force from 1999-01-01.

**P01** (a) In any civil action for recovery of damages suffered as a result of domestic violence, the time for commencement of the action shall be the later of the following:

**P02** (1) Within three years from the date of the last act of domestic violence by the defendant against the plaintiff.

**P03** (2) Within three years from the date the plaintiff discovers or reasonably should have discovered that an injury or illness resulted
from an act of domestic violence by the defendant against the plaintiff.

**P04** (b) As used in this section, “domestic violence” has the same meaning as defined in Section 6211 of the Family Code.
-/

/-!
## Choices made where the text is open

- Is the last day to file the same calendar day three years later (read here as yes, inclusive)?
- For a start date of Feb 29, the deadline is modelled as Feb 28 three years later (Feb 29 does not exist then). Should it be Mar 1?
- Weekend and holiday extensions and other tolling rules are not modelled.
- Whether the facts meet the Family Code 6211 definition of domestic violence is taken as given in the flag.
- Start date of February 29: the section does not say whether three years later is February 28 or March 1.
-/

/-!
## Points a checker marked as unclear or missing

- three years from Feb 29 is mapped to Feb 28. The section doesn't say whether it should be Feb 28 or Mar 1.
- discoveryDate is a single date standing for 'discovers or reasonably should have discovered'. The caller has to supply the earlier of actual and constructive discovery.
-/

namespace CaliforniaLaw.CCP.S340_15

/-- Calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2000
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a civil action for damages from domestic violence (P01-P04). -/
structure Case where
  /-- True if this is a civil action for damages suffered as a result of domestic violence as defined in Family Code 6211 (P01, P04). -/
  isDomesticViolenceDamagesAction : Bool := true
  /-- Date of the last act of domestic violence by the defendant against the plaintiff (P02). -/
  lastActDate : Date := {}
  /-- Date the plaintiff discovered or reasonably should have discovered that an injury or illness resulted from the defendant's domestic violence; none if not applicable (P03). -/
  discoveryDate : Option Date := none
  deriving DecidableEq, Repr

/-- Last date on which the action may be commenced: the later of three years after the last act and three years after discovery (if any).
`none` if this is not a domestic violence damages action. Does NOT cover other tolling rules. -/
-- "the time for commencement of the action shall be the later of the following: (1) Within three years from the date of the
-- last act of domestic violence ... (2) Within three years from the date the plaintiff discovers or reasonably should have
-- discovered that an injury or illness resulted from an act of domestic violence"
-- Reading: the deadline is the same calendar day three years on (inclusive). A Feb 29 start gives Feb 28.
def commencementDeadline (c : Case) : Option Date :=
  if c.isDomesticViolenceDamagesAction then
    let plus3 : Date → Date := fun x =>
      if x.month == 2 && x.day == 29 then { x with year := x.year + 3, day := 28 }
      else { x with year := x.year + 3 }
    let le : Date → Date → Bool := fun a b =>
      a.year < b.year || (a.year == b.year && (a.month < b.month || (a.month == b.month && a.day ≤ b.day)))
    let first := plus3 c.lastActDate
    match c.discoveryDate with
    | none => some first
    | some dd =>
      let second := plus3 dd
      if le first second then some second else some first
  else none

def d (y m dd : Nat) : Date := { year := y, month := m, day := dd }

#guard commencementDeadline { lastActDate := d 2020 5 10 } == some (d 2023 5 10)
#guard commencementDeadline { lastActDate := d 2020 5 10, discoveryDate := some (d 2021 1 1) } == some (d 2024 1 1)
#guard commencementDeadline { lastActDate := d 2020 5 10, discoveryDate := some (d 2019 1 1) } == some (d 2023 5 10)
#guard commencementDeadline { lastActDate := d 2020 5 10, discoveryDate := some (d 2020 5 10) } == some (d 2023 5 10)
#guard commencementDeadline { lastActDate := d 2020 5 10, discoveryDate := some (d 2020 5 11) } == some (d 2023 5 11)
#guard commencementDeadline { lastActDate := d 2020 5 10, discoveryDate := some (d 2020 5 9) } == some (d 2023 5 10)
#guard commencementDeadline { isDomesticViolenceDamagesAction := false } == none
#guard commencementDeadline { lastActDate := d 2020 2 29 } == some (d 2023 2 28)
#guard commencementDeadline { lastActDate := d 2020 12 31 } == some (d 2023 12 31)

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- last act only (P01 P02): three years from last act
#guard (commencementDeadline { lastActDate := ⟨2010, 5, 15⟩ } == (some ⟨2013, 5, 15⟩ : Option Date))

-- default dates (P02): 2000-01-01 plus three years
#guard (commencementDeadline {} == (some ⟨2003, 1, 1⟩ : Option Date))

-- later discovery (P01 P03): later of the two
#guard (commencementDeadline { lastActDate := ⟨2010, 5, 15⟩, discoveryDate := some ⟨2012, 3, 1⟩ } == (some ⟨2015, 3, 1⟩ : Option Date))

-- discovery before last act (P01 P02 P03): last act gives later date
#guard (commencementDeadline { lastActDate := ⟨2010, 5, 15⟩, discoveryDate := some ⟨2009, 1, 1⟩ } == (some ⟨2013, 5, 15⟩ : Option Date))

-- discovery later month same year (P01 P03): June after May
#guard (commencementDeadline { lastActDate := ⟨2010, 5, 15⟩, discoveryDate := some ⟨2010, 6, 1⟩ } == (some ⟨2013, 6, 1⟩ : Option Date))

-- discovery later day same month (P01 P03): day 20 after 15
#guard (commencementDeadline { lastActDate := ⟨2010, 5, 15⟩, discoveryDate := some ⟨2010, 5, 20⟩ } == (some ⟨2013, 5, 20⟩ : Option Date))

-- discovery earlier day same month (P01 P02): last act later
#guard (commencementDeadline { lastActDate := ⟨2010, 5, 15⟩, discoveryDate := some ⟨2010, 5, 10⟩ } == (some ⟨2013, 5, 15⟩ : Option Date))

-- discovery same day (P01 P02 P03): same result
#guard (commencementDeadline { lastActDate := ⟨2010, 5, 15⟩, discoveryDate := some ⟨2010, 5, 15⟩ } == (some ⟨2013, 5, 15⟩ : Option Date))

-- discovery next year earlier month (P01 P03): year decides
#guard (commencementDeadline { lastActDate := ⟨2010, 11, 30⟩, discoveryDate := some ⟨2011, 2, 1⟩ } == (some ⟨2014, 2, 1⟩ : Option Date))

-- year end (P02): three years
#guard (commencementDeadline { lastActDate := ⟨2019, 12, 31⟩ } == (some ⟨2022, 12, 31⟩ : Option Date))

-- not domestic violence action (P01 P04): section does not apply
#guard (commencementDeadline { isDomesticViolenceDamagesAction := false, lastActDate := ⟨2010, 5, 15⟩ } == (none : Option Date))

-- not DV with discovery (P01): section does not apply
#guard (commencementDeadline { isDomesticViolenceDamagesAction := false, lastActDate := ⟨2010, 5, 15⟩, discoveryDate := some ⟨2012, 1, 1⟩ } == (none : Option Date))

-- late discovery many years later (P01 P03): discovery rule
#guard (commencementDeadline { lastActDate := ⟨2001, 7, 4⟩, discoveryDate := some ⟨2020, 8, 9⟩ } == (some ⟨2023, 8, 9⟩ : Option Date))

end CaliforniaLaw.CCP.S340_15
