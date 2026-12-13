/-!
# Vehicle Code § 21056

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Section 21055 does not relieve the driver of a vehicle from the duty to drive with due regard for the safety of all persons using the highway, nor protect him from the consequences of an arbitrary exercise of the privileges granted in that section.
-/

/-!
## Choices made where the text is open

- Whether an exercise of the privileges is "arbitrary" and whether "due regard" was shown are decided by a court; they are taken as given facts. Plain reading used: protection requires privileges, no arbitrary exercise, and due regard.
-/

/-!
## Points a checker marked as unclear or missing

- P01 only says what 21055 does NOT do (relieve the due-regard duty, protect against arbitrary exercise); it never states affirmatively that non-arbitrary, due-regard exercise is protected. The code's positive 'protected' result when privileges apply, exercise is not arbitrary and due regard is shown is a fair reading of the negative implication.
- what 21055's privileges are and what the 'consequences' are is outside the section; the code takes privilegesGrantedBy21055 as an input.
-/

namespace CaliforniaLaw.VEH.S21056

/-- Facts about a driver relying on the privileges of Section 21055. -/
structure Case where
  /-- The driver is entitled to the privileges granted in Section 21055, which is looked up elsewhere (P01). -/
  privilegesGrantedBy21055 : Bool := false
  /-- The driver exercised those privileges arbitrarily (P01). -/
  arbitraryExercise : Bool := false
  /-- The driver drove with due regard for the safety of all persons using the highway (P01). -/
  droveWithDueRegard : Bool := true
  deriving DecidableEq, Repr

/-- Whether the driver is protected by Section 21055 from the consequences of the driving: true only if the privileges apply, the exercise was not arbitrary, and due regard was shown (P01). Does not say what the consequences are. -/
-- "Section 21055 does not relieve the driver of a vehicle from the duty to drive with due
-- regard for the safety of all persons using the highway, nor protect him from the
-- consequences of an arbitrary exercise of the privileges granted in that section."
-- Plain reading: protection needs the privileges, no arbitrary exercise, and due regard.
def protectedFromConsequences (c : Case) : Bool :=
  c.privilegesGrantedBy21055 && !c.arbitraryExercise && c.droveWithDueRegard

#guard protectedFromConsequences ({ privilegesGrantedBy21055 := true } : Case) == true
#guard protectedFromConsequences ({} : Case) == false
#guard protectedFromConsequences ({ privilegesGrantedBy21055 := true, arbitraryExercise := true } : Case) == false
#guard protectedFromConsequences ({ privilegesGrantedBy21055 := true, droveWithDueRegard := false } : Case) == false
#guard protectedFromConsequences ({ privilegesGrantedBy21055 := true, arbitraryExercise := true, droveWithDueRegard := false } : Case) == false
#guard protectedFromConsequences ({ privilegesGrantedBy21055 := false, droveWithDueRegard := true } : Case) == false
#guard protectedFromConsequences ({ privilegesGrantedBy21055 := false, arbitraryExercise := true } : Case) == false
#guard protectedFromConsequences ({ privilegesGrantedBy21055 := true, arbitraryExercise := false, droveWithDueRegard := true } : Case) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all defaults (P01): no 21055 privileges apply, so nothing in 21055 protects the driver
#guard (protectedFromConsequences {} == false)

-- privileges, not arbitrary, due regard (P01): privileges apply, exercise not arbitrary, due regard shown
#guard (protectedFromConsequences {privilegesGrantedBy21055 := true, arbitraryExercise := false, droveWithDueRegard := true} == true)

-- privileges only set (defaults rest) (P01): defaults are not arbitrary and due regard
#guard (protectedFromConsequences {privilegesGrantedBy21055 := true} == true)

-- privileges, arbitrary exercise (P01): 21055 does not protect from consequences of arbitrary exercise
#guard (protectedFromConsequences {privilegesGrantedBy21055 := true, arbitraryExercise := true, droveWithDueRegard := true} == false)

-- privileges, no due regard (P01): 21055 does not relieve the duty of due regard
#guard (protectedFromConsequences {privilegesGrantedBy21055 := true, arbitraryExercise := false, droveWithDueRegard := false} == false)

-- privileges, arbitrary and no due regard (P01): both limits fail
#guard (protectedFromConsequences {privilegesGrantedBy21055 := true, arbitraryExercise := true, droveWithDueRegard := false} == false)

-- no privileges, not arbitrary, due regard (P01): no privileges granted to protect
#guard (protectedFromConsequences {privilegesGrantedBy21055 := false, arbitraryExercise := false, droveWithDueRegard := true} == false)

-- no privileges, arbitrary (P01): no privileges and arbitrary
#guard (protectedFromConsequences {privilegesGrantedBy21055 := false, arbitraryExercise := true, droveWithDueRegard := true} == false)

-- no privileges, no due regard (P01): no privileges and no due regard
#guard (protectedFromConsequences {privilegesGrantedBy21055 := false, arbitraryExercise := false, droveWithDueRegard := false} == false)

-- nothing right (P01): every condition fails
#guard (protectedFromConsequences {privilegesGrantedBy21055 := false, arbitraryExercise := true, droveWithDueRegard := false} == false)

-- privileges and arbitrary (due regard default) (P01): arbitrary exercise is not protected even with due regard
#guard (protectedFromConsequences {privilegesGrantedBy21055 := true, arbitraryExercise := true} == false)

-- privileges, due regard false (arbitrary default) (P01): duty of due regard not relieved
#guard (protectedFromConsequences {privilegesGrantedBy21055 := true, droveWithDueRegard := false} == false)

end CaliforniaLaw.VEH.S21056
