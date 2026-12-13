/-!
# Code of Civil Procedure § 416.60

Status: **passed**

## The law

Stats. 1972, Ch. 579. In force from between 1972-01-01 and 1974-01-01 (exact day not in files).

**P01** A summons may be served on a minor by delivering a copy of the summons and of the complaint to his parent, guardian, conservator, or similar fiduciary, or, if no such person can be found with reasonable diligence, to any person having the care or control of such minor or with whom he resides or by whom he is employed, and to the minor if he is at least 12 years of age.
-/

/-!
## Choices made where the text is open

- "and to the minor if he is at least 12": read as an additional delivery required on top of the fiduciary or care-person delivery, not an alternative. Please confirm.
- Whether delivery to a care person is valid when a fiduciary could have been found is not allowed here (fiduciary required). Whether a fiduciary delivery is also valid when none "could be found" is accepted.
- Whether the "reasonable diligence" fact is true is left to the court; the model takes it from the header flag.
- Deliveries may be one copy each of summons and complaint; the header does not separate them, so both are assumed delivered.
- Delivery to a parent/guardian when the facts also say no such person could be found with reasonable diligence (contradictory facts; outcome not fixed by the text).
-/

/-!
## Points a checker marked as unclear or missing

- Delivery of both the summons and the complaint is assumed in each deliveredTo entry. There is no separate flag for delivering only one of them.
-/

namespace CaliforniaLaw.CCP.S416_60

/-- A person to whom papers were delivered (P01). -/
inductive Recipient where
  /-- The minor's parent, guardian, conservator, or similar fiduciary. -/
  | parentGuardianFiduciary
  /-- A person having care or control of the minor, with whom the minor resides, or by whom the minor is employed. -/
  | careResidenceOrEmployer
  /-- The minor. -/
  | minor
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one attempted service of summons and complaint on a minor (P01). -/
structure Case where
  /-- P01: everyone to whom copies of the summons and complaint were delivered. -/
  deliveredTo : List Recipient := []
  /-- P01: a parent, guardian, conservator, or similar fiduciary could be found with reasonable diligence. -/
  fiduciaryFoundWithReasonableDiligence : Bool := true
  /-- P01: age of the minor in whole years. -/
  minorAgeYears : Nat := 0
  deriving DecidableEq, Repr

-- "by delivering a copy of the summons and of the complaint to his parent, guardian, conservator, or
-- similar fiduciary, or, if no such person can be found with reasonable diligence, to any person
-- having the care or control of such minor or with whom he resides or by whom he is employed"
-- If a fiduciary can be found, delivery to the fiduciary is required; otherwise a care/residence/
-- employer recipient suffices (a fiduciary delivery also suffices).
def fiduciaryRequirementMet (c : Case) : Bool :=
  if c.fiduciaryFoundWithReasonableDiligence then
    c.deliveredTo.contains Recipient.parentGuardianFiduciary
  else
    c.deliveredTo.contains Recipient.parentGuardianFiduciary
      || c.deliveredTo.contains Recipient.careResidenceOrEmployer

/-- 1 if the delivery is valid service on the minor under this section, else 0. Does NOT cover other methods of service. -/
-- "and to the minor if he is at least 12 years of age." Age 12 exactly requires delivery to the minor.
def validServiceOnMinor (c : Case) : Nat :=
  if fiduciaryRequirementMet c && (decide (c.minorAgeYears < 12) || c.deliveredTo.contains Recipient.minor)
  then 1 else 0

#guard validServiceOnMinor { deliveredTo := [Recipient.parentGuardianFiduciary], minorAgeYears := 11 } == 1
#guard validServiceOnMinor { deliveredTo := [Recipient.parentGuardianFiduciary], minorAgeYears := 12 } == 0
#guard validServiceOnMinor { deliveredTo := [Recipient.parentGuardianFiduciary, Recipient.minor], minorAgeYears := 12 } == 1
#guard validServiceOnMinor { deliveredTo := [Recipient.parentGuardianFiduciary, Recipient.minor], minorAgeYears := 13 } == 1
#guard validServiceOnMinor { deliveredTo := [Recipient.careResidenceOrEmployer], minorAgeYears := 5 } == 0
#guard validServiceOnMinor { deliveredTo := [Recipient.careResidenceOrEmployer], minorAgeYears := 5, fiduciaryFoundWithReasonableDiligence := false } == 1
#guard validServiceOnMinor { deliveredTo := [Recipient.careResidenceOrEmployer], minorAgeYears := 12, fiduciaryFoundWithReasonableDiligence := false } == 0
#guard validServiceOnMinor { deliveredTo := [Recipient.careResidenceOrEmployer, Recipient.minor], minorAgeYears := 14, fiduciaryFoundWithReasonableDiligence := false } == 1
#guard validServiceOnMinor { deliveredTo := [Recipient.other], minorAgeYears := 5, fiduciaryFoundWithReasonableDiligence := false } == 0
#guard validServiceOnMinor { deliveredTo := [Recipient.minor], minorAgeYears := 5 } == 0
#guard validServiceOnMinor {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- parent, minor age 5 (P01): delivery to parent; minor under 12
#guard (validServiceOnMinor {deliveredTo := [Recipient.parentGuardianFiduciary], minorAgeYears := 5} == 1)

