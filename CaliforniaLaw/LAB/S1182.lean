/-!
# Labor Code § 1182

Status: **passed**

## The law

Stats. 1980, Ch. 1083. In force from between 1980-01-01 and 1982-01-01 (exact day not in files).

**P01** (a) After receipt of the wage board report and the public hearings on the proposed regulations, the commission may, upon its own motion, amend or rescind an existing order or promulgate a new order.

**P02** However, with respect to proposed regulations based on recommendations supported by at least two-thirds of the members of the wage board, the commission shall adopt such proposed regulations, unless it finds there is no substantial evidence to support such recommendations.

**P03** (b) If at any time the federal minimum wage applicable to employees covered by the Fair Labor Standards Act of 1938, as amended, prior to February 1, 1967, is scheduled to exceed the minimum wage fixed by the commission, the provisions of Sections 1178 and 1178.5 pertaining to wage boards shall be waived and the commission shall, in a public meeting, adopt an order fixing a new minimum wage at the scheduled higher federal minimum wage.

**P04** The effective date of such order shall be the same as the effective date of the federal minimum wage, and such order shall not become operative in the event the scheduled increase in the federal minimum wage does not become operative.
-/

/-!
## Choices made where the text is open

- With zero wage board members, I treat the two-thirds test as not met (no recommendation exists). Confirm.
- P03: I read "scheduled to exceed" as strictly greater than the state minimum.
- P04: the order is not operative if the federal increase does not become operative; I model this as no required wage (0). Confirm that this is the intended effect.
- P03 only applies to the federal minimum wage "prior to February 1, 1967" version; the header gives one scheduled figure and I trust it is that one.
- A wage board with zero members (or zero supporting out of zero): whether "at least two-thirds of the members" is met is not meaningful from the words.
-/

/-!
## Points a checker marked as unclear or missing

- P02's duty to adopt comes as a 'However' to P01, whose powers arise only after the commission receives the wage board report and holds the public hearings. The facts cannot express whether those steps have happened, so mustAdoptProposed may return true before the duty exists.
-/

namespace CaliforniaLaw.LAB.S1182

/-- A wage order situation before the commission. -/
structure Case where
  /-- Total number of members of the wage board (P02). -/
  wageBoardMembers : Nat := 0
  /-- Number of wage board members supporting the recommendation behind a proposed regulation (P02). -/
  membersSupporting : Nat := 0
  /-- The commission finds there is no substantial evidence to support the recommendations (P02). -/
  noSubstantialEvidenceFound : Bool := false
  /-- The state minimum wage fixed by the commission, in cents per hour (P03). -/
  stateMinimumCents : Nat := 0
  /-- The scheduled federal minimum wage for employees covered by the Fair Labor Standards Act of 1938 as amended prior to February 1, 1967, in cents per hour (P03). -/
  federalScheduledMinimumCents : Nat := 0
  /-- The scheduled federal increase actually becomes operative (P04). -/
  federalIncreaseOperative : Bool := true
  deriving DecidableEq, Repr

/-- Whether the commission must adopt the proposed regulations from a wage board recommendation: at least two-thirds of the board supports it (membersSupporting * 3 >= wageBoardMembers * 2) and the commission has not found no substantial evidence (P02). Does NOT cover the commission's discretion to amend or rescind on its own motion (P01). -/
-- "with respect to proposed regulations based on recommendations supported by at least two-thirds of the
-- members of the wage board, the commission shall adopt such proposed regulations, unless it finds there
-- is no substantial evidence to support such recommendations."
-- "Unless" attaches to the duty to adopt. An empty board (0 members) is treated as no recommendation.
def mustAdoptProposed (c : Case) : Bool :=
  c.wageBoardMembers > 0
    && c.membersSupporting * 3 >= c.wageBoardMembers * 2
    && !c.noSubstantialEvidenceFound

/-- The new minimum wage in cents per hour the commission must fix by order at a public meeting, waiving wage board procedures: the scheduled federal minimum if it exceeds the state minimum and the increase is operative; otherwise 0 (no order required) (P03, P04). Does NOT cover the effective date, which is the federal effective date. -/
-- "If at any time the federal minimum wage ... is scheduled to exceed the minimum wage fixed by the
-- commission, ... the commission shall ... adopt an order fixing a new minimum wage at the scheduled
-- higher federal minimum wage." "such order shall not become operative in the event the scheduled
-- increase in the federal minimum wage does not become operative."
def requiredMinimumWageCents (c : Case) : Nat :=
  if c.federalScheduledMinimumCents > c.stateMinimumCents && c.federalIncreaseOperative then
    c.federalScheduledMinimumCents
  else 0

