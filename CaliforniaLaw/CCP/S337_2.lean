/-!
# Code of Civil Procedure § 337.2

Status: **passed**

## The law

Stats. 1970, Ch. 89. In force from between 1970-01-01 and 1972-01-01 (exact day not in files).

**P01** Where a lease of real property is in writing, no action shall be brought under Section 1951.2 of the Civil Code more than four years after the breach of the lease and abandonment of the property, or more than four years after the termination of the right of the lessee to possession of the property, whichever is the earlier time.
-/

/-!
## Choices made where the text is open

- "Four years after" is computed by adding 4 to the year and keeping month and day. A trigger date of 29 February can land on a date that does not exist (for example 2096 to 2100); I did not handle that case.
- "Brought" is taken to be the filing date of the action.
- The header states that the earlier of the two dates controls; the section's "whichever is the earlier time" is read that way.
- How to count four years from a February 29 trigger date (e.g. 2000-02-29 to an action brought on 2004-02-29 or 2004-03-01, or a 2001-02-28 vs 2004-02-29 trigger in a leap year).
-/

/-!
## Points a checker marked as unclear or missing

- four years from Feb 29 into a non-leap year (e.g. 2096-02-29 -> 2100) gives the nonexistent date 2100-02-29. In practice that means Feb 28 is allowed and Mar 1 is barred, which is one fair reading of the date arithmetic.
- the user supplies breachAndAbandonmentDate already set to the later of the two events. Nothing checks it.
-/

namespace CaliforniaLaw.CCP.S337_2

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2001. -/
  year : Nat := 2000
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a lessor's action under Civil Code 1951.2 on a lease of real property (P01). -/
structure Case where
  /-- The lease of real property is in writing (P01). If false this section does not apply. -/
  leaseInWriting : Bool := true
  /-- The action is brought under Civil Code Section 1951.2 (P01). If false this section does not apply. -/
  actionUnder1951_2 : Bool := true
  /-- Date on which both the breach of the lease and the abandonment of the property had occurred
      (the date the later of the two happened); none if they have not both occurred (P01). -/
  breachAndAbandonmentDate : Option Date := none
  /-- Date on which the lessee's right to possession of the property terminated; none if it has not (P01). -/
  possessionTerminatedDate : Option Date := none
  /-- Date the action was brought (filed) (P01). -/
  actionBroughtDate : Date := {}
  deriving DecidableEq, Repr

/-- Helper: a is strictly later than b. -/
def dateGt (a b : Date) : Bool :=
  if a.year != b.year then decide (a.year > b.year)
  else if a.month != b.month then decide (a.month > b.month)
  else decide (a.day > b.day)

/-- Helper: the same month and day, four calendar years later. -/
def addFourYears (d : Date) : Date := { d with year := d.year + 4 }

/-- Helper: the earlier of whichever dates exist. -/
def earlierDate : Option Date → Option Date → Option Date
  | none, b => b
  | a, none => a
  | some a, some b => if dateGt a b then some b else some a

/-- True if this section bars the action: the lease is written, the action is under Civil Code 1951.2, and
    the action was brought more than four years (counted in calendar years) after the EARLIER of the
    breach-and-abandonment date and the termination-of-possession date (whichever of those exist).
    False if no triggering date exists or the section does not apply. Does NOT cover oral leases,
    tolling, or other limitation periods. -/
/- P01: "Where a lease of real property is in writing, no action shall be brought under Section 1951.2 of the Civil Code
   more than four years after the breach of the lease and abandonment of the property, or more than four years after the
   termination of the right of the lessee to possession of the property, whichever is the earlier time." -/
def actionTimeBarred (c : Case) : Bool :=
  if c.leaseInWriting && c.actionUnder1951_2 then
    match earlierDate c.breachAndAbandonmentDate c.possessionTerminatedDate with
    | none => false
    | some d => dateGt c.actionBroughtDate (addFourYears d)
  else false

def mkDate (y m d : Nat) : Date := { year := y, month := m, day := d }

