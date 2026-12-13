/-!
# Vehicle Code § 23103

Status: **passed**

## The law

Stats. 2010, Ch. 685, Sec. 2 (AB 2479, 2009-10 session). In force from 2011-01-01.

**P01** (a) A person who drives a vehicle upon a highway in willful or wanton disregard for the safety of persons or property is guilty of reckless driving.

**P02** (b) A person who drives a vehicle in an offstreet parking facility, as defined in subdivision (c) of Section 12500, in willful or wanton disregard for the safety of persons or property is guilty of reckless driving.

**P03** (c) Except as otherwise provided in Section 40008, persons convicted of the offense of reckless driving shall be punished by imprisonment in a county jail for not less than five days nor more than 90 days or by a
fine of not less than one hundred forty-five dollars ($145) nor more than one thousand dollars ($1,000), or by both that fine and imprisonment, except as provided in Section 23104 or 23105.
-/

/-!
## Choices made where the text is open

- P03: The five-day minimum jail term is not modelled, since no function in the header returns it. The model also doesn't say whether jail, a fine, or both is imposed.
- P03: The model treats "otherSectionPunishmentApplies" as covering Sections 40008, 23104 and 23105 together. It returns 0 for every limit in that case. Those sections may only change part of the punishment. A person should confirm this reading.
- P03: Whether a conviction without willful or wanton disregard can exist is left to the facts. The punishment rules depend only on "convicted".
- Convicted, but the facts do not show reckless driving (no willful disregard, or place other): unclear whether the punishment functions should depend on the conviction field alone.
-/

/-!
## Points a checker marked as unclear or missing

- the 5-day jail minimum and the jail/fine/both alternatives are not exposed as functions. The code is not wrong on them, only incomplete.
- the exceptions in §40008, §23104, and §23105 are folded into one flag, otherSectionPunishmentApplies. Their content is outside this section.
- 'willful or wanton' and 'persons or property' are folded into one flag.
-/

namespace CaliforniaLaw.VEH.S23103

/-- Where the driving took place (P01-P02). -/
inductive Place where
  /-- P01: upon a highway. -/
  | highway
  /-- P02: in an offstreet parking facility as defined in Section 12500(c). -/
  | offstreetParkingFacility
  /-- Anywhere else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a driver. -/
structure Case where
  /-- P01-P02: where the person drove. -/
  place : Place := Place.highway
  /-- P01-P02: the driving was in willful or wanton disregard for the safety of persons or
  property. -/
  willfulOrWantonDisregard : Bool := false
  /-- P03: the person was convicted of reckless driving. -/
  convicted : Bool := false
  /-- P03: punishment is instead set by Section 40008, 23104 or 23105 (they apply to this
  conviction). -/
  otherSectionPunishmentApplies : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person is guilty of reckless driving (true = guilty) under P01-P02. -/
-- "(a) A person who drives a vehicle upon a highway in willful or wanton disregard for the
-- safety of persons or property is guilty of reckless driving."
-- "(b) A person who drives a vehicle in an offstreet parking facility ... in willful or wanton
-- disregard ... is guilty of reckless driving."
def isRecklessDriving (c : Case) : Bool :=
  match c.place with
  | Place.highway => c.willfulOrWantonDisregard
  | Place.offstreetParkingFacility => c.willfulOrWantonDisregard
  | Place.other => false

/-- Helper: P03's range governs when convicted and no other section sets the punishment. -/
def p03Governs (c : Case) : Bool :=
  c.convicted && !c.otherSectionPunishmentApplies

/-- The maximum county jail term in days under P03 (90) for a convicted person; 0 if not
convicted or if another section sets the punishment. -/
-- "Except as otherwise provided in Section 40008, ... imprisonment in a county jail for not
-- less than five days nor more than 90 days ... except as provided in Section 23104 or 23105."
-- Reading: the exceptions are one flag, otherSectionPunishmentApplies.
def maxJailDays (c : Case) : Nat :=
  if p03Governs c then 90 else 0