#guard mustAdoptProposed { wageBoardMembers := 9, membersSupporting := 6 } = true
#guard mustAdoptProposed { wageBoardMembers := 9, membersSupporting := 5 } = false
#guard mustAdoptProposed { wageBoardMembers := 9, membersSupporting := 9 } = true
#guard mustAdoptProposed { wageBoardMembers := 9, membersSupporting := 6, noSubstantialEvidenceFound := true } = false
#guard mustAdoptProposed {} = false
#guard requiredMinimumWageCents { stateMinimumCents := 100, federalScheduledMinimumCents := 101 } = 101
#guard requiredMinimumWageCents { stateMinimumCents := 100, federalScheduledMinimumCents := 100 } = 0
#guard requiredMinimumWageCents { stateMinimumCents := 100, federalScheduledMinimumCents := 99 } = 0
#guard requiredMinimumWageCents { stateMinimumCents := 100, federalScheduledMinimumCents := 150, federalIncreaseOperative := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 6 of 9 support (P02): exactly two-thirds (18 >= 18)
#guard (mustAdoptProposed {wageBoardMembers := 9, membersSupporting := 6} == true)

-- 5 of 9 support (P02): 15 < 18, under two-thirds
#guard (mustAdoptProposed {wageBoardMembers := 9, membersSupporting := 5} == false)

-- 7 of 9 support (P02): 21 >= 18
#guard (mustAdoptProposed {wageBoardMembers := 9, membersSupporting := 7} == true)

-- 7 of 10 support (P02): 21 >= 20
#guard (mustAdoptProposed {wageBoardMembers := 10, membersSupporting := 7} == true)

-- 6 of 10 support (P02): 18 < 20
#guard (mustAdoptProposed {wageBoardMembers := 10, membersSupporting := 6} == false)

-- unanimous but no substantial evidence (P02): unless finds no substantial evidence
#guard (mustAdoptProposed {wageBoardMembers := 9, membersSupporting := 9, noSubstantialEvidenceFound := true} == false)

-- 6 of 9, no substantial evidence (P02): finding defeats the duty
#guard (mustAdoptProposed {wageBoardMembers := 9, membersSupporting := 6, noSubstantialEvidenceFound := true} == false)

-- federal one cent higher (P03 P04): scheduled to exceed; fix at federal
#guard (requiredMinimumWageCents {stateMinimumCents := 1000, federalScheduledMinimumCents := 1001} == 1001)

-- federal equal (P03): does not exceed
#guard (requiredMinimumWageCents {stateMinimumCents := 1000, federalScheduledMinimumCents := 1000} == 0)

-- federal lower (P03): does not exceed
#guard (requiredMinimumWageCents {stateMinimumCents := 1000, federalScheduledMinimumCents := 999} == 0)

-- federal higher, operative (P03 P04): order at scheduled federal wage
#guard (requiredMinimumWageCents {stateMinimumCents := 1000, federalScheduledMinimumCents := 1100, federalIncreaseOperative := true} == 1100)

-- federal higher, not operative (P04): order does not become operative
#guard (requiredMinimumWageCents {stateMinimumCents := 1000, federalScheduledMinimumCents := 1100, federalIncreaseOperative := false} == 0)

-- federal lower, not operative (P03 P04): no order
#guard (requiredMinimumWageCents {stateMinimumCents := 1000, federalScheduledMinimumCents := 900, federalIncreaseOperative := false} == 0)

-- audit 1 case 0 (whole section): Other side: P03 makes the duty to adopt depend on the federal wage being 'scheduled' to exceed, so an order fixing 150 is still adopted. But under P04 that order never takes effect when the federal increase fails, so no 150 minimum is required in practice. The defined measure covers only an operative requirement and returns 0 here, not 150.
#guard !(requiredMinimumWageCents { stateMinimumCents := 100, federalScheduledMinimumCents := 150, federalIncreaseOperative := false } == 150)

end CaliforniaLaw.LAB.S1182
