/-!
# Civil Code § 1575

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** Undue influence consists:
1.

**P02** In the use, by one in whom a confidence is reposed by another, or who holds a real or apparent authority over him, of such confidence or authority for the purpose of obtaining an unfair advantage over him;
2.

**P03** In taking an unfair advantage of another’s weakness of mind; or,
3.

**P04** In taking a grossly oppressive and unfair advantage of another’s necessities or distress.
-/

namespace CaliforniaLaw.CIV.S1575

/-- Facts about one act possibly constituting undue influence (Civil Code 1575). -/
structure Case where
  /-- The actor is a person in whom the other reposed confidence (P02). -/
  confidenceReposedInActor : Bool := false
  /-- The actor holds real or apparent authority over the other (P02). -/
  actorHoldsAuthority : Bool := false
  /-- The actor used that confidence or authority for the purpose of obtaining an unfair advantage over the other (P02). -/
  usedForUnfairAdvantage : Bool := false
  /-- The actor took unfair advantage of the other's weakness of mind (P03). -/
  tookAdvantageOfWeakMind : Bool := false
  /-- The actor took a grossly oppressive and unfair advantage of the other's necessities or distress (P04). -/
  tookOppressiveAdvantageOfDistress : Bool := false
  deriving DecidableEq, Repr

/-- Whether the act is undue influence under any of the three kinds in this section (P01-P04). Does NOT cover remedies. -/
/- "Undue influence consists: 1. In the use, by one in whom a confidence is reposed by another, or who
   holds a real or apparent authority over him, of such confidence or authority for the purpose of
   obtaining an unfair advantage over him; 2. In taking an unfair advantage of another's weakness of
   mind; or, 3. In taking a grossly oppressive and unfair advantage of another's necessities or distress."
   The "or" inside item 1 joins confidence / authority; the three items are alternatives. -/
def isUndueInfluence (c : Case) : Bool :=
  ((c.confidenceReposedInActor || c.actorHoldsAuthority) && c.usedForUnfairAdvantage) ||
  c.tookAdvantageOfWeakMind || c.tookOppressiveAdvantageOfDistress

#guard isUndueInfluence {} == false
#guard isUndueInfluence { confidenceReposedInActor := true, usedForUnfairAdvantage := true } == true
#guard isUndueInfluence { actorHoldsAuthority := true, usedForUnfairAdvantage := true } == true
#guard isUndueInfluence { confidenceReposedInActor := true } == false
#guard isUndueInfluence { actorHoldsAuthority := true } == false
#guard isUndueInfluence { usedForUnfairAdvantage := true } == false
#guard isUndueInfluence { tookAdvantageOfWeakMind := true } == true
#guard isUndueInfluence { tookOppressiveAdvantageOfDistress := true } == true
#guard isUndueInfluence { confidenceReposedInActor := true, actorHoldsAuthority := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing (P01): no kind met
#guard (isUndueInfluence {} == false)

-- confidence used (P02): first kind via confidence
#guard (isUndueInfluence {confidenceReposedInActor := true, usedForUnfairAdvantage := true} == true)

-- authority used (P02): first kind via authority
#guard (isUndueInfluence {actorHoldsAuthority := true, usedForUnfairAdvantage := true} == true)

-- both confidence and authority used (P02): first kind
#guard (isUndueInfluence {confidenceReposedInActor := true, actorHoldsAuthority := true, usedForUnfairAdvantage := true} == true)

-- confidence but not used (P02): must use it for unfair advantage
#guard (isUndueInfluence {confidenceReposedInActor := true} == false)

-- authority but not used (P02): must use it for unfair advantage
#guard (isUndueInfluence {actorHoldsAuthority := true} == false)

-- used but no confidence or authority (P02): first kind needs one in whom confidence reposed or with authority
#guard (isUndueInfluence {usedForUnfairAdvantage := true} == false)

-- weakness of mind (P03): second kind
#guard (isUndueInfluence {tookAdvantageOfWeakMind := true} == true)

-- oppressive advantage of distress (P04): third kind
#guard (isUndueInfluence {tookOppressiveAdvantageOfDistress := true} == true)

-- weakness plus distress (P03 P04): either suffices
#guard (isUndueInfluence {tookAdvantageOfWeakMind := true, tookOppressiveAdvantageOfDistress := true} == true)

-- confidence not used plus weak mind (P02 P03): second kind independent
#guard (isUndueInfluence {confidenceReposedInActor := true, tookAdvantageOfWeakMind := true} == true)

-- all (P02 P03 P04): all kinds
#guard (isUndueInfluence {confidenceReposedInActor := true, actorHoldsAuthority := true, usedForUnfairAdvantage := true, tookAdvantageOfWeakMind := true, tookOppressiveAdvantageOfDistress := true} == true)

end CaliforniaLaw.CIV.S1575
