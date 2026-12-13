/-!
# Code of Civil Procedure § 116.790

Status: **passed**

## The law

Stats. 1991, Ch. 915, Sec. 27 (SB 771, 1991-92 session). In force from 1992-01-01.

**P01** If the superior court finds that the appeal was without substantial merit and not based on good faith, but was intended to harass or delay the other party, or to encourage the other party to abandon the claim, the court may award the other party (a) attorney’s fees actually and reasonably incurred in connection with the appeal, not exceeding one thousand dollars ($1,000), and (b) any actual loss of earnings and any expenses of transportation and lodging actually and reasonably incurred in connection with the appeal, not exceeding one thousand dollars ($1,000), following a hearing on the matter.
-/

/-!
## Choices made where the text is open

- The text says "without substantial merit and not based on good faith, but was intended to harass or delay": it is read as all three findings being required, with "or" inside the intent finding only. A person should confirm.
- Whether the hearing must come before the award or may be held on the same occasion is not stated; only that a hearing was held is checked.
-/

/-!
## Points a checker marked as unclear or missing

- the award may go only to 'the other party' (not the appellant). The Case has no field for which party is asking, so an appellant's request cannot be shown to yield 0.
-/

namespace CaliforniaLaw.CCP.S116_790

/-- Facts about a small claims appeal and a request for costs (CCP 116.790). -/
structure Case where
  /-- P01: the superior court found the appeal was without substantial merit. -/
  withoutSubstantialMerit : Bool := false
  /-- P01: the court found the appeal was not based on good faith. -/
  notInGoodFaith : Bool := false
  /-- P01: the court found the appeal was intended to harass or delay the other party, or to encourage the other party to abandon the claim. -/
  intendedToHarassDelayOrDiscourage : Bool := false
  /-- P01: a hearing on the matter was held. -/
  hearingHeld : Bool := false
  /-- P01(a): attorney's fees actually and reasonably incurred in connection with the appeal, in cents. -/
  attorneyFeesCents : Nat := 0
  /-- P01(b): actual loss of earnings actually and reasonably incurred, in cents. -/
  lostEarningsCents : Nat := 0
  /-- P01(b): transportation and lodging expenses actually and reasonably incurred, in cents. -/
  transportationLodgingCents : Nat := 0
  deriving DecidableEq, Repr

/-- The most, in cents, the court may award the other party: attorney's fees up to 100000 plus lost earnings and transportation/lodging expenses together up to 100000. 0 if the findings are not all made or no hearing was held. The award is discretionary ("may"), so this is a ceiling, not a required amount. -/
/- P01: "If the superior court finds that the appeal was without substantial merit and not based on good
faith, but was intended to harass or delay the other party, or to encourage the other party to abandon
the claim, the court may award the other party (a) attorney's fees ... not exceeding one thousand
dollars ($1,000), and (b) any actual loss of earnings and any expenses of transportation and lodging ...
not exceeding one thousand dollars ($1,000), following a hearing on the matter." All three findings
and the hearing are required; the (b) cap covers earnings and travel together. -/
def maxAwardCents (c : Case) : Nat :=
  if c.withoutSubstantialMerit && c.notInGoodFaith && c.intendedToHarassDelayOrDiscourage && c.hearingHeld then
    Nat.min c.attorneyFeesCents 100000 + Nat.min (c.lostEarningsCents + c.transportationLodgingCents) 100000
  else 0

#guard maxAwardCents { withoutSubstantialMerit := true, notInGoodFaith := true, intendedToHarassDelayOrDiscourage := true, hearingHeld := true, attorneyFeesCents := 150000, lostEarningsCents := 50000, transportationLodgingCents := 20000 } == 170000
#guard maxAwardCents { withoutSubstantialMerit := true, notInGoodFaith := true, intendedToHarassDelayOrDiscourage := true, hearingHeld := true, attorneyFeesCents := 100000, lostEarningsCents := 100000 } == 200000
#guard maxAwardCents { withoutSubstantialMerit := true, notInGoodFaith := true, intendedToHarassDelayOrDiscourage := true, hearingHeld := true, attorneyFeesCents := 100001, lostEarningsCents := 100001 } == 200000
#guard maxAwardCents { withoutSubstantialMerit := true, notInGoodFaith := true, intendedToHarassDelayOrDiscourage := true, hearingHeld := true, attorneyFeesCents := 99999, lostEarningsCents := 99999 } == 199998
#guard maxAwardCents { withoutSubstantialMerit := true, notInGoodFaith := true, intendedToHarassDelayOrDiscourage := true, hearingHeld := true, lostEarningsCents := 60000, transportationLodgingCents := 60000 } == 100000
#guard maxAwardCents { withoutSubstantialMerit := false, notInGoodFaith := true, intendedToHarassDelayOrDiscourage := true, hearingHeld := true, attorneyFeesCents := 5000 } == 0
#guard maxAwardCents { withoutSubstantialMerit := true, notInGoodFaith := false, intendedToHarassDelayOrDiscourage := true, hearingHeld := true, attorneyFeesCents := 5000 } == 0
#guard maxAwardCents { withoutSubstantialMerit := true, notInGoodFaith := true, intendedToHarassDelayOrDiscourage := false, hearingHeld := true, attorneyFeesCents := 5000 } == 0
#guard maxAwardCents { withoutSubstantialMerit := true, notInGoodFaith := true, intendedToHarassDelayOrDiscourage := true, hearingHeld := false, attorneyFeesCents := 5000 } == 0
#guard maxAwardCents {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all findings, modest amounts (P01): 50000 fees + (30000+20000) expenses, both under caps
#guard (maxAwardCents {withoutSubstantialMerit := true, notInGoodFaith := true, intendedToHarassDelayOrDiscourage := true, hearingHeld := true, attorneyFeesCents := 50000, lostEarningsCents := 30000, transportationLodgingCents := 20000} == 100000)

