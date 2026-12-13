/-!
# Vehicle Code § 22366

Status: **passed**

## The law

Stats. 1995, Ch. 766, Sec. 34 (SB 726, 1995-96 session). In force from 1996-01-01.

**P01** (a) Whenever the Director of Transportation determines the date upon which the state may establish a maximum speed limit of 65 miles per hour on highways without subjecting the state to a reduction in the amount of federal aid for highways, the director shall notify the Secretary of State of that determination.

**P02** (b) The notice required under subdivision (a) shall state that it is being made pursuant to this section.

**P03** (c) The notice shall specify a date which is either the date determined pursuant to subdivision (a), or a later date designated by the director.
-/

/-!
## Choices made where the text is open

- "Later date designated by the director" is read as any date on or after the determined date; the section does not say whether the designation must be a separate act.
- The section sets no deadline for giving the notice; none is modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P03 allows a later date only if it was 'designated by the director'. No fact records who chose the later date, so any later date is accepted.
- No fact records whether the director actually made a determination (the trigger in P01). The model assumes one was made. Date fields are not checked for validity (e.g. month 13).
-/

namespace CaliforniaLaw.VEH.S22366

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 1996. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a notice from the Director of Transportation to the Secretary of State (VEH 22366). -/
structure Case where
  /-- P01: the date the Director determined on which the state may set a 65 mph maximum without a reduction in federal highway aid. -/
  determinedDate : Date := {}
  /-- P03: the date the notice specifies. -/
  specifiedDate : Date := {}
  /-- P01: the Director has notified the Secretary of State of the determination. -/
  secretaryOfStateNotified : Bool := false
  /-- P02: the notice states that it is made pursuant to this section. -/
  noticeStatesPursuantToSection : Bool := false
  deriving DecidableEq, Repr

/-- Whether the notice meets the section's requirements: the Secretary of State was notified, the notice states it is made under this section, and the specified date is the determined date or a later one (P01-P03).
It does NOT cover the determination itself or what happens after notice. -/
/- Law (P01): "the director shall notify the Secretary of State of that determination."
   (P02) "The notice required under subdivision (a) shall state that it is being made pursuant to this
   section."
   (P03) "The notice shall specify a date which is either the date determined pursuant to subdivision (a),
   or a later date designated by the director." So specified date >= determined date. -/
def noticeComplies (c : Case) : Bool :=
  c.secretaryOfStateNotified && c.noticeStatesPursuantToSection &&
    dateLe c.determinedDate c.specifiedDate
where
  dateLe (a b : Date) : Bool :=
    decide (a.year < b.year) ||
      (a.year == b.year && (decide (a.month < b.month) ||
        (a.month == b.month && decide (a.day ≤ b.day))))

-- Tests
#guard noticeComplies { determinedDate := { year := 1996, month := 5, day := 10 }, specifiedDate := { year := 1996, month := 5, day := 10 }, secretaryOfStateNotified := true, noticeStatesPursuantToSection := true }
#guard noticeComplies { determinedDate := { year := 1996, month := 5, day := 10 }, specifiedDate := { year := 1996, month := 5, day := 11 }, secretaryOfStateNotified := true, noticeStatesPursuantToSection := true }
#guard !noticeComplies { determinedDate := { year := 1996, month := 5, day := 10 }, specifiedDate := { year := 1996, month := 5, day := 9 }, secretaryOfStateNotified := true, noticeStatesPursuantToSection := true }
#guard noticeComplies { determinedDate := { year := 1996, month := 5, day := 10 }, specifiedDate := { year := 1996, month := 6, day := 1 }, secretaryOfStateNotified := true, noticeStatesPursuantToSection := true }
#guard !noticeComplies { determinedDate := { year := 1996, month := 6, day := 1 }, specifiedDate := { year := 1996, month := 5, day := 30 }, secretaryOfStateNotified := true, noticeStatesPursuantToSection := true }
#guard noticeComplies { determinedDate := { year := 1996, month := 12, day := 31 }, specifiedDate := { year := 1997, month := 1, day := 1 }, secretaryOfStateNotified := true, noticeStatesPursuantToSection := true }
#guard !noticeComplies { determinedDate := { year := 1997, month := 1, day := 1 }, specifiedDate := { year := 1996, month := 12, day := 31 }, secretaryOfStateNotified := true, noticeStatesPursuantToSection := true }
#guard !noticeComplies { secretaryOfStateNotified := false, noticeStatesPursuantToSection := true }
#guard !noticeComplies { secretaryOfStateNotified := true, noticeStatesPursuantToSection := false }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- same date, all formalities (P01 P02 P03): specified date equals determined date
#guard (noticeComplies {determinedDate := ⟨1996, 6, 15⟩, specifiedDate := ⟨1996, 6, 15⟩, secretaryOfStateNotified := true, noticeStatesPursuantToSection := true} == true)