/-- The minimum fine in cents under P03 (14500) if convicted and P03's range governs;
0 otherwise. Does not say whether a fine or jail is imposed. -/
-- "a fine of not less than one hundred forty-five dollars ($145)"
def minFineCents (c : Case) : Nat :=
  if p03Governs c then 14500 else 0

/-- The maximum fine in cents under P03 (100000) if convicted and P03's range governs;
0 otherwise. -/
-- "nor more than one thousand dollars ($1,000)"
def maxFineCents (c : Case) : Nat :=
  if p03Governs c then 100000 else 0

#guard isRecklessDriving { place := Place.highway, willfulOrWantonDisregard := true } == true
#guard isRecklessDriving { place := Place.offstreetParkingFacility, willfulOrWantonDisregard := true } == true
#guard isRecklessDriving { place := Place.other, willfulOrWantonDisregard := true } == false
#guard isRecklessDriving { place := Place.highway, willfulOrWantonDisregard := false } == false
#guard maxJailDays { convicted := true } == 90
#guard maxJailDays { convicted := false } == 0
#guard maxJailDays { convicted := true, otherSectionPunishmentApplies := true } == 0
#guard minFineCents { convicted := true } == 14500
#guard minFineCents { convicted := true, otherSectionPunishmentApplies := true } == 0
#guard maxFineCents { convicted := true } == 100000
#guard maxFineCents { convicted := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- highway, willful (P01): highway with willful disregard
#guard (isRecklessDriving {place := Place.highway, willfulOrWantonDisregard := true} == true)

-- parking facility, willful (P02): offstreet parking facility
#guard (isRecklessDriving {place := Place.offstreetParkingFacility, willfulOrWantonDisregard := true} == true)

-- elsewhere, willful (P01 P02): neither highway nor facility
#guard (isRecklessDriving {place := Place.other, willfulOrWantonDisregard := true} == false)

-- highway, no disregard (P01): needs willful or wanton disregard
#guard (isRecklessDriving {place := Place.highway, willfulOrWantonDisregard := false} == false)

-- parking facility, no disregard (P02): needs willful or wanton disregard
#guard (isRecklessDriving {place := Place.offstreetParkingFacility} == false)

-- default (P01): no disregard
#guard (isRecklessDriving {} == false)

-- jail max convicted (P03): not more than 90 days
#guard (maxJailDays {willfulOrWantonDisregard := true, convicted := true} == 90)

-- min fine convicted (P03): $145
#guard (minFineCents {willfulOrWantonDisregard := true, convicted := true} == 14500)

-- max fine convicted (P03): $1,000
#guard (maxFineCents {willfulOrWantonDisregard := true, convicted := true} == 100000)

-- jail other section (P03): other section governs
#guard (maxJailDays {willfulOrWantonDisregard := true, convicted := true, otherSectionPunishmentApplies := true} == 0)

-- min fine other section (P03): other section governs
#guard (minFineCents {willfulOrWantonDisregard := true, convicted := true, otherSectionPunishmentApplies := true} == 0)

-- max fine other section (P03): other section governs
#guard (maxFineCents {willfulOrWantonDisregard := true, convicted := true, otherSectionPunishmentApplies := true} == 0)

-- jail not convicted (P03): not convicted
#guard (maxJailDays {willfulOrWantonDisregard := true, convicted := false} == 0)

-- min fine not convicted (P03): not convicted
#guard (minFineCents {willfulOrWantonDisregard := true} == 0)

-- max fine not convicted (P03): not convicted
#guard (maxFineCents {willfulOrWantonDisregard := true} == 0)

-- convicted in parking facility (P02 P03): same punishment
#guard (maxJailDays {place := Place.offstreetParkingFacility, willfulOrWantonDisregard := true, convicted := true} == 90)

end CaliforniaLaw.VEH.S23103
