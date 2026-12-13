/-!
# Civil Code § 3340

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** For wrongful injuries to animals being subjects of property, committed willfully or by gross negligence, in disregard of humanity, exemplary damages may be given.
-/

/-!
## Choices made where the text is open

- Does "in disregard of humanity" qualify both "willfully" and "by gross negligence", or only gross negligence? I applied it to both, which is the stricter reading.
- "May be given" is discretionary, so true means exemplary damages are permitted, not required.
-/

/-!
## Points a checker marked as unclear or missing

- The code requires 'in disregard of humanity' for both willful and grossly negligent injuries, not only for gross negligence. This is a fair reading of the comma placement.
-/

namespace CaliforniaLaw.CIV.S3340

/-- Facts about an injury to an animal (CIV 3340). -/
structure Case where
  /-- P01: the animal is a subject of property (owned). -/
  animalIsProperty : Bool := false
  /-- P01: the injury was wrongful. -/
  injuryWrongful : Bool := false
  /-- P01: the injury was committed willfully. -/
  committedWillfully : Bool := false
  /-- P01: the injury was committed by gross negligence. -/
  committedByGrossNegligence : Bool := false
  /-- P01: the act was in disregard of humanity. -/
  inDisregardOfHumanity : Bool := false
  deriving DecidableEq, Repr

-- P01: "For wrongful injuries to animals being subjects of property, committed willfully or by gross negligence,
-- in disregard of humanity, exemplary damages may be given."
-- Reading: "in disregard of humanity" applies to both willful and grossly negligent injuries (see the open points above).
def exemplaryDamagesAvailable (c : Case) : Bool :=
  c.animalIsProperty && c.injuryWrongful &&
    (c.committedWillfully || c.committedByGrossNegligence) && c.inDisregardOfHumanity

#guard exemplaryDamagesAvailable { animalIsProperty := true, injuryWrongful := true, committedWillfully := true, inDisregardOfHumanity := true } == true
#guard exemplaryDamagesAvailable { animalIsProperty := true, injuryWrongful := true, committedByGrossNegligence := true, inDisregardOfHumanity := true } == true
#guard exemplaryDamagesAvailable { animalIsProperty := true, injuryWrongful := true, committedWillfully := true } == false
#guard exemplaryDamagesAvailable { animalIsProperty := true, injuryWrongful := true, inDisregardOfHumanity := true } == false
#guard exemplaryDamagesAvailable { animalIsProperty := false, injuryWrongful := true, committedWillfully := true, inDisregardOfHumanity := true } == false
#guard exemplaryDamagesAvailable { animalIsProperty := true, injuryWrongful := false, committedWillfully := true, inDisregardOfHumanity := true } == false
#guard exemplaryDamagesAvailable { animalIsProperty := true, injuryWrongful := true, committedWillfully := true, committedByGrossNegligence := true, inDisregardOfHumanity := true } == true
#guard exemplaryDamagesAvailable {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- willful, all elements (P01): wrongful, willful, disregard of humanity, owned animal
#guard (exemplaryDamagesAvailable ({animalIsProperty := true, injuryWrongful := true, committedWillfully := true, inDisregardOfHumanity := true} : Case) == true)

-- gross negligence, all elements (P01): gross negligence is the alternative to willfulness
#guard (exemplaryDamagesAvailable ({animalIsProperty := true, injuryWrongful := true, committedByGrossNegligence := true, inDisregardOfHumanity := true} : Case) == true)

-- both willful and grossly negligent (P01): either suffices
#guard (exemplaryDamagesAvailable ({animalIsProperty := true, injuryWrongful := true, committedWillfully := true, committedByGrossNegligence := true, inDisregardOfHumanity := true} : Case) == true)

-- neither willful nor grossly negligent (P01): must be willful or grossly negligent
#guard (exemplaryDamagesAvailable ({animalIsProperty := true, injuryWrongful := true, inDisregardOfHumanity := true} : Case) == false)

-- not owned animal (P01): animal must be a subject of property
#guard (exemplaryDamagesAvailable ({animalIsProperty := false, injuryWrongful := true, committedWillfully := true, inDisregardOfHumanity := true} : Case) == false)

-- not wrongful (P01): injury must be wrongful
#guard (exemplaryDamagesAvailable ({animalIsProperty := true, injuryWrongful := false, committedWillfully := true, inDisregardOfHumanity := true} : Case) == false)

-- willful but not in disregard of humanity (P01): disregard of humanity is required
#guard (exemplaryDamagesAvailable ({animalIsProperty := true, injuryWrongful := true, committedWillfully := true, inDisregardOfHumanity := false} : Case) == false)

-- gross negligence without disregard of humanity (P01): disregard of humanity is required
#guard (exemplaryDamagesAvailable ({animalIsProperty := true, injuryWrongful := true, committedByGrossNegligence := true, inDisregardOfHumanity := false} : Case) == false)

-- all false (P01): no element met
#guard (exemplaryDamagesAvailable ({} : Case) == false)

-- unowned, gross negligence (P01): animal must be property
#guard (exemplaryDamagesAvailable ({animalIsProperty := false, injuryWrongful := true, committedByGrossNegligence := true, inDisregardOfHumanity := true} : Case) == false)

-- not wrongful, gross negligence (P01): injury must be wrongful
#guard (exemplaryDamagesAvailable ({animalIsProperty := true, injuryWrongful := false, committedByGrossNegligence := true, inDisregardOfHumanity := true} : Case) == false)

-- only disregard of humanity (P01): other elements missing
#guard (exemplaryDamagesAvailable ({inDisregardOfHumanity := true} : Case) == false)

end CaliforniaLaw.CIV.S3340
