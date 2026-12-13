/-!
# Labor Code § 1199.5

Status: **passed**

## The law

Stats. 2016, Ch. 866, Sec. 2 (SB 1063, 2015-16 session). In force from 2017-01-01.

**P01** Every employer or other person acting either individually or as an officer, agent, or employee of another person is guilty of a misdemeanor and is punishable by a fine of not more than ten thousand dollars ($10,000), or by imprisonment for not more than six months, or by both, who willfully does any of the following:

**P02** (a) Pays or causes to be paid any employee a wage less than the rate paid to an employee of another sex, race, or ethnicity, as required by Section 1197.5.

**P03** (b) Reduces the wages of any employee in order to comply with Section 1197.5.

**P04** No
person shall be imprisoned pursuant to this section except for an offense committed after the conviction of the person for a prior offense pursuant to this section.
-/

/-!
## Choices made where the text is open

- "Willfully" in P01 could attach only to the lead-in or to each of (a) and (b); I applied it to both.
- P04 bars imprisonment unless the offense came after a prior conviction under this section. The fine is not limited by P04; I keep the full $10,000 maximum for a first offense.
- "Or by both" (fine and imprisonment together) is allowed only when imprisonment is allowed; the two functions are reported separately.
- Header gap: whether (a) is "as required by Section 1197.5" (a real pay-equity violation) is taken as given in paidLessThanRequired.
- Doing both (a) and (b) willfully: whether that is one offense (one $10,000 cap) or two separate offenses with separate fines.
-/

/-!
## Points a checker marked as unclear or missing

- whether the underpayment is 'as required by Section 1197.5' depends on another section and is supplied as a single Bool.
-/

namespace CaliforniaLaw.LAB.S1199_5

/-- Facts about one person's conduct under LAB 1199.5. -/
structure Case where
  /-- P01: the person is an employer, or another person acting individually or as officer, agent or employee of another. -/
  isCoveredPerson : Bool := false
  /-- P01: the person acted willfully. -/
  willful : Bool := false
  /-- P02: paid or caused to be paid an employee a wage less than the rate paid to an employee of another sex, race or ethnicity, as required by Section 1197.5. -/
  paidLessThanRequired : Bool := false
  /-- P03: reduced an employee's wages in order to comply with Section 1197.5. -/
  reducedWagesToComply : Bool := false
  /-- P04: the person has a prior conviction under this section. -/
  hasPriorConviction : Bool := false
  /-- P04: the present offense was committed after that prior conviction. -/
  offenseAfterPriorConviction : Bool := false
  deriving DecidableEq, Repr

-- Helper: a misdemeanor is committed. "Every employer or other person ... is guilty of a misdemeanor ... who willfully
-- does any of the following: (a) Pays ... (b) Reduces ..." The "willfully" attaches to both (a) and (b); the
-- "or" between (a) and (b) means either one suffices.
def commitsMisdemeanor (c : Case) : Bool :=
  c.isCoveredPerson && c.willful && (c.paidLessThanRequired || c.reducedWagesToComply)

/-- Maximum fine in cents for the person's conduct under this section (P01: $10,000 = 1000000 cents). 0 if no misdemeanor is committed. Does not cover the Section 1197.5 civil remedies. -/
-- "... punishable by a fine of not more than ten thousand dollars ($10,000), or by imprisonment for not more than
-- six months, or by both ..."
def maxFineCents (c : Case) : Nat :=
  if commitsMisdemeanor c then 1000000 else 0

/-- Maximum imprisonment in months (P01: six months). 0 if no misdemeanor is committed, or if imprisonment is barred because the offense was not committed after a prior conviction under this section (P04). -/
-- "No person shall be imprisoned pursuant to this section except for an offense committed after the conviction of
-- the person for a prior offense pursuant to this section."
def maxImprisonmentMonths (c : Case) : Nat :=
  if commitsMisdemeanor c && c.hasPriorConviction && c.offenseAfterPriorConviction then 6 else 0

