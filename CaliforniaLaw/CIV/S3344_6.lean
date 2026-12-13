/-!
# Civil Code § 3344.6

Status: **passed**

## The law

Stats. 1991, Ch. 1051, Sec. 1 (SB 209, 1991-92 session). In force from 1992-01-01.

**P01** (a) Any candidate for elective office whose election or defeat is expressly advocated in any campaign advertisement which violates subdivision (a) of Section 115.2 of the Penal Code shall have a civil cause of action against any person committing the violation.

**P02** (b) If a mass mailing or other printed matter which violates subdivision (a) of Section 115.2 of the Penal Code expressly advocates the election or defeat of more than one candidate, only the candidate or candidates to whom the misstatement or misrepresentation directly relates shall have a civil cause of
action pursuant to this section.

**P03** (c) Any person bringing a cause of action pursuant to this section may recover damages in an amount of two times the cost of the communication, but not to exceed fifty thousand dollars ($50,000).
-/

/-!
## Choices made where the text is open

- P03: "the cost of the communication" is not tied to a particular communication (unlike the sister section); with several candidates in one mailing it is unclear whether each gets two times the whole cost or a share. I use the one cost field.
- P02: the "directly relates" test is applied only when more than one candidate is advocated; with one candidate, the claimant needs no such link.
- P03: the cap of $50,000 is taken per claimant, not per communication.
-/

/-!
## Points a checker marked as unclear or missing

- P03 says the claimant 'may recover' two times the cost, capped at $50,000. The code returns min(2*cost, $50,000) as the maximum. That fits the words.
- P02 limits standing only for a 'mass mailing or other printed matter'. The code has no separate medium fact, so advocatesMoreThanOneCandidate does both jobs. Its documentation limits it to mass mailings or printed matter, so a broadcast ad naming several candidates must be entered as false. Followed carefully, the answers are correct.
-/

namespace CaliforniaLaw.CIV.S3344_6

/-- Facts about a campaign communication and a candidate who may sue. Money in cents. -/
structure Case where
  /-- P01: the claimant is a candidate for elective office. -/
  claimantIsCandidate : Bool := true
  /-- P01: the campaign advertisement expressly advocates the claimant's election or defeat. -/
  expresslyAdvocatesClaimantElectionOrDefeat : Bool := true
  /-- P01: the advertisement violates Penal Code 115.2(a). That question belongs to the other section and is a single yes/no here. -/
  violatesPenalCode115_2a : Bool := false
  /-- P02: the mass mailing or printed matter expressly advocates the election or defeat of more than one candidate. -/
  advocatesMoreThanOneCandidate : Bool := false
  /-- P02: the misstatement or misrepresentation directly relates to the claimant. -/
  misstatementDirectlyRelatesToClaimant : Bool := true
  /-- P03: the cost of the communication, in cents. -/
  costOfCommunicationCents : Nat := 0
  deriving DecidableEq, Repr

/-- True if the claimant has a civil cause of action against the person who committed the violation. Does NOT cover whether the person is liable or proof of the violation. -/
-- (a) "Any candidate for elective office whose election or defeat is expressly advocated in any
-- campaign advertisement which violates subdivision (a) of Section 115.2 of the Penal Code
-- shall have a civil cause of action against any person committing the violation."
-- (b) "If a mass mailing or other printed matter ... expressly advocates the election or defeat
-- of more than one candidate, only the candidate or candidates to whom the misstatement or
-- misrepresentation directly relates shall have a civil cause of action"
def hasCauseOfAction (c : Case) : Bool :=
  c.claimantIsCandidate && c.expresslyAdvocatesClaimantElectionOrDefeat && c.violatesPenalCode115_2a &&
    (!c.advocatesMoreThanOneCandidate || c.misstatementDirectlyRelatesToClaimant)

/-- Maximum damages in cents recoverable: two times the cost of the communication, capped at $50,000 (5,000,000 cents); 0 if there is no cause of action. Does NOT cover other relief. -/
-- (c) "may recover damages in an amount of two times the cost of the communication, but not to
-- exceed fifty thousand dollars ($50,000)."
def maxDamagesCents (c : Case) : Nat :=
  if hasCauseOfAction c then min (2 * c.costOfCommunicationCents) 5000000 else 0