-- parent only, minor age 11 (P01): under 12, no delivery to minor needed
#guard (validServiceOnMinor {deliveredTo := [Recipient.parentGuardianFiduciary], minorAgeYears := 11} == 1)

-- parent only, minor age 12 (P01): at least 12: must also deliver to minor
#guard (validServiceOnMinor {deliveredTo := [Recipient.parentGuardianFiduciary], minorAgeYears := 12} == 0)

-- parent and minor, age 12 (P01): both delivered
#guard (validServiceOnMinor {deliveredTo := [Recipient.parentGuardianFiduciary, Recipient.minor], minorAgeYears := 12} == 1)

-- minor and parent, age 13 (P01): both delivered, order irrelevant
#guard (validServiceOnMinor {deliveredTo := [Recipient.minor, Recipient.parentGuardianFiduciary], minorAgeYears := 13} == 1)

-- minor only, age 15 (P01): parent or substitute also required
#guard (validServiceOnMinor {deliveredTo := [Recipient.minor], minorAgeYears := 15} == 0)

-- minor only, age 5 (P01): parent or substitute required
#guard (validServiceOnMinor {deliveredTo := [Recipient.minor], minorAgeYears := 5} == 0)

-- caretaker when parent findable (P01): caretaker only if no parent can be found
#guard (validServiceOnMinor {deliveredTo := [Recipient.careResidenceOrEmployer], fiduciaryFoundWithReasonableDiligence := true, minorAgeYears := 5} == 0)

-- caretaker when parent not findable, age 5 (P01): substitute recipient allowed
#guard (validServiceOnMinor {deliveredTo := [Recipient.careResidenceOrEmployer], fiduciaryFoundWithReasonableDiligence := false, minorAgeYears := 5} == 1)

-- caretaker and minor, not findable, age 12 (P01): substitute plus minor at 12
#guard (validServiceOnMinor {deliveredTo := [Recipient.careResidenceOrEmployer, Recipient.minor], fiduciaryFoundWithReasonableDiligence := false, minorAgeYears := 12} == 1)

-- caretaker only, not findable, age 12 (P01): minor 12 must also be served
#guard (validServiceOnMinor {deliveredTo := [Recipient.careResidenceOrEmployer], fiduciaryFoundWithReasonableDiligence := false, minorAgeYears := 12} == 0)

-- caretaker only, not findable, age 11 (P01): under 12
#guard (validServiceOnMinor {deliveredTo := [Recipient.careResidenceOrEmployer], fiduciaryFoundWithReasonableDiligence := false, minorAgeYears := 11} == 1)

-- other person only (P01): not a listed recipient
#guard (validServiceOnMinor {deliveredTo := [Recipient.other], minorAgeYears := 5} == 0)

-- nobody (P01): no delivery
#guard (validServiceOnMinor {deliveredTo := [], minorAgeYears := 5} == 0)

-- other and parent, age 3 (P01): parent received
#guard (validServiceOnMinor {deliveredTo := [Recipient.other, Recipient.parentGuardianFiduciary], minorAgeYears := 3} == 1)

-- caretaker, parent, minor, age 14 (P01): parent and minor received
#guard (validServiceOnMinor {deliveredTo := [Recipient.careResidenceOrEmployer, Recipient.parentGuardianFiduciary, Recipient.minor], minorAgeYears := 14} == 1)

-- caretaker and minor, parent findable, age 14 (P01): caretaker not allowed when parent can be found
#guard (validServiceOnMinor {deliveredTo := [Recipient.careResidenceOrEmployer, Recipient.minor], fiduciaryFoundWithReasonableDiligence := true, minorAgeYears := 14} == 0)

-- other and minor, age 14 (P01): no parent or substitute
#guard (validServiceOnMinor {deliveredTo := [Recipient.other, Recipient.minor], minorAgeYears := 14} == 0)

end CaliforniaLaw.CCP.S416_60