#guard maxFineCents {} = 0
#guard maxFineCents { isCoveredPerson := true, willful := true, paidLessThanRequired := true } = 1000000
#guard maxFineCents { isCoveredPerson := true, willful := true, reducedWagesToComply := true } = 1000000
#guard maxFineCents { isCoveredPerson := true, willful := false, paidLessThanRequired := true } = 0
#guard maxFineCents { isCoveredPerson := false, willful := true, paidLessThanRequired := true } = 0
#guard maxFineCents { isCoveredPerson := true, willful := true } = 0
#guard maxImprisonmentMonths { isCoveredPerson := true, willful := true, paidLessThanRequired := true } = 0
#guard maxImprisonmentMonths { isCoveredPerson := true, willful := true, paidLessThanRequired := true, hasPriorConviction := true } = 0
#guard maxImprisonmentMonths { isCoveredPerson := true, willful := true, paidLessThanRequired := true, offenseAfterPriorConviction := true } = 0
#guard maxImprisonmentMonths { isCoveredPerson := true, willful := true, paidLessThanRequired := true, hasPriorConviction := true, offenseAfterPriorConviction := true } = 6
#guard maxImprisonmentMonths { isCoveredPerson := true, willful := false, paidLessThanRequired := true, hasPriorConviction := true, offenseAfterPriorConviction := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- willful underpayment, max fine (P01 P02): misdemeanor, fine not more than $10,000
#guard (maxFineCents {isCoveredPerson := true, willful := true, paidLessThanRequired := true} == 1000000)

-- first offense no jail (P01 P02 P04): no imprisonment without prior conviction
#guard (maxImprisonmentMonths {isCoveredPerson := true, willful := true, paidLessThanRequired := true} == 0)

-- offense after prior conviction, jail (P01 P02 P04): imprisonment up to six months allowed after prior conviction
#guard (maxImprisonmentMonths {isCoveredPerson := true, willful := true, paidLessThanRequired := true, hasPriorConviction := true, offenseAfterPriorConviction := true} == 6)

-- offense after prior conviction, fine unchanged (P01 P04): fine still capped at $10,000
#guard (maxFineCents {isCoveredPerson := true, willful := true, paidLessThanRequired := true, hasPriorConviction := true, offenseAfterPriorConviction := true} == 1000000)

-- prior conviction but offense not after it (P04): offense must be committed after prior conviction
#guard (maxImprisonmentMonths {isCoveredPerson := true, willful := true, paidLessThanRequired := true, hasPriorConviction := true, offenseAfterPriorConviction := false} == 0)

-- not willful, no fine (P01): only willful acts are misdemeanors
#guard (maxFineCents {isCoveredPerson := true, willful := false, paidLessThanRequired := true} == 0)

-- not willful with prior, no jail (P01 P04): no misdemeanor without willfulness
#guard (maxImprisonmentMonths {isCoveredPerson := true, willful := false, paidLessThanRequired := true, hasPriorConviction := true, offenseAfterPriorConviction := true} == 0)

-- reduced wages to comply (P01 P03): reducing wages to comply is listed act
#guard (maxFineCents {isCoveredPerson := true, willful := true, reducedWagesToComply := true} == 1000000)

-- reduced wages after prior conviction (P01 P03 P04): six months after prior
#guard (maxImprisonmentMonths {isCoveredPerson := true, willful := true, reducedWagesToComply := true, hasPriorConviction := true, offenseAfterPriorConviction := true} == 6)

-- willful but no listed act (P01): must do one of the listed acts
#guard (maxFineCents {isCoveredPerson := true, willful := true} == 0)

-- no listed act with prior (P01 P04): no offense
#guard (maxImprisonmentMonths {isCoveredPerson := true, willful := true, hasPriorConviction := true, offenseAfterPriorConviction := true} == 0)

-- not a covered person (P01): only employer or person acting as described
#guard (maxFineCents {isCoveredPerson := false, willful := true, paidLessThanRequired := true} == 0)

end CaliforniaLaw.LAB.S1199_5
