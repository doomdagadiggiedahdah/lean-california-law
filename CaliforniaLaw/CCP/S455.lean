/-!
# Code of Civil Procedure § 455

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** In an action for the recovery of real property, it must be described in the complaint with such certainty as to enable an officer, upon execution, to identify it.
-/

/-!
## Choices made where the text is open

- "Such certainty as to enable an officer, upon execution, to identify it" is a court judgment; it is taken as given in one yes/no field.
- I required both that the property is described and that the description enables identification. Confirm.
- The enactment date is only known to be between 1872-01-01 and 1874-01-01; not used.
-/

/-!
## Points a checker marked as unclear or missing

- Whether the description is certain enough is a single Bool left to the facts. That is a fair modelling of a judgment call.
-/

namespace CaliforniaLaw.CCP.S455

/-- Facts about one complaint (CCP 455). -/
structure Case where
  /-- The action is one for the recovery of real property (P01). -/
  isActionForRecoveryOfRealProperty : Bool := false
  /-- The complaint describes the property (P01). -/
  propertyDescribedInComplaint : Bool := false
  /-- The description is certain enough to enable an officer, upon execution, to identify the property. This is a judgment left to the court, so it is one yes/no field (P01). -/
  descriptionEnablesOfficerToIdentify : Bool := false
  deriving DecidableEq, Repr

/-- True if the complaint meets the description requirement of this section (P01). True when it is not an action for recovery of real property. Does NOT cover any other pleading requirement. -/
/- "In an action for the recovery of real property, it must be described in the complaint with
   such certainty as to enable an officer, upon execution, to identify it."
   Both the description and its certainty are required; vacuously met for other actions. -/
def descriptionRequirementMet (c : Case) : Bool :=
  !c.isActionForRecoveryOfRealProperty
    || (c.propertyDescribedInComplaint && c.descriptionEnablesOfficerToIdentify)

#guard descriptionRequirementMet {} == true
#guard descriptionRequirementMet { isActionForRecoveryOfRealProperty := true } == false
#guard descriptionRequirementMet { isActionForRecoveryOfRealProperty := true, propertyDescribedInComplaint := true } == false
#guard descriptionRequirementMet { isActionForRecoveryOfRealProperty := true, propertyDescribedInComplaint := true, descriptionEnablesOfficerToIdentify := true } == true
#guard descriptionRequirementMet { isActionForRecoveryOfRealProperty := true, descriptionEnablesOfficerToIdentify := true } == false
#guard descriptionRequirementMet { propertyDescribedInComplaint := true } == true
#guard descriptionRequirementMet { descriptionEnablesOfficerToIdentify := true } == true
#guard descriptionRequirementMet { propertyDescribedInComplaint := true, descriptionEnablesOfficerToIdentify := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- real property, described with certainty (P01): described with enough certainty for an officer to identify it
#guard (descriptionRequirementMet { isActionForRecoveryOfRealProperty := true, propertyDescribedInComplaint := true, descriptionEnablesOfficerToIdentify := true } == true)

-- real property, described but too vague (P01): description does not enable an officer to identify it
#guard (descriptionRequirementMet { isActionForRecoveryOfRealProperty := true, propertyDescribedInComplaint := true, descriptionEnablesOfficerToIdentify := false } == false)

-- real property, not described (P01): property must be described in the complaint
#guard (descriptionRequirementMet { isActionForRecoveryOfRealProperty := true, propertyDescribedInComplaint := false, descriptionEnablesOfficerToIdentify := false } == false)

-- real property, not described though identifiable flag set (P01): it must be described in the complaint
#guard (descriptionRequirementMet { isActionForRecoveryOfRealProperty := true, propertyDescribedInComplaint := false, descriptionEnablesOfficerToIdentify := true } == false)

-- not real property action, nothing described (P01): section applies only to actions for recovery of real property
#guard (descriptionRequirementMet { isActionForRecoveryOfRealProperty := false, propertyDescribedInComplaint := false, descriptionEnablesOfficerToIdentify := false } == true)

-- not real property action, described vaguely (P01): section does not apply
#guard (descriptionRequirementMet { isActionForRecoveryOfRealProperty := false, propertyDescribedInComplaint := true, descriptionEnablesOfficerToIdentify := false } == true)

-- not real property action, described well (P01): section does not apply
#guard (descriptionRequirementMet { isActionForRecoveryOfRealProperty := false, propertyDescribedInComplaint := true, descriptionEnablesOfficerToIdentify := true } == true)

-- not real property action, identifiable flag only (P01): section does not apply
#guard (descriptionRequirementMet { isActionForRecoveryOfRealProperty := false, propertyDescribedInComplaint := false, descriptionEnablesOfficerToIdentify := true } == true)

-- defaults (P01): default is not a real property action
#guard (descriptionRequirementMet {} == true)

-- real property only flag (P01): no description at all
#guard (descriptionRequirementMet { isActionForRecoveryOfRealProperty := true } == false)

-- real property, good description (decide form) (P01): requirement met
#guard (decide (descriptionRequirementMet { isActionForRecoveryOfRealProperty := true, propertyDescribedInComplaint := true, descriptionEnablesOfficerToIdentify := true } = true))

-- real property, vague description (decide form) (P01): not certain enough for an officer to identify
#guard (decide (descriptionRequirementMet { isActionForRecoveryOfRealProperty := true, propertyDescribedInComplaint := true } = false))

end CaliforniaLaw.CCP.S455
