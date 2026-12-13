/-!
# Labor Code § 1134

Status: **passed**

## The law

Stats. 1976, Ch. 1079. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** It shall be unlawful for any employer willingly and knowingly to utilize any professional strikebreaker to replace an employee or employees involved in a strike or lockout at a place of business located within this state.
-/

/-!
## Choices made where the text is open

- "Willingly and knowingly" is modelled as two separate required facts. Whether "knowingly" means knowing the person is a professional strikebreaker (as the header says) is left to a court.
-/

/-!
## Points a checker marked as unclear or missing

- 'professional strikebreaker' is not defined in this section. It is modelled as a single Bool.
-/

namespace CaliforniaLaw.LAB.S1134

/-- An employer's use of a worker during a strike or lockout. -/
structure Case where
  /-- The employer used the person willingly (P01). -/
  willingly : Bool := false
  /-- The employer used the person knowingly, i.e. knew the person was a professional strikebreaker (P01). -/
  knowingly : Bool := false
  /-- The person is a "professional strikebreaker" as defined in Labor Code 1133 (other section; one yes/no field) (P01). -/
  isProfessionalStrikebreaker : Bool := false
  /-- The person was used to replace an employee or employees involved in a strike or lockout (P01). -/
  replacingStrikingOrLockedOutEmployee : Bool := false
  /-- The place of business is located within California (P01). -/
  placeOfBusinessInCalifornia : Bool := false
  deriving DecidableEq, Repr

/-- Whether the employer's conduct is unlawful under this section (P01). 1 = unlawful, 0 = not. Does NOT cover penalties. -/
/- "It shall be unlawful for any employer willingly and knowingly to utilize any professional strikebreaker
   to replace an employee or employees involved in a strike or lockout at a place of business located
   within this state." All five conditions are required. -/
def isUnlawful (c : Case) : Nat :=
  if c.willingly && c.knowingly && c.isProfessionalStrikebreaker
      && c.replacingStrikingOrLockedOutEmployee && c.placeOfBusinessInCalifornia then 1 else 0

def allTrue : Case :=
  { willingly := true, knowingly := true, isProfessionalStrikebreaker := true,
    replacingStrikingOrLockedOutEmployee := true, placeOfBusinessInCalifornia := true }

#guard isUnlawful allTrue == 1
#guard isUnlawful { allTrue with willingly := false } == 0
#guard isUnlawful { allTrue with knowingly := false } == 0
#guard isUnlawful { allTrue with isProfessionalStrikebreaker := false } == 0
#guard isUnlawful { allTrue with replacingStrikingOrLockedOutEmployee := false } == 0
#guard isUnlawful { allTrue with placeOfBusinessInCalifornia := false } == 0
#guard isUnlawful {} == 0
#guard isUnlawful { willingly := true, knowingly := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements (P01): every element met
#guard (isUnlawful {willingly := true, knowingly := true, isProfessionalStrikebreaker := true, replacingStrikingOrLockedOutEmployee := true, placeOfBusinessInCalifornia := true} == 1)

-- not willingly (P01): must be willing
#guard (isUnlawful {knowingly := true, isProfessionalStrikebreaker := true, replacingStrikingOrLockedOutEmployee := true, placeOfBusinessInCalifornia := true} == 0)

-- not knowingly (P01): must be knowing
#guard (isUnlawful {willingly := true, isProfessionalStrikebreaker := true, replacingStrikingOrLockedOutEmployee := true, placeOfBusinessInCalifornia := true} == 0)

-- not a professional strikebreaker (P01): only professional strikebreakers
#guard (isUnlawful {willingly := true, knowingly := true, replacingStrikingOrLockedOutEmployee := true, placeOfBusinessInCalifornia := true} == 0)

-- not replacing striking employee (P01): must replace employees in strike or lockout
#guard (isUnlawful {willingly := true, knowingly := true, isProfessionalStrikebreaker := true, placeOfBusinessInCalifornia := true} == 0)

-- place of business outside California (P01): must be within this state
#guard (isUnlawful {willingly := true, knowingly := true, isProfessionalStrikebreaker := true, replacingStrikingOrLockedOutEmployee := true} == 0)

-- nothing true (P01): no elements
#guard (isUnlawful {} == 0)

-- willing and knowing but neither strikebreaker nor replacing (P01): missing two elements
#guard (isUnlawful {willingly := true, knowingly := true, placeOfBusinessInCalifornia := true} == 0)

-- strikebreaker replacing in CA but neither willing nor knowing (P01): both mental elements missing
#guard (isUnlawful {isProfessionalStrikebreaker := true, replacingStrikingOrLockedOutEmployee := true, placeOfBusinessInCalifornia := true} == 0)

-- only California (P01): missing elements
#guard (isUnlawful {placeOfBusinessInCalifornia := true} == 0)

-- all but strikebreaker and California (P01): missing two elements
#guard (isUnlawful {willingly := true, knowingly := true, replacingStrikingOrLockedOutEmployee := true} == 0)

-- all but knowing and California (P01): missing two elements
#guard (isUnlawful {willingly := true, isProfessionalStrikebreaker := true, replacingStrikingOrLockedOutEmployee := true} == 0)

end CaliforniaLaw.LAB.S1134
