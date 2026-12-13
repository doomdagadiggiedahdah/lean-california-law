/-!
# Vehicle Code § 21050

Status: **passed**

## The law

Stats. 1967, Ch. 586. In force from between 1967-01-01 and 1969-01-01 (exact day not in files).

**P01** Every person riding or driving an animal upon a highway has all of the rights and is subject to all of the duties applicable to the driver of a vehicle by this division and Division 10 (commencing with Section 20000), except those provisions which by their very nature can have no application.
-/

/-!
## Points a checker marked as unclear or missing

- Whether a provision 'by its very nature can have no application' is a judgment. The code takes it as an input fact, which is reasonable.
-/

namespace CaliforniaLaw.VEH.S21050

/-- A person riding or driving an animal and one duty or right of a vehicle driver (VEH 21050). -/
structure Case where
  /-- P01: the person is riding or driving an animal. -/
  ridingOrDrivingAnimal : Bool := true
  /-- P01: the person is on a highway. -/
  onHighway : Bool := true
  /-- P01: the provision is in this division or in Division 10 (commencing with Section 20000). -/
  provisionInDivision10OrThisDivision : Bool := true
  /-- P01: by its very nature the provision can have no application to a person with an animal (for example, equipment rules for motor vehicles). -/
  provisionInapplicableByNature : Bool := false
  deriving DecidableEq, Repr

/-- Whether the provision's rights and duties for vehicle drivers apply to this person (P01). Does NOT cover whether the person complied with the provision. -/
/- "Every person riding or driving an animal upon a highway has all of the rights and is subject to all of the duties
   applicable to the driver of a vehicle by this division and Division 10 (commencing with Section 20000), except those
   provisions which by their very nature can have no application." -/
def driverRulesApply (c : Case) : Bool :=
  c.ridingOrDrivingAnimal && c.onHighway && c.provisionInDivision10OrThisDivision &&
  !c.provisionInapplicableByNature

/- Tests -/
#guard driverRulesApply {}
#guard !driverRulesApply { ridingOrDrivingAnimal := false }
#guard !driverRulesApply { onHighway := false }
#guard !driverRulesApply { provisionInDivision10OrThisDivision := false }
#guard !driverRulesApply { provisionInapplicableByNature := true }
#guard driverRulesApply { provisionInapplicableByNature := false }
#guard !driverRulesApply { onHighway := false, provisionInapplicableByNature := true }
#guard !driverRulesApply { ridingOrDrivingAnimal := false, onHighway := false }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- rider on highway, applicable provision (P01): rider on highway has driver rights and duties
#guard (driverRulesApply {} == true)

-- all facts explicit, applies (P01): every condition met, no exception
#guard (driverRulesApply {ridingOrDrivingAnimal := true, onHighway := true, provisionInDivision10OrThisDivision := true, provisionInapplicableByNature := false} == true)

-- provision inapplicable by nature (P01): excepted provisions
#guard (driverRulesApply {provisionInapplicableByNature := true} == false)

-- provision outside the divisions (P01): only this division and Division 10
#guard (driverRulesApply {provisionInDivision10OrThisDivision := false} == false)

-- not on highway (P01): section covers riding upon a highway
#guard (driverRulesApply {onHighway := false} == false)

-- not riding or driving an animal (P01): section covers persons riding or driving an animal
#guard (driverRulesApply {ridingOrDrivingAnimal := false} == false)

-- inapplicable and off highway (P01): both conditions fail
#guard (driverRulesApply {onHighway := false, provisionInapplicableByNature := true} == false)

-- outside divisions and inapplicable (P01): neither the divisions nor the nature test is satisfied
#guard (driverRulesApply {provisionInDivision10OrThisDivision := false, provisionInapplicableByNature := true} == false)

-- no animal, off highway (P01): not a rider and not on a highway
#guard (driverRulesApply {ridingOrDrivingAnimal := false, onHighway := false} == false)

-- no animal, otherwise fine (P01): section only covers persons riding or driving an animal
#guard (driverRulesApply {ridingOrDrivingAnimal := false, onHighway := true, provisionInDivision10OrThisDivision := true, provisionInapplicableByNature := false} == false)

-- nothing satisfied (P01): no condition met
#guard (driverRulesApply {ridingOrDrivingAnimal := false, onHighway := false, provisionInDivision10OrThisDivision := false, provisionInapplicableByNature := true} == false)

-- off highway, provision outside divisions (P01): not on a highway and not a covered provision
#guard (driverRulesApply {onHighway := false, provisionInDivision10OrThisDivision := false} == false)

end CaliforniaLaw.VEH.S21050
