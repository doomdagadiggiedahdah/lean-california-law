/-!
# Vehicle Code § 21661

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Whenever upon any grade the width of the roadway is insufficient to permit the passing of vehicles approaching from opposite directions at the point of meeting, the driver of the vehicle descending the grade shall yield the right-of-way to the vehicle ascending the grade and shall, if necessary, back his vehicle to a place in the highway where it is possible for the vehicles to pass.
-/

/-!
## Choices made where the text is open

- The duty to back up "if necessary" is not modelled separately; mustYield covers yielding and the back-up duty together.
- "Descending" and "ascending" is a fact the header gives; the section does not say what happens on a level or unclear grade.
-/

/-!
## Points a checker marked as unclear or missing

- 'approaching from opposite directions' is folded into onGrade, and the conditional duty to back up ('if necessary') is not output separately. It is bundled into mustYield.
-/

namespace CaliforniaLaw.VEH.S21661

/-- Two vehicles approaching each other on a grade, viewed from one driver's vehicle (P01). -/
structure Case where
  /-- The vehicles are approaching from opposite directions upon a grade (P01). -/
  onGrade : Bool := false
  /-- The roadway width is insufficient to permit passing at the point of meeting (P01). -/
  widthInsufficient : Bool := false
  /-- The vehicle in question is the one descending the grade (true) rather than ascending (false) (P01). -/
  isDescending : Bool := false
  deriving DecidableEq, Repr

/-- True when the driver of the vehicle in question must yield the right-of-way (and back up if necessary)
to the other vehicle. Does not cover right-of-way in any other situation. -/
/- P01: "Whenever upon any grade the width of the roadway is insufficient to permit the passing of
   vehicles approaching from opposite directions at the point of meeting, the driver of the vehicle
   descending the grade shall yield the right-of-way to the vehicle ascending the grade and shall, if
   necessary, back his vehicle to a place in the highway where it is possible for the vehicles to pass." -/
def mustYield (c : Case) : Bool :=
  c.onGrade && c.widthInsufficient && c.isDescending

#guard mustYield ({ onGrade := true, widthInsufficient := true, isDescending := true } : Case) = true
#guard mustYield ({ onGrade := true, widthInsufficient := true, isDescending := false } : Case) = false
#guard mustYield ({ onGrade := true, widthInsufficient := false, isDescending := true } : Case) = false
#guard mustYield ({ onGrade := false, widthInsufficient := true, isDescending := true } : Case) = false
#guard mustYield ({} : Case) = false
#guard mustYield ({ onGrade := true, isDescending := true } : Case) = false
#guard mustYield ({ widthInsufficient := true, isDescending := true } : Case) = false
#guard mustYield ({ onGrade := true, widthInsufficient := true } : Case) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- descending, narrow, on grade (P01): descending driver shall yield
#guard (mustYield {onGrade := true, widthInsufficient := true, isDescending := true} == true)

-- ascending, narrow, on grade (P01): right-of-way goes to the ascending vehicle
#guard (mustYield {onGrade := true, widthInsufficient := true, isDescending := false} == false)

-- descending, wide enough (P01): width sufficient to pass
#guard (mustYield {onGrade := true, widthInsufficient := false, isDescending := true} == false)

-- ascending, wide enough (P01): no condition met
#guard (mustYield {onGrade := true, widthInsufficient := false, isDescending := false} == false)

-- descending flag, not on grade, narrow (P01): only upon a grade
#guard (mustYield {onGrade := false, widthInsufficient := true, isDescending := true} == false)

-- not on grade, narrow, ascending (P01): not on grade
#guard (mustYield {onGrade := false, widthInsufficient := true, isDescending := false} == false)

-- not on grade, wide, descending (P01): neither condition
#guard (mustYield {onGrade := false, widthInsufficient := false, isDescending := true} == false)

-- all false (P01): no conditions
#guard (mustYield {} == false)

-- pair at narrow grade (P01): descending yields, ascending does not
#guard (mustYield {onGrade := true, widthInsufficient := true, isDescending := true} && !mustYield {onGrade := true, widthInsufficient := true, isDescending := false})

-- pair at wide grade (P01): neither must yield when passing possible
#guard (!mustYield {onGrade := true, widthInsufficient := false, isDescending := true} && !mustYield {onGrade := true, widthInsufficient := false, isDescending := false})

-- decide form descending (P01): all three conditions
#guard (decide (mustYield {onGrade := true, widthInsufficient := true, isDescending := true} = true))

-- decide form flat road (P01): no grade
#guard (decide (mustYield {onGrade := false, widthInsufficient := false, isDescending := false} = false))

end CaliforniaLaw.VEH.S21661
