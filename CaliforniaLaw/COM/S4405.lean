/-!
# Commercial Code § 4405

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 44 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) A payor or collecting bank’s authority to accept, pay, or collect an item or to account for proceeds of its collection, if otherwise effective, is not rendered ineffective by incompetence of a customer of either bank existing at the time the item is issued or its collection is undertaken if the bank does not know of an adjudication of incompetence.

**P02** Neither death nor incompetence of a customer revokes the authority to accept, pay, collect, or account until the bank knows of the fact of death or of an adjudication of incompetence and has reasonable opportunity to act on it.

**P03** (b) Even with knowledge, a bank may, for 10 days after the date of death, pay or certify checks drawn on or before that date unless ordered to stop payment by a person claiming an interest in the account.
-/

/-!
## Choices made where the text is open

- P03: "for 10 days after the date of death" read as daysSinceDeath <= 10 (day 10 included). Please confirm.
- P03 lets the bank "pay or certify" only; it does not mention collecting or accepting. The single header function treats all as one authority, so the exception covers all of them.
- P01 requires knowledge of an "adjudication" of incompetence, while P02 for death requires only knowledge of the "fact" of death; modelled as the header facts say.
- P03: when the customer is also adjudicated incompetent and known to the bank, the death exception does not override the incompetence revocation (my reading).
- P03: whether a stop-payment order by a person "claiming an interest" must be timely or valid is not specified.
- Effect of a stop-payment order when the bank does not yet know of the death (P03 speaks only of the period after knowledge).
- A customer both dead and adjudicated incompetent, both known: whether P03's 10-day allowance still applies.
-/

/-!
## Points a checker marked as unclear or missing

- 'for 10 days after the date of death' — the code counts day 10 as inside the window (daysSinceDeath <= 10). That is a fair reading.
- the code lifts only revocation by death under P03, not revocation by a known adjudication of incompetence. That fits P03, which speaks only of the date of death.
- P03 lets a bank only 'pay or certify checks'. bankAuthorityEffective has no fact for which act is involved (accept, collect, account), so the 10-day exception also keeps alive authority to collect or account, which P03 does not cover.
-/

namespace CaliforniaLaw.COM.S4405

/-- Facts about a bank handling an item of a customer who died or became incompetent (COM 4405). -/
structure Case where
  /-- The customer has died (P02). -/
  customerDied : Bool := false
  /-- The customer is incompetent (P01). -/
  customerIncompetent : Bool := false
  /-- The bank knows of the death (P02). -/
  bankKnowsOfDeath : Bool := false
  /-- The bank knows of an adjudication of incompetence (P01, P02). -/
  bankKnowsOfAdjudication : Bool := false
  /-- The bank has had reasonable opportunity to act on what it knows (P02). -/
  bankHadReasonableOpportunity : Bool := false
  /-- Days since the date of death (P03). -/
  daysSinceDeath : Nat := 0
  /-- The item is a check drawn on or before the date of death (P03). -/
  checkDatedOnOrBeforeDeath : Bool := false
  /-- A person claiming an interest in the account ordered the bank to stop payment (P03). -/
  stopPaymentOrdered : Bool := false
  deriving DecidableEq, Repr

/-- Whether the bank's authority to accept, pay, collect, or account for the item is still effective (not revoked by death or incompetence): authority continues unless the bank knows of the death or adjudication and has had reasonable opportunity to act; even with knowledge, it may pay or certify checks dated on or before death for 10 days after death unless a stop-payment order was given (P01-P03). -/
-- P01: authority "is not rendered ineffective by incompetence ... if the bank does not know of an adjudication of incompetence."
-- P02: "Neither death nor incompetence of a customer revokes the authority ... until the bank knows of the fact of death or of an adjudication of incompetence and has reasonable opportunity to act on it."
-- P03: "Even with knowledge, a bank may, for 10 days after the date of death, pay or certify checks drawn on or before that date unless ordered to stop payment by a person claiming an interest in the account."
-- Plain reading: "for 10 days after the date of death" means daysSinceDeath <= 10. The P03 exception lifts only the revocation by death, not by incompetence.
def bankAuthorityEffective (c : Case) : Bool :=
  let revokedByDeath := c.customerDied && c.bankKnowsOfDeath && c.bankHadReasonableOpportunity
  let revokedByIncompetence :=
    c.customerIncompetent && c.bankKnowsOfAdjudication && c.bankHadReasonableOpportunity
  let deathException :=
    c.customerDied && decide (c.daysSinceDeath ≤ 10) && c.checkDatedOnOrBeforeDeath
      && !c.stopPaymentOrdered
  !revokedByIncompetence && (!revokedByDeath || deathException)

