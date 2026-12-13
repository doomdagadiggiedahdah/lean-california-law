/-!
# Vehicle Code § 23104

Status: **passed**

## The law

Stats. 2011, Ch. 15, Sec. 609 (AB 109, 2011-12 session). In force from 2011-10-01.

**P01** (a) Except as provided in subdivision (b), whenever reckless driving of a vehicle proximately causes bodily injury to a person other than the driver, the person driving the vehicle shall, upon conviction thereof, be punished by imprisonment in the county jail for not less than 30 days nor more than six months or by a fine of not less than two hundred twenty dollars ($220) nor more than one thousand dollars ($1,000), or by both the fine and imprisonment.

**P02** (b) A person convicted of reckless driving that proximately causes great bodily injury, as defined in Section 12022.7 of the Penal Code, to a person other than the driver, who previously has been convicted of a violation of Section
23103, 23104, 23105, 23109, 23109.1, 23152, or 23153, shall be punished by imprisonment pursuant to subdivision (h) of Section 1170 of the Penal Code, by imprisonment in the county jail for not less than 30 days nor more than six months or by a fine of not less than two hundred twenty dollars ($220) nor more than one thousand dollars ($1,000) or by both the fine and imprisonment.
-/

/-!
## Choices made where the text is open

- P01/P02: "imprisonment ... or a fine ... or both" lets the court choose; the functions give only the allowed range of each, not which penalty is imposed.
- P02: the Penal Code 1170(h) imprisonment alternative is not modelled (header excludes it); its length is outside this section.
- P02: great bodily injury with a prior conviction is treated as enough for the section to apply even if causedBodilyInjuryToOther is false. Please confirm.
- P02: (b) repeats the same jail and fine range as (a), so (b) changes only the added 1170(h) option. Confirm this is intended.
- Whether a prior conviction under the listed sections must come before the present offence, or before the present conviction, is not stated.
- A case marked great bodily injury but with `causedBodilyInjuryToOther := false` (inconsistent facts): left out.
-/

/-!
## Points a checker marked as unclear or missing

- subdivisionBApplies does not require causedBodilyInjuryToOther. The injuryIsGreatBodilyInjury field is documented as great bodily injury to a person other than the driver, so in a consistent fact pattern the result is the same.
- subdivision (b) adds imprisonment under Penal Code 1170(h) as an option, which (a) does not have. The code has no output for this, so the difference between (a) and (b) punishment cannot be observed. Every jail and fine number the code does output (30 days, 6 months, $220, $1,000) is correct for both subdivisions.
-/

namespace CaliforniaLaw.VEH.S23104

/-- Facts about a person convicted of reckless driving (VEH 23104). -/
structure Case where
  /-- P01: the person was convicted of reckless driving. -/
  convictedOfRecklessDriving : Bool := false
  /-- P01: the reckless driving proximately caused bodily injury to a person other than the driver. -/
  causedBodilyInjuryToOther : Bool := false
  /-- P02: the injury is great bodily injury as defined in Penal Code 12022.7 (to a person other than the driver). -/
  injuryIsGreatBodilyInjury : Bool := false
  /-- P02: the person previously was convicted of a violation of Section 23103, 23104, 23105, 23109, 23109.1, 23152, or 23153. -/
  hasPriorListedConviction : Bool := false
  deriving DecidableEq, Repr

-- (a) "whenever reckless driving of a vehicle proximately causes bodily injury to a person
-- other than the driver, the person driving the vehicle shall, upon conviction thereof, be punished ..."
-- (b) "A person convicted of reckless driving that proximately causes great bodily injury ... who
-- previously has been convicted of a violation of Section 23103, 23104, ..."
-- Both subdivisions carry the same jail and fine range, so the numbers are the same
-- whichever one applies. Reading: (b) applies on conviction + great bodily injury + prior.
def subdivisionAApplies (c : Case) : Bool :=
  c.convictedOfRecklessDriving && c.causedBodilyInjuryToOther

def subdivisionBApplies (c : Case) : Bool :=
  c.convictedOfRecklessDriving && c.injuryIsGreatBodilyInjury && c.hasPriorListedConviction

def sectionPunishes (c : Case) : Bool :=
  subdivisionAApplies c || subdivisionBApplies c

/-- Minimum county jail term in days (P01, P02); none if this section's punishment does not apply. Does NOT cover the Penal Code 1170(h) imprisonment alternative in P02. -/
-- "imprisonment in the county jail for not less than 30 days"
def minJailDays (c : Case) : Option Nat :=
  if sectionPunishes c then some 30 else none

/-- Maximum county jail term in months (six months) (P01, P02); none if not applicable. Does NOT cover the Penal Code 1170(h) alternative. -/
-- "nor more than six months"
def maxJailMonths (c : Case) : Option Nat :=
  if sectionPunishes c then some 6 else none

/-- Minimum fine in cents (22000) (P01, P02); none if not applicable. -/
-- "a fine of not less than two hundred twenty dollars ($220)"
def minFineCents (c : Case) : Option Nat :=
  if sectionPunishes c then some 22000 else none

/-- Maximum fine in cents (100000) (P01, P02); none if not applicable. -/
-- "nor more than one thousand dollars ($1,000)"
def maxFineCents (c : Case) : Option Nat :=
  if sectionPunishes c then some 100000 else none

