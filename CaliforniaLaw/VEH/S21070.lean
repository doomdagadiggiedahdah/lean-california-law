/-!
# Vehicle Code § 21070

Status: **passed**

## The law

Stats. 2006, Ch. 898, Sec. 3 (SB 1021, 2005-06 session). In force from 2007-01-01.

**P01** Notwithstanding any other provision of law, a driver who violates any provision of this division, that is punishable as an infraction, and as a result of that violation proximately causes bodily injury or great bodily injury, as defined in Section 12022.7 of the Penal Code, to another person is guilty of the public offense of unsafe operation of a motor vehicle with bodily injury or great bodily injury.

**P02** That violation is punishable as an infraction pursuant to Section 42001.19.
-/

/-!
## Choices made where the text is open

- "Notwithstanding any other provision of law" is not modelled: the section does not say which other provisions it overrides. Read as having no effect on the four conditions.
- Whether the injury must meet the Penal Code 12022.7 definition for plain "bodily injury", or only for "great bodily injury", is unclear. The header gives one yes/no, so it is taken as given.
-/

/-!
## Points a checker marked as unclear or missing

- 'bodily injury or great bodily injury' is folded into one Bool. This is fair because either one satisfies P01 and the result is the same.
- the facts are independent Bools, so they cannot express a case with several violations where the infraction violation is not the one that caused the injury, e.g. a misdemeanor violation caused the injury and a separate infraction did not. P01 needs the injury to result from 'that violation', the infraction. The code relies on the user to set the fields consistently for one single violation.
-/

namespace CaliforniaLaw.VEH.S21070

/-- Facts about one driver and one incident (VEH 21070). -/
structure Case where
  /-- The person was a driver at the time (P01). -/
  wasDriver : Bool := false
  /-- The driver violated a provision of this division of the Vehicle Code (P01). -/
  violatedDivisionProvision : Bool := false
  /-- That violation is punishable as an infraction (P01). -/
  violationIsInfraction : Bool := false
  /-- The violation proximately caused bodily injury, or great bodily injury as defined
  in Penal Code 12022.7, to another person (P01). Injury only to the driver does not count. -/
  proximatelyCausedInjuryToAnother : Bool := false
  deriving DecidableEq, Repr

/-- True if the driver is guilty of the offense of unsafe operation of a motor vehicle
with bodily injury or great bodily injury. The punishment is an infraction under Section
42001.19 (not covered here). -/
-- "a driver who violates any provision of this division, that is punishable as an
-- infraction, and as a result of that violation proximately causes bodily injury or great
-- bodily injury ... to another person is guilty of the public offense of unsafe operation
-- of a motor vehicle with bodily injury or great bodily injury."
-- All four conditions are required (conjunction).
def guiltyOfUnsafeOperationWithInjury (c : Case) : Bool :=
  c.wasDriver && c.violatedDivisionProvision && c.violationIsInfraction
    && c.proximatelyCausedInjuryToAnother

#guard guiltyOfUnsafeOperationWithInjury
  { wasDriver := true, violatedDivisionProvision := true, violationIsInfraction := true,
    proximatelyCausedInjuryToAnother := true } == true
#guard guiltyOfUnsafeOperationWithInjury
  { wasDriver := true, violatedDivisionProvision := true, violationIsInfraction := true,
    proximatelyCausedInjuryToAnother := false } == false
#guard guiltyOfUnsafeOperationWithInjury
  { wasDriver := true, violatedDivisionProvision := true, violationIsInfraction := false,
    proximatelyCausedInjuryToAnother := true } == false
#guard guiltyOfUnsafeOperationWithInjury
  { wasDriver := true, violatedDivisionProvision := false, violationIsInfraction := true,
    proximatelyCausedInjuryToAnother := true } == false
#guard guiltyOfUnsafeOperationWithInjury
  { wasDriver := false, violatedDivisionProvision := true, violationIsInfraction := true,
    proximatelyCausedInjuryToAnother := true } == false
#guard guiltyOfUnsafeOperationWithInjury {} == false
#guard guiltyOfUnsafeOperationWithInjury { wasDriver := true } == false
#guard guiltyOfUnsafeOperationWithInjury
  { violatedDivisionProvision := true, violationIsInfraction := true,
    proximatelyCausedInjuryToAnother := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements (P01): driver, infraction violation, proximately caused injury to another
#guard (guiltyOfUnsafeOperationWithInjury { wasDriver := true, violatedDivisionProvision := true, violationIsInfraction := true, proximatelyCausedInjuryToAnother := true } == true)

-- not a driver (P01): applies to a driver
#guard (guiltyOfUnsafeOperationWithInjury { wasDriver := false, violatedDivisionProvision := true, violationIsInfraction := true, proximatelyCausedInjuryToAnother := true } == false)

-- no violation (P01): needs a violation of the division
#guard (guiltyOfUnsafeOperationWithInjury { wasDriver := true, violatedDivisionProvision := false, violationIsInfraction := true, proximatelyCausedInjuryToAnother := true } == false)

-- violation not an infraction (P01): violation must be punishable as an infraction
#guard (guiltyOfUnsafeOperationWithInjury { wasDriver := true, violatedDivisionProvision := true, violationIsInfraction := false, proximatelyCausedInjuryToAnother := true } == false)

-- no injury to another (P01): must proximately cause injury to another person
#guard (guiltyOfUnsafeOperationWithInjury { wasDriver := true, violatedDivisionProvision := true, violationIsInfraction := true, proximatelyCausedInjuryToAnother := false } == false)

-- nothing (P01): no element
#guard (guiltyOfUnsafeOperationWithInjury {} == false)

-- injury only (P01): no driver, no violation
#guard (guiltyOfUnsafeOperationWithInjury { proximatelyCausedInjuryToAnother := true } == false)

-- driver with injury but no violation (P01): injury must result from an infraction violation
#guard (guiltyOfUnsafeOperationWithInjury { wasDriver := true, proximatelyCausedInjuryToAnother := true } == false)

-- driver infraction violation no injury (P01): no injury
#guard (guiltyOfUnsafeOperationWithInjury { wasDriver := true, violatedDivisionProvision := true, violationIsInfraction := true } == false)

-- non-infraction violation, no injury (P01): two elements missing
#guard (guiltyOfUnsafeOperationWithInjury { wasDriver := true, violatedDivisionProvision := true } == false)

-- non-driver infraction no injury (P01): not driver, no injury
#guard (guiltyOfUnsafeOperationWithInjury { violatedDivisionProvision := true, violationIsInfraction := true } == false)

-- all elements via decide (P01 P02): guilty; punishment is separate
#guard (decide (guiltyOfUnsafeOperationWithInjury { wasDriver := true, violatedDivisionProvision := true, violationIsInfraction := true, proximatelyCausedInjuryToAnother := true } = true))

end CaliforniaLaw.VEH.S21070