-- fees exactly $1,000 (P01): not exceeding $1,000 includes $1,000
#guard (maxAwardCents {withoutSubstantialMerit := true, notInGoodFaith := true, intendedToHarassDelayOrDiscourage := true, hearingHeld := true, attorneyFeesCents := 100000} == 100000)

-- fees one cent under cap (P01): under cap, full amount
#guard (maxAwardCents {withoutSubstantialMerit := true, notInGoodFaith := true, intendedToHarassDelayOrDiscourage := true, hearingHeld := true, attorneyFeesCents := 99999} == 99999)

-- fees one cent over cap (P01): fees capped at $1,000
#guard (maxAwardCents {withoutSubstantialMerit := true, notInGoodFaith := true, intendedToHarassDelayOrDiscourage := true, hearingHeld := true, attorneyFeesCents := 100001} == 100000)

-- expenses exactly $1,000 (P01): (b) total 100000, at cap
#guard (maxAwardCents {withoutSubstantialMerit := true, notInGoodFaith := true, intendedToHarassDelayOrDiscourage := true, hearingHeld := true, lostEarningsCents := 60000, transportationLodgingCents := 40000} == 100000)

-- expenses one cent under (P01): (b) total under cap
#guard (maxAwardCents {withoutSubstantialMerit := true, notInGoodFaith := true, intendedToHarassDelayOrDiscourage := true, hearingHeld := true, lostEarningsCents := 60000, transportationLodgingCents := 39999} == 99999)

-- expenses one cent over (P01): (b) capped at $1,000
#guard (maxAwardCents {withoutSubstantialMerit := true, notInGoodFaith := true, intendedToHarassDelayOrDiscourage := true, hearingHeld := true, lostEarningsCents := 60000, transportationLodgingCents := 40001} == 100000)

-- both categories over cap (P01): 1000 + 1000 dollars
#guard (maxAwardCents {withoutSubstantialMerit := true, notInGoodFaith := true, intendedToHarassDelayOrDiscourage := true, hearingHeld := true, attorneyFeesCents := 250000, lostEarningsCents := 150000, transportationLodgingCents := 50000} == 200000)

-- fees over, expenses under (P01): 100000 + 17345
#guard (maxAwardCents {withoutSubstantialMerit := true, notInGoodFaith := true, intendedToHarassDelayOrDiscourage := true, hearingHeld := true, attorneyFeesCents := 300000, lostEarningsCents := 12345, transportationLodgingCents := 5000} == 117345)

-- fees under, expenses over (P01): 25000 + capped 100000
#guard (maxAwardCents {withoutSubstantialMerit := true, notInGoodFaith := true, intendedToHarassDelayOrDiscourage := true, hearingHeld := true, attorneyFeesCents := 25000, lostEarningsCents := 0, transportationLodgingCents := 180000} == 125000)

-- no amounts (P01): only actually incurred amounts may be awarded
#guard (maxAwardCents {withoutSubstantialMerit := true, notInGoodFaith := true, intendedToHarassDelayOrDiscourage := true, hearingHeld := true} == 0)

-- appeal had substantial merit (P01): finding of no substantial merit required
#guard (maxAwardCents {withoutSubstantialMerit := false, notInGoodFaith := true, intendedToHarassDelayOrDiscourage := true, hearingHeld := true, attorneyFeesCents := 50000, lostEarningsCents := 50000} == 0)

-- appeal in good faith (P01): finding of no good faith required
#guard (maxAwardCents {withoutSubstantialMerit := true, notInGoodFaith := false, intendedToHarassDelayOrDiscourage := true, hearingHeld := true, attorneyFeesCents := 50000, lostEarningsCents := 50000} == 0)

-- no intent to harass/delay/discourage (P01): finding of intent to harass, delay or discourage required
#guard (maxAwardCents {withoutSubstantialMerit := true, notInGoodFaith := true, intendedToHarassDelayOrDiscourage := false, hearingHeld := true, attorneyFeesCents := 50000, lostEarningsCents := 50000} == 0)

-- no hearing (P01): award follows a hearing on the matter
#guard (maxAwardCents {withoutSubstantialMerit := true, notInGoodFaith := true, intendedToHarassDelayOrDiscourage := true, hearingHeld := false, attorneyFeesCents := 50000, lostEarningsCents := 50000} == 0)

-- nothing found (P01): no findings, no hearing
#guard (maxAwardCents {attorneyFeesCents := 300000, lostEarningsCents := 300000, transportationLodgingCents := 300000} == 0)

end CaliforniaLaw.CCP.S116_790
