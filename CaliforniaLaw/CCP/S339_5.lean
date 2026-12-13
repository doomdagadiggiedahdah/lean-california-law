/-!
# Code of Civil Procedure § 339.5

Status: **passed**

## The law

Stats. 1970, Ch. 89. In force from between 1970-01-01 and 1972-01-01 (exact day not in files).

**P01** Where a lease of real property is not in writing, no action shall be brought under Section 1951.2 of the Civil Code more than two years after the breach of the lease and abandonment of the property, or more than two years after the termination of the right of the lessee to possession of the property, whichever is the earlier time.
-/

/-!
## Choices made where the text is open

- "Two years" from a 29 February date: I used 28 February two years later. Should it be 1 March?
- If only one of the two events occurred, I use that one alone; the text says "whichever is the earlier time", which could be read as needing both.
- The section says "breach of the lease and abandonment" as one event; I treat the single date field as the date both were complete.
- Earlier event on February 29: the section does not say whether "two years after" lands on February 28 or March 1 of a non-leap year.
-/

/-!
## Points a checker marked as unclear or missing

- two years after February 29 is taken as February 28.
- breach and abandonment are a single date ('if both occurred'); the user has to enter the later of the two. If only one has occurred, the field must be none.
-/

namespace CaliforniaLaw.CCP.S339_5

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one action on a lease of real property under Civil Code 1951.2. -/
structure Case where
  /-- The lease is in writing (P01). The two-year limit applies only to leases not in writing. -/
  leaseInWriting : Bool := false
  /-- Date of the breach of the lease and abandonment of the property, if both occurred (P01). -/
  breachAndAbandonmentDate : Option Date := none
  /-- Date the lessee's right to possession terminated, if it did (P01). -/
  possessionTerminatedDate : Option Date := none
  deriving DecidableEq, Repr

/-- The last date (the two-year anniversary of the earlier of the two events) by which the action must be brought, or none if this section sets no limit (written lease or neither event occurred). Does NOT cover other limits for written leases. -/
/- Law (P01): "Where a lease of real property is not in writing, no action shall be brought under Section
   1951.2 of the Civil Code more than two years after the breach of the lease and abandonment of the
   property, or more than two years after the termination of the right of the lessee to possession of the
   property, whichever is the earlier time."
   Reading: the last day is the two-year anniversary of the earlier event; if only one event occurred,
   that one is used. Two years after 29 February is taken as 28 February. -/
def deadline (c : Case) : Option Date :=
  if c.leaseInWriting then none
  else
    match c.breachAndAbandonmentDate, c.possessionTerminatedDate with
    | none, none => none
    | some a, none => some (plus2 a)
    | none, some b => some (plus2 b)
    | some a, some b => some (plus2 (earlier a b))
where
  earlier (a b : Date) : Date :=
    if decide (a.year < b.year) ||
        (a.year == b.year && (decide (a.month < b.month) ||
          (a.month == b.month && decide (a.day ≤ b.day)))) then a else b
  plus2 (d : Date) : Date :=
    if d.month == 2 && d.day == 29 then { year := d.year + 2, month := 2, day := 28 }
    else { d with year := d.year + 2 }