-- Tests
#guard hasCauseOfAction ({ violatesPenalCode115_2a := true } : Case) = true
#guard hasCauseOfAction ({ violatesPenalCode115_2a := false } : Case) = false
#guard hasCauseOfAction ({ violatesPenalCode115_2a := true, claimantIsCandidate := false } : Case) = false
#guard hasCauseOfAction ({ violatesPenalCode115_2a := true, expresslyAdvocatesClaimantElectionOrDefeat := false } : Case) = false
#guard hasCauseOfAction ({ violatesPenalCode115_2a := true, advocatesMoreThanOneCandidate := true, misstatementDirectlyRelatesToClaimant := false } : Case) = false
#guard hasCauseOfAction ({ violatesPenalCode115_2a := true, advocatesMoreThanOneCandidate := true, misstatementDirectlyRelatesToClaimant := true } : Case) = true
#guard hasCauseOfAction ({ violatesPenalCode115_2a := true, advocatesMoreThanOneCandidate := false, misstatementDirectlyRelatesToClaimant := false } : Case) = true
#guard maxDamagesCents ({ violatesPenalCode115_2a := true, costOfCommunicationCents := 1000 } : Case) = 2000
#guard maxDamagesCents ({ violatesPenalCode115_2a := true, costOfCommunicationCents := 2500000 } : Case) = 5000000
#guard maxDamagesCents ({ violatesPenalCode115_2a := true, costOfCommunicationCents := 2500001 } : Case) = 5000000
#guard maxDamagesCents ({ violatesPenalCode115_2a := true, costOfCommunicationCents := 2499999 } : Case) = 4999998
#guard maxDamagesCents ({ violatesPenalCode115_2a := false, costOfCommunicationCents := 1000 } : Case) = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violating ad advocating claimant (P01): candidate expressly advocated in violating ad
#guard (hasCauseOfAction {violatesPenalCode115_2a := true} == true)

-- no violation (P01): ad must violate 115.2(a)
#guard (hasCauseOfAction {violatesPenalCode115_2a := false} == false)

-- not a candidate (P01): only candidates
#guard (hasCauseOfAction {claimantIsCandidate := false, violatesPenalCode115_2a := true} == false)

-- claimant not expressly advocated (P01): election or defeat must be expressly advocated
#guard (hasCauseOfAction {expresslyAdvocatesClaimantElectionOrDefeat := false, violatesPenalCode115_2a := true} == false)

-- multiple candidates, misstatement relates (P02): candidate to whom misstatement directly relates
#guard (hasCauseOfAction {violatesPenalCode115_2a := true, advocatesMoreThanOneCandidate := true, misstatementDirectlyRelatesToClaimant := true} == true)

-- multiple candidates, misstatement does not relate (P02): only candidates the misstatement directly relates to
#guard (hasCauseOfAction {violatesPenalCode115_2a := true, advocatesMoreThanOneCandidate := true, misstatementDirectlyRelatesToClaimant := false} == false)

-- single candidate, relation flag false (P01 P02): P02 limit only applies to more than one candidate
#guard (hasCauseOfAction {violatesPenalCode115_2a := true, advocatesMoreThanOneCandidate := false, misstatementDirectlyRelatesToClaimant := false} == true)

-- damages double cost (P03): two times cost
#guard (maxDamagesCents {violatesPenalCode115_2a := true, costOfCommunicationCents := 100000} == 200000)

-- damages exactly at cap (P03): 2 x $25,000 = $50,000
#guard (maxDamagesCents {violatesPenalCode115_2a := true, costOfCommunicationCents := 2500000} == 5000000)

-- damages one cent under cap (P03): 2 x 2,499,999
#guard (maxDamagesCents {violatesPenalCode115_2a := true, costOfCommunicationCents := 2499999} == 4999998)

-- damages one cent over half-cap (P03): capped at $50,000
#guard (maxDamagesCents {violatesPenalCode115_2a := true, costOfCommunicationCents := 2500001} == 5000000)

-- damages far over cap (P03): capped
#guard (maxDamagesCents {violatesPenalCode115_2a := true, costOfCommunicationCents := 10000000} == 5000000)

-- no cause of action, no damages (P02 P03): no cause of action
#guard (maxDamagesCents {violatesPenalCode115_2a := true, advocatesMoreThanOneCandidate := true, misstatementDirectlyRelatesToClaimant := false, costOfCommunicationCents := 100000} == 0)

-- no violation, no damages (P01 P03): no cause of action
#guard (maxDamagesCents {violatesPenalCode115_2a := false, costOfCommunicationCents := 100000} == 0)

end CaliforniaLaw.CIV.S3344_6
