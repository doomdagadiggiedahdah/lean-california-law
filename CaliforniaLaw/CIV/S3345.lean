/-!
# Civil Code § 3345

Status: **passed**

## The law

Stats. 2022, Ch. 78, Sec. 1 (AB 1730, 2021-22 session). In force from 2023-01-01.

**P01** (a) This section shall apply only in actions brought by, on behalf of, or for the benefit of those individuals specified in paragraphs (1) to (3), inclusive, to redress unfair or deceptive acts or practices or unfair methods of competition.

**P02** (1) Senior citizens, as defined in subdivision (f) of Section 1761.

**P03** (2) Disabled persons, as defined in subdivision (g)
of Section 1761.

**P04** (3) Veterans, as defined in Section 18540.4 of the Government Code.

**P05** (b) Whenever a trier of fact is authorized by a statute to impose either a fine, or a civil penalty or other penalty, or any other remedy the purpose or effect of which is to punish or deter, and the amount of the fine, penalty, or other remedy is subject to the trier of fact’s discretion, the trier of fact shall consider
the factors set forth in paragraphs (1) to (3), inclusive, in addition to other appropriate factors, in determining the amount of fine, civil penalty or other penalty, or other remedy to impose.

**P06** Whenever the trier of fact makes an affirmative finding in regard to one or more of the factors set forth in paragraphs (1) to (3), inclusive, it may impose a fine, civil penalty or other penalty, or other remedy in an amount up to three times greater than authorized by the statute, or, where the statute does not authorize a specific amount, up to three times greater than the amount the trier of fact would impose in the absence of that affirmative
finding.

**P07** (1) Whether the defendant knew or should have known that
their conduct was directed to one or more senior citizens, disabled persons, or veterans.

**P08** (2) Whether the defendant’s conduct caused one or more senior citizens, disabled persons, or veterans to suffer: loss or encumbrance of a primary residence, principal employment, or source of income; substantial loss of property set aside for retirement, or for personal or family care and maintenance; or substantial loss of payments received under a pension or retirement plan or a government benefits program, or assets essential to the health or welfare of the senior citizen, disabled person, or veteran.

**P09** (3) Whether one or more senior citizens, disabled persons, or veterans are substantially more vulnerable than other members of the public to the defendant’s conduct because of age, poor health or infirmity, impaired understanding, restricted mobility, or disability, and actually suffered substantial physical, emotional, or economic damage resulting from the defendant’s conduct.
-/

/-!
## Choices made where the text is open

- "Up to three times greater than authorized" (P06) could mean 3x the base or 4x the base (base plus three times). I used 3x, as the header says.
- Whether the three factors (P07-P09) are applied by the trier of fact itself or only by a finding: I treat a true finding flag as the affirmative finding; the section does not say who proves it or to what standard.
- Whether the "action brought by, on behalf of, or for the benefit of" a protected person (P01) needs a protected person to be a named party or only a beneficiary: I use the header flags as given.
- The max amount is only raised when the section applies AND a discretionary penalty exists; I treat a non-discretionary penalty as not raised (P05 "subject to the trier of fact's discretion").
- Maximum amount when the penalty is not discretionary but a finding is made: whether the tripling in P06 still reaches non-discretionary amounts is not settled.
- "Up to three times greater than" could be read as base plus three times base (4x); the header fixes 3x, so only that reading is tested.
-/

/-!
## Points a checker marked as unclear or missing

- P06 'up to three times greater than' is read as 3x the base, not base + 3x base (4x). This is a fair plain reading.
- maxAmountCents allows the enhancement only when discretionaryPenalty (P05) is true. P06 is worded independently ('whenever the trier of fact makes an affirmative finding'), but the findings come from the P05 consideration, so tying the two together is a fair reading.
- P05 also lets the trier consider 'other appropriate factors'. These are not modeled, and the code gives only a cap, not the amount actually imposed.
- P09 has two parts that must both hold: substantially more vulnerable AND actually suffered substantial damage. The code collapses them into one Bool, so a finding of vulnerability alone cannot be expressed separately.
-/

namespace CaliforniaLaw.CIV.S3345

/-- One fine or penalty decision. Money in cents. -/
structure Case where
  /-- The action is brought to redress unfair or deceptive acts or practices or unfair methods of competition (P01). -/
  redressUnfairOrDeceptive : Bool := true
  /-- The action is brought by, for, or for the benefit of a senior citizen as defined in Civil Code 1761(f) (one yes/no; defined elsewhere) (P02). -/
  forSeniorCitizen : Bool := false
  /-- ... of a disabled person as defined in Civil Code 1761(g) (P03). -/
  forDisabledPerson : Bool := false
  /-- ... of a veteran as defined in Government Code 18540.4 (P04). -/
  forVeteran : Bool := false
  /-- A statute authorizes a fine, civil penalty, other penalty, or other punitive or deterrent remedy whose amount is within the trier of fact's discretion (P05). -/
  discretionaryPenalty : Bool := true
  /-- The amount the statute authorizes, or if it authorizes no specific amount, the amount the trier of fact would impose without the affirmative finding, in cents (P06). -/
  baseAmountCents : Nat := 0
  /-- Affirmative finding: defendant knew or should have known the conduct was directed to seniors, disabled persons or veterans (P07). -/
  findingKnewOrShouldHaveKnown : Bool := false
  /-- Affirmative finding: the conduct caused such persons the listed losses (home, employment, income, retirement or care property, pension or benefits, essential assets) (P08). -/
  findingCausedListedLoss : Bool := false
  /-- Affirmative finding: such persons were substantially more vulnerable and actually suffered substantial damage (P09). -/
  findingSubstantiallyMoreVulnerable : Bool := false
  deriving DecidableEq, Repr