#guard actionTimeBarred { breachAndAbandonmentDate := some (mkDate 2000 1 1), actionBroughtDate := mkDate 2004 1 1 } = false
#guard actionTimeBarred { breachAndAbandonmentDate := some (mkDate 2000 1 1), actionBroughtDate := mkDate 2004 1 2 } = true
#guard actionTimeBarred { breachAndAbandonmentDate := some (mkDate 2000 1 1), actionBroughtDate := mkDate 2003 12 31 } = false
#guard actionTimeBarred { possessionTerminatedDate := some (mkDate 2000 6 15), actionBroughtDate := mkDate 2004 6 16 } = true
#guard actionTimeBarred { possessionTerminatedDate := some (mkDate 2000 6 15), actionBroughtDate := mkDate 2004 6 15 } = false
#guard actionTimeBarred { breachAndAbandonmentDate := some (mkDate 2000 1 1), possessionTerminatedDate := some (mkDate 1999 6 1), actionBroughtDate := mkDate 2003 6 2 } = true
#guard actionTimeBarred { breachAndAbandonmentDate := some (mkDate 2000 1 1), possessionTerminatedDate := some (mkDate 2005 1 1), actionBroughtDate := mkDate 2004 1 2 } = true
#guard actionTimeBarred { actionBroughtDate := mkDate 2030 1 1 } = false
#guard actionTimeBarred { leaseInWriting := false, breachAndAbandonmentDate := some (mkDate 2000 1 1), actionBroughtDate := mkDate 2010 1 1 } = false
#guard actionTimeBarred { actionUnder1951_2 := false, breachAndAbandonmentDate := some (mkDate 2000 1 1), actionBroughtDate := mkDate 2010 1 1 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly four years after breach (P01): not more than four years
#guard (actionTimeBarred {breachAndAbandonmentDate := some {year := 2000, month := 3, day := 15}, actionBroughtDate := {year := 2004, month := 3, day := 15}} == false)

-- four years and one day (P01): more than four years
#guard (actionTimeBarred {breachAndAbandonmentDate := some {year := 2000, month := 3, day := 15}, actionBroughtDate := {year := 2004, month := 3, day := 16}} == true)

-- one day before four years (P01): within four years
#guard (actionTimeBarred {breachAndAbandonmentDate := some {year := 2000, month := 3, day := 15}, actionBroughtDate := {year := 2004, month := 3, day := 14}} == false)

-- next month after anniversary (P01): more than four years
#guard (actionTimeBarred {breachAndAbandonmentDate := some {year := 2000, month := 3, day := 15}, actionBroughtDate := {year := 2004, month := 4, day := 1}} == true)

-- previous month before anniversary (P01): within four years
#guard (actionTimeBarred {breachAndAbandonmentDate := some {year := 2000, month := 3, day := 15}, actionBroughtDate := {year := 2004, month := 2, day := 28}} == false)

-- year boundary, exactly (P01): not more than four years
#guard (actionTimeBarred {possessionTerminatedDate := some {year := 2000, month := 12, day := 31}, actionBroughtDate := {year := 2004, month := 12, day := 31}} == false)

-- year boundary, next day (P01): more than four years
#guard (actionTimeBarred {possessionTerminatedDate := some {year := 2000, month := 12, day := 31}, actionBroughtDate := {year := 2005, month := 1, day := 1}} == true)

-- breach earlier than termination (P01): earlier date 2000-03-15 governs; more than four years after it
#guard (actionTimeBarred {breachAndAbandonmentDate := some {year := 2000, month := 3, day := 15}, possessionTerminatedDate := some {year := 2001, month := 6, day := 1}, actionBroughtDate := {year := 2004, month := 6, day := 1}} == true)

-- termination earlier, one day over (P01): earlier date 2000-05-10 governs
#guard (actionTimeBarred {breachAndAbandonmentDate := some {year := 2002, month := 1, day := 1}, possessionTerminatedDate := some {year := 2000, month := 5, day := 10}, actionBroughtDate := {year := 2004, month := 5, day := 11}} == true)

-- termination earlier, exactly four years (P01): not more than four years after the earlier date
#guard (actionTimeBarred {breachAndAbandonmentDate := some {year := 2002, month := 1, day := 1}, possessionTerminatedDate := some {year := 2000, month := 5, day := 10}, actionBroughtDate := {year := 2004, month := 5, day := 10}} == false)

-- neither date (P01): no triggering event
#guard (actionTimeBarred {actionBroughtDate := {year := 2020, month := 1, day := 1}} == false)

-- oral lease (P01): section only covers written leases
#guard (actionTimeBarred {leaseInWriting := false, breachAndAbandonmentDate := some {year := 2000, month := 3, day := 15}, actionBroughtDate := {year := 2010, month := 1, day := 1}} == false)

-- not under 1951.2 (P01): section only covers 1951.2 actions
#guard (actionTimeBarred {actionUnder1951_2 := false, breachAndAbandonmentDate := some {year := 2000, month := 3, day := 15}, actionBroughtDate := {year := 2010, month := 1, day := 1}} == false)

-- within four years of both (P01): within four years of earlier date 2001-01-01
#guard (actionTimeBarred {breachAndAbandonmentDate := some {year := 2001, month := 1, day := 1}, possessionTerminatedDate := some {year := 2002, month := 1, day := 1}, actionBroughtDate := {year := 2004, month := 12, day := 31}} == false)

end CaliforniaLaw.CCP.S337_2
