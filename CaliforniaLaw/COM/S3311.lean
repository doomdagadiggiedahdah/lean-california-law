/-!
# Commercial Code § 3311

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) If a person against whom a claim is asserted proves that (1) that person in good faith tendered an instrument to the claimant as full satisfaction of the claim, (2) the amount of the claim was unliquidated or subject to a bona fide dispute, and (3) the claimant obtained payment of the instrument, the following subdivisions apply.

**P02** (b) Unless subdivision (c) applies, the claim is discharged if the person against whom the claim is asserted proves that the instrument or an
accompanying written communication contained a conspicuous statement to the effect that the instrument was tendered as full satisfaction of the claim.

**P03** (c) Subject to subdivision (d), a claim is not discharged under subdivision (b) if either of the following applies:

**P04** (1) The claimant, if an organization, proves that (A) within a reasonable time before the tender, the claimant sent a conspicuous statement to the person against whom the claim is asserted that communications concerning disputed debts, including an instrument tendered as full satisfaction of a debt, are to be sent to a designated person, office, or place, and (B) the instrument or accompanying communication was not received by that designated person, office, or place.

**P05** (2) The claimant, whether or not an organization, proves that within 90 days after
payment of the instrument, the claimant tendered repayment of the amount of the instrument to the person against whom the claim is asserted.

**P06** This paragraph does not apply if the claimant is an organization that sent a statement complying with subparagraph (A) of paragraph (1).

**P07** (d) A claim is discharged if the person against whom the claim is asserted proves that within a reasonable time before collection of the instrument was initiated, the claimant, or an agent of the claimant having direct responsibility with respect to the disputed obligation, knew that the instrument was tendered in full satisfaction of the claim.
-/

/-!
## Choices made where the text is open

- P07: I read (d) as needing the (a) prerequisites but not the conspicuous statement of (b), and as overriding the (c) defences ("Subject to subdivision (d)"). Confirm that (d) does not require (b).
- P06: the exception to (c)(2) turns on the organization having "sent a statement complying with subparagraph (A)"; I use designatedPlaceStatementSent only, not whether it was received (that is (B)).
- P04: (c)(1) applies only to an organization; the claimant being an organization is a separate fact from the statement having been sent.
- P01/P07: "reasonable time" (before tender, before collection) is a court question; the header supplies it as one yes/no fact each.
- P05: "tendered repayment of the amount of the instrument" is treated as a yes/no fact with no check on whether the amount was full.
- (a) met, no conspicuous full-satisfaction statement, but claimant knew before collection: unclear whether (d) discharges independently of the (b) statement requirement.
-/

/-!
## Points a checker marked as unclear or missing

- Whether the 90-day window in P05 includes day 90 is folded into the Bool repaidWithin90Days. 'Within 90 days' suggests it does.
- The 'reasonable time' standards in P04(A) and P07 are folded into Bools. That is fair, because they are questions of fact.
-/

namespace CaliforniaLaw.COM.S3311

/-- A claim and an instrument tendered as full satisfaction. -/
structure Case where
  /-- The person tendered the instrument to the claimant in good faith as full satisfaction (P01(1)). -/
  goodFaithTender : Bool := false
  /-- The claim was unliquidated or subject to a bona fide dispute (P01(2)). -/
  unliquidatedOrDisputed : Bool := false
  /-- The claimant obtained payment of the instrument (P01(3)). -/
  claimantObtainedPayment : Bool := false
  /-- The instrument or an accompanying written communication contained a conspicuous statement that it was tendered as full satisfaction (P02). -/
  conspicuousFullSatisfactionStatement : Bool := false
  /-- The claimant is an organization (P04, P06). -/
  claimantIsOrganization : Bool := false
  /-- Within a reasonable time before the tender, the claimant sent a conspicuous statement that communications about disputed debts, including full-satisfaction instruments, go to a designated person, office, or place (P04(A)). -/
  designatedPlaceStatementSent : Bool := false
  /-- The instrument or accompanying communication was not received by that designated person, office, or place (P04(B)). -/
  notReceivedByDesignatedPlace : Bool := false
  /-- Within 90 days after payment of the instrument, the claimant tendered repayment of the instrument's amount (P05). -/
  repaidWithin90Days : Bool := false
  /-- Within a reasonable time before collection was initiated, the claimant or an agent with direct responsibility for the disputed obligation knew the instrument was tendered in full satisfaction (P07). -/
  claimantKnewBeforeCollection : Bool := false
  deriving DecidableEq, Repr

