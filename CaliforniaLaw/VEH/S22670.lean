/-!
# Vehicle Code § 22670

Status: **passed**

## The law

Stats. 2004, Ch. 650, Sec. 10 (AB 3047, 2003-04 session). In force from 2005-01-01.

**P01** (a) For lien sale purposes, the public agency causing the removal of the vehicle shall determine if the estimated value of the vehicle that has been ordered removed, towed, or stored is five hundred dollars ($500) or less, over five hundred dollars ($500) but four thousand dollars ($4,000) or less, or over four thousand dollars ($4,000).

**P02** (b) If the public agency fails or refuses to put a value on, or to estimate the value of, the vehicle within three days after the date of
removal of the vehicle, the garage keeper specified in Section 22851 or the garage keeper’s agent shall determine, under penalty of perjury, if the estimated value of the vehicle that has been ordered removed, towed, or stored, is five hundred dollars ($500) or less, over five hundred dollars ($500) but four thousand dollars ($4,000) or less, or over four thousand dollars ($4,000).
-/

/-!
## Choices made where the text is open

- P02: "fails or refuses ... within three days" is read as: if the agency did not value the vehicle within three days, the garage keeper determines. The text does not say what happens if the agency values it late (after day three) after the garage keeper has already valued it. I treat late valuation as a failure.
- The header has no fact for the date of removal or the date of agency valuation beyond the within-three-days flag. That seems enough, so nothing is missing.
-/

/-!
## Points a checker marked as unclear or missing

- the 'three days after the date of removal' boundary is folded into the boolean agencyValuedWithinThreeDays, so day counting (whether day 3 is inclusive) cannot be tested.
- the garage keeper's 'under penalty of perjury' requirement is not represented.
-/

namespace CaliforniaLaw.VEH.S22670

/-- Who determines the estimated value of a removed vehicle for lien sale purposes. -/
inductive Determiner where
  /-- P01: the public agency that caused the removal. -/
  | agency
  /-- P02: the garage keeper (or agent), under penalty of perjury. -/
  | garageKeeper
  deriving DecidableEq, Repr

/-- The value band for lien sale purposes (P01, P02). -/
inductive Band where
  /-- $500 or less. -/
  | upTo500
  /-- Over $500 but $4,000 or less. -/
  | from500To4000
  /-- Over $4,000. -/
  | over4000
  deriving DecidableEq, Repr

/-- Facts about a vehicle ordered removed, towed or stored. -/
structure Case where
  /-- P01/P02: the estimated value of the vehicle, in cents. -/
  estimatedValueCents : Nat := 0
  /-- P02: the public agency valued the vehicle within three days after the date of removal. -/
  agencyValuedWithinThreeDays : Bool := false
  deriving DecidableEq, Repr

/-- Answer: who must determine the value band (agency, or garage keeper if the agency failed or refused to value within three days). Does NOT cover the lien sale itself. -/
-- P01 "the public agency causing the removal of the vehicle shall determine if the estimated value ..."
-- P02 "If the public agency fails or refuses to put a value on, or to estimate the value of, the vehicle within three
-- days after the date of removal of the vehicle, the garage keeper ... or the garage keeper's agent shall determine,
-- under penalty of perjury, ..."
def determiner (c : Case) : Determiner :=
  if c.agencyValuedWithinThreeDays then Determiner.agency else Determiner.garageKeeper

/-- Answer: the value band the estimated value falls in. Does NOT cover who determines it. -/
-- "five hundred dollars ($500) or less, over five hundred dollars ($500) but four thousand dollars ($4,000) or less,
-- or over four thousand dollars ($4,000)" -- $500 = 50000 cents, $4,000 = 400000 cents.
def valueBand (c : Case) : Band :=
  if c.estimatedValueCents ≤ 50000 then Band.upTo500
  else if c.estimatedValueCents ≤ 400000 then Band.from500To4000
  else Band.over4000

#guard valueBand { estimatedValueCents := 0 } == Band.upTo500
#guard valueBand { estimatedValueCents := 49999 } == Band.upTo500
#guard valueBand { estimatedValueCents := 50000 } == Band.upTo500
#guard valueBand { estimatedValueCents := 50001 } == Band.from500To4000
#guard valueBand { estimatedValueCents := 399999 } == Band.from500To4000
#guard valueBand { estimatedValueCents := 400000 } == Band.from500To4000
#guard valueBand { estimatedValueCents := 400001 } == Band.over4000
#guard determiner { agencyValuedWithinThreeDays := true } == Determiner.agency
#guard determiner { agencyValuedWithinThreeDays := false } == Determiner.garageKeeper
#guard determiner {} == Determiner.garageKeeper

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- agency valued in time (P01): agency determines
#guard (determiner {agencyValuedWithinThreeDays := true} == Determiner.agency)

-- agency did not value in time (P02): garage keeper takes over
#guard (determiner {agencyValuedWithinThreeDays := false} == Determiner.garageKeeper)

-- garage keeper, high value (P02): value does not change who determines
#guard (determiner {estimatedValueCents := 400001, agencyValuedWithinThreeDays := false} == Determiner.garageKeeper)

-- agency, low value (P01): agency valued in time
#guard (determiner {estimatedValueCents := 100, agencyValuedWithinThreeDays := true} == Determiner.agency)

-- zero value (P01): $0 is $500 or less
#guard (valueBand {estimatedValueCents := 0} == Band.upTo500)

-- $499.99 (P01): under $500
#guard (valueBand {estimatedValueCents := 49999} == Band.upTo500)

-- exactly $500 (P01): $500 or less
#guard (valueBand {estimatedValueCents := 50000} == Band.upTo500)

-- $500.01 (P01): over $500
#guard (valueBand {estimatedValueCents := 50001} == Band.from500To4000)

-- $3,999.99 (P01): under $4,000
#guard (valueBand {estimatedValueCents := 399999} == Band.from500To4000)

-- exactly $4,000 (P01): $4,000 or less
#guard (valueBand {estimatedValueCents := 400000} == Band.from500To4000)

-- $4,000.01 (P01): over $4,000
#guard (valueBand {estimatedValueCents := 400001} == Band.over4000)

-- $100,000 (P01): over $4,000
#guard (valueBand {estimatedValueCents := 10000000} == Band.over4000)

-- garage keeper band at $500 (P02): same bands for garage keeper
#guard (valueBand {estimatedValueCents := 50000, agencyValuedWithinThreeDays := false} == Band.upTo500)

-- garage keeper band at $4,000.01 (P02): same bands for garage keeper
#guard (valueBand {estimatedValueCents := 400001, agencyValuedWithinThreeDays := false} == Band.over4000)

end CaliforniaLaw.VEH.S22670