-- Tests
#guard deadline { leaseInWriting := true, breachAndAbandonmentDate := some { year := 2000, month := 1, day := 1 } } == none
#guard deadline {} == none
#guard deadline { breachAndAbandonmentDate := some { year := 2000, month := 5, day := 1 } } == some ({ year := 2002, month := 5, day := 1 } : Date)
#guard deadline { possessionTerminatedDate := some { year := 2000, month := 5, day := 1 } } == some ({ year := 2002, month := 5, day := 1 } : Date)
#guard deadline { breachAndAbandonmentDate := some { year := 2000, month := 5, day := 1 }, possessionTerminatedDate := some { year := 2001, month := 3, day := 1 } } == some ({ year := 2002, month := 5, day := 1 } : Date)
#guard deadline { breachAndAbandonmentDate := some { year := 2001, month := 3, day := 1 }, possessionTerminatedDate := some { year := 2000, month := 5, day := 1 } } == some ({ year := 2002, month := 5, day := 1 } : Date)
#guard deadline { breachAndAbandonmentDate := some { year := 2000, month := 5, day := 1 }, possessionTerminatedDate := some { year := 2000, month := 5, day := 2 } } == some ({ year := 2002, month := 5, day := 1 } : Date)
#guard deadline { breachAndAbandonmentDate := some { year := 2000, month := 5, day := 2 }, possessionTerminatedDate := some { year := 2000, month := 5, day := 1 } } == some ({ year := 2002, month := 5, day := 1 } : Date)
#guard deadline { breachAndAbandonmentDate := some { year := 2000, month := 5, day := 1 }, possessionTerminatedDate := some { year := 2000, month := 5, day := 1 } } == some ({ year := 2002, month := 5, day := 1 } : Date)
#guard deadline { breachAndAbandonmentDate := some { year := 1999, month := 12, day := 31 } } == some ({ year := 2001, month := 12, day := 31 } : Date)
#guard deadline { possessionTerminatedDate := some { year := 2000, month := 2, day := 29 } } == some ({ year := 2002, month := 2, day := 28 } : Date)

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- only breach and abandonment (P01): two years after breach and abandonment
#guard (deadline {breachAndAbandonmentDate := some ⟨2020, 3, 15⟩} == (some ⟨2022, 3, 15⟩ : Option Date))

-- only possession terminated (P01): two years after termination of right to possession
#guard (deadline {possessionTerminatedDate := some ⟨2019, 7, 1⟩} == (some ⟨2021, 7, 1⟩ : Option Date))

-- breach earlier than termination (P01): whichever is earlier: breach
#guard (deadline {breachAndAbandonmentDate := some ⟨2020, 3, 15⟩, possessionTerminatedDate := some ⟨2020, 6, 1⟩} == (some ⟨2022, 3, 15⟩ : Option Date))

-- termination earlier than breach (P01): whichever is earlier: termination
#guard (deadline {breachAndAbandonmentDate := some ⟨2020, 6, 1⟩, possessionTerminatedDate := some ⟨2020, 3, 15⟩} == (some ⟨2022, 3, 15⟩ : Option Date))

-- same day (P01): both on same day
#guard (deadline {breachAndAbandonmentDate := some ⟨2021, 5, 10⟩, possessionTerminatedDate := some ⟨2021, 5, 10⟩} == (some ⟨2023, 5, 10⟩ : Option Date))

-- one day apart same month (P01): termination one day earlier
#guard (deadline {breachAndAbandonmentDate := some ⟨2020, 5, 11⟩, possessionTerminatedDate := some ⟨2020, 5, 10⟩} == (some ⟨2022, 5, 10⟩ : Option Date))

-- across year boundary (P01): breach in earlier year is earlier despite larger month and day
#guard (deadline {breachAndAbandonmentDate := some ⟨2020, 12, 31⟩, possessionTerminatedDate := some ⟨2021, 1, 1⟩} == (some ⟨2022, 12, 31⟩ : Option Date))

-- earlier month but larger day (P01): month decides before day
#guard (deadline {breachAndAbandonmentDate := some ⟨2020, 11, 30⟩, possessionTerminatedDate := some ⟨2020, 12, 1⟩} == (some ⟨2022, 11, 30⟩ : Option Date))

-- termination earlier year, later month (P01): year decides first
#guard (deadline {breachAndAbandonmentDate := some ⟨2020, 1, 15⟩, possessionTerminatedDate := some ⟨2019, 12, 1⟩} == (some ⟨2021, 12, 1⟩ : Option Date))

-- end of month versus first of next (P01): Jan 31 is earlier
#guard (deadline {breachAndAbandonmentDate := some ⟨2020, 1, 31⟩, possessionTerminatedDate := some ⟨2020, 2, 1⟩} == (some ⟨2022, 1, 31⟩ : Option Date))

-- written lease, both events (P01): section applies only where lease not in writing
#guard (deadline {leaseInWriting := true, breachAndAbandonmentDate := some ⟨2020, 3, 15⟩, possessionTerminatedDate := some ⟨2020, 6, 1⟩} == (none : Option Date))

-- written lease, one event (P01): written lease outside this section
#guard (deadline {leaseInWriting := true, possessionTerminatedDate := some ⟨2019, 7, 1⟩} == (none : Option Date))

-- oral lease, no events (P01): no triggering event, no deadline
#guard (deadline {} == (none : Option Date))

end CaliforniaLaw.CCP.S339_5
