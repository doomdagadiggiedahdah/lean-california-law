/-!
# Vehicle Code § 22406.1

Status: **passed**

## The law

Stats. 2004, Ch. 952, Sec. 29 (AB 3049, 2003-04 session). In force from 2005-09-20.

**P01** (a) A person who operates a commercial motor vehicle, as defined in subdivision (b) of Section 15210, upon a highway at a speed exceeding a posted speed limit established under this code by 15 miles per hour or more, is guilty of a misdemeanor.

**P02** (b) A person who holds a commercial driver’s license, as defined in subdivision (a) of Section 15210, and operates a noncommerical motor vehicle upon a highway at a speed exceeding a
posted speed limit established under this code by 15 miles per hour or more, is guilty of an infraction.

**P03** (c) A violation of either subdivision (a) or (b) is a “serious traffic violation,” as defined in subdivision (p) of Section 15210, and is subject to the sanctions provided under Section 15306 or 15308, in addition to any other penalty provided by law.

**P04** (d) This section shall become operative on September 20, 2005.
-/

/-!
## Points a checker marked as unclear or missing

- mphOverLimit is a Nat, so a fractional excess such as 14.6 mph cannot be expressed. Whether that reaches 'by 15 miles per hour or more' depends on rounding the facts cannot show.
- The sanctions under 15306/15308 are not modeled. The only output is the 'serious traffic violation' flag.
-/

namespace CaliforniaLaw.VEH.S22406_1

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2006. -/
  year : Nat := 2005
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one speeding event (VEH 22406.1). -/
structure Case where
  /-- Date of the driving. The section is operative on 2005-09-20 (P04). -/
  date : Date := {}
  /-- The vehicle is a commercial motor vehicle as defined in Veh. Code 15210(b) (P01). False means a noncommercial motor vehicle. -/
  commercialVehicle : Bool := false
  /-- The driver holds a commercial driver's license as defined in 15210(a) (P02). -/
  holdsCDL : Bool := false
  /-- The driving was upon a highway (P01, P02). -/
  onHighway : Bool := true
  /-- The speed limit exceeded is a posted speed limit established under the Vehicle Code (P01, P02). -/
  postedLimitUnderCode : Bool := true
  /-- Miles per hour by which the driver's speed exceeded the posted limit (0 if not over) (P01, P02). -/
  mphOverLimit : Nat := 0
  deriving DecidableEq, Repr

/- Helper. "(d) This section shall become operative on September 20, 2005." Operative on that day and after. -/
def operative (d : Date) : Bool :=
  decide (d.year > 2005 ∨ (d.year = 2005 ∧ (d.month > 9 ∨ (d.month = 9 ∧ d.day ≥ 20))))

/- Helper. "upon a highway at a speed exceeding a posted speed limit established under this code by 15 miles per hour or more" (both (a) and (b)). 15 exactly counts. -/
def speeding (c : Case) : Bool :=
  operative c.date && c.onHighway && c.postedLimitUnderCode && decide (c.mphOverLimit ≥ 15)

/-- Grade of offense: 0 = no violation under this section, 1 = infraction (P02), 2 = misdemeanor (P01).
Does NOT cover other penalties or other speeding offenses. -/
/- "(a) A person who operates a commercial motor vehicle ... is guilty of a misdemeanor."
   "(b) A person who holds a commercial driver's license ... and operates a noncommerical motor vehicle ... is guilty of an infraction."
   A commercial vehicle falls under (a) whether or not the driver holds a CDL. -/
def offense_grade (c : Case) : Nat :=
  if !speeding c then 0
  else if c.commercialVehicle then 2
  else if c.holdsCDL then 1
  else 0

/-- 1 if the conduct is a "serious traffic violation" under subdivision (c) (any violation of (a) or (b)), else 0 (P03). Does NOT cover the sanctions themselves. -/
/- "(c) A violation of either subdivision (a) or (b) is a "serious traffic violation"" -/
def is_serious_traffic_violation (c : Case) : Nat :=
  if offense_grade c > 0 then 1 else 0

def d0920 : Date := { year := 2005, month := 9, day := 20 }

