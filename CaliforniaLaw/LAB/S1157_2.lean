/-!
# Labor Code § 1157.2

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** In any election where none of the choices on the ballot receives a majority, a runoff shall be conducted, the ballot providing for a selection between the two choices receiving the largest and second largest number of valid votes cast in the election.
-/

/-!
## Choices made where the text is open

- "Majority" is read as more than half of valid votes cast (as in the header). Confirm.
- How are ties for second place (or for first) resolved on the runoff ballot? Not stated; always 2 choices modelled.
- An election with no choices is treated as needing no runoff; a one-choice election with zero votes would count as needing a runoff yet cannot have two choices.
- The in-force date is not exact (1975-1977); not modelled.
- An election with no choices or no valid votes at all (empty list or all zeros): whether "none receives a majority" calls for a runoff is not clear.
- How a tie for first or second place is handled when picking which two choices go on the runoff ballot.
-/

/-!
## Points a checker marked as unclear or missing

- with an empty ballot (no choices), 'none of the choices receives a majority' is literally true. The code returns runoffRequired=false. That is a fair reading, because there are no 'two choices' to put on a runoff ballot.
- a single choice with zero votes ([0]) gives runoffRequired=true and runoffBallotChoices=2, although only one choice exists. P01 assumes there are at least two choices, so the text doesn't settle this case.
- when zero votes are cast ([0,0]), the code requires a runoff. That follows the literal words, since no choice received a majority.
- runoffBallotChoices only returns how many choices go on the runoff ballot (2). It never says which ones: the largest and second-largest vote-getters required by P01. There is also no way to show ties for first or second place, and those change who is on the runoff ballot.
- the facts only hold valid votes per choice. If a majority were measured against all ballots cast, including invalid ones, or against registered voters, the result could change, and that can't be expressed here.
-/

namespace CaliforniaLaw.LAB.S1157_2

/-- An election with its results. -/
structure Case where
  /-- Valid votes cast for each choice on the ballot, one entry per choice (P01). Invalid votes are excluded. -/
  validVotesPerChoice : List Nat := []
  deriving DecidableEq, Repr

/-- Whether a runoff must be conducted: true when no choice receives a majority (more than half) of the valid votes cast (P01). -/
-- "In any election where none of the choices on the ballot receives a majority, a runoff shall be conducted"
-- Majority = more than half of valid votes cast. An election with no choices is treated as no election (false).
def runoffRequired (c : Case) : Bool :=
  let total := c.validVotesPerChoice.foldl (· + ·) 0
  !c.validVotesPerChoice.isEmpty && !(c.validVotesPerChoice.any (fun v => decide (2 * v > total)))

/-- Number of choices on the runoff ballot: 2 if a runoff is required, else 0. Does not say how ties for second place are resolved (P01). -/
-- "the ballot providing for a selection between the two choices receiving the largest and second largest number of valid votes"
def runoffBallotChoices (c : Case) : Nat :=
  if runoffRequired c then 2 else 0

#guard runoffRequired { validVotesPerChoice := [51, 49] } = false
#guard runoffRequired { validVotesPerChoice := [50, 50] } = true
#guard runoffRequired { validVotesPerChoice := [50, 49] } = false
#guard runoffRequired { validVotesPerChoice := [40, 35, 25] } = true
#guard runoffRequired { validVotesPerChoice := [] } = false
#guard runoffRequired { validVotesPerChoice := [0, 0] } = true
#guard runoffBallotChoices { validVotesPerChoice := [40, 35, 25] } = 2
#guard runoffBallotChoices { validVotesPerChoice := [51, 49] } = 0
#guard runoffBallotChoices { validVotesPerChoice := [50, 50] } = 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly half, three choices (P01): 5 of 10 is not more than half
#guard (runoffRequired {validVotesPerChoice := [5, 4, 1]} == true)

-- one over half (P01): 6 of 10 is a majority
#guard (runoffRequired {validVotesPerChoice := [6, 3, 1]} == false)

-- 50 of 100 (P01): exactly half is not a majority
#guard (runoffRequired {validVotesPerChoice := [50, 49, 1]} == true)

-- 51 of 100 (P01): 51 > 50
#guard (runoffRequired {validVotesPerChoice := [51, 48, 1]} == false)

-- 49 of 100 leading (P01): no choice over half
#guard (runoffRequired {validVotesPerChoice := [49, 30, 21]} == true)

-- odd total, 5 of 11 (P01): 5 is not more than 5.5
#guard (runoffRequired {validVotesPerChoice := [5, 4, 2]} == true)

-- odd total, 6 of 11 (P01): 6 > 5.5
#guard (runoffRequired {validVotesPerChoice := [6, 5]} == false)

-- two-way tie (P01): each has exactly half
#guard (runoffRequired {validVotesPerChoice := [2, 2]} == true)

-- majority not listed first (P01): 7 of 11 is a majority
#guard (runoffRequired {validVotesPerChoice := [1, 3, 7]} == false)

-- single choice (P01): 5 of 5 is a majority
#guard (runoffRequired {validVotesPerChoice := [5]} == false)

-- ballot size runoff (P01): runoff between two choices
#guard (runoffBallotChoices {validVotesPerChoice := [5, 4, 1]} == 2)

-- ballot size no runoff (P01): majority reached, no runoff
#guard (runoffBallotChoices {validVotesPerChoice := [6, 3, 1]} == 0)

-- ballot size, many choices (P01): 30 of 100, runoff is between two choices
#guard (runoffBallotChoices {validVotesPerChoice := [30, 25, 20, 15, 10]} == 2)

-- ballot size, tie for second (P01): 4 of 10 no majority; runoff ballot has two choices
#guard (runoffBallotChoices {validVotesPerChoice := [4, 3, 3]} == 2)

-- ballot size, 51 of 100 (P01): majority
#guard (runoffBallotChoices {validVotesPerChoice := [51, 48, 1]} == 0)

-- ballot size, 50 of 100 (P01): exactly half is not a majority
#guard (runoffBallotChoices {validVotesPerChoice := [50, 50]} == 2)

end CaliforniaLaw.LAB.S1157_2
