/-!
# Labor Code § 1134.2

Status: **passed**

## The law

Stats. 1976, Ch. 1079. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** It shall be unlawful for any professional strikebreaker willingly and knowingly to offer himself for employment or to replace an employee or employees involved in a strike or lockout at a place of business located within this state.
-/

/-!
## Choices made where the text is open

- "involved in a strike or lockout" may attach only to the replaced employee or also to the place of business where the person offers himself for employment; the header has no strike-exists flag, so none is modelled for the offer branch. Plainest reading used.
-/

/-!
## Points a checker marked as unclear or missing

- It is unclear whether 'involved in a strike or lockout' also limits the 'offer himself for employment' branch. The field's doc builds the strike/lockout context into offeredSelfForEmployment, which is a fair reading.
-/

namespace CaliforniaLaw.LAB.S1134_2

/-- One person's conduct in relation to a strike or lockout (Labor Code 1134.2). -/
structure Case where
  /-- The person is a professional strikebreaker (definition is outside this section; one yes/no) (P01). -/
  isProfessionalStrikebreaker : Bool := false
  /-- The person acted willingly and knowingly (P01). -/
  actedWillinglyAndKnowingly : Bool := false
  /-- The person offered himself or herself for employment at a place of business involved in a strike or lockout (P01). -/
  offeredSelfForEmployment : Bool := false
  /-- The person replaced an employee or employees involved in a strike or lockout (P01). -/
  replacedEmployeeInStrikeOrLockout : Bool := false
  /-- The place of business is located within California (P01). -/
  placeOfBusinessInCalifornia : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the person's conduct is unlawful under this section (professional strikebreaker, willingly and knowingly, offering self for employment or replacing an employee in a strike or lockout, at a place of business in California); else 0. Does NOT cover penalties. -/
-- P01: "It shall be unlawful for any professional strikebreaker willingly and knowingly to
-- offer himself for employment or to replace an employee or employees involved in a strike
-- or lockout at a place of business located within this state."
-- Reading: strikebreaker AND willing/knowing AND (offered OR replaced) AND place in California.
def strikebreakerActUnlawful (c : Case) : Nat :=
  if c.isProfessionalStrikebreaker && c.actedWillinglyAndKnowingly
      && (c.offeredSelfForEmployment || c.replacedEmployeeInStrikeOrLockout)
      && c.placeOfBusinessInCalifornia then 1 else 0

#guard strikebreakerActUnlawful { isProfessionalStrikebreaker := true, actedWillinglyAndKnowingly := true, offeredSelfForEmployment := true, placeOfBusinessInCalifornia := true } = 1
#guard strikebreakerActUnlawful { isProfessionalStrikebreaker := true, actedWillinglyAndKnowingly := true, replacedEmployeeInStrikeOrLockout := true, placeOfBusinessInCalifornia := true } = 1
#guard strikebreakerActUnlawful { isProfessionalStrikebreaker := true, actedWillinglyAndKnowingly := true, offeredSelfForEmployment := true, replacedEmployeeInStrikeOrLockout := true, placeOfBusinessInCalifornia := true } = 1
#guard strikebreakerActUnlawful { actedWillinglyAndKnowingly := true, offeredSelfForEmployment := true, placeOfBusinessInCalifornia := true } = 0
#guard strikebreakerActUnlawful { isProfessionalStrikebreaker := true, offeredSelfForEmployment := true, placeOfBusinessInCalifornia := true } = 0
#guard strikebreakerActUnlawful { isProfessionalStrikebreaker := true, actedWillinglyAndKnowingly := true, offeredSelfForEmployment := true } = 0
#guard strikebreakerActUnlawful { isProfessionalStrikebreaker := true, actedWillinglyAndKnowingly := true, placeOfBusinessInCalifornia := true } = 0
#guard strikebreakerActUnlawful {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- offers self, all elements (P01): offer for employment
#guard (strikebreakerActUnlawful {isProfessionalStrikebreaker := true, actedWillinglyAndKnowingly := true, offeredSelfForEmployment := true, placeOfBusinessInCalifornia := true} == 1)

-- replaces employee, all elements (P01): replacing striking employee
#guard (strikebreakerActUnlawful {isProfessionalStrikebreaker := true, actedWillinglyAndKnowingly := true, replacedEmployeeInStrikeOrLockout := true, placeOfBusinessInCalifornia := true} == 1)

-- both acts (P01): either act suffices
#guard (strikebreakerActUnlawful {isProfessionalStrikebreaker := true, actedWillinglyAndKnowingly := true, offeredSelfForEmployment := true, replacedEmployeeInStrikeOrLockout := true, placeOfBusinessInCalifornia := true} == 1)

-- no act (P01): no prohibited act
#guard (strikebreakerActUnlawful {isProfessionalStrikebreaker := true, actedWillinglyAndKnowingly := true, placeOfBusinessInCalifornia := true} == 0)

-- not professional strikebreaker (P01): applies only to professional strikebreakers
#guard (strikebreakerActUnlawful {isProfessionalStrikebreaker := false, actedWillinglyAndKnowingly := true, offeredSelfForEmployment := true, placeOfBusinessInCalifornia := true} == 0)

-- not willingly and knowingly (P01): mental state required
#guard (strikebreakerActUnlawful {isProfessionalStrikebreaker := true, actedWillinglyAndKnowingly := false, replacedEmployeeInStrikeOrLockout := true, placeOfBusinessInCalifornia := true} == 0)

-- outside California (P01): place of business must be in state
#guard (strikebreakerActUnlawful {isProfessionalStrikebreaker := true, actedWillinglyAndKnowingly := true, offeredSelfForEmployment := true, replacedEmployeeInStrikeOrLockout := true, placeOfBusinessInCalifornia := false} == 0)

-- all false (P01): nothing shown
#guard (strikebreakerActUnlawful {} == 0)

-- replaces, outside California (P01): place of business must be in state
#guard (strikebreakerActUnlawful {isProfessionalStrikebreaker := true, actedWillinglyAndKnowingly := true, replacedEmployeeInStrikeOrLockout := true, placeOfBusinessInCalifornia := false} == 0)

-- replaces, not professional (P01): applies only to professional strikebreakers
#guard (strikebreakerActUnlawful {isProfessionalStrikebreaker := false, actedWillinglyAndKnowingly := true, replacedEmployeeInStrikeOrLockout := true, placeOfBusinessInCalifornia := true} == 0)

-- offers, not willingly (P01): mental state required
#guard (strikebreakerActUnlawful {isProfessionalStrikebreaker := true, actedWillinglyAndKnowingly := false, offeredSelfForEmployment := true, placeOfBusinessInCalifornia := true} == 0)

-- both acts, neither professional nor willing (P01): two elements missing
#guard (strikebreakerActUnlawful {isProfessionalStrikebreaker := false, actedWillinglyAndKnowingly := false, offeredSelfForEmployment := true, replacedEmployeeInStrikeOrLockout := true, placeOfBusinessInCalifornia := true} == 0)

end CaliforniaLaw.LAB.S1134_2