#guard offense_grade ({ date := d0920, commercialVehicle := true, mphOverLimit := 15 } : Case) = 2
#guard offense_grade ({ date := d0920, commercialVehicle := true, mphOverLimit := 14 } : Case) = 0
#guard offense_grade ({ date := d0920, commercialVehicle := true, mphOverLimit := 16 } : Case) = 2
#guard offense_grade ({ date := d0920, holdsCDL := true, mphOverLimit := 15 } : Case) = 1
#guard offense_grade ({ date := d0920, holdsCDL := true, mphOverLimit := 14 } : Case) = 0
#guard offense_grade ({ date := d0920, mphOverLimit := 30 } : Case) = 0
#guard offense_grade ({ date := { year := 2005, month := 9, day := 19 }, commercialVehicle := true, mphOverLimit := 20 } : Case) = 0
#guard offense_grade ({ date := { year := 2005, month := 10, day := 1 }, commercialVehicle := true, mphOverLimit := 20 } : Case) = 2
#guard offense_grade ({ date := { year := 2006, month := 1, day := 1 }, holdsCDL := true, mphOverLimit := 20 } : Case) = 1
#guard offense_grade ({ date := d0920, commercialVehicle := true, mphOverLimit := 20, onHighway := false } : Case) = 0
#guard offense_grade ({ date := d0920, commercialVehicle := true, mphOverLimit := 20, postedLimitUnderCode := false } : Case) = 0
#guard is_serious_traffic_violation ({ date := d0920, commercialVehicle := true, mphOverLimit := 15 } : Case) = 1
#guard is_serious_traffic_violation ({ date := d0920, holdsCDL := true, mphOverLimit := 15 } : Case) = 1
#guard is_serious_traffic_violation ({ date := d0920, commercialVehicle := true, mphOverLimit := 14 } : Case) = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- commercial exactly 15 over (P01): 15 mph or more, misdemeanor
#guard (offense_grade {date := {year := 2006, month := 1, day := 1}, commercialVehicle := true, mphOverLimit := 15} == 2)

-- commercial 14 over (P01): under 15
#guard (offense_grade {date := {year := 2006, month := 1, day := 1}, commercialVehicle := true, mphOverLimit := 14} == 0)

-- commercial 16 over (P01): over 15
#guard (offense_grade {date := {year := 2006, month := 1, day := 1}, commercialVehicle := true, mphOverLimit := 16} == 2)

-- commercial with CDL 20 over (P01): commercial vehicle, subdivision (a)
#guard (offense_grade {date := {year := 2006, month := 1, day := 1}, commercialVehicle := true, holdsCDL := true, mphOverLimit := 20} == 2)

-- CDL holder noncommercial 15 over (P02): infraction
#guard (offense_grade {date := {year := 2006, month := 1, day := 1}, holdsCDL := true, mphOverLimit := 15} == 1)

-- CDL holder noncommercial 14 over (P02): under 15
#guard (offense_grade {date := {year := 2006, month := 1, day := 1}, holdsCDL := true, mphOverLimit := 14} == 0)

-- CDL holder noncommercial 16 over (P02): infraction
#guard (offense_grade {date := {year := 2006, month := 1, day := 1}, holdsCDL := true, mphOverLimit := 16} == 1)

-- no CDL noncommercial 30 over (P02): neither subdivision
#guard (offense_grade {date := {year := 2006, month := 1, day := 1}, mphOverLimit := 30} == 0)

-- commercial not on highway (P01): must be upon a highway
#guard (offense_grade {date := {year := 2006, month := 1, day := 1}, commercialVehicle := true, onHighway := false, mphOverLimit := 20} == 0)

-- CDL not posted limit (P02): must exceed a posted limit under the code
#guard (offense_grade {date := {year := 2006, month := 1, day := 1}, holdsCDL := true, postedLimitUnderCode := false, mphOverLimit := 20} == 0)

-- day before operative (P04): operative September 20, 2005
#guard (offense_grade {date := {year := 2005, month := 9, day := 19}, commercialVehicle := true, mphOverLimit := 20} == 0)

-- operative day (P04): operative that day
#guard (offense_grade {date := {year := 2005, month := 9, day := 20}, commercialVehicle := true, mphOverLimit := 20} == 2)

-- day after operative, CDL (P02 P04): operative
#guard (offense_grade {date := {year := 2005, month := 9, day := 21}, holdsCDL := true, mphOverLimit := 20} == 1)

-- serious: commercial 15 (P03): violation of (a)
#guard (is_serious_traffic_violation {date := {year := 2006, month := 1, day := 1}, commercialVehicle := true, mphOverLimit := 15} == 1)

-- serious: CDL noncommercial 15 (P03): violation of (b)
#guard (is_serious_traffic_violation {date := {year := 2006, month := 1, day := 1}, holdsCDL := true, mphOverLimit := 15} == 1)

-- serious: commercial 14 (P03): no violation
#guard (is_serious_traffic_violation {date := {year := 2006, month := 1, day := 1}, commercialVehicle := true, mphOverLimit := 14} == 0)

-- serious: no CDL noncommercial (P03): no violation
#guard (is_serious_traffic_violation {date := {year := 2006, month := 1, day := 1}, mphOverLimit := 25} == 0)

-- serious: before operative (P03 P04): section not yet operative
#guard (is_serious_traffic_violation {date := {year := 2005, month := 9, day := 19}, commercialVehicle := true, mphOverLimit := 25} == 0)

end CaliforniaLaw.VEH.S22406_1
