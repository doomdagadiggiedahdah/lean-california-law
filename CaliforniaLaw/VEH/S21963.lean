/-!
# Vehicle Code § 21963

Status: **passed**

## The law

Stats. 1993, Ch. 1149, Sec. 7 (AB 1419, 1993-94 session). In force from 1994-01-01.

**P01** A totally or partially blind pedestrian who is carrying a predominantly white cane (with or without a red tip), or using a guide dog, shall have the right-of-way, and the driver of any vehicle approaching this pedestrian, who fails to yield the right-of-way, or to take all reasonably necessary precautions to avoid injury to this blind pedestrian, is guilty of a misdemeanor, punishable by imprisonment in the county jail not exceeding six months, or by a fine of not less than five hundred dollars ($500) nor more than one thousand dollars ($1,000), or both.

**P02** This section shall not preclude prosecution under any other applicable provision of law.
-/

/-!
## Choices made where the text is open

- "fails to yield the right-of-way, or to take all reasonably necessary precautions": I read this as guilty if the driver failed to yield OR failed to take the precautions (header agrees).
- Whether a cane is "predominantly white" and whether precautions were "reasonably necessary" are left to the court; the rules take them as given facts.
- Header gap: the section gives no facts for where the pedestrian is (crossing or not); none is modelled.
-/

/-!
## Points a checker marked as unclear or missing

- the 1994-01-01 date gate comes from the header, not from the section text. It only affects pre-1994 incidents.
- there is no flag for whether the cane is 'predominantly white'. carryingWhiteCane bundles it, so a cane that is not predominantly white has to be entered as false by the user.
-/

namespace CaliforniaLaw.VEH.S21963

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 1995. -/
  year : Nat := 1994
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one driver and one pedestrian encounter (P01). -/
structure Case where
  /-- Date of the incident. This version of the section applies only on or after 1994-01-01 (header). -/
  incidentDate : Date := {}
  /-- The pedestrian is totally or partially blind (P01). -/
  pedestrianBlind : Bool := false
  /-- The pedestrian is carrying a predominantly white cane, with or without a red tip (P01). -/
  carryingWhiteCane : Bool := false
  /-- The pedestrian is using a guide dog (P01). -/
  usingGuideDog : Bool := false
  /-- The driver's vehicle was approaching this pedestrian (P01). If false, the driver is not covered. -/
  driverApproaching : Bool := false
  /-- The driver yielded the right-of-way to the pedestrian (P01). Meaningful only if approaching. -/
  driverYielded : Bool := false
  /-- The driver took all reasonably necessary precautions to avoid injury to the pedestrian (P01).
      Meaningful only if approaching. -/
  driverTookPrecautions : Bool := false
  deriving DecidableEq, Repr

/-- True if the driver is guilty of the misdemeanor under this section: incident on/after 1994-01-01,
    blind pedestrian with white cane or guide dog, driver approaching, and the driver failed to yield OR
    failed to take all reasonably necessary precautions. Does NOT cover prosecution under other
    provisions of law (P02). -/
/- P01: "A totally or partially blind pedestrian who is carrying a predominantly white cane (with or without a red tip),
   or using a guide dog, shall have the right-of-way, and the driver of any vehicle approaching this pedestrian, who fails
   to yield the right-of-way, or to take all reasonably necessary precautions to avoid injury to this blind pedestrian,
   is guilty of a misdemeanor" -/
def driverGuilty (c : Case) : Bool :=
  decide (c.incidentDate.year ≥ 1994) && c.pedestrianBlind &&
  (c.carryingWhiteCane || c.usingGuideDog) && c.driverApproaching &&
  (!c.driverYielded || !c.driverTookPrecautions)

/-- Minimum fine in cents ($500 = 50000) if guilty and a fine is imposed; 0 if not guilty. A fine is
    an alternative or addition to jail (P01). -/
/- P01: "a fine of not less than five hundred dollars ($500)" -/
def minFineCents (c : Case) : Nat := if driverGuilty c then 50000 else 0

/-- Maximum fine in cents ($1,000 = 100000) if guilty; 0 if not guilty. -/
/- P01: "nor more than one thousand dollars ($1,000)" -/
def maxFineCents (c : Case) : Nat := if driverGuilty c then 100000 else 0

/-- Maximum county jail term in months (six) if guilty; 0 if not guilty. -/
/- P01: "imprisonment in the county jail not exceeding six months" -/
def maxJailMonths (c : Case) : Nat := if driverGuilty c then 6 else 0

def baseGuilty : Case := { pedestrianBlind := true, carryingWhiteCane := true, driverApproaching := true }