-- (a) "If a person against whom a claim is asserted proves that (1) that person in good faith
-- tendered an instrument to the claimant as full satisfaction of the claim, (2) the amount of
-- the claim was unliquidated or subject to a bona fide dispute, and (3) the claimant obtained
-- payment of the instrument, the following subdivisions apply." All three are required.
def prerequisites (c : Case) : Bool :=
  c.goodFaithTender && c.unliquidatedOrDisputed && c.claimantObtainedPayment

-- (c)(1) "The claimant, if an organization, proves that (A) within a reasonable time before the
-- tender, the claimant sent a conspicuous statement ... designated person, office, or place, and
-- (B) the instrument or accompanying communication was not received by that designated ..."
def designatedPlaceDefence (c : Case) : Bool :=
  c.claimantIsOrganization && c.designatedPlaceStatementSent && c.notReceivedByDesignatedPlace

-- (c)(2) "The claimant, whether or not an organization, proves that within 90 days after payment
-- of the instrument, the claimant tendered repayment ... This paragraph does not apply if the
-- claimant is an organization that sent a statement complying with subparagraph (A) of
-- paragraph (1)."
def repaymentDefence (c : Case) : Bool :=
  c.repaidWithin90Days && !(c.claimantIsOrganization && c.designatedPlaceStatementSent)

/-- True if the claim is discharged under this section. False means not discharged by this section. Does not cover other ways of discharge. -/
-- (b) "Unless subdivision (c) applies, the claim is discharged if ... the instrument or an
-- accompanying written communication contained a conspicuous statement to the effect that the
-- instrument was tendered as full satisfaction of the claim."
-- (c) "Subject to subdivision (d), a claim is not discharged under subdivision (b) if either of
-- the following applies" -> (c)(1) or (c)(2).
-- (d) "A claim is discharged if ... within a reasonable time before collection of the instrument
-- was initiated, the claimant, or an agent ... knew that the instrument was tendered in full
-- satisfaction of the claim." (d) overrides (c) and does not need the conspicuous statement.
def claimDischarged (c : Case) : Bool :=
  prerequisites c &&
  (c.claimantKnewBeforeCollection ||
   (c.conspicuousFullSatisfactionStatement && !(designatedPlaceDefence c || repaymentDefence c)))

def base : Case :=
  { goodFaithTender := true, unliquidatedOrDisputed := true, claimantObtainedPayment := true,
    conspicuousFullSatisfactionStatement := true }

#guard claimDischarged base == true
#guard claimDischarged { base with goodFaithTender := false } == false
#guard claimDischarged { base with unliquidatedOrDisputed := false } == false
#guard claimDischarged { base with claimantObtainedPayment := false } == false
#guard claimDischarged { base with conspicuousFullSatisfactionStatement := false } == false
#guard claimDischarged { base with conspicuousFullSatisfactionStatement := false, claimantKnewBeforeCollection := true } == true
#guard claimDischarged { base with claimantKnewBeforeCollection := true, repaidWithin90Days := true } == true
#guard claimDischarged { base with repaidWithin90Days := true } == false
#guard claimDischarged { base with claimantIsOrganization := true, designatedPlaceStatementSent := true, notReceivedByDesignatedPlace := true } == false
#guard claimDischarged { base with claimantIsOrganization := true, designatedPlaceStatementSent := true, notReceivedByDesignatedPlace := false } == true
#guard claimDischarged { base with claimantIsOrganization := true, designatedPlaceStatementSent := true, repaidWithin90Days := true } == true
#guard claimDischarged { base with claimantIsOrganization := true, repaidWithin90Days := true } == false
#guard claimDischarged { base with designatedPlaceStatementSent := true, notReceivedByDesignatedPlace := true } == true
#guard claimDischarged { base with claimantKnewBeforeCollection := true, goodFaithTender := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- basic discharge (P01 P02): (a) met and conspicuous statement
#guard (claimDischarged {goodFaithTender := true, unliquidatedOrDisputed := true, claimantObtainedPayment := true, conspicuousFullSatisfactionStatement := true} == true)

-- no conspicuous statement, no knowledge (P02): (b) requires the statement
#guard (claimDischarged {goodFaithTender := true, unliquidatedOrDisputed := true, claimantObtainedPayment := true} == false)

