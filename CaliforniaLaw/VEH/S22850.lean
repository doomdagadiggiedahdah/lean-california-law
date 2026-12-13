/-!
# Vehicle Code § 22850

Status: **passed**

## The law

Stats. 1975, Ch. 239. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** Whenever an officer or employee removes a vehicle from a highway, or from public or private property, unless otherwise provided, he shall take the vehicle to the nearest garage or other place of safety or to a garage designated or maintained by the governmental agency of which the officer or employee is a member, where the vehicle shall be placed in storage.

**P02** At the time of such removal, the officer or employee shall determine the amount of mileage on the vehicle.
-/

/-!
## Choices made where the text is open

- "Unless otherwise provided": I read it as lifting only the duty to take the vehicle to a garage or safe place and store it (P01). The header doc for `compliant` could be read as meaning nothing at all is decided when other law applies (so always true). I kept the mileage duty (P02) in force. Which is intended?
- If no officer or employee removed the vehicle, the section imposes no duty, so `compliant` returns true.
- "Nearest": I do not test whether the garage is actually the nearest; the header treats the nearest garage or place of safety as one destination value.
- "At the time of such removal": mileage must be determined at removal; one yes/no field.
- Whether "unless otherwise provided" in P01 also displaces the P02 mileage duty: otherwiseProvided true with mileage not determined could be compliant or not.
- When no officer or employee removed the vehicle, whether `compliant` should be true (no duties arise) or false; the section imposes no duty in that case.
-/

/-!
## Points a checker marked as unclear or missing

- 'unless otherwise provided' is read as lifting only P01's take-and-store duty. The P02 mileage duty still applies, which matches the sentence structure.
-/

namespace CaliforniaLaw.VEH.S22850

/-- Where the vehicle was taken (P01). -/
inductive Destination where
  /-- The nearest garage or other place of safety (P01). -/
  | nearestGarageOrSafePlace
  /-- A garage designated or maintained by the officer's or employee's governmental agency (P01). -/
  | agencyGarage
  /-- Anywhere else (P01). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a vehicle removal (P01-P02). -/
structure Case where
  /-- An officer or employee removed the vehicle from a highway or from public or private property (P01). -/
  removedByOfficerOrEmployee : Bool := false
  /-- Other law provides otherwise for this removal ("unless otherwise provided") (P01). -/
  otherwiseProvided : Bool := false
  /-- Where the vehicle was taken (P01). -/
  takenTo : Destination := Destination.other
  /-- The vehicle was placed in storage there (P01). -/
  placedInStorage : Bool := false
  /-- The officer or employee determined the vehicle's mileage at the time of removal (P02). -/
  mileageDeterminedAtRemoval : Bool := false
  deriving DecidableEq, Repr

/-- True if the officer or employee met the duties of this section: took the vehicle to a permitted place and stored it, and determined mileage at removal. Returns true when the removal is covered by other law (otherwiseProvided) only for the part this section still decides, which is nothing; see doc. Does not cover charges or liability. -/
/- "Whenever an officer or employee removes a vehicle from a highway, or from public or
private property, unless otherwise provided, he shall take the vehicle to the nearest garage
or other place of safety or to a garage designated or maintained by the governmental agency
of which the officer or employee is a member, where the vehicle shall be placed in storage."
"At the time of such removal, the officer or employee shall determine the amount of mileage
on the vehicle."
Readings: if no officer or employee removed the vehicle the section imposes nothing (true).
"Unless otherwise provided" is read as lifting the take-and-store duty of P01 only; the
mileage duty of P02 is a separate sentence and still applies. -/
def compliant (c : Case) : Bool :=
  if !c.removedByOfficerOrEmployee then true
  else if c.otherwiseProvided then c.mileageDeterminedAtRemoval
  else
    (c.takenTo == Destination.nearestGarageOrSafePlace
      || c.takenTo == Destination.agencyGarage)
    && c.placedInStorage && c.mileageDeterminedAtRemoval

