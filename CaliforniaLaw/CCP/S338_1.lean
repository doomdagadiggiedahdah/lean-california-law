/-!
# Code of Civil Procedure § 338.1

Status: **passed**

## The law

Stats. 2023, Ch. 337, Sec. 1 (AB 631, 2023-24 session). In force from 2024-01-01.

**P01** An action for civil penalties or punitive damages authorized under Chapter 6.5 (commencing with Section 25100), Chapter 6.67 (commencing with Section 25270), Chapter 6.7 (commencing with Section 25280), or Chapter 6.95 (commencing with Section 25500) of Division 20 of, or Part 2 (commencing with Section 78000) of Division 45 of, the Health and Safety Code, or Chapter 1 (commencing with Section 3000) of Division 3 of the Public Resources Code, shall be commenced within five years after the discovery by the agency bringing the action of the facts constituting the grounds for commencing the action.
-/

/-!
## Choices made where the text is open

- Feb 29 discovery: I kept Feb 29 as the deadline date, so a filing on Mar 1 five years later counts as late. Should the deadline instead be Feb 28 or Mar 1?
- I read "within five years after" as allowing filing on the fifth anniversary itself. Is that right?
- When the agency "discovered" the facts is taken as a given input; a court may have to decide it.
- Discovery on Feb 29 and commencement on Mar 1 five years later (no Feb 29 that year): whether that is within five years.
- Commencement dated before the discovery date.
-/

/-!
## Points a checker marked as unclear or missing

- For a discovery on Feb 29, the code sets a deadline of Feb 29 five years later, a date that does not exist. In effect Feb 28 is timely and Mar 1 is late. The words do not settle this case.
-/

namespace CaliforniaLaw.CCP.S338_1

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- An action by an agency. -/
structure Case where
  /-- The action seeks civil penalties or punitive damages authorized under Health and Safety Code Division 20 Chapter 6.5, 6.67, 6.7 or 6.95, Health and Safety Code Division 45 Part 2, or Public Resources Code Division 3 Chapter 1 (P01). -/
  coveredAction : Bool := true
  /-- The action is brought by an agency (P01). -/
  broughtByAgency : Bool := true
  /-- The date the agency discovered the facts constituting the grounds for the action (P01). -/
  discoveryDate : Date := {}
  /-- The date the action is (or would be) commenced (P01). -/
  commencementDate : Date := {}
  deriving DecidableEq, Repr

/-- The last date to commence the action: the same month and day five years after discovery (a Feb 29 discovery gives Feb 29, which may not exist). None if this section does not apply (not a covered action or not brought by an agency). Does NOT cover other limitation periods. -/
-- "An action for civil penalties or punitive damages authorized under ... shall be
-- commenced within five years after the discovery by the agency bringing the action
-- of the facts constituting the grounds for commencing the action."
def deadline (c : Case) : Option Date :=
  if c.coveredAction && c.broughtByAgency then
    some { year := c.discoveryDate.year + 5, month := c.discoveryDate.month, day := c.discoveryDate.day }
  else none

/-- Helper: a is on or before b. -/
def dateLe (a b : Date) : Bool :=
  Nat.blt a.year b.year ||
    (a.year == b.year &&
      (Nat.blt a.month b.month || (a.month == b.month && Nat.ble a.day b.day)))

/-- True if this section applies and the action is commenced on or before the deadline. False if late or if the section does not apply. -/
-- Reading: "within five years after" discovery allows commencement on the fifth anniversary.
def timelyCommenced (c : Case) : Bool :=
  match deadline c with
  | none => false
  | some d => dateLe c.commencementDate d