-- Helper: at least one of the three factor findings was affirmatively made (P06-P09).
def anyFinding (c : Case) : Bool :=
  c.findingKnewOrShouldHaveKnown || c.findingCausedListedLoss || c.findingSubstantiallyMoreVulnerable

/-- Whether the section applies and the trier of fact must consider the three factors in P07-P09 (P01, P05). `true` means it must. -/
-- (a) "This section shall apply only in actions brought by, on behalf of, or for the benefit of those
-- individuals specified in paragraphs (1) to (3), inclusive, to redress unfair or deceptive acts or practices
-- or unfair methods of competition."
-- (b) "Whenever a trier of fact is authorized by a statute to impose either a fine, or a civil penalty or other
-- penalty, ... and the amount ... is subject to the trier of fact's discretion, the trier of fact shall consider the factors ..."
def mustConsiderFactors (c : Case) : Bool :=
  c.redressUnfairOrDeceptive && (c.forSeniorCitizen || c.forDisabledPerson || c.forVeteran) && c.discretionaryPenalty

/-- The largest amount in cents that may be imposed: three times baseAmountCents if the section applies and at least one affirmative finding was made, else baseAmountCents (P06). Does NOT say what the trier actually imposes. -/
-- "Whenever the trier of fact makes an affirmative finding in regard to one or more of the factors ..., it may
-- impose a fine ... in an amount up to three times greater than authorized by the statute, or, where the statute
-- does not authorize a specific amount, up to three times greater than the amount the trier of fact would impose
-- in the absence of that affirmative finding."
-- Plainest reading: "three times greater than" = 3 x base (not 4 x). Listed in the open points above.
def maxAmountCents (c : Case) : Nat :=
  if mustConsiderFactors c && anyFinding c then 3 * c.baseAmountCents else c.baseAmountCents

#guard mustConsiderFactors {} = false
#guard mustConsiderFactors { forSeniorCitizen := true } = true
#guard mustConsiderFactors { forDisabledPerson := true } = true
#guard mustConsiderFactors { forVeteran := true } = true
#guard mustConsiderFactors { forSeniorCitizen := true, redressUnfairOrDeceptive := false } = false
#guard mustConsiderFactors { forSeniorCitizen := true, discretionaryPenalty := false } = false
#guard maxAmountCents { forSeniorCitizen := true, baseAmountCents := 100, findingKnewOrShouldHaveKnown := true } = 300
#guard maxAmountCents { forVeteran := true, baseAmountCents := 100, findingCausedListedLoss := true } = 300
#guard maxAmountCents { forDisabledPerson := true, baseAmountCents := 100, findingSubstantiallyMoreVulnerable := true } = 300
#guard maxAmountCents { forSeniorCitizen := true, baseAmountCents := 100 } = 100
#guard maxAmountCents { baseAmountCents := 100, findingKnewOrShouldHaveKnown := true } = 100
#guard maxAmountCents { forSeniorCitizen := true, baseAmountCents := 0, findingKnewOrShouldHaveKnown := true } = 0
#guard maxAmountCents { forSeniorCitizen := true, baseAmountCents := 1, findingKnewOrShouldHaveKnown := true } = 3

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- senior, unfair practice, discretionary penalty (P01 P02 P05): all conditions of (a) and (b)
#guard (mustConsiderFactors {forSeniorCitizen := true} == true)

-- disabled person (P01 P03 P05): listed group
#guard (mustConsiderFactors {forDisabledPerson := true} == true)

-- veteran (P01 P04 P05): listed group
#guard (mustConsiderFactors {forVeteran := true} == true)

-- no listed group (P01): applies only in actions for seniors, disabled or veterans
#guard (mustConsiderFactors {} == false)

-- not unfair or deceptive action (P01): only actions to redress unfair or deceptive acts
#guard (mustConsiderFactors {forSeniorCitizen := true, redressUnfairOrDeceptive := false} == false)

-- no discretionary penalty (P05): factors considered only where amount is discretionary
#guard (mustConsiderFactors {forSeniorCitizen := true, discretionaryPenalty := false} == false)

-- finding 1 triples (P06 P07): up to three times
#guard (maxAmountCents {forSeniorCitizen := true, baseAmountCents := 100000, findingKnewOrShouldHaveKnown := true} == 300000)

-- finding 2 triples (P06 P08): up to three times
#guard (maxAmountCents {forVeteran := true, baseAmountCents := 100000, findingCausedListedLoss := true} == 300000)

-- finding 3 triples (P06 P09): 3 x 250050 = 750150
#guard (maxAmountCents {forDisabledPerson := true, baseAmountCents := 250050, findingSubstantiallyMoreVulnerable := true} == 750150)

-- all three findings still triple (P06): one or more findings: up to three times, not compounded
#guard (maxAmountCents {forSeniorCitizen := true, baseAmountCents := 100000, findingKnewOrShouldHaveKnown := true, findingCausedListedLoss := true, findingSubstantiallyMoreVulnerable := true} == 300000)

-- no finding (P06): no affirmative finding, no increase
#guard (maxAmountCents {forSeniorCitizen := true, baseAmountCents := 100000} == 100000)

-- finding but no listed group (P01 P06): section does not apply
#guard (maxAmountCents {baseAmountCents := 100000, findingKnewOrShouldHaveKnown := true} == 100000)

-- finding but not unfair/deceptive action (P01 P06): section does not apply
#guard (maxAmountCents {forSeniorCitizen := true, redressUnfairOrDeceptive := false, baseAmountCents := 100000, findingKnewOrShouldHaveKnown := true} == 100000)

-- zero base (P06): three times zero
#guard (maxAmountCents {forSeniorCitizen := true, baseAmountCents := 0, findingKnewOrShouldHaveKnown := true} == 0)

end CaliforniaLaw.CIV.S3345
