/-!
# Labor Code § 1025

Status: **passed**

## The law

Stats. 1987, Ch. 506, Sec. 2. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** Every private employer regularly employing 25 or more employees shall reasonably accommodate any employee who wishes to voluntarily enter and participate in an alcohol or drug rehabilitation program, provided that this reasonable accommodation does not impose an undue hardship on the employer.

**P02** Nothing in this chapter shall be construed to prohibit an employer from refusing to hire, or discharging an employee who, because of the employee’s current use of alcohol or drugs, is unable to perform his or her duties, or cannot perform the duties in a manner which would not endanger his or her health or safety or the health or safety of others.
-/

/-!
## Choices made where the text is open

- Undue hardship is left to a court or other law; the rule just takes the undueHardship flag as given.
- P02 "unable to perform" and "cannot perform ... without endangering" are read as alternatives (either one suffices), using the two header flags.
- P02 is read as independent of P01: mayRefuseOrDischarge does not depend on employer size or privacy, and does not itself cancel the P01 duty. Whether the P02 exception overrides P01 when both flags are true is for a person to decide.
- "This chapter" in P02 is not in the files, so the scope of what is "not prohibited" cannot be checked.
- Employer size: "25 or more" is read as at least 25.
-/

/-!
## Points a checker marked as unclear or missing

- 'voluntarily' and 'current' (as opposed to past) use are folded into the input Bools rather than modeled separately; this is harmless if the inputs are set honestly.
-/

namespace CaliforniaLaw.LAB.S1025

/-- One employer and employee. -/
structure Case where
  /-- The employer is a private employer (P01). -/
  isPrivateEmployer : Bool := true
  /-- Number of employees the employer regularly employs (P01). -/
  regularEmployees : Nat := 0
  /-- The employee wishes to voluntarily enter and participate in an alcohol or drug rehabilitation program (P01). -/
  wantsRehab : Bool := false
  /-- The accommodation would impose an undue hardship on the employer (one yes/no; left to a court or other law) (P01). -/
  undueHardship : Bool := false
  /-- Because of current use of alcohol or drugs the employee is unable to perform their duties (P02). -/
  unableToPerformDueToCurrentUse : Bool := false
  /-- Because of current use of alcohol or drugs the employee cannot perform their duties in a manner that would not endanger their own or others' health or safety (P02). -/
  endangersSafetyDueToCurrentUse : Bool := false
  deriving DecidableEq, Repr

/-- True if the employer must reasonably accommodate the employee under P01. Does NOT cover the P02 exception. -/
-- "Every private employer regularly employing 25 or more employees shall reasonably accommodate
-- any employee who wishes to voluntarily enter and participate in an alcohol or drug
-- rehabilitation program, provided that this reasonable accommodation does not impose an undue
-- hardship on the employer."
-- "Provided that" attaches to the duty: no duty if undue hardship.
def mustAccommodate (c : Case) : Bool :=
  c.isPrivateEmployer && decide (c.regularEmployees ≥ 25) && c.wantsRehab && !c.undueHardship

/-- True if P02 makes clear this chapter does not prohibit refusing to hire or discharging the employee. -/
-- "Nothing in this chapter shall be construed to prohibit an employer from refusing to hire, or
-- discharging an employee who, because of the employee's current use of alcohol or drugs, is
-- unable to perform his or her duties, or cannot perform the duties in a manner which would not
-- endanger his or her health or safety or the health or safety of others."
-- The two conditions are alternatives (either suffices).
def mayRefuseOrDischarge (c : Case) : Bool :=
  c.unableToPerformDueToCurrentUse || c.endangersSafetyDueToCurrentUse

#guard mustAccommodate { regularEmployees := 25, wantsRehab := true } = true
#guard mustAccommodate { regularEmployees := 24, wantsRehab := true } = false
#guard mustAccommodate { regularEmployees := 26, wantsRehab := true } = true
#guard mustAccommodate { regularEmployees := 100, wantsRehab := true, undueHardship := true } = false
#guard mustAccommodate { regularEmployees := 100, wantsRehab := false } = false
#guard mustAccommodate { isPrivateEmployer := false, regularEmployees := 100, wantsRehab := true } = false
#guard mayRefuseOrDischarge {} = false
#guard mayRefuseOrDischarge { unableToPerformDueToCurrentUse := true } = true
#guard mayRefuseOrDischarge { endangersSafetyDueToCurrentUse := true } = true
#guard mayRefuseOrDischarge { unableToPerformDueToCurrentUse := true, endangersSafetyDueToCurrentUse := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly 25 employees (P01): 25 or more
#guard (mustAccommodate {regularEmployees := 25, wantsRehab := true} == true)

-- 24 employees (P01): under 25
#guard (mustAccommodate {regularEmployees := 24, wantsRehab := true} == false)

-- 26 employees (P01): over 25
#guard (mustAccommodate {regularEmployees := 26, wantsRehab := true} == true)

-- 0 employees (P01): under 25
#guard (mustAccommodate {regularEmployees := 0, wantsRehab := true} == false)

-- public employer (P01): only private employers
#guard (mustAccommodate {isPrivateEmployer := false, regularEmployees := 100, wantsRehab := true} == false)

-- undue hardship (P01): accommodation must not impose undue hardship
#guard (mustAccommodate {regularEmployees := 100, wantsRehab := true, undueHardship := true} == false)

-- undue hardship at 25 (P01): undue hardship excuses
#guard (mustAccommodate {regularEmployees := 25, wantsRehab := true, undueHardship := true} == false)

-- no wish for rehab (P01): duty only for employee who wishes to enter a program
#guard (mustAccommodate {regularEmployees := 100} == false)

-- P02 facts do not change P01 (P01 P02): function does not cover the P02 exception
#guard (mustAccommodate {regularEmployees := 25, wantsRehab := true, unableToPerformDueToCurrentUse := true} == true)

-- unable to perform (P02): unable to perform duties due to current use
#guard (mayRefuseOrDischarge {unableToPerformDueToCurrentUse := true} == true)

-- endangers safety (P02): cannot perform without endangering safety
#guard (mayRefuseOrDischarge {endangersSafetyDueToCurrentUse := true} == true)

-- both P02 grounds (P02): either ground suffices
#guard (mayRefuseOrDischarge {unableToPerformDueToCurrentUse := true, endangersSafetyDueToCurrentUse := true} == true)

-- no P02 ground (P02): P02 does not apply
#guard (mayRefuseOrDischarge {regularEmployees := 100, wantsRehab := true} == false)

-- small employer, unable (P02): P02 has no size limit
#guard (mayRefuseOrDischarge {regularEmployees := 3, unableToPerformDueToCurrentUse := true} == true)

-- large employer wanting rehab, endangers (P01 P02): P02 ground met
#guard (mayRefuseOrDischarge {regularEmployees := 50, wantsRehab := true, endangersSafetyDueToCurrentUse := true} == true)

end CaliforniaLaw.LAB.S1025
