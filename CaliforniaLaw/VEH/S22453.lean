/-!
# Vehicle Code § 22453

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Failure of the driver of a motor vehicle carrying any passenger for hire to stop as required in Section 22452 shall not be imputed to any bona fide passenger for hire in such vehicle.
-/

/-!
## Choices made where the text is open

- When the driver did not fail to stop, I return false (nothing to impute). The header says it does not cover whether 22452 was violated, so please confirm that is the intended result.
- For someone who is not a bona fide passenger for hire, this section does not say the failure is imputed; I return true only because nothing here blocks imputation. Other law decides whether imputation really happens.
- Driver failed to stop and the person is not a bona fide passenger for hire: the section only says it is not imputed to bona fide passengers; it does not say it is imputed to anyone else.
- Driver failed to stop and the vehicle was not carrying a passenger for hire: the section does not apply and does not say whether the failure is imputed.
-/

/-!
## Points a checker marked as unclear or missing

- failureImputed returns true (imputed) for a person who is not a bona fide passenger for hire. P01 only blocks imputation to bona fide passengers for hire. It does not say the failure IS imputed to anyone else. The code's comment reads true as 'this section does not block imputation', which is a fair reading, but the name overstates what the section decides.
-/

namespace CaliforniaLaw.VEH.S22453

/-- Facts about a failure to stop as required by Section 22452 (VEH 22453). -/
structure Case where
  /-- True if the driver of the motor vehicle failed to stop as required in Section 22452 (P01). -/
  driverFailedToStop : Bool := true
  /-- True if the vehicle was carrying a passenger for hire (P01). -/
  carryingPassengerForHire : Bool := true
  /-- True if the person asked about is a bona fide passenger for hire in that vehicle (P01). -/
  isBonaFidePassengerForHire : Bool := true
  deriving DecidableEq, Repr

/-- Whether the driver's failure to stop is imputed to the person asked about: true means imputed. Does not cover whether Section 22452 was violated. -/
/- "Failure of the driver of a motor vehicle carrying any passenger for hire to stop as required in
   Section 22452 shall not be imputed to any bona fide passenger for hire in such vehicle."
   Reading: not imputed to a bona fide passenger for hire in a vehicle carrying passengers for hire;
   if there was no failure there is nothing to impute (false); for anyone else this section does not
   block imputation (true when there was a failure). -/
def failureImputed (c : Case) : Bool :=
  c.driverFailedToStop && !(c.carryingPassengerForHire && c.isBonaFidePassengerForHire)

#guard !(failureImputed {})
#guard failureImputed { isBonaFidePassengerForHire := false }
#guard failureImputed { carryingPassengerForHire := false }
#guard failureImputed { carryingPassengerForHire := false, isBonaFidePassengerForHire := false }
#guard !(failureImputed { driverFailedToStop := false })
#guard !(failureImputed { driverFailedToStop := false, isBonaFidePassengerForHire := false })
#guard !(failureImputed { carryingPassengerForHire := true, isBonaFidePassengerForHire := true })
#guard failureImputed { driverFailedToStop := true, isBonaFidePassengerForHire := false, carryingPassengerForHire := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- bona fide passenger, driver failed (P01): not imputed to bona fide passenger
#guard (failureImputed {} == false)

-- bona fide passenger, explicit (P01): not imputed
#guard (failureImputed {driverFailedToStop := true, carryingPassengerForHire := true, isBonaFidePassengerForHire := true} == false)

-- bona fide passenger, decide form (P01): not imputed
#guard (decide (failureImputed {driverFailedToStop := true} = false))

-- driver did not fail to stop (P01): no failure to impute
#guard (failureImputed {driverFailedToStop := false} == false)

-- no failure, not bona fide (P01): no failure to impute
#guard (failureImputed {driverFailedToStop := false, isBonaFidePassengerForHire := false} == false)

-- no failure, not carrying for hire (P01): no failure to impute
#guard (failureImputed {driverFailedToStop := false, carryingPassengerForHire := false, isBonaFidePassengerForHire := false} == false)

-- no failure, carrying, bona fide (P01): no failure to impute
#guard (failureImputed {driverFailedToStop := false, carryingPassengerForHire := true, isBonaFidePassengerForHire := true} == false)

-- no failure, not carrying, bona fide flag (P01): no failure to impute
#guard (failureImputed {driverFailedToStop := false, carryingPassengerForHire := false} == false)

-- bona fide passenger, negation form (P01): not imputed
#guard (!(failureImputed {carryingPassengerForHire := true, isBonaFidePassengerForHire := true}))

-- bona fide passenger, carrying set (P01): not imputed
#guard (failureImputed {carryingPassengerForHire := true} == false)

-- bona fide passenger, bona fide set (P01): not imputed
#guard (failureImputed {isBonaFidePassengerForHire := true} == false)

-- no failure, decide form (P01): no failure to impute
#guard (decide (failureImputed {driverFailedToStop := false, carryingPassengerForHire := true, isBonaFidePassengerForHire := false} = false))

end CaliforniaLaw.VEH.S22453
