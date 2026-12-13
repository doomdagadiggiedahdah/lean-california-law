/-!
# Business and Professions Code § 16800

Status: **passed**

## The law

Stats. 1953, Ch. 67. In force from between 1953-01-01 and 1955-01-01 (exact day not in files).

**P01** It is unlawful for any two or more persons, or corporations, to combine or agree together to do any act which will, in any respect, prevent any person from buying livestock at any place in this State.
-/

namespace CaliforniaLaw.BPC.S16800

/-- A combination or agreement concerning livestock buying (P01). -/
structure Case where
  /-- Number of persons or corporations who combined or agreed together (P01 "two or more"). -/
  partiesCount : Nat := 0
  /-- They combined or agreed to do an act (P01). -/
  combinedOrAgreed : Bool := false
  /-- The act would, in any respect, prevent any person from buying livestock (P01). -/
  actPreventsBuyingLivestock : Bool := false
  /-- The buying prevented is at a place in California (P01 "any place in this State"). -/
  placeInCalifornia : Bool := true
  deriving DecidableEq, Repr

/-- True when the combination or agreement is unlawful (P01). Does NOT cover penalties. -/
/- P01: "It is unlawful for any two or more persons, or corporations, to combine or agree together to do any
   act which will, in any respect, prevent any person from buying livestock at any place in this State." -/
def isUnlawful (c : Case) : Bool :=
  decide (2 ≤ c.partiesCount) && c.combinedOrAgreed && c.actPreventsBuyingLivestock && c.placeInCalifornia

#guard isUnlawful { partiesCount := 2, combinedOrAgreed := true, actPreventsBuyingLivestock := true } == true
#guard isUnlawful { partiesCount := 1, combinedOrAgreed := true, actPreventsBuyingLivestock := true } == false
#guard isUnlawful { partiesCount := 3, combinedOrAgreed := true, actPreventsBuyingLivestock := true } == true
#guard isUnlawful { partiesCount := 0, combinedOrAgreed := true, actPreventsBuyingLivestock := true } == false
#guard isUnlawful { partiesCount := 2, combinedOrAgreed := false, actPreventsBuyingLivestock := true } == false
#guard isUnlawful { partiesCount := 2, combinedOrAgreed := true, actPreventsBuyingLivestock := false } == false
#guard isUnlawful { partiesCount := 2, combinedOrAgreed := true, actPreventsBuyingLivestock := true, placeInCalifornia := false } == false
#guard isUnlawful {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- two parties (P01): two or more combine to prevent buying livestock
#guard (isUnlawful {partiesCount := 2, combinedOrAgreed := true, actPreventsBuyingLivestock := true} == true)

-- one party (P01): needs two or more
#guard (isUnlawful {partiesCount := 1, combinedOrAgreed := true, actPreventsBuyingLivestock := true} == false)

-- three parties (P01): more than two
#guard (isUnlawful {partiesCount := 3, combinedOrAgreed := true, actPreventsBuyingLivestock := true} == true)

-- zero parties (P01): needs two or more
#guard (isUnlawful {partiesCount := 0, combinedOrAgreed := true, actPreventsBuyingLivestock := true} == false)

-- no agreement (P01): must combine or agree
#guard (isUnlawful {partiesCount := 2, combinedOrAgreed := false, actPreventsBuyingLivestock := true} == false)

-- act does not prevent buying (P01): act must prevent buying livestock
#guard (isUnlawful {partiesCount := 2, combinedOrAgreed := true, actPreventsBuyingLivestock := false} == false)

-- outside California (P01): any place in this State
#guard (isUnlawful {partiesCount := 2, combinedOrAgreed := true, actPreventsBuyingLivestock := true, placeInCalifornia := false} == false)

-- default (P01): nothing met
#guard (isUnlawful {} == false)

-- many parties (P01): two or more
#guard (isUnlawful {partiesCount := 50, combinedOrAgreed := true, actPreventsBuyingLivestock := true} == true)

-- one party outside state (P01): two conditions fail
#guard (isUnlawful {partiesCount := 1, combinedOrAgreed := true, actPreventsBuyingLivestock := true, placeInCalifornia := false} == false)

-- two parties nothing else (P01): no agreement, no prevention
#guard (isUnlawful {partiesCount := 2} == false)

-- two parties agreed, in California explicit (P01): all met
#guard (isUnlawful {partiesCount := 2, combinedOrAgreed := true, actPreventsBuyingLivestock := true, placeInCalifornia := true} == true)

end CaliforniaLaw.BPC.S16800
