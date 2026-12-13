/-!
# Labor Code § 1154.6

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** It shall be an unfair labor practice for an employer or labor organization, or their agents, willfully to arrange for persons to become employees for the primary purpose of voting in elections.
-/

/-!
## Choices made where the text is open

- Whether arranging for a single person (not "persons") to become an employee is covered.
- How "primary purpose" is judged when voting is one of several equal purposes.
-/

namespace CaliforniaLaw.LAB.S1154_6

/-- Facts about one act of arranging employment (LAB 1154.6). -/
structure Case where
  /-- The actor is an employer, a labor organization, or an agent of either (P01). -/
  actorIsEmployerOrUnionOrAgent : Bool := false
  /-- The actor arranged for persons to become employees (P01). -/
  arrangedForPersonsToBecomeEmployees : Bool := false
  /-- The arrangement was willful (P01). -/
  willful : Bool := false
  /-- The primary purpose of the arrangement was for the persons to vote in elections (P01). -/
  primaryPurposeIsVoting : Bool := false
  deriving DecidableEq, Repr

/-- True if the act is an unfair labor practice under this section (P01). -/
-- "It shall be an unfair labor practice for an employer or labor organization, or their agents,
-- willfully to arrange for persons to become employees for the primary purpose of voting in elections."
-- All four facts are required.
def isUnfairLaborPractice (c : Case) : Bool :=
  c.actorIsEmployerOrUnionOrAgent && c.arrangedForPersonsToBecomeEmployees
  && c.willful && c.primaryPurposeIsVoting

/-- Test base: all four facts true. -/
def votingBase : Case :=
  { actorIsEmployerOrUnionOrAgent := true, arrangedForPersonsToBecomeEmployees := true,
    willful := true, primaryPurposeIsVoting := true }

#guard isUnfairLaborPractice votingBase == true
#guard isUnfairLaborPractice {} == false
#guard isUnfairLaborPractice { votingBase with actorIsEmployerOrUnionOrAgent := false } == false
#guard isUnfairLaborPractice { votingBase with arrangedForPersonsToBecomeEmployees := false } == false
#guard isUnfairLaborPractice { votingBase with willful := false } == false
#guard isUnfairLaborPractice { votingBase with primaryPurposeIsVoting := false } == false
#guard isUnfairLaborPractice { votingBase with willful := true, primaryPurposeIsVoting := true } == true
#guard isUnfairLaborPractice { actorIsEmployerOrUnionOrAgent := true, arrangedForPersonsToBecomeEmployees := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements (P01): every element met
#guard (isUnfairLaborPractice {actorIsEmployerOrUnionOrAgent := true, arrangedForPersonsToBecomeEmployees := true, willful := true, primaryPurposeIsVoting := true} == true)

-- actor not employer/union/agent (P01): actor element missing
#guard (isUnfairLaborPractice {arrangedForPersonsToBecomeEmployees := true, willful := true, primaryPurposeIsVoting := true} == false)

-- no arrangement (P01): must arrange for persons to become employees
#guard (isUnfairLaborPractice {actorIsEmployerOrUnionOrAgent := true, willful := true, primaryPurposeIsVoting := true} == false)

-- not willful (P01): must be willful
#guard (isUnfairLaborPractice {actorIsEmployerOrUnionOrAgent := true, arrangedForPersonsToBecomeEmployees := true, primaryPurposeIsVoting := true} == false)

-- voting not primary purpose (P01): primary purpose must be voting
#guard (isUnfairLaborPractice {actorIsEmployerOrUnionOrAgent := true, arrangedForPersonsToBecomeEmployees := true, willful := true} == false)

-- nothing (P01): no elements
#guard (isUnfairLaborPractice {} == false)

-- only actor (P01): other elements missing
#guard (isUnfairLaborPractice {actorIsEmployerOrUnionOrAgent := true} == false)

-- only arrangement (P01): other elements missing
#guard (isUnfairLaborPractice {arrangedForPersonsToBecomeEmployees := true} == false)

-- only willful (P01): other elements missing
#guard (isUnfairLaborPractice {willful := true} == false)

-- only voting purpose (P01): other elements missing
#guard (isUnfairLaborPractice {primaryPurposeIsVoting := true} == false)

-- actor and arrangement only (P01): not willful, no voting purpose
#guard (isUnfairLaborPractice {actorIsEmployerOrUnionOrAgent := true, arrangedForPersonsToBecomeEmployees := true} == false)

-- willful voting purpose, no actor or arrangement (P01): no qualifying actor or arrangement
#guard (isUnfairLaborPractice {willful := true, primaryPurposeIsVoting := true} == false)

end CaliforniaLaw.LAB.S1154_6