-- no good faith (P01): (a)(1) fails
#guard (claimDischarged {goodFaithTender := false, unliquidatedOrDisputed := true, claimantObtainedPayment := true, conspicuousFullSatisfactionStatement := true} == false)

-- liquidated undisputed (P01): (a)(2) fails
#guard (claimDischarged {goodFaithTender := true, unliquidatedOrDisputed := false, claimantObtainedPayment := true, conspicuousFullSatisfactionStatement := true} == false)

-- not paid (P01): (a)(3) fails
#guard (claimDischarged {goodFaithTender := true, unliquidatedOrDisputed := true, claimantObtainedPayment := false, conspicuousFullSatisfactionStatement := true} == false)

-- (a) fails even with knowledge (P01 P07): subdivisions apply only if (a) proved
#guard (claimDischarged {goodFaithTender := false, unliquidatedOrDisputed := true, claimantObtainedPayment := true, conspicuousFullSatisfactionStatement := true, claimantKnewBeforeCollection := true} == false)

-- org designated place, not received (P03 P04): (c)(1) applies
#guard (claimDischarged {goodFaithTender := true, unliquidatedOrDisputed := true, claimantObtainedPayment := true, conspicuousFullSatisfactionStatement := true, claimantIsOrganization := true, designatedPlaceStatementSent := true, notReceivedByDesignatedPlace := true} == false)

-- org designated place, not received, but knew (P04 P07): (d) overrides (c)
#guard (claimDischarged {goodFaithTender := true, unliquidatedOrDisputed := true, claimantObtainedPayment := true, conspicuousFullSatisfactionStatement := true, claimantIsOrganization := true, designatedPlaceStatementSent := true, notReceivedByDesignatedPlace := true, claimantKnewBeforeCollection := true} == true)

-- org designated place, received (P04): (c)(1)(B) not met
#guard (claimDischarged {goodFaithTender := true, unliquidatedOrDisputed := true, claimantObtainedPayment := true, conspicuousFullSatisfactionStatement := true, claimantIsOrganization := true, designatedPlaceStatementSent := true, notReceivedByDesignatedPlace := false} == true)

-- non-org claims designated place (P04): (c)(1) only for organizations
#guard (claimDischarged {goodFaithTender := true, unliquidatedOrDisputed := true, claimantObtainedPayment := true, conspicuousFullSatisfactionStatement := true, claimantIsOrganization := false, designatedPlaceStatementSent := true, notReceivedByDesignatedPlace := true} == true)

-- individual repaid within 90 days (P05): (c)(2) applies
#guard (claimDischarged {goodFaithTender := true, unliquidatedOrDisputed := true, claimantObtainedPayment := true, conspicuousFullSatisfactionStatement := true, repaidWithin90Days := true} == false)

-- individual repaid but knew (P05 P07): (d) overrides (c)
#guard (claimDischarged {goodFaithTender := true, unliquidatedOrDisputed := true, claimantObtainedPayment := true, conspicuousFullSatisfactionStatement := true, repaidWithin90Days := true, claimantKnewBeforeCollection := true} == true)

-- org without designation repaid (P05 P06): (c)(2) applies to organizations that sent no designation
#guard (claimDischarged {goodFaithTender := true, unliquidatedOrDisputed := true, claimantObtainedPayment := true, conspicuousFullSatisfactionStatement := true, claimantIsOrganization := true, repaidWithin90Days := true} == false)

-- org with designation, received, repaid (P04 P05 P06): (c)(2) excluded by P06 and (c)(1)(B) fails
#guard (claimDischarged {goodFaithTender := true, unliquidatedOrDisputed := true, claimantObtainedPayment := true, conspicuousFullSatisfactionStatement := true, claimantIsOrganization := true, designatedPlaceStatementSent := true, notReceivedByDesignatedPlace := false, repaidWithin90Days := true} == true)

-- org with designation, not received, repaid (P04 P06): (c)(1) applies
#guard (claimDischarged {goodFaithTender := true, unliquidatedOrDisputed := true, claimantObtainedPayment := true, conspicuousFullSatisfactionStatement := true, claimantIsOrganization := true, designatedPlaceStatementSent := true, notReceivedByDesignatedPlace := true, repaidWithin90Days := true} == false)

end CaliforniaLaw.COM.S3311
