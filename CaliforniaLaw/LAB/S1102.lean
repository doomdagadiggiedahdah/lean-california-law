/-!
# Labor Code § 1102

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** No employer shall coerce or influence or attempt to coerce or influence his employees through or by means of threat of discharge or loss of employment to adopt or follow or refrain from adopting or following any particular course or line of political action or political activity.
-/

/-!
## Points a checker marked as unclear or missing

- intendedToCoerceOrInfluence folds actual coercion or influence and an attempt into one flag. That is fair, since the text forbids either.
-/

namespace CaliforniaLaw.LAB.S1102

/-- Facts about an employer's conduct toward employees (P01). -/
structure Case where
  /-- The person acting is an employer and the target is the employer's employee (P01). -/
  employerAndEmployee : Bool := true
  /-- The employer made a threat of discharge or loss of employment (P01). -/
  threatenedDischargeOrLoss : Bool := false
  /-- The threat was made to coerce or influence, or attempt to coerce or influence, the employee (P01). Attempts count whether or not they succeeded. -/
  intendedToCoerceOrInfluence : Bool := false
  /-- The aim was to make the employee adopt, follow, or refrain from adopting or following a particular course of political action or political activity (P01). -/
  aimedAtPoliticalActionOrActivity : Bool := false
  deriving DecidableEq, Repr

/-- Whether the employer's conduct is prohibited by this section (P01). Does NOT cover penalties or remedies. -/
/- "No employer shall coerce or influence or attempt to coerce or influence his employees
   through or by means of threat of discharge or loss of employment to adopt or follow or
   refrain from adopting or following any particular course or line of political action or
   political activity."
   All four elements must be present. -/
def prohibited (c : Case) : Bool :=
  c.employerAndEmployee && c.threatenedDischargeOrLoss &&
  c.intendedToCoerceOrInfluence && c.aimedAtPoliticalActionOrActivity

#guard prohibited { threatenedDischargeOrLoss := true, intendedToCoerceOrInfluence := true, aimedAtPoliticalActionOrActivity := true } == true
#guard prohibited { intendedToCoerceOrInfluence := true, aimedAtPoliticalActionOrActivity := true } == false
#guard prohibited { threatenedDischargeOrLoss := true, aimedAtPoliticalActionOrActivity := true } == false
#guard prohibited { threatenedDischargeOrLoss := true, intendedToCoerceOrInfluence := true } == false
#guard prohibited { employerAndEmployee := false, threatenedDischargeOrLoss := true, intendedToCoerceOrInfluence := true, aimedAtPoliticalActionOrActivity := true } == false
#guard prohibited {} == false
#guard prohibited { threatenedDischargeOrLoss := true } == false
#guard prohibited { threatenedDischargeOrLoss := true, intendedToCoerceOrInfluence := true, aimedAtPoliticalActionOrActivity := true, employerAndEmployee := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements present (P01): threat of discharge to influence political activity
#guard (prohibited {threatenedDischargeOrLoss := true, intendedToCoerceOrInfluence := true, aimedAtPoliticalActionOrActivity := true} == true)

-- not an employer (P01): applies to employers and their employees
#guard (prohibited {employerAndEmployee := false, threatenedDischargeOrLoss := true, intendedToCoerceOrInfluence := true, aimedAtPoliticalActionOrActivity := true} == false)

-- no threat (P01): must be by threat of discharge or loss
#guard (prohibited {threatenedDischargeOrLoss := false, intendedToCoerceOrInfluence := true, aimedAtPoliticalActionOrActivity := true} == false)

-- no intent to coerce or influence (P01): coerce or influence required
#guard (prohibited {threatenedDischargeOrLoss := true, intendedToCoerceOrInfluence := false, aimedAtPoliticalActionOrActivity := true} == false)

-- not political (P01): political action or activity required
#guard (prohibited {threatenedDischargeOrLoss := true, intendedToCoerceOrInfluence := true, aimedAtPoliticalActionOrActivity := false} == false)

-- defaults (P01): nothing done
#guard (prohibited {} == false)

-- threat only (P01): no coercion aim
#guard (prohibited {threatenedDischargeOrLoss := true} == false)

-- intent only (P01): no threat
#guard (prohibited {intendedToCoerceOrInfluence := true} == false)

-- political aim only (P01): no threat
#guard (prohibited {aimedAtPoliticalActionOrActivity := true} == false)

-- non-employer, nothing else (P01): nothing
#guard (prohibited {employerAndEmployee := false} == false)

-- non-employer with threat only (P01): multiple elements missing
#guard (prohibited {employerAndEmployee := false, threatenedDischargeOrLoss := true} == false)

-- non-employer with political coercion but no threat (P01): not employer, no threat
#guard (prohibited {employerAndEmployee := false, intendedToCoerceOrInfluence := true, aimedAtPoliticalActionOrActivity := true} == false)

end CaliforniaLaw.LAB.S1102
