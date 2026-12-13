/-!
# Labor Code § 1142.5

Status: **passed**

## The law

Stats. 1979, Ch. 468. In force from between 1979-01-01 and 1981-01-01 (exact day not in files).

**P01** (a) The board shall maintain, at its principal office, a telephone line 24 hours a day, seven days a week, for the purpose of providing interested persons with information concerning their rights and responsibilities under this part, or for referring such persons to the appropriate agency or entity with the capacity to render advice or help in dealing with any situation arising out of agricultural labor disputes.

**P02** In order to carry out its responsibilities pursuant to this subdivision, the board may contract with an answering service to receive telephone messages during periods of time that its principal office is normally not open for business.

**P03** Such messages shall be transmitted to the board on the board’s next business day, or at such earlier time as the board specifies, or to its designated representative at the earliest possible time.

**P04** (b) Whenever a petition for an election has been filed in a bargaining unit in which a majority of the employees are engaged in a strike, the necessary and appropriate services of the board in the region in which the election will be held shall be available to the parties involved 24 hours a day until the election is held.
-/

/-!
## Choices made where the text is open

- The header has no fact for the "majority engaged in a strike" being judged at filing time versus later. I use the current value of majorityStriking.
- Subdivision (a) (the 24-hour telephone line and answering service) has no field in the header, so it is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- majorityStriking is a Bool, so the boundary where exactly half are striking (not a majority) depends on the caller.
- P01-P03 (the 24/7 phone line, the optional answering service and message transmission timing) are not modeled.
-/

namespace CaliforniaLaw.LAB.S1142_5

/-- Facts about an election petition (Lab. Code 1142.5). -/
structure Case where
  /-- A petition for an election has been filed in the bargaining unit (P04). -/
  petitionFiled : Bool := false
  /-- A majority of the employees in that bargaining unit are engaged in a strike (P04). -/
  majorityStriking : Bool := false
  /-- The election has already been held (P04). -/
  electionHeld : Bool := false
  deriving DecidableEq, Repr

/-- Hours per day the board's necessary and appropriate services in the region of the election must be available to the parties under subdivision (b): 24 if a petition is filed, a majority are striking, and the election has not been held; otherwise 0 (meaning this subdivision requires nothing). Does NOT cover the telephone line in subdivision (a). -/
/- "Whenever a petition for an election has been filed in a bargaining unit in which a majority of the
employees are engaged in a strike, the necessary and appropriate services of the board in the region in
which the election will be held shall be available to the parties involved 24 hours a day until the
election is held." -/
def regionalServiceHoursPerDay (c : Case) : Nat :=
  if c.petitionFiled && c.majorityStriking && !c.electionHeld then 24 else 0

#guard regionalServiceHoursPerDay { petitionFiled := true, majorityStriking := true } = 24
#guard regionalServiceHoursPerDay { petitionFiled := true, majorityStriking := true, electionHeld := true } = 0
#guard regionalServiceHoursPerDay { petitionFiled := false, majorityStriking := true } = 0
#guard regionalServiceHoursPerDay { petitionFiled := true, majorityStriking := false } = 0
#guard regionalServiceHoursPerDay {} = 0
#guard regionalServiceHoursPerDay { electionHeld := true } = 0
#guard regionalServiceHoursPerDay { petitionFiled := true, electionHeld := true } = 0
#guard regionalServiceHoursPerDay { majorityStriking := true, electionHeld := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- petition, majority striking, before election (P04): 24 hours a day until election
#guard (regionalServiceHoursPerDay {petitionFiled := true, majorityStriking := true, electionHeld := false} == 24)

-- election held (P04): only until the election is held
#guard (regionalServiceHoursPerDay {petitionFiled := true, majorityStriking := true, electionHeld := true} == 0)

-- no majority striking (P04): needs majority on strike
#guard (regionalServiceHoursPerDay {petitionFiled := true, majorityStriking := false, electionHeld := false} == 0)

-- no petition (P04): needs a petition filed
#guard (regionalServiceHoursPerDay {petitionFiled := false, majorityStriking := true, electionHeld := false} == 0)

-- nothing (P04): no conditions
#guard (regionalServiceHoursPerDay {} == 0)

-- petition only, election held (P04): no strike majority
#guard (regionalServiceHoursPerDay {petitionFiled := true, majorityStriking := false, electionHeld := true} == 0)

-- strike only, election held (P04): no petition
#guard (regionalServiceHoursPerDay {petitionFiled := false, majorityStriking := true, electionHeld := true} == 0)

-- election held only (P04): no petition
#guard (regionalServiceHoursPerDay {electionHeld := true} == 0)

-- strike case is not 0 (P04): 24 hours required
#guard ((regionalServiceHoursPerDay {petitionFiled := true, majorityStriking := true} != 0) == true)

-- before vs after election (P04): 24 - 0
#guard (regionalServiceHoursPerDay {petitionFiled := true, majorityStriking := true, electionHeld := false} - regionalServiceHoursPerDay {petitionFiled := true, majorityStriking := true, electionHeld := true} == 24)

-- strike case not 23 (P04): full 24 hours
#guard ((regionalServiceHoursPerDay {petitionFiled := true, majorityStriking := true} == 23) == false)

-- strike only, no election, defaults (P04): no petition
#guard (regionalServiceHoursPerDay {majorityStriking := true} == 0)

end CaliforniaLaw.LAB.S1142_5