#guard driverGuilty baseGuilty = true
#guard driverGuilty { baseGuilty with driverYielded := true, driverTookPrecautions := true } = false
#guard driverGuilty { baseGuilty with driverYielded := true, driverTookPrecautions := false } = true
#guard driverGuilty { baseGuilty with driverYielded := false, driverTookPrecautions := true } = true
#guard driverGuilty { baseGuilty with incidentDate := { year := 1993, month := 12, day := 31 } } = false
#guard driverGuilty { baseGuilty with incidentDate := { year := 1994, month := 1, day := 1 } } = true
#guard driverGuilty { baseGuilty with carryingWhiteCane := false } = false
#guard driverGuilty { baseGuilty with carryingWhiteCane := false, usingGuideDog := true } = true
#guard driverGuilty { baseGuilty with driverApproaching := false } = false
#guard driverGuilty { baseGuilty with pedestrianBlind := false } = false
#guard minFineCents baseGuilty = 50000
#guard maxFineCents baseGuilty = 100000
#guard maxJailMonths baseGuilty = 6
#guard minFineCents {} = 0 && maxFineCents {} = 0 && maxJailMonths {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- guilty: cane, neither yield nor precautions (P01): failed to yield
#guard (driverGuilty {incidentDate := {year := 1994, month := 1, day := 1}, pedestrianBlind := true, carryingWhiteCane := true, driverApproaching := true} == true)

-- yielded, no precautions (P01): failed to take all reasonably necessary precautions
#guard (driverGuilty {pedestrianBlind := true, carryingWhiteCane := true, driverApproaching := true, driverYielded := true, driverTookPrecautions := false} == true)

-- precautions, did not yield (P01): failed to yield
#guard (driverGuilty {pedestrianBlind := true, carryingWhiteCane := true, driverApproaching := true, driverYielded := false, driverTookPrecautions := true} == true)

-- yielded and precautions (P01): did both
#guard (driverGuilty {pedestrianBlind := true, carryingWhiteCane := true, driverApproaching := true, driverYielded := true, driverTookPrecautions := true} == false)

-- not blind (P01): must be a blind pedestrian
#guard (driverGuilty {pedestrianBlind := false, carryingWhiteCane := true, driverApproaching := true} == false)

-- blind, no cane or dog (P01): needs white cane or guide dog
#guard (driverGuilty {pedestrianBlind := true, carryingWhiteCane := false, usingGuideDog := false, driverApproaching := true} == false)

-- guide dog (P01): guide dog qualifies
#guard (driverGuilty {pedestrianBlind := true, usingGuideDog := true, driverApproaching := true} == true)

-- cane and dog (P01): no precautions taken
#guard (driverGuilty {pedestrianBlind := true, carryingWhiteCane := true, usingGuideDog := true, driverApproaching := true, driverYielded := true} == true)

-- not approaching (P01): driver must be approaching
#guard (driverGuilty {pedestrianBlind := true, carryingWhiteCane := true, driverApproaching := false} == false)

-- before effective date (P01): this version in force from 1994-01-01
#guard (driverGuilty {incidentDate := {year := 1993, month := 12, day := 31}, pedestrianBlind := true, carryingWhiteCane := true, driverApproaching := true} == false)

-- day after effective date (P01): in force
#guard (driverGuilty {incidentDate := {year := 1994, month := 1, day := 2}, pedestrianBlind := true, carryingWhiteCane := true, driverApproaching := true} == true)

-- min fine guilty (P01): not less than $500
#guard (minFineCents {pedestrianBlind := true, carryingWhiteCane := true, driverApproaching := true} == 50000)

-- max fine guilty (P01): not more than $1,000
#guard (maxFineCents {pedestrianBlind := true, carryingWhiteCane := true, driverApproaching := true} == 100000)

-- max jail guilty (P01): not exceeding six months
#guard (maxJailMonths {pedestrianBlind := true, usingGuideDog := true, driverApproaching := true} == 6)

-- min fine not guilty (P01): not guilty
#guard (minFineCents {pedestrianBlind := true, carryingWhiteCane := true, driverApproaching := true, driverYielded := true, driverTookPrecautions := true} == 0)

-- max fine not guilty (P01): not guilty
#guard (maxFineCents {pedestrianBlind := false, carryingWhiteCane := true, driverApproaching := true} == 0)

-- max jail not guilty (date) (P01): before effective date
#guard (maxJailMonths {incidentDate := {year := 1993, month := 12, day := 31}, pedestrianBlind := true, carryingWhiteCane := true, driverApproaching := true} == 0)

end CaliforniaLaw.VEH.S21963
