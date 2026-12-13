/-!
# Vehicle Code § 22410

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** No person shall operate any vehicle equipped with any metal tire in contact with the surface of the highway at a speed in excess of six miles per hour.
-/

/-!
## Choices made where the text is open

- Effective date of the section is not in the files (between 1959-01-01 and 1961-01-01); no date rule is modelled.
- Speed is whole mph, so 6.5 mph cannot be expressed; a person should decide if fractional speeds matter.
-/

/-!
## Points a checker marked as unclear or missing

- speed is whole mph (Nat), so a speed such as 6.5 mph (in excess of six) cannot be expressed.
-/

namespace CaliforniaLaw.VEH.S22410

/-- One operation of a vehicle (P01). -/
structure Case where
  /-- True if the vehicle is equipped with any metal tire in contact with the surface of the highway (P01). -/
  metalTireContactsHighway : Bool := false
  /-- Speed of operation in miles per hour (whole mph) (P01). -/
  speedMph : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the operation violates the section: metal tire in contact with the highway and speed in excess of six miles per hour (P01).
Does NOT cover penalties. -/
/- P01: "No person shall operate any vehicle equipped with any metal tire in contact with the surface of the highway at a speed in excess of six miles per hour." -/
def isViolation (c : Case) : Bool :=
  c.metalTireContactsHighway && decide (c.speedMph > 6)

#guard isViolation { metalTireContactsHighway := true, speedMph := 7 } = true
#guard isViolation { metalTireContactsHighway := true, speedMph := 6 } = false
#guard isViolation { metalTireContactsHighway := true, speedMph := 5 } = false
#guard isViolation { metalTireContactsHighway := true, speedMph := 0 } = false
#guard isViolation { metalTireContactsHighway := false, speedMph := 60 } = false
#guard isViolation { metalTireContactsHighway := true, speedMph := 100 } = true
#guard isViolation {} = false
#guard isViolation { speedMph := 7 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- metal tire at 6 mph (P01): 6 is not in excess of six
#guard (isViolation {metalTireContactsHighway := true, speedMph := 6} == false)

-- metal tire at 7 mph (P01): in excess of six
#guard (isViolation {metalTireContactsHighway := true, speedMph := 7} == true)

-- metal tire at 5 mph (P01): under six
#guard (isViolation {metalTireContactsHighway := true, speedMph := 5} == false)

-- metal tire at 0 mph (P01): not in excess of six
#guard (isViolation {metalTireContactsHighway := true, speedMph := 0} == false)

-- metal tire at 60 mph (P01): well over six
#guard (isViolation {metalTireContactsHighway := true, speedMph := 60} == true)

-- no metal tire at 7 mph (P01): rule applies only to metal tire in contact with highway
#guard (isViolation {metalTireContactsHighway := false, speedMph := 7} == false)

-- no metal tire at 60 mph (P01): no metal tire
#guard (isViolation {metalTireContactsHighway := false, speedMph := 60} == false)

-- no metal tire at 6 mph (P01): neither condition
#guard (isViolation {metalTireContactsHighway := false, speedMph := 6} == false)

-- defaults (P01): no metal tire, speed 0
#guard (isViolation {} == false)

-- metal tire at 8 mph (P01): over six
#guard (isViolation {metalTireContactsHighway := true, speedMph := 8} == true)

-- metal tire at 1 mph (P01): under six
#guard (isViolation {metalTireContactsHighway := true, speedMph := 1} == false)

-- metal tire at 100 mph (P01): over six
#guard (isViolation {metalTireContactsHighway := true, speedMph := 100} == true)

end CaliforniaLaw.VEH.S22410
