/-!
# Vehicle Code § 21713

Status: **passed**

## The law

Stats. 1983, Ch. 1092, Sec. 392. In force from 1984-01-01.

**P01** No person shall operate on any highway any privately owned armored car unless a license to operate such car has first been obtained from the commissioner in accordance with Chapter 2.5 (commencing with Section 2500) of Division 2.

**P02** Violation of this section is a misdemeanor and upon conviction is punishable by a fine not exceeding one thousand dollars ($1,000) or by imprisonment in the county jail for not to exceed six months or by both such fine and imprisonment.
-/

/-!
## Points a checker marked as unclear or missing

- six months of county jail is counted as 180 days; calendar months could be 181-184 days.
- 'first been obtained' (license obtained before operating) is folded into one Bool licenseObtained; timing of a later-obtained license cannot be expressed separately.
-/

namespace CaliforniaLaw.VEH.S21713

/-- Facts about one person operating a vehicle (P01-P02). -/
structure Case where
  /-- The vehicle is a privately owned armored car (P01). -/
  privatelyOwnedArmoredCar : Bool := false
  /-- The person operates it on a highway (P01). -/
  operatedOnHighway : Bool := false
  /-- A license to operate the car was first obtained from the commissioner under Chapter 2.5 of Division 2 (P01). -/
  licenseObtained : Bool := false
  deriving DecidableEq, Repr

/-
P01: "No person shall operate on any highway any privately owned armored car unless a
license to operate such car has first been obtained from the commissioner ..."
-/
/-- Whether the person violated the section (and so commits a misdemeanor): true if operating a privately owned armored car on a highway without the license (P01-P02). -/
def isViolation (c : Case) : Bool :=
  c.privatelyOwnedArmoredCar && c.operatedOnHighway && !c.licenseObtained

/-
P02: "... punishable by a fine not exceeding one thousand dollars ($1,000) ..."
-/
/-- Maximum fine in cents on conviction (P02); 0 if no violation. Does not cover the fine actually imposed. -/
def maxFineCents (c : Case) : Nat :=
  if isViolation c then 100000 else 0

/-
P02: "... or by imprisonment in the county jail for not to exceed six months or by both
such fine and imprisonment."  Six months counted as 180 days.
-/
/-- Maximum county jail term in days on conviction, counting six months as 180 days (P02); 0 if no violation. -/
def maxJailDays (c : Case) : Nat :=
  if isViolation c then 180 else 0

-- Tests
#guard isViolation { privatelyOwnedArmoredCar := true, operatedOnHighway := true } = true
#guard isViolation { privatelyOwnedArmoredCar := true, operatedOnHighway := true, licenseObtained := true } = false
#guard isViolation { privatelyOwnedArmoredCar := true, licenseObtained := false } = false
#guard isViolation { operatedOnHighway := true } = false
#guard isViolation {} = false
#guard maxFineCents { privatelyOwnedArmoredCar := true, operatedOnHighway := true } = 100000
#guard maxFineCents { privatelyOwnedArmoredCar := true, operatedOnHighway := true, licenseObtained := true } = 0
#guard maxJailDays { privatelyOwnedArmoredCar := true, operatedOnHighway := true } = 180
#guard maxJailDays {} = 0
#guard maxFineCents {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- unlicensed armored car on highway (P01): no license
#guard (isViolation {privatelyOwnedArmoredCar := true, operatedOnHighway := true, licenseObtained := false} == true)

-- licensed armored car (P01): license obtained
#guard (isViolation {privatelyOwnedArmoredCar := true, operatedOnHighway := true, licenseObtained := true} == false)

-- not on highway (P01): only on highways
#guard (isViolation {privatelyOwnedArmoredCar := true, operatedOnHighway := false} == false)

-- not armored car (P01): only privately owned armored cars
#guard (isViolation {privatelyOwnedArmoredCar := false, operatedOnHighway := true} == false)

-- default (P01): nothing
#guard (isViolation {} == false)

-- fine violation (P02): $1,000
#guard (maxFineCents {privatelyOwnedArmoredCar := true, operatedOnHighway := true} == 100000)

-- fine licensed (P02): no violation
#guard (maxFineCents {privatelyOwnedArmoredCar := true, operatedOnHighway := true, licenseObtained := true} == 0)

-- fine not highway (P02): no violation
#guard (maxFineCents {privatelyOwnedArmoredCar := true} == 0)

-- jail violation (P02): six months
#guard (maxJailDays {privatelyOwnedArmoredCar := true, operatedOnHighway := true} == 180)

-- jail licensed (P02): no violation
#guard (maxJailDays {privatelyOwnedArmoredCar := true, operatedOnHighway := true, licenseObtained := true} == 0)

-- jail not armored car (P02): no violation
#guard (maxJailDays {operatedOnHighway := true} == 0)

-- default jail (P02): no violation
#guard (maxJailDays {} == 0)

end CaliforniaLaw.VEH.S21713