#guard bankAuthorityEffective {} == true
#guard bankAuthorityEffective { customerDied := true, bankKnowsOfDeath := true, bankHadReasonableOpportunity := true } == false
#guard bankAuthorityEffective { customerDied := true, bankKnowsOfDeath := true, bankHadReasonableOpportunity := false } == true
#guard bankAuthorityEffective { customerDied := true, bankKnowsOfDeath := false, bankHadReasonableOpportunity := true } == true
#guard bankAuthorityEffective { customerDied := true, bankKnowsOfDeath := true, bankHadReasonableOpportunity := true, checkDatedOnOrBeforeDeath := true, daysSinceDeath := 10 } == true
#guard bankAuthorityEffective { customerDied := true, bankKnowsOfDeath := true, bankHadReasonableOpportunity := true, checkDatedOnOrBeforeDeath := true, daysSinceDeath := 11 } == false
#guard bankAuthorityEffective { customerDied := true, bankKnowsOfDeath := true, bankHadReasonableOpportunity := true, checkDatedOnOrBeforeDeath := true, daysSinceDeath := 5, stopPaymentOrdered := true } == false
#guard bankAuthorityEffective { customerDied := true, bankKnowsOfDeath := true, bankHadReasonableOpportunity := true, checkDatedOnOrBeforeDeath := false, daysSinceDeath := 5 } == false
#guard bankAuthorityEffective { customerIncompetent := true, bankKnowsOfAdjudication := true, bankHadReasonableOpportunity := true } == false
#guard bankAuthorityEffective { customerIncompetent := true, bankKnowsOfAdjudication := false, bankHadReasonableOpportunity := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing happened (P01 P02): no death or incompetence
#guard (bankAuthorityEffective {} == true)

-- death unknown to bank (P02): not revoked until bank knows
#guard (bankAuthorityEffective {customerDied := true, bankHadReasonableOpportunity := true} == true)

-- death known, no opportunity (P02): needs reasonable opportunity to act
#guard (bankAuthorityEffective {customerDied := true, bankKnowsOfDeath := true, daysSinceDeath := 20} == true)

-- death known with opportunity, not a pre-death check (P02 P03): revoked; P03 only covers checks drawn on or before death
#guard (bankAuthorityEffective {customerDied := true, bankKnowsOfDeath := true, bankHadReasonableOpportunity := true, daysSinceDeath := 3} == false)

-- pre-death check on day 10 (P03): within 10 days after death
#guard (bankAuthorityEffective {customerDied := true, bankKnowsOfDeath := true, bankHadReasonableOpportunity := true, daysSinceDeath := 10, checkDatedOnOrBeforeDeath := true} == true)

-- pre-death check on day 11 (P03): past 10 days
#guard (bankAuthorityEffective {customerDied := true, bankKnowsOfDeath := true, bankHadReasonableOpportunity := true, daysSinceDeath := 11, checkDatedOnOrBeforeDeath := true} == false)

-- pre-death check on day 9 (P03): within 10 days
#guard (bankAuthorityEffective {customerDied := true, bankKnowsOfDeath := true, bankHadReasonableOpportunity := true, daysSinceDeath := 9, checkDatedOnOrBeforeDeath := true} == true)

-- pre-death check day 5 with stop order (P03): stop payment by person claiming interest
#guard (bankAuthorityEffective {customerDied := true, bankKnowsOfDeath := true, bankHadReasonableOpportunity := true, daysSinceDeath := 5, checkDatedOnOrBeforeDeath := true, stopPaymentOrdered := true} == false)

-- pre-death check day 10 with stop order (P03): stop payment
#guard (bankAuthorityEffective {customerDied := true, bankKnowsOfDeath := true, bankHadReasonableOpportunity := true, daysSinceDeath := 10, checkDatedOnOrBeforeDeath := true, stopPaymentOrdered := true} == false)

-- incompetent, no adjudication known (P01): bank does not know of adjudication
#guard (bankAuthorityEffective {customerIncompetent := true, bankHadReasonableOpportunity := true} == true)

-- incompetent, adjudication known, opportunity (P02): revoked
#guard (bankAuthorityEffective {customerIncompetent := true, bankKnowsOfAdjudication := true, bankHadReasonableOpportunity := true} == false)

-- incompetent, adjudication known, no opportunity (P02): needs reasonable opportunity
#guard (bankAuthorityEffective {customerIncompetent := true, bankKnowsOfAdjudication := true} == true)

-- death known with opportunity, day 0 pre-death check (P03): within 10 days after death
#guard (bankAuthorityEffective {customerDied := true, bankKnowsOfDeath := true, bankHadReasonableOpportunity := true, daysSinceDeath := 0, checkDatedOnOrBeforeDeath := true} == true)

end CaliforniaLaw.COM.S4405