#guard minJailDays ({} : Case) = none
#guard minJailDays ({ convictedOfRecklessDriving := true, causedBodilyInjuryToOther := true } : Case) = some 30
#guard minJailDays ({ convictedOfRecklessDriving := true } : Case) = none
#guard minJailDays ({ causedBodilyInjuryToOther := true } : Case) = none
#guard maxJailMonths ({ convictedOfRecklessDriving := true, causedBodilyInjuryToOther := true } : Case) = some 6
#guard minFineCents ({ convictedOfRecklessDriving := true, causedBodilyInjuryToOther := true } : Case) = some 22000
#guard maxFineCents ({ convictedOfRecklessDriving := true, causedBodilyInjuryToOther := true } : Case) = some 100000
#guard maxFineCents ({ convictedOfRecklessDriving := true, injuryIsGreatBodilyInjury := true, hasPriorListedConviction := true } : Case) = some 100000
#guard maxFineCents ({ convictedOfRecklessDriving := true, injuryIsGreatBodilyInjury := true } : Case) = none
#guard minFineCents ({ convictedOfRecklessDriving := true, hasPriorListedConviction := true } : Case) = none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- (a) bodily injury: min jail 30 days (P01): not less than 30 days
#guard (minJailDays {convictedOfRecklessDriving := true, causedBodilyInjuryToOther := true} == some 30)

-- (a) bodily injury: max jail 6 months (P01): nor more than six months
#guard (maxJailMonths {convictedOfRecklessDriving := true, causedBodilyInjuryToOther := true} == some 6)

-- (a) bodily injury: min fine $220 (P01): not less than $220
#guard (minFineCents {convictedOfRecklessDriving := true, causedBodilyInjuryToOther := true} == some 22000)

-- (a) bodily injury: max fine $1,000 (P01): nor more than $1,000
#guard (maxFineCents {convictedOfRecklessDriving := true, causedBodilyInjuryToOther := true} == some 100000)

-- not convicted: no punishment (P01): punished upon conviction
#guard (minJailDays {convictedOfRecklessDriving := false, causedBodilyInjuryToOther := true} == (none : Option Nat))

-- not convicted: no max fine (P01): punished upon conviction
#guard (maxFineCents {convictedOfRecklessDriving := false, causedBodilyInjuryToOther := true} == (none : Option Nat))

-- convicted, no injury: section does not apply (jail) (P01): requires bodily injury to another
#guard (maxJailMonths {convictedOfRecklessDriving := true, causedBodilyInjuryToOther := false} == (none : Option Nat))

-- convicted, no injury: section does not apply (fine) (P01): requires bodily injury to another
#guard (minFineCents {convictedOfRecklessDriving := true, causedBodilyInjuryToOther := false} == (none : Option Nat))

-- defaults: nothing applies (P01): no conviction, no injury
#guard (minJailDays {} == (none : Option Nat))

-- (b) GBI with prior: min jail 30 days (P02): (b) county jail not less than 30 days
#guard (minJailDays {convictedOfRecklessDriving := true, causedBodilyInjuryToOther := true, injuryIsGreatBodilyInjury := true, hasPriorListedConviction := true} == some 30)

-- (b) GBI with prior: max jail 6 months (P02): (b) nor more than six months
#guard (maxJailMonths {convictedOfRecklessDriving := true, causedBodilyInjuryToOther := true, injuryIsGreatBodilyInjury := true, hasPriorListedConviction := true} == some 6)

-- (b) GBI with prior: min fine $220 (P02): (b) fine not less than $220
#guard (minFineCents {convictedOfRecklessDriving := true, causedBodilyInjuryToOther := true, injuryIsGreatBodilyInjury := true, hasPriorListedConviction := true} == some 22000)

-- (b) GBI with prior: max fine $1,000 (P02): (b) nor more than $1,000
#guard (maxFineCents {convictedOfRecklessDriving := true, causedBodilyInjuryToOther := true, injuryIsGreatBodilyInjury := true, hasPriorListedConviction := true} == some 100000)

-- GBI without prior: falls to (a), min jail 30 (P01 P02): (b) needs prior; (a) applies
#guard (minJailDays {convictedOfRecklessDriving := true, causedBodilyInjuryToOther := true, injuryIsGreatBodilyInjury := true, hasPriorListedConviction := false} == some 30)

-- GBI without prior: max fine $1,000 (P01 P02): (a)
#guard (maxFineCents {convictedOfRecklessDriving := true, causedBodilyInjuryToOther := true, injuryIsGreatBodilyInjury := true, hasPriorListedConviction := false} == some 100000)

-- prior but ordinary injury: (a), min fine $220 (P01 P02): (b) needs GBI; (a) applies
#guard (minFineCents {convictedOfRecklessDriving := true, causedBodilyInjuryToOther := true, injuryIsGreatBodilyInjury := false, hasPriorListedConviction := true} == some 22000)

-- prior but ordinary injury: max jail 6 months (P01 P02): (a)
#guard (maxJailMonths {convictedOfRecklessDriving := true, causedBodilyInjuryToOther := true, injuryIsGreatBodilyInjury := false, hasPriorListedConviction := true} == some 6)

-- prior, not convicted now: none (P01 P02): both subdivisions require a conviction
#guard (maxJailMonths {convictedOfRecklessDriving := false, causedBodilyInjuryToOther := true, injuryIsGreatBodilyInjury := true, hasPriorListedConviction := true} == (none : Option Nat))

end CaliforniaLaw.VEH.S23104
