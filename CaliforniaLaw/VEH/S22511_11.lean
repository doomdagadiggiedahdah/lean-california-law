/-!
# Vehicle Code § 22511.11

Status: **passed**

## The law

Stats. 1992, Ch. 1187, Sec. 2 (SB 2043, 1991-92 session). In force from 1993-01-01.

**P01** (a) The Office of the State Architect shall propose regulations specifying the location of disabled person parking stalls or spaces designated pursuant to Section 22511.8, for parking facilities constructed or reconstructed pursuant to a building permit issued on or after October 1, 1993.

**P02** In specifying the placement of those stalls or spaces near buildings or facilities and within parking structures, consideration shall be given to the special access needs of disabled persons.

**P03** (b) The Office of the State Architect shall submit the regulations proposed pursuant to subdivision (a) to the State Building Standards Commission on or before July 1, 1993, for approval, adoption, and publication in Title 24 of the California Code of Regulations.
-/

/-!
## Choices made where the text is open

- P01: The section only directs the Office of the State Architect to propose regulations; it does not itself bind a parking facility. I modelled "regulations apply" as: has designated stalls, built or rebuilt under a building permit, and permit issued on or after 1993-10-01 (the permit date itself counts). Please confirm this is the intended meaning.
- P01: "constructed or reconstructed" is read as covering both with the same permit-date test.
- P01: Whether the regulations actually adopted apply is outside this section (they are in Title 24).
- Header: no fact says whether the regulations have been approved and adopted; the rule assumes they have.
-/

/-!
## Points a checker marked as unclear or missing

- The code requires the facility to have stalls designated under 22511.8 for the regulations to apply. This is a fair reading, since the regulations specify the location of those stalls.
- P02 (consideration of special access needs) and P03 (submission to the State Building Standards Commission on or before 1993-07-01) are not modeled. Only the P01 scope is modeled.
- Dates are not validated (e.g. month 13 or day 0 are accepted). This does not affect valid calendar dates.
-/

namespace CaliforniaLaw.VEH.S22511_11

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 1993. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a parking facility and the State Architect's regulations (P01-P03). -/
structure Case where
  /-- The facility has disabled person parking stalls or spaces designated under Section 22511.8 (P01). -/
  hasDisabledStalls : Bool := true
  /-- The facility was constructed or reconstructed under a building permit (P01). -/
  builtUnderBuildingPermit : Bool := true
  /-- Date the building permit was issued (P01). -/
  permitDate : Date := {}
  deriving DecidableEq, Repr

-- Helpers (not part of the law).
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day
def dateLe (a b : Date) : Bool := decide (dateKey a ≤ dateKey b)
def mkDate (y m dd : Nat) : Date := { year := y, month := m, day := dd }

/-- Whether the stall-location regulations proposed under (a) are to apply to this facility: 1 if it has designated stalls and its building permit was issued on or after 1993-10-01, else 0. Does not cover the content of the regulations. -/
/- P01: "The Office of the State Architect shall propose regulations specifying the location of disabled
   person parking stalls or spaces designated pursuant to Section 22511.8, for parking facilities
   constructed or reconstructed pursuant to a building permit issued on or after October 1, 1993." -/
def regulationsApply (c : Case) : Nat :=
  if c.hasDisabledStalls && c.builtUnderBuildingPermit && dateLe (mkDate 1993 10 1) c.permitDate then 1 else 0

#guard regulationsApply { permitDate := mkDate 1993 10 1 } == 1
#guard regulationsApply { permitDate := mkDate 1993 9 30 } == 0
#guard regulationsApply { permitDate := mkDate 1993 10 2 } == 1
#guard regulationsApply { permitDate := mkDate 1994 1 1 } == 1
#guard regulationsApply { permitDate := mkDate 1992 12 31 } == 0
#guard regulationsApply { permitDate := mkDate 2000 1 1, hasDisabledStalls := false } == 0
#guard regulationsApply { permitDate := mkDate 2000 1 1, builtUnderBuildingPermit := false } == 0
#guard regulationsApply { permitDate := mkDate 1993 10 1, hasDisabledStalls := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- permit on 1993-10-01 (P01): on or after October 1, 1993
#guard (regulationsApply { permitDate := { year := 1993, month := 10, day := 1 } } == 1)

-- permit on 1993-09-30 (P01): one day before
#guard (regulationsApply { permitDate := { year := 1993, month := 9, day := 30 } } == 0)

-- permit on 1993-10-02 (P01): one day after
#guard (regulationsApply { permitDate := { year := 1993, month := 10, day := 2 } } == 1)

-- permit on 1993-10-31 (P01): after
#guard (regulationsApply { permitDate := { year := 1993, month := 10, day := 31 } } == 1)

-- permit on 1993-11-01 (P01): after
#guard (regulationsApply { permitDate := { year := 1993, month := 11, day := 1 } } == 1)

-- permit on 1993-09-01 (P01): before
#guard (regulationsApply { permitDate := { year := 1993, month := 9, day := 1 } } == 0)

-- permit on 1993-01-15 (P01): before
#guard (regulationsApply { permitDate := { year := 1993, month := 1, day := 15 } } == 0)

-- permit on 1992-12-31 (P01): before
#guard (regulationsApply { permitDate := { year := 1992, month := 12, day := 31 } } == 0)

-- permit on 1994-01-01 (P01): after
#guard (regulationsApply { permitDate := { year := 1994, month := 1, day := 1 } } == 1)

-- permit on 1994-02-05 (P01): after even though month/day earlier than October
#guard (regulationsApply { permitDate := { year := 1994, month := 2, day := 5 } } == 1)

-- permit on 2020-05-15 (P01): after
#guard (regulationsApply { permitDate := { year := 2020, month := 5, day := 15 } } == 1)

-- no designated stalls (P01): regulations concern designated stalls
#guard (regulationsApply { hasDisabledStalls := false, permitDate := { year := 1994, month := 1, day := 1 } } == 0)

-- not built under permit (P01): constructed or reconstructed pursuant to a building permit
#guard (regulationsApply { builtUnderBuildingPermit := false, permitDate := { year := 1994, month := 1, day := 1 } } == 0)

-- no stalls, old permit (P01): both fail
#guard (regulationsApply { hasDisabledStalls := false, permitDate := { year := 1990, month := 6, day := 1 } } == 0)

end CaliforniaLaw.VEH.S22511_11
