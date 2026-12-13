/-!
# Vehicle Code § 21206

Status: **passed**

## The law

Stats. 1976, Ch. 751. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** This chapter does not prevent local authorities, by ordinance, from regulating the registration of bicycles and the parking and operation of bicycles on pedestrian or bicycle facilities, provided such regulation is not in conflict with the provisions of this code.
-/

/-!
## Choices made where the text is open

- Does "on pedestrian or bicycle facilities" qualify registration too? I read it as qualifying only parking and operation.
- What counts as "in conflict with the provisions of this code" is left to a court; the case supplies it as a yes/no fact.
- "This chapter" is not identified in the text; the rule only covers this one section's permission.
-/

/-!
## Points a checker marked as unclear or missing

- 'on pedestrian or bicycle facilities' read as limiting parking and operation but not registration; fair reading.
- byLocalOrdinance merges 'by a local authority' and 'by ordinance' into one flag; a non-local body acting by ordinance cannot be distinguished, but the result (false unless both) is the same.
-/

namespace CaliforniaLaw.VEH.S21206

/-- Subject matter of a local bicycle ordinance (P01). -/
inductive BikeSubject where
  /-- Registration of bicycles. -/
  | registration
  /-- Parking of bicycles on pedestrian or bicycle facilities. -/
  | parkingOnFacilities
  /-- Operation of bicycles on pedestrian or bicycle facilities. -/
  | operationOnFacilities
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- A local ordinance regulating bicycles. -/
structure Case where
  /-- What the ordinance regulates (P01). -/
  subject : BikeSubject := BikeSubject.other
  /-- True if the ordinance is adopted by a local authority, by ordinance (P01). -/
  byLocalOrdinance : Bool := true
  /-- True if the regulation conflicts with a provision of the Vehicle Code (P01). -/
  conflictsWithCode : Bool := false
  deriving DecidableEq, Repr

/-- True if this chapter does not prevent the local authority from adopting this regulation (P01). Does NOT say whether other law allows it. -/
-- "This chapter does not prevent local authorities, by ordinance, from regulating the registration
-- of bicycles and the parking and operation of bicycles on pedestrian or bicycle facilities,
-- provided such regulation is not in conflict with the provisions of this code."
-- Reading: "on pedestrian or bicycle facilities" covers parking and operation, not registration.
def localRegulationAllowed (c : Case) : Bool :=
  c.byLocalOrdinance && !c.conflictsWithCode
    && (c.subject == BikeSubject.registration
        || c.subject == BikeSubject.parkingOnFacilities
        || c.subject == BikeSubject.operationOnFacilities)

#guard localRegulationAllowed { subject := BikeSubject.registration } = true
#guard localRegulationAllowed { subject := BikeSubject.parkingOnFacilities } = true
#guard localRegulationAllowed { subject := BikeSubject.operationOnFacilities } = true
#guard localRegulationAllowed { subject := BikeSubject.other } = false
#guard localRegulationAllowed { subject := BikeSubject.registration, conflictsWithCode := true } = false
#guard localRegulationAllowed { subject := BikeSubject.operationOnFacilities, byLocalOrdinance := false } = false
#guard localRegulationAllowed { subject := BikeSubject.parkingOnFacilities, conflictsWithCode := true } = false
#guard localRegulationAllowed {} = false
#guard localRegulationAllowed { subject := BikeSubject.registration, byLocalOrdinance := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- registration, no conflict (P01): registration listed, by ordinance, no conflict
#guard (localRegulationAllowed {subject := BikeSubject.registration, byLocalOrdinance := true, conflictsWithCode := false} == true)

-- parking on facilities, no conflict (P01): parking on facilities listed
#guard (localRegulationAllowed {subject := BikeSubject.parkingOnFacilities, byLocalOrdinance := true, conflictsWithCode := false} == true)

-- operation on facilities, no conflict (P01): operation on facilities listed
#guard (localRegulationAllowed {subject := BikeSubject.operationOnFacilities, byLocalOrdinance := true, conflictsWithCode := false} == true)

-- registration, conflicts (P01): proviso: must not conflict with code
#guard (localRegulationAllowed {subject := BikeSubject.registration, byLocalOrdinance := true, conflictsWithCode := true} == false)

-- parking, conflicts (P01): proviso: must not conflict
#guard (localRegulationAllowed {subject := BikeSubject.parkingOnFacilities, byLocalOrdinance := true, conflictsWithCode := true} == false)

-- operation, conflicts (P01): proviso: must not conflict
#guard (localRegulationAllowed {subject := BikeSubject.operationOnFacilities, byLocalOrdinance := true, conflictsWithCode := true} == false)

-- other subject, no conflict (P01): subject not among those saved
#guard (localRegulationAllowed {subject := BikeSubject.other, byLocalOrdinance := true, conflictsWithCode := false} == false)

-- other subject, conflicts (P01): unlisted and conflicting
#guard (localRegulationAllowed {subject := BikeSubject.other, byLocalOrdinance := true, conflictsWithCode := true} == false)

-- registration not by ordinance (P01): must be by ordinance
#guard (localRegulationAllowed {subject := BikeSubject.registration, byLocalOrdinance := false, conflictsWithCode := false} == false)

-- parking not by ordinance (P01): must be by ordinance
#guard (localRegulationAllowed {subject := BikeSubject.parkingOnFacilities, byLocalOrdinance := false, conflictsWithCode := false} == false)

-- operation not by ordinance (P01): must be by ordinance
#guard (localRegulationAllowed {subject := BikeSubject.operationOnFacilities, byLocalOrdinance := false, conflictsWithCode := false} == false)

-- not by ordinance and conflicts (P01): two conditions fail
#guard (localRegulationAllowed {subject := BikeSubject.registration, byLocalOrdinance := false, conflictsWithCode := true} == false)

end CaliforniaLaw.VEH.S21206