#guard deadline { discoveryDate := { year := 2020, month := 3, day := 1 } } == some ({ year := 2025, month := 3, day := 1 } : Date)
#guard timelyCommenced { discoveryDate := { year := 2020, month := 3, day := 1 }, commencementDate := { year := 2025, month := 3, day := 1 } }
#guard !timelyCommenced { discoveryDate := { year := 2020, month := 3, day := 1 }, commencementDate := { year := 2025, month := 3, day := 2 } }
#guard timelyCommenced { discoveryDate := { year := 2020, month := 3, day := 1 }, commencementDate := { year := 2025, month := 2, day := 28 } }
#guard timelyCommenced { discoveryDate := { year := 2020, month := 3, day := 1 }, commencementDate := { year := 2024, month := 12, day := 31 } }
#guard !timelyCommenced { discoveryDate := { year := 2020, month := 3, day := 1 }, commencementDate := { year := 2026, month := 1, day := 1 } }
#guard deadline { coveredAction := false } == none
#guard deadline { broughtByAgency := false } == none
#guard !timelyCommenced { broughtByAgency := false }
#guard deadline { discoveryDate := { year := 2020, month := 2, day := 29 } } == some ({ year := 2025, month := 2, day := 29 } : Date)
#guard !timelyCommenced { discoveryDate := { year := 2020, month := 2, day := 29 }, commencementDate := { year := 2025, month := 3, day := 1 } }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- deadline five years (P01): five years after discovery
#guard (deadline {discoveryDate := ⟨2020, 3, 15⟩} == some (⟨2025, 3, 15⟩ : Date))

-- deadline Feb 29 (P01): same month and day per header
#guard (deadline {discoveryDate := ⟨2024, 2, 29⟩} == some (⟨2029, 2, 29⟩ : Date))

-- not covered, no deadline (P01): section only covers listed penalty actions
#guard (deadline {coveredAction := false, discoveryDate := ⟨2020, 3, 15⟩} == (none : Option Date))

-- not by agency, no deadline (P01): action must be brought by the agency
#guard (deadline {broughtByAgency := false, discoveryDate := ⟨2020, 3, 15⟩} == (none : Option Date))

-- commenced on deadline (P01): within five years
#guard (timelyCommenced {discoveryDate := ⟨2020, 3, 15⟩, commencementDate := ⟨2025, 3, 15⟩} == true)

-- one day late (P01): past five years
#guard (timelyCommenced {discoveryDate := ⟨2020, 3, 15⟩, commencementDate := ⟨2025, 3, 16⟩} == false)

-- one day early (P01): within five years
#guard (timelyCommenced {discoveryDate := ⟨2020, 3, 15⟩, commencementDate := ⟨2025, 3, 14⟩} == true)

-- next month, earlier day (P01): April is after March 15
#guard (timelyCommenced {discoveryDate := ⟨2020, 3, 15⟩, commencementDate := ⟨2025, 4, 1⟩} == false)

-- earlier month, later day (P01): February 2025 before deadline
#guard (timelyCommenced {discoveryDate := ⟨2020, 3, 15⟩, commencementDate := ⟨2025, 2, 28⟩} == true)

-- year end before deadline year (P01): well within
#guard (timelyCommenced {discoveryDate := ⟨2020, 3, 15⟩, commencementDate := ⟨2024, 12, 31⟩} == true)

-- next year early (P01): past five years
#guard (timelyCommenced {discoveryDate := ⟨2020, 3, 15⟩, commencementDate := ⟨2026, 1, 1⟩} == false)

-- Feb 29 discovery, Feb 28 filing (P01): before five years elapse
#guard (timelyCommenced {discoveryDate := ⟨2024, 2, 29⟩, commencementDate := ⟨2029, 2, 28⟩} == true)

-- Dec 31 discovery, Jan 1 six years (P01): deadline 2024-12-31
#guard (timelyCommenced {discoveryDate := ⟨2019, 12, 31⟩, commencementDate := ⟨2025, 1, 1⟩} == false)

-- Dec 31 discovery, deadline day (P01): on the deadline
#guard (timelyCommenced {discoveryDate := ⟨2019, 12, 31⟩, commencementDate := ⟨2024, 12, 31⟩} == true)

-- not covered timely date (P01): false when section does not apply
#guard (timelyCommenced {coveredAction := false, discoveryDate := ⟨2020, 3, 15⟩, commencementDate := ⟨2021, 1, 1⟩} == false)

-- not agency timely date (P01): false when section does not apply
#guard (timelyCommenced {broughtByAgency := false, discoveryDate := ⟨2020, 3, 15⟩, commencementDate := ⟨2021, 1, 1⟩} == false)

end CaliforniaLaw.CCP.S338_1
