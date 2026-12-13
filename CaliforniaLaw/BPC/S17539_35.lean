/-!
# Business and Professions Code § 17539.35

Status: **passed**

## The law

Stats. 1994, Ch. 1074, Sec. 1 (SB 861, 1993-94 session). In force from 1995-01-01.

**P01** No person shall advertise, offer, or operate any contest, as defined in subdivision (e) of Section 17539.3, in which any prize, including any money, property, service, or other matter of value, may be awarded or transferred if the opportunity to win that prize is conditioned on a minimum number of entries or contest participants.
-/

namespace CaliforniaLaw.BPC.S17539_35

/-- Facts about one person's conduct regarding a contest (P01). -/
structure Case where
  /-- The scheme is a "contest" as defined in subdivision (e) of Section 17539.3 (a question defined by that section) (P01). -/
  isContestAsDefined : Bool := false
  /-- The person advertises, offers, or operates the contest (P01). -/
  advertisesOffersOrOperates : Bool := false
  /-- A prize (money, property, service, or other matter of value) may be awarded or transferred (P01). -/
  prizeMayBeAwarded : Bool := false
  /-- The opportunity to win the prize is conditioned on a minimum number of entries or contest participants (P01). -/
  conditionedOnMinimumEntriesOrParticipants : Bool := false
  deriving DecidableEq, Repr

/-- True if the conduct is prohibited by this section (P01). Does not cover exemptions in other sections, penalties, or other laws. -/
-- "No person shall advertise, offer, or operate any contest, as defined in subdivision (e) of
-- Section 17539.3, in which any prize ... may be awarded or transferred if the opportunity to win
-- that prize is conditioned on a minimum number of entries or contest participants."
-- All four facts must hold; "advertise, offer, or operate" is any one of the three.
def isProhibited (c : Case) : Bool :=
  c.isContestAsDefined && c.advertisesOffersOrOperates && c.prizeMayBeAwarded
    && c.conditionedOnMinimumEntriesOrParticipants

#guard isProhibited { isContestAsDefined := true, advertisesOffersOrOperates := true, prizeMayBeAwarded := true, conditionedOnMinimumEntriesOrParticipants := true } = true
#guard isProhibited { advertisesOffersOrOperates := true, prizeMayBeAwarded := true, conditionedOnMinimumEntriesOrParticipants := true } = false
#guard isProhibited { isContestAsDefined := true, prizeMayBeAwarded := true, conditionedOnMinimumEntriesOrParticipants := true } = false
#guard isProhibited { isContestAsDefined := true, advertisesOffersOrOperates := true, conditionedOnMinimumEntriesOrParticipants := true } = false
#guard isProhibited { isContestAsDefined := true, advertisesOffersOrOperates := true, prizeMayBeAwarded := true } = false
#guard isProhibited {} = false
#guard isProhibited { isContestAsDefined := true, advertisesOffersOrOperates := true } = false
#guard isProhibited { prizeMayBeAwarded := true, conditionedOnMinimumEntriesOrParticipants := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements present (P01): contest, advertised/operated, prize, conditioned on minimum entries
#guard (isProhibited {isContestAsDefined := true, advertisesOffersOrOperates := true, prizeMayBeAwarded := true, conditionedOnMinimumEntriesOrParticipants := true} == true)

-- not a contest (P01): P01 covers only contests as defined
#guard (isProhibited {isContestAsDefined := false, advertisesOffersOrOperates := true, prizeMayBeAwarded := true, conditionedOnMinimumEntriesOrParticipants := true} == false)

-- person does not advertise, offer or operate (P01): P01 prohibits advertising, offering or operating
#guard (isProhibited {isContestAsDefined := true, advertisesOffersOrOperates := false, prizeMayBeAwarded := true, conditionedOnMinimumEntriesOrParticipants := true} == false)

-- no prize (P01): P01 requires a prize that may be awarded
#guard (isProhibited {isContestAsDefined := true, advertisesOffersOrOperates := true, prizeMayBeAwarded := false, conditionedOnMinimumEntriesOrParticipants := true} == false)

-- no minimum-entries condition (P01): P01 requires conditioning on a minimum number of entries or participants
#guard (isProhibited {isContestAsDefined := true, advertisesOffersOrOperates := true, prizeMayBeAwarded := true, conditionedOnMinimumEntriesOrParticipants := false} == false)

-- nothing present (P01): no element met
#guard (isProhibited {} == false)

-- not contest and no minimum (P01): two elements missing
#guard (isProhibited {isContestAsDefined := false, advertisesOffersOrOperates := true, prizeMayBeAwarded := true, conditionedOnMinimumEntriesOrParticipants := false} == false)

-- no conduct and no prize (P01): two elements missing
#guard (isProhibited {isContestAsDefined := true, advertisesOffersOrOperates := false, prizeMayBeAwarded := false, conditionedOnMinimumEntriesOrParticipants := true} == false)

-- only minimum condition (P01): three elements missing
#guard (isProhibited {conditionedOnMinimumEntriesOrParticipants := true} == false)

-- only contest (P01): three elements missing
#guard (isProhibited {isContestAsDefined := true} == false)

-- all except contest via anonymous constructor (P01): not a contest
#guard (isProhibited ⟨false, true, true, true⟩ == false)

-- all true via anonymous constructor (P01): all elements present
#guard (decide (isProhibited ⟨true, true, true, true⟩ = true))

end CaliforniaLaw.BPC.S17539_35