-- one day later (P03): later date designated by director allowed
#guard (noticeComplies {determinedDate := ⟨1996, 6, 15⟩, specifiedDate := ⟨1996, 6, 16⟩, secretaryOfStateNotified := true, noticeStatesPursuantToSection := true} == true)

-- one day earlier (P03): earlier date not allowed
#guard (noticeComplies {determinedDate := ⟨1996, 6, 15⟩, specifiedDate := ⟨1996, 6, 14⟩, secretaryOfStateNotified := true, noticeStatesPursuantToSection := true} == false)

-- next year, smaller month (P03): 1996-01-01 is later than 1995-12-31
#guard (noticeComplies {determinedDate := ⟨1995, 12, 31⟩, specifiedDate := ⟨1996, 1, 1⟩, secretaryOfStateNotified := true, noticeStatesPursuantToSection := true} == true)

-- previous year, larger month (P03): 1995-12-31 is earlier
#guard (noticeComplies {determinedDate := ⟨1996, 1, 1⟩, specifiedDate := ⟨1995, 12, 31⟩, secretaryOfStateNotified := true, noticeStatesPursuantToSection := true} == false)

-- next month, smaller day (P03): April 1 later than March 31
#guard (noticeComplies {determinedDate := ⟨1996, 3, 31⟩, specifiedDate := ⟨1996, 4, 1⟩, secretaryOfStateNotified := true, noticeStatesPursuantToSection := true} == true)

-- previous month, larger day (P03): March 31 earlier than April 1
#guard (noticeComplies {determinedDate := ⟨1996, 4, 1⟩, specifiedDate := ⟨1996, 3, 31⟩, secretaryOfStateNotified := true, noticeStatesPursuantToSection := true} == false)

-- years later (P03): any later date allowed
#guard (noticeComplies {determinedDate := ⟨1996, 6, 15⟩, specifiedDate := ⟨1999, 1, 1⟩, secretaryOfStateNotified := true, noticeStatesPursuantToSection := true} == true)

-- not notified (P01): Secretary of State must be notified
#guard (noticeComplies {determinedDate := ⟨1996, 6, 15⟩, specifiedDate := ⟨1996, 6, 15⟩, secretaryOfStateNotified := false, noticeStatesPursuantToSection := true} == false)

-- does not state pursuant to section (P02): notice must state it is made pursuant to this section
#guard (noticeComplies {determinedDate := ⟨1996, 6, 15⟩, specifiedDate := ⟨1996, 6, 15⟩, secretaryOfStateNotified := true, noticeStatesPursuantToSection := false} == false)

-- later date but no statement (P02 P03): statement still required
#guard (noticeComplies {determinedDate := ⟨1996, 6, 15⟩, specifiedDate := ⟨1996, 7, 1⟩, secretaryOfStateNotified := true, noticeStatesPursuantToSection := false} == false)

-- formalities met but earlier date by a year (P03): earlier date not allowed
#guard (noticeComplies {determinedDate := ⟨1996, 6, 15⟩, specifiedDate := ⟨1995, 6, 15⟩, secretaryOfStateNotified := true, noticeStatesPursuantToSection := true} == false)

-- nothing done (P01 P02): not notified, no statement
#guard (noticeComplies {} == false)

end CaliforniaLaw.VEH.S22366