-- Tests
#guard compliant { removedByOfficerOrEmployee := true, takenTo := Destination.nearestGarageOrSafePlace, placedInStorage := true, mileageDeterminedAtRemoval := true }
#guard compliant { removedByOfficerOrEmployee := true, takenTo := Destination.agencyGarage, placedInStorage := true, mileageDeterminedAtRemoval := true }
#guard !compliant { removedByOfficerOrEmployee := true, takenTo := Destination.other, placedInStorage := true, mileageDeterminedAtRemoval := true }
#guard !compliant { removedByOfficerOrEmployee := true, takenTo := Destination.agencyGarage, placedInStorage := false, mileageDeterminedAtRemoval := true }
#guard !compliant { removedByOfficerOrEmployee := true, takenTo := Destination.agencyGarage, placedInStorage := true, mileageDeterminedAtRemoval := false }
#guard compliant { removedByOfficerOrEmployee := true, otherwiseProvided := true, takenTo := Destination.other, mileageDeterminedAtRemoval := true }
#guard !compliant { removedByOfficerOrEmployee := true, otherwiseProvided := true, mileageDeterminedAtRemoval := false }
#guard compliant {}
#guard compliant { removedByOfficerOrEmployee := false, takenTo := Destination.other }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nearest garage, stored, mileage (P01 P02): all duties met
#guard (compliant { removedByOfficerOrEmployee := true, takenTo := Destination.nearestGarageOrSafePlace, placedInStorage := true, mileageDeterminedAtRemoval := true } == true)

-- agency garage, stored, mileage (P01 P02): agency garage is a permitted place
#guard (compliant { removedByOfficerOrEmployee := true, takenTo := Destination.agencyGarage, placedInStorage := true, mileageDeterminedAtRemoval := true } == true)

-- other destination (P01): not a permitted place
#guard (compliant { removedByOfficerOrEmployee := true, takenTo := Destination.other, placedInStorage := true, mileageDeterminedAtRemoval := true } == false)

-- nearest garage not stored (P01): vehicle shall be placed in storage
#guard (compliant { removedByOfficerOrEmployee := true, takenTo := Destination.nearestGarageOrSafePlace, mileageDeterminedAtRemoval := true } == false)

-- agency garage not stored (P01): vehicle shall be placed in storage
#guard (compliant { removedByOfficerOrEmployee := true, takenTo := Destination.agencyGarage, mileageDeterminedAtRemoval := true } == false)

-- nearest garage no mileage (P02): mileage must be determined at removal
#guard (compliant { removedByOfficerOrEmployee := true, takenTo := Destination.nearestGarageOrSafePlace, placedInStorage := true } == false)

-- agency garage no mileage (P02): mileage must be determined at removal
#guard (compliant { removedByOfficerOrEmployee := true, takenTo := Destination.agencyGarage, placedInStorage := true } == false)

-- removed, nothing done (P01 P02): no duty met
#guard (compliant { removedByOfficerOrEmployee := true } == false)

-- other place, not stored, no mileage (P01 P02): no duty met
#guard (compliant { removedByOfficerOrEmployee := true, takenTo := Destination.other } == false)

-- otherwise provided, everything done (P01 P02): all duties met in any case
#guard (compliant { removedByOfficerOrEmployee := true, otherwiseProvided := true, takenTo := Destination.nearestGarageOrSafePlace, placedInStorage := true, mileageDeterminedAtRemoval := true } == true)

-- otherwise provided, other place, mileage (P01 P02): unless otherwise provided displaces the destination/storage duty; mileage done
#guard (compliant { removedByOfficerOrEmployee := true, otherwiseProvided := true, takenTo := Destination.other, mileageDeterminedAtRemoval := true } == true)

-- otherwise provided, agency garage, all done (P01 P02): all duties met in any case
#guard (compliant { removedByOfficerOrEmployee := true, otherwiseProvided := true, takenTo := Destination.agencyGarage, placedInStorage := true, mileageDeterminedAtRemoval := true } == true)

end CaliforniaLaw.VEH.S22850
