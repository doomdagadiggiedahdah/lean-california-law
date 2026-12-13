/-!
# Vehicle Code § 22352.5

Status: **passed**

## The law

Stats. 2025, Ch. 555, Sec. 3 (AB 382, 2025-26 session). In force from 2026-01-01.

**P01** (a) Notwithstanding Section 22352, a local authority may, by ordinance or resolution, determine and declare a prima facie speed limit of 20 miles per hour in a school zone.

**P02** (b) For purposes of this section, “school zone” has the same meaning as defined in Section 22352.

**P03** (c) This section shall remain in effect until January 1, 2031, and as of that date is repealed.
-/

/-!
## Choices made where the text is open

- Subdivision (a) allows "a prima facie speed limit of 20 miles per hour". I authorize only exactly 20 mph, not lower or other limits. Should limits below 20 be allowed?
- I treat the section as in force only from 2026-01-01 and repealed on 2031-01-01, so 2030-12-31 is authorized and 2031-01-01 is not. Whether an ordinance adopted before repeal stays valid afterwards is not covered.
- Whether the action date can be before the in-force date of 2026-01-01 (for example an ordinance adopted in advance) is not stated; I treat earlier dates as not authorized.
- Action before 2026-01-01: the section's text sets only the repeal date; the start date appears only in the heading note.
-/

/-!
## Points a checker marked as unclear or missing

- The section is in effect from 2026-01-01 through 2030-12-31 and repealed from 2031-01-01. The code tests only the year, and that matches because both limits fall on January 1.
- P01 authorizes a limit of exactly 20 mph. The code requires proposedLimitMph = 20, which matches the words.
-/

namespace CaliforniaLaw.VEH.S22352_5

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2026
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a proposed school-zone speed limit (VEH 22352.5). -/
structure Case where
  /-- Date the local authority acts (P03: section is repealed as of January 1, 2031). -/
  actionDate : Date := {}
  /-- True if the body acting is a local authority acting by ordinance or resolution (P01). -/
  byLocalAuthorityOrdinanceOrResolution : Bool := true
  /-- True if the place is a school zone as defined in Section 22352 (P02); one yes/no field because that definition is elsewhere. -/
  inSchoolZone : Bool := true
  /-- Prima facie speed limit proposed, in miles per hour (P01). -/
  proposedLimitMph : Nat := 20
  deriving DecidableEq, Repr

/-- The section is in effect: from January 1, 2026 (in force date) until it is repealed on January 1, 2031. -/
def inEffect (d : Date) : Bool :=
  decide (2026 ≤ d.year) && decide (d.year < 2031)

/-- Whether this section authorizes the local authority to determine and declare the proposed prima facie speed limit: true means authorized. Does not cover other limits under Section 22352. -/
/- "(a) Notwithstanding Section 22352, a local authority may, by ordinance or resolution, determine and
   declare a prima facie speed limit of 20 miles per hour in a school zone."
   "(c) This section shall remain in effect until January 1, 2031, and as of that date is repealed."
   Reading: authorized only for exactly 20 mph, in a school zone, by a local authority by ordinance or
   resolution, on a date from 2026-01-01 up to and including 2030-12-31. -/
def authorized (c : Case) : Bool :=
  c.byLocalAuthorityOrdinanceOrResolution
  && c.inSchoolZone
  && decide (c.proposedLimitMph = 20)
  && inEffect c.actionDate

#guard authorized {}
#guard authorized { actionDate := { year := 2030, month := 12, day := 31 } }
#guard !(authorized { actionDate := { year := 2031, month := 1, day := 1 } })
#guard !(authorized { actionDate := { year := 2025, month := 12, day := 31 } })
#guard authorized { actionDate := { year := 2026, month := 1, day := 1 } }
#guard !(authorized { proposedLimitMph := 25 })
#guard !(authorized { proposedLimitMph := 15 })
#guard !(authorized { inSchoolZone := false })
#guard !(authorized { byLocalAuthorityOrdinanceOrResolution := false })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default 2026-01-01, 20 mph (P01): local authority, school zone, 20 mph, in effect
#guard (authorized {} == true)

-- 2030-12-31 (P03): day before repeal
#guard (authorized {actionDate := {year := 2030, month := 12, day := 31}} == true)

-- 2031-01-01 (P03): repealed as of that date
#guard (authorized {actionDate := {year := 2031, month := 1, day := 1}} == false)

-- 2031-01-02 (P03): after repeal
#guard (authorized {actionDate := {year := 2031, month := 1, day := 2}} == false)

-- 2030-06-15 (P03): before repeal
#guard (authorized {actionDate := {year := 2030, month := 6, day := 15}} == true)

-- 2032 (P03): after repeal
#guard (authorized {actionDate := {year := 2032, month := 5, day := 1}} == false)

-- 25 mph (P01): only 20 mph authorized
#guard (authorized {proposedLimitMph := 25} == false)

-- 21 mph (P01): only 20 mph authorized
#guard (authorized {proposedLimitMph := 21} == false)

-- 19 mph (P01): only 20 mph authorized
#guard (authorized {proposedLimitMph := 19} == false)

-- not local authority (P01): local authority by ordinance or resolution required
#guard (authorized {byLocalAuthorityOrdinanceOrResolution := false} == false)

-- not school zone (P01 P02): school zone required
#guard (authorized {inSchoolZone := false} == false)

-- 20 mph late 2030 not school zone (P01 P03): school zone required
#guard (authorized {actionDate := {year := 2030, month := 12, day := 31}, inSchoolZone := false} == false)

-- 20 mph in 2028 (P01): all conditions met
#guard (authorized {actionDate := {year := 2028, month := 3, day := 10}, proposedLimitMph := 20} == true)

-- 25 mph in 2031 (P01 P03): repealed and wrong limit
#guard (authorized {actionDate := {year := 2031, month := 1, day := 1}, proposedLimitMph := 25} == false)

end CaliforniaLaw.VEH.S22352_5
