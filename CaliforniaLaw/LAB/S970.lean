/-!
# Labor Code § 970

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** No person, or agent or officer thereof, directly or indirectly, shall influence, persuade, or engage any person to change from one place to another in this State or from any place outside to any place within the State, or from any place within the State to any place outside, for the purpose of working in any branch of labor, through or by means of knowingly false representations, whether spoken, written, or advertised in printed form, concerning either:

**P02** (a) The kind, character, or existence of such work;

**P03** (b) The length of time such work will last, or the compensation therefor;

**P04** (c) The sanitary or housing conditions relating to or surrounding the work;

**P05** (d) The existence or nonexistence of any strike, lockout, or other labor dispute affecting it and pending between the proposed employer and the persons then or last engaged in the performance of the labor for which the employee is sought.
-/

/-!
## Choices made where the text is open

- "Knowingly" is taken to attach to the falsity of the representation; whether the actor knew is a fact given by the field.
- "either" before a list of four subjects is read as any one of the four suffices.
-/

namespace CaliforniaLaw.LAB.S970

/-- The move the person was induced to make (P01). -/
inductive Move where
  /-- From one place in this State to another place in this State. -/
  | withinState
  /-- From a place outside the State to a place within it. -/
  | intoState
  /-- From a place within the State to a place outside it. -/
  | outOfState
  /-- Any other move, such as between two places outside the State. -/
  | other
  deriving DecidableEq, Repr

/-- One instance of inducing a person to move for work (P01-P05). -/
structure Case where
  /-- The actor is a person, or the agent or officer of a person, directly or indirectly (P01). -/
  actorIsPersonOrAgentOrOfficer : Bool := true
  /-- The actor influenced, persuaded or engaged a person to change place (P01). -/
  influencedPersonToMove : Bool := false
  /-- The move involved (P01). -/
  move : Move := Move.other
  /-- The purpose was to work in any branch of labor (P01). -/
  forPurposeOfWorking : Bool := false
  /-- The influence was by representations, spoken, written or advertised in print, that were knowingly false (P01). -/
  knowinglyFalseRepresentation : Bool := false
  /-- The false representation concerned the kind, character or existence of the work (P02). -/
  falseAboutKindCharacterOrExistence : Bool := false
  /-- The false representation concerned how long the work will last or its compensation (P03). -/
  falseAboutDurationOrCompensation : Bool := false
  /-- The false representation concerned sanitary or housing conditions relating to or surrounding the work (P04). -/
  falseAboutSanitaryOrHousing : Bool := false
  /-- The false representation concerned the existence or nonexistence of a strike, lockout or other labor dispute affecting the work and pending between the proposed employer and the persons then or last doing the work (P05). -/
  falseAboutLaborDispute : Bool := false
  deriving DecidableEq, Repr

/-- True if the conduct is prohibited by this section: all of P01's elements hold, the move is within, into or out of the State, and the knowingly false representation concerned at least one of the four subjects in P02-P05. Does not cover penalties or remedies. -/
/- "No person, or agent or officer thereof, directly or indirectly, shall influence, persuade, or engage any person to change from
   one place to another in this State or from any place outside to any place within the State, or from any place within the State
   to any place outside, for the purpose of working in any branch of labor, through or by means of knowingly false
   representations ... concerning either: (a) kind, character, or existence of such work; (b) length of time ... or the
   compensation; (c) sanitary or housing conditions; (d) existence or nonexistence of any strike, lockout, or other labor dispute."
   "either" ... (a)-(d): any one subject suffices. Any move except Move.other counts. -/
def isProhibited (c : Case) : Bool :=
  let moveCovered :=
    match c.move with
    | Move.withinState => true
    | Move.intoState => true
    | Move.outOfState => true
    | Move.other => false
  let subject :=
    c.falseAboutKindCharacterOrExistence || c.falseAboutDurationOrCompensation
      || c.falseAboutSanitaryOrHousing || c.falseAboutLaborDispute
  c.actorIsPersonOrAgentOrOfficer && c.influencedPersonToMove && moveCovered && c.forPurposeOfWorking
    && c.knowinglyFalseRepresentation && subject

def lab970Base : Case :=
  { influencedPersonToMove := true, move := Move.withinState, forPurposeOfWorking := true,
    knowinglyFalseRepresentation := true, falseAboutKindCharacterOrExistence := true }

