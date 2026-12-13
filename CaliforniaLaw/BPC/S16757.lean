/-!
# Business and Professions Code § 16757

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** (a) In prosecutions under this chapter, it is sufficient to prove that a trust or combination exists, and that the defendant belonged to it, or acted for or in connection with it, without proving all the members belonging to it, or proving or producing any article of agreement, or any written instrument on which it may have been based, or that it was evidenced by any written instrument at all.

**P02** (b) The character of the trust or combination alleged may be established by proof of its general reputation as such.
-/

/-!
## Choices made where the text is open

- Reputation proof is read as sufficient on its own to establish character ("may be established"). Whether a court may still demand more is not decided.
- "belonged to it, or acted for or in connection with it" is one fact (defendantMembershipProved); either way counts.
- Whether the "reputation" and "other proof" routes exclude each other is not addressed; either is enough.
-/

/-!
## Points a checker marked as unclear or missing

- characterEstablished also returns true for 'characterProvedOtherwise'. P02 only allows proof by general reputation and says nothing about other means. This adds to the section but doesn't contradict it.
- characterEstablished treats reputation proof as conclusive. P02 says the character 'may be established' by reputation, which arguably makes such proof admissible and capable of sufficing rather than automatically sufficient.
- the section applies only to 'prosecutions under this chapter'; there is no fact for the kind of proceeding.
-/

namespace CaliforniaLaw.BPC.S16757

/-- Facts about the proof offered in one prosecution under this chapter (Business and Professions Code 16757). -/
structure Case where
  /-- The prosecution proved that a trust or combination exists (P01). -/
  trustExistsProved : Bool := false
  /-- The prosecution proved the defendant belonged to it, or acted for or in connection with it (P01). -/
  defendantMembershipProved : Bool := false
  /-- The prosecution proved all the members of the trust. Not required (P01). -/
  allMembersProved : Bool := false
  /-- The prosecution proved or produced an article of agreement or written instrument, or that it was evidenced in writing. Not required (P01). -/
  writtenInstrumentProved : Bool := false
  /-- The only proof of the character of the trust or combination alleged is its general reputation as such (P02). -/
  characterProvedByReputation : Bool := false
  /-- The character of the trust or combination was proved by some other means (P02). -/
  characterProvedOtherwise : Bool := false
  deriving DecidableEq, Repr

/-- Whether the proof suffices on the existence and defendant's connection elements: a trust exists and the defendant belonged to it or acted for it (P01). Does NOT cover other elements of the offense or the weight of evidence. -/
-- P01: "it is sufficient to prove that a trust or combination exists, and that the defendant belonged to it, or acted for or in connection with it, without proving all the members ... or any written instrument"
-- allMembersProved and writtenInstrumentProved are deliberately ignored.
def existenceAndMembershipSufficient (c : Case) : Bool :=
  c.trustExistsProved && c.defendantMembershipProved

/-- Whether the character of the trust or combination is adequately established: by general reputation or by other proof (P02). -/
-- P02: "The character of the trust or combination alleged may be established by proof of its general reputation as such."
def characterEstablished (c : Case) : Bool :=
  c.characterProvedByReputation || c.characterProvedOtherwise

#guard existenceAndMembershipSufficient {} == false
#guard existenceAndMembershipSufficient { trustExistsProved := true, defendantMembershipProved := true } == true
#guard existenceAndMembershipSufficient { trustExistsProved := true } == false
#guard existenceAndMembershipSufficient { defendantMembershipProved := true } == false
#guard existenceAndMembershipSufficient { trustExistsProved := true, defendantMembershipProved := true, allMembersProved := false, writtenInstrumentProved := false } == true
#guard existenceAndMembershipSufficient { allMembersProved := true, writtenInstrumentProved := true } == false
#guard characterEstablished {} == false
#guard characterEstablished { characterProvedByReputation := true } == true
#guard characterEstablished { characterProvedOtherwise := true } == true
#guard characterEstablished { characterProvedByReputation := true, characterProvedOtherwise := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- trust and membership proved (P01): sufficient without all members or writings
#guard (existenceAndMembershipSufficient {trustExistsProved := true, defendantMembershipProved := true} == true)

-- trust only (P01): must also prove defendant belonged or acted for it
#guard (existenceAndMembershipSufficient {trustExistsProved := true} == false)

-- membership only (P01): must prove trust exists
#guard (existenceAndMembershipSufficient {defendantMembershipProved := true} == false)

-- nothing proved (P01): neither element
#guard (existenceAndMembershipSufficient {} == false)

-- both plus all members and writing (P01): extra proof does no harm
#guard (existenceAndMembershipSufficient {trustExistsProved := true, defendantMembershipProved := true, allMembersProved := true, writtenInstrumentProved := true} == true)

-- all members and writing but no trust or membership (P01): the required elements are missing
#guard (existenceAndMembershipSufficient {allMembersProved := true, writtenInstrumentProved := true} == false)

-- trust and written instrument, no membership (P01): defendant's connection not proved
#guard (existenceAndMembershipSufficient {trustExistsProved := true, writtenInstrumentProved := true, allMembersProved := true} == false)

-- character by reputation only (P02): general reputation suffices
#guard (characterEstablished {characterProvedByReputation := true} == true)

-- character by other proof (P02): other proof
#guard (characterEstablished {characterProvedOtherwise := true} == true)

-- character by both (P02): either suffices
#guard (characterEstablished {characterProvedByReputation := true, characterProvedOtherwise := true} == true)

-- character not proved (P02): no proof of character
#guard (characterEstablished {trustExistsProved := true, defendantMembershipProved := true} == false)

-- reputation plus full existence proof (P01 P02): both functions satisfied
#guard (characterEstablished {trustExistsProved := true, defendantMembershipProved := true, characterProvedByReputation := true} == true && existenceAndMembershipSufficient {trustExistsProved := true, defendantMembershipProved := true, characterProvedByReputation := true} == true)

-- nothing at all: character (P02): no proof
#guard (characterEstablished {} == false)

end CaliforniaLaw.BPC.S16757
