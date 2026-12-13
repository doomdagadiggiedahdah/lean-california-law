/-!
# Labor Code § 1303

Status: **passed**

## The law

Stats. 2017, Ch. 561, Sec. 153 (AB 1516, 2017-18 session). In force from 2018-01-01.

**P01** Any person, or agent or officer of that person, employing either directly or indirectly through third persons, or any parent or guardian of a minor affected by this chapter who violates any provision of this chapter, or who employs, or permits any minor to be employed in violation of this chapter, is guilty of a misdemeanor, punishable by a fine of not less than one thousand dollars ($1,000) nor more than five thousand dollars ($5,000) or imprisonment in the county jail for not more than six months, or both.

**P02** Any person who willfully violates this chapter shall, upon conviction, be subject to a fine of not more than ten thousand dollars ($10,000) or to imprisonment in the county jail for not more than six months, or both.

**P03** A person shall not be imprisoned under this section, except for an offense committed after
the conviction of that person for a prior offense under this chapter.
-/

/-!
## Choices made where the text is open

- A willful violation also violates P01, so the $1,000 minimum and $5,000 cap of P01 might still apply alongside the $10,000 cap of P02. I read P02 as replacing P01 for willful violations (min 0, max $10,000), as the header suggests.
- P03 says "under this section": I applied the imprisonment bar to both P01 and P02 offenses.
- "Or both" (fine and imprisonment together) is not modelled; only the limits are.
- Whether a conviction needs the violated flag to be true: I keyed only on the convicted flag.
- Convicted but `violated := false`: inconsistent facts; left out.
-/

/-!
## Points a checker marked as unclear or missing

- a willful violator also 'violates any provision of this chapter' and so falls within P01 too. The code applies only P02 and sets the minimum fine to 0, dropping P01's $1,000 floor. Applying both (floor $1,000, cap $10,000) would also be a fair reading.
- the 'or both' combinations and the choice between fine and jail are not modelled; only the bounds are returned.
-/

namespace CaliforniaLaw.LAB.S1303

/-- Facts about one person's offense under the chapter. -/
structure Case where
  /-- The person (or agent/officer, or parent/guardian of a minor) violated the chapter, or employed or permitted a minor to be employed in violation of it (P01). -/
  violated : Bool := false
  /-- The violation was willful (P02). -/
  willful : Bool := false
  /-- The person has been convicted of this offense (P02). -/
  convicted : Bool := false
  /-- The offense was committed after the person's conviction for a prior offense under this chapter (P03). -/
  committedAfterPriorConviction : Bool := false
  deriving DecidableEq, Repr

/-- Minimum fine in cents for a conviction (P01: 100000 for a non-willful violation; no minimum stated for willful, so 0). Zero if not convicted. -/
-- "... punishable by a fine of not less than one thousand dollars ($1,000) nor more than five
-- thousand dollars ($5,000) ..." (P01). "Any person who willfully violates this chapter
-- shall, upon conviction, be subject to a fine of not more than ten thousand dollars
-- ($10,000) ..." (P02).
-- Reading: willful conviction falls under P02 (no minimum); otherwise P01.
def minFineCents (c : Case) : Nat :=
  if !c.convicted then 0
  else if c.willful then 0
  else 100000

/-- Maximum fine in cents for a conviction (P01: 500000 non-willful; P02: 1000000 willful). Zero if not convicted. -/
-- Same quotes as above: $5,000 maximum, or $10,000 for a willful violation.
def maxFineCents (c : Case) : Nat :=
  if !c.convicted then 0
  else if c.willful then 1000000
  else 500000

/-- Maximum county jail term in months (6) if imprisonment is allowed; 0 if not convicted or if imprisonment is barred by P03 (no prior conviction before the offense). -/
-- "imprisonment in the county jail for not more than six months" (P01, P02).
-- "A person shall not be imprisoned under this section, except for an offense committed after
-- the conviction of that person for a prior offense under this chapter." (P03)
def maxJailMonths (c : Case) : Nat :=
  if c.convicted && c.committedAfterPriorConviction then 6 else 0

#guard minFineCents { convicted := true, violated := true } == 100000
#guard maxFineCents { convicted := true, violated := true } == 500000
#guard minFineCents { convicted := true, violated := true, willful := true } == 0
#guard maxFineCents { convicted := true, violated := true, willful := true } == 1000000
#guard minFineCents { violated := true } == 0
#guard maxFineCents { violated := true, willful := true } == 0
#guard maxJailMonths { convicted := true, violated := true } == 0
#guard maxJailMonths { convicted := true, violated := true, committedAfterPriorConviction := true } == 6
#guard maxJailMonths { violated := true, committedAfterPriorConviction := true } == 0
#guard maxJailMonths { convicted := true, willful := true, committedAfterPriorConviction := true } == 6

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- non-willful convicted min (P01): not less than $1,000
#guard (minFineCents {violated := true, convicted := true} == 100000)

-- non-willful convicted max (P01): not more than $5,000
#guard (maxFineCents {violated := true, convicted := true} == 500000)

-- non-willful no prior jail (P01 P03): no imprisonment without prior conviction
#guard (maxJailMonths {violated := true, convicted := true, committedAfterPriorConviction := false} == 0)

-- non-willful with prior jail (P01 P03): six months, prior conviction
#guard (maxJailMonths {violated := true, convicted := true, committedAfterPriorConviction := true} == 6)

-- willful max (P02): not more than $10,000
#guard (maxFineCents {violated := true, willful := true, convicted := true} == 1000000)

-- willful min (P02): no minimum stated for willful (per header)
#guard (minFineCents {violated := true, willful := true, convicted := true} == 0)

-- willful with prior jail (P02 P03): six months
#guard (maxJailMonths {violated := true, willful := true, convicted := true, committedAfterPriorConviction := true} == 6)

-- willful no prior jail (P02 P03): P03 bars imprisonment
#guard (maxJailMonths {violated := true, willful := true, convicted := true} == 0)

-- not convicted min (P01): not convicted
#guard (minFineCents {violated := true, convicted := false} == 0)

-- not convicted max (P01): not convicted
#guard (maxFineCents {violated := true, convicted := false} == 0)

-- not convicted, prior flag, jail (P03): not convicted
#guard (maxJailMonths {violated := true, convicted := false, committedAfterPriorConviction := true} == 0)

-- willful not convicted max (P02): not convicted
#guard (maxFineCents {violated := true, willful := true, convicted := false} == 0)

-- non-willful with prior, fine unchanged (P01 P03): prior conviction does not change fine
#guard (maxFineCents {violated := true, convicted := true, committedAfterPriorConviction := true} == 500000)

end CaliforniaLaw.LAB.S1303