#guard isProhibited {} == false
#guard isProhibited lab970Base == true
#guard isProhibited { lab970Base with move := Move.intoState } == true
#guard isProhibited { lab970Base with move := Move.outOfState } == true
#guard isProhibited { lab970Base with move := Move.other } == false
#guard isProhibited { lab970Base with knowinglyFalseRepresentation := false } == false
#guard isProhibited { lab970Base with falseAboutKindCharacterOrExistence := false } == false
#guard isProhibited { lab970Base with falseAboutKindCharacterOrExistence := false, falseAboutDurationOrCompensation := true } == true
#guard isProhibited { lab970Base with falseAboutKindCharacterOrExistence := false, falseAboutSanitaryOrHousing := true } == true
#guard isProhibited { lab970Base with falseAboutKindCharacterOrExistence := false, falseAboutLaborDispute := true } == true
#guard isProhibited { lab970Base with forPurposeOfWorking := false } == false
#guard isProhibited { lab970Base with influencedPersonToMove := false } == false
#guard isProhibited { lab970Base with actorIsPersonOrAgentOrOfficer := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- within state, false about kind of work (P01 P02): all P01 elements plus subject (a)
#guard (isProhibited {influencedPersonToMove := true, move := Move.withinState, forPurposeOfWorking := true, knowinglyFalseRepresentation := true, falseAboutKindCharacterOrExistence := true} == true)

-- false about compensation (P01 P03): subject (b)
#guard (isProhibited {influencedPersonToMove := true, move := Move.withinState, forPurposeOfWorking := true, knowinglyFalseRepresentation := true, falseAboutDurationOrCompensation := true} == true)

-- false about housing (P01 P04): subject (c)
#guard (isProhibited {influencedPersonToMove := true, move := Move.withinState, forPurposeOfWorking := true, knowinglyFalseRepresentation := true, falseAboutSanitaryOrHousing := true} == true)

-- false about strike (P01 P05): subject (d)
#guard (isProhibited {influencedPersonToMove := true, move := Move.withinState, forPurposeOfWorking := true, knowinglyFalseRepresentation := true, falseAboutLaborDispute := true} == true)

-- two subjects false (P01 P02 P03): either subject suffices
#guard (isProhibited {influencedPersonToMove := true, move := Move.withinState, forPurposeOfWorking := true, knowinglyFalseRepresentation := true, falseAboutKindCharacterOrExistence := true, falseAboutDurationOrCompensation := true} == true)

-- false but about no listed subject (P01): representation must concern one of (a)-(d)
#guard (isProhibited {influencedPersonToMove := true, move := Move.withinState, forPurposeOfWorking := true, knowinglyFalseRepresentation := true} == false)

-- into state (P01 P02): from outside to within the State is covered
#guard (isProhibited {influencedPersonToMove := true, move := Move.intoState, forPurposeOfWorking := true, knowinglyFalseRepresentation := true, falseAboutKindCharacterOrExistence := true} == true)

-- out of state (P01 P03): from within to outside the State is covered
#guard (isProhibited {influencedPersonToMove := true, move := Move.outOfState, forPurposeOfWorking := true, knowinglyFalseRepresentation := true, falseAboutDurationOrCompensation := true} == true)

-- move between two outside places (P01 P02): move not of a listed kind
#guard (isProhibited {influencedPersonToMove := true, move := Move.other, forPurposeOfWorking := true, knowinglyFalseRepresentation := true, falseAboutKindCharacterOrExistence := true} == false)

-- representation not knowingly false (P01 P02): must be knowingly false
#guard (isProhibited {influencedPersonToMove := true, move := Move.withinState, forPurposeOfWorking := true, knowinglyFalseRepresentation := false, falseAboutKindCharacterOrExistence := true} == false)

-- not for purpose of working (P01 P04): move must be for purpose of working
#guard (isProhibited {influencedPersonToMove := true, move := Move.withinState, forPurposeOfWorking := false, knowinglyFalseRepresentation := true, falseAboutSanitaryOrHousing := true} == false)

-- no one induced to move (P01 P05): must influence, persuade or engage a person to change place
#guard (isProhibited {influencedPersonToMove := false, move := Move.withinState, forPurposeOfWorking := true, knowinglyFalseRepresentation := true, falseAboutLaborDispute := true} == false)

-- actor not person or agent (P01 P02): prohibition addresses persons, agents or officers
#guard (isProhibited {actorIsPersonOrAgentOrOfficer := false, influencedPersonToMove := true, move := Move.withinState, forPurposeOfWorking := true, knowinglyFalseRepresentation := true, falseAboutKindCharacterOrExistence := true} == false)

-- all defaults (P01): no elements present
#guard (isProhibited {} == false)

end CaliforniaLaw.LAB.S970
