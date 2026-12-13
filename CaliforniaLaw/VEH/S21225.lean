/-!
# Vehicle Code § 21225

Status: **passed**

## The law

Stats. 2004, Ch. 755, Sec. 6 (AB 1878, 2003-04 session). In force from 2005-01-01.

**P01** This article does not prevent a local authority, by ordinance, from regulating the registration of motorized scooters and the parking and operation of motorized scooters on pedestrian or bicycle facilities and local streets and highways, if that regulation is not in conflict with this code.
-/

/-!
## Choices made where the text is open

- The "and" between registration and parking and operation, and between facilities and streets, is read as listing separate permitted subjects, so any one suffices. Is that right?
- "Parking and operation" is read as parking or operation. Does a regulation need to cover both?
- Whether a regulation "is in conflict with this code" is left to a court; the rule takes it as a given yes or no fact.
-/

/-!
## Points a checker marked as unclear or missing

- 'pedestrian or bicycle facilities and local streets and highways' could be read as requiring coverage of both kinds of place together. The code treats each kind of place as enough on its own, which is the natural reading of a list of permitted subjects.
- Case.subject takes a single value. A regulation that covers several subjects at once, some listed and some not, cannot be described. The section is silent on mixed regulations, so the answer to such a case is not settled.
-/

namespace CaliforniaLaw.VEH.S21225

/-- What the local regulation addresses. Source: P01. -/
inductive Subject where
  /-- Registration of motorized scooters. -/
  | registration
  /-- Parking or operation of motorized scooters on pedestrian or bicycle facilities. -/
  | pedestrianOrBicycleFacilities
  /-- Parking or operation of motorized scooters on local streets and highways. -/
  | localStreetsAndHighways
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a local regulation. -/
structure Case where
  /-- The regulation is adopted by a local authority. Source: P01. -/
  byLocalAuthority : Bool := true
  /-- The regulation is made by ordinance. Source: P01. -/
  byOrdinance : Bool := true
  /-- What the regulation addresses. Source: P01. -/
  subject : Subject := Subject.other
  /-- The regulation conflicts with the Vehicle Code. Source: P01. -/
  conflictsWithVehicleCode : Bool := false
  deriving DecidableEq, Repr

/-- True if this article does not prevent the local regulation (local authority, by ordinance, on a listed subject, without conflict with the code). Does NOT cover whether other law permits it. -/
-- "This article does not prevent a local authority, by ordinance, from regulating the
-- registration of motorized scooters and the parking and operation of motorized scooters on
-- pedestrian or bicycle facilities and local streets and highways, if that regulation is not
-- in conflict with this code."
-- Reading: each listed subject is permitted on its own; the "and"s list alternatives.
def localRegulationPermitted (c : Case) : Bool :=
  c.byLocalAuthority && c.byOrdinance && !c.conflictsWithVehicleCode &&
    (match c.subject with
     | Subject.registration => true
     | Subject.pedestrianOrBicycleFacilities => true
     | Subject.localStreetsAndHighways => true
     | Subject.other => false)

#guard localRegulationPermitted {} = false
#guard localRegulationPermitted { subject := Subject.registration } = true
#guard localRegulationPermitted { subject := Subject.pedestrianOrBicycleFacilities } = true
#guard localRegulationPermitted { subject := Subject.localStreetsAndHighways } = true
#guard localRegulationPermitted { subject := Subject.registration, byOrdinance := false } = false
#guard localRegulationPermitted { subject := Subject.registration, byLocalAuthority := false } = false
#guard localRegulationPermitted { subject := Subject.registration, conflictsWithVehicleCode := true } = false
#guard localRegulationPermitted { subject := Subject.other, conflictsWithVehicleCode := true } = false
#guard localRegulationPermitted { subject := Subject.localStreetsAndHighways, byOrdinance := false, conflictsWithVehicleCode := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- registration ordinance (P01): local authority, ordinance, registration, no conflict
#guard (localRegulationPermitted {subject := Subject.registration} == true)

-- pedestrian/bicycle facilities (P01): listed subject
#guard (localRegulationPermitted {subject := Subject.pedestrianOrBicycleFacilities} == true)

-- local streets and highways (P01): listed subject
#guard (localRegulationPermitted {subject := Subject.localStreetsAndHighways} == true)

-- unlisted subject (P01): not one of the listed subjects
#guard (localRegulationPermitted {subject := Subject.other} == false)

-- registration conflicts with code (P01): only if not in conflict with this code
#guard (localRegulationPermitted {subject := Subject.registration, conflictsWithVehicleCode := true} == false)

-- facilities conflicts with code (P01): conflict defeats it
#guard (localRegulationPermitted {subject := Subject.pedestrianOrBicycleFacilities, conflictsWithVehicleCode := true} == false)

-- registration not by ordinance (P01): must be by ordinance
#guard (localRegulationPermitted {subject := Subject.registration, byOrdinance := false} == false)

-- streets not by ordinance (P01): must be by ordinance
#guard (localRegulationPermitted {subject := Subject.localStreetsAndHighways, byOrdinance := false} == false)

-- not local authority (P01): must be a local authority
#guard (localRegulationPermitted {subject := Subject.registration, byLocalAuthority := false} == false)

-- streets not local authority (P01): must be a local authority
#guard (localRegulationPermitted {subject := Subject.localStreetsAndHighways, byLocalAuthority := false} == false)

-- other subject and conflict (P01): fails two conditions
#guard (localRegulationPermitted {subject := Subject.other, conflictsWithVehicleCode := true} == false)

-- streets, conflict, no ordinance (P01): fails two conditions
#guard (localRegulationPermitted {subject := Subject.localStreetsAndHighways, conflictsWithVehicleCode := true, byOrdinance := false} == false)

end CaliforniaLaw.VEH.S21225
