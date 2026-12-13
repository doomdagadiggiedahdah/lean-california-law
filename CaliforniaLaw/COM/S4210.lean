/-!
# Commercial Code § 4210

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 46 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) A collecting bank has a security interest in an item and any accompanying documents or the proceeds of either:

**P02** (1) In case of an item deposited in an account to the extent to which credit given for the item has been withdrawn or applied.

**P03** (2) In case of an item for which it has given credit available for withdrawal as of right, to the extent of the credit given, whether or not the credit is drawn upon or there is a right of chargeback.

**P04** (3) If it makes an advance on or against the item.

**P05** (b) If credit given for several items received at one time or pursuant to a single agreement is withdrawn or applied in part, the security interest remains upon all the items, any accompanying documents or the proceeds of either.

**P06** For the purpose of this
section, credits first given are first withdrawn.

**P07** (c) Receipt by a collecting bank of a final settlement for an item is a realization on its security interest in the item, accompanying documents, and proceeds.

**P08** So long as the bank does not receive final settlement for the item or give up possession of the item or possession or control of the accompanying documents for purposes other than collection, the security interest continues to that extent and is subject to Division 9 (commencing with Section 9101), but all of the following are applicable:

**P09** (1) No security agreement is necessary to make the security interest enforceable (subparagraph (A) of paragraph (3) of subdivision (b) of Section 9203).

**P10** (2) No filing is required to perfect the security interest.

**P11** (3) The security interest has priority over conflicting perfected security interests in the item, accompanying documents, or
proceeds.
-/

/-!
## Choices made where the text is open

- "To the extent" in P02, P03 and P08 limits the interest to an amount; the rules give only yes/no that an interest exists, not how much.
- "does not receive final settlement ... or give up possession" is read as: the interest ends if either happens.
- P06 (credits first given are first withdrawn) matters for which item's credit was withdrawn; the header supplies only group totals, so it is not modelled separately.
- In P03, "credit given" must be above zero for the interest to exist; this is the plainest reading.
- Credit available for withdrawal as of right but zero cents of credit given: P03 says "to the extent of the credit given", so whether an interest of zero extent counts as having an interest is unclear.
- Withdrawn amount greater than credit given: these facts are inconsistent, and the section does not say how to treat them.
-/

/-!
## Points a checker marked as unclear or missing

- P08 'give up possession of the item or possession or control of the accompanying documents for purposes other than collection'. The code reads 'for purposes other than collection' as qualifying both kinds of giving up. That is a fair reading.
- the code models only whether a security interest exists, not its extent. P02 limits it to credit withdrawn or applied, P03 to credit given, and P04 has no stated limit. P06 (first-in-first-out allocation of withdrawals) is assumed already applied to the input fields.
- P05 is handled by putting group totals into the per-item fields. A bank cannot express a per-item withdrawal of zero inside a group whose withdrawal is partial, but the group-total convention gives the answer P05 requires (the interest stays on all items).
-/

namespace CaliforniaLaw.COM.S4210

/-- Facts about one item handled by a collecting bank. -/
structure Case where
  /-- The item was deposited in an account (P02). -/
  depositedInAccount : Bool := true
  /-- Credit given for the item (or, if given for several items at one time or under a single agreement, for the group), in cents (P02-P03, P05). -/
  creditGivenCents : Nat := 0
  /-- Part of the credit given has been withdrawn or applied, in cents (for a group, the group's total; credits first given are first withdrawn) (P02, P05-P06). -/
  creditWithdrawnOrAppliedCents : Nat := 0
  /-- Credit was given for several items at one time or under a single agreement (P05). -/
  creditForSeveralItems : Bool := false
  /-- The credit given is available for withdrawal as of right (P03). -/
  creditAvailableAsOfRight : Bool := false
  /-- The bank made an advance on or against the item (P04). -/
  advanceMade : Bool := false
  /-- The bank received final settlement for the item (P07-P08). -/
  finalSettlementReceived : Bool := false
  /-- The bank gave up possession of the item, or possession or control of accompanying documents, for purposes other than collection (P08). -/
  gaveUpPossessionOtherThanCollection : Bool := false
  deriving DecidableEq, Repr

/-- True if the collecting bank has a security interest in the item, accompanying documents or proceeds: credit for it has been withdrawn or applied (including for several items given credit together, P05), or credit available as of right was given, or the bank made an advance (P01-P05). Does NOT say whether the interest continues. -/
-- (a) "A collecting bank has a security interest in an item ...: (1) In case of an item deposited
-- in an account to the extent to which credit given for the item has been withdrawn or applied.
-- (2) In case of an item for which it has given credit available for withdrawal as of right, to
-- the extent of the credit given ... (3) If it makes an advance on or against the item."
-- (b) "If credit given for several items ... is withdrawn or applied in part, the security
-- interest remains upon all the items" -- the group-total fields already express this.
def hasSecurityInterest (c : Case) : Bool :=
  (c.depositedInAccount && decide (0 < c.creditWithdrawnOrAppliedCents))
    || (c.creditAvailableAsOfRight && decide (0 < c.creditGivenCents))
    || c.advanceMade

/-- True if the security interest still continues, so that it needs no security agreement or filing and has priority over conflicting perfected security interests (P08-P11): the bank has the interest and has neither received final settlement nor given up possession/control for non-collection purposes. Does NOT cover other Division 9 rules. -/
-- (c) "So long as the bank does not receive final settlement for the item or give up possession of
-- the item or possession or control of the accompanying documents for purposes other than
-- collection, the security interest continues ... (1) No security agreement is necessary ...
-- (2) No filing is required ... (3) The security interest has priority over conflicting perfected
-- security interests ..."
-- Reading: "does not receive ... or give up" means neither happened.
def interestContinuesWithPriority (c : Case) : Bool :=
  hasSecurityInterest c && !c.finalSettlementReceived && !c.gaveUpPossessionOtherThanCollection

#guard hasSecurityInterest {} = false
#guard hasSecurityInterest { creditGivenCents := 100, creditWithdrawnOrAppliedCents := 1 } = true
#guard hasSecurityInterest { creditGivenCents := 100, creditWithdrawnOrAppliedCents := 0 } = false
#guard hasSecurityInterest { creditGivenCents := 100, creditAvailableAsOfRight := true } = true
#guard hasSecurityInterest { creditGivenCents := 0, creditAvailableAsOfRight := true } = false
#guard hasSecurityInterest { advanceMade := true } = true
#guard hasSecurityInterest { depositedInAccount := false, creditGivenCents := 100, creditWithdrawnOrAppliedCents := 50 } = false
#guard hasSecurityInterest { creditForSeveralItems := true, creditGivenCents := 500, creditWithdrawnOrAppliedCents := 10 } = true
#guard interestContinuesWithPriority { advanceMade := true } = true
#guard interestContinuesWithPriority { advanceMade := true, finalSettlementReceived := true } = false
#guard interestContinuesWithPriority { advanceMade := true, gaveUpPossessionOtherThanCollection := true } = false
#guard interestContinuesWithPriority {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing happened (P01 P02 P03 P04): no credit withdrawn, none available as of right, no advance
#guard (hasSecurityInterest {} == false)

-- deposited, 1 cent withdrawn (P01 P02): credit withdrawn to some extent gives an interest to that extent
#guard (hasSecurityInterest {depositedInAccount := true, creditGivenCents := 10000, creditWithdrawnOrAppliedCents := 1} == true)

-- deposited, nothing withdrawn, not available as of right (P01 P02 P03): no withdrawal, no credit available as of right, no advance
#guard (hasSecurityInterest {depositedInAccount := true, creditGivenCents := 10000, creditWithdrawnOrAppliedCents := 0} == false)

-- deposited, all withdrawn (P01 P02): credit fully withdrawn
#guard (hasSecurityInterest {depositedInAccount := true, creditGivenCents := 10000, creditWithdrawnOrAppliedCents := 10000} == true)

-- not deposited, credit withdrawn only (P02): P02 applies only to an item deposited in an account; no other ground
#guard (hasSecurityInterest {depositedInAccount := false, creditGivenCents := 10000, creditWithdrawnOrAppliedCents := 5000} == false)

-- credit available as of right, not drawn (P01 P03): whether or not the credit is drawn upon
#guard (hasSecurityInterest {creditGivenCents := 10000, creditAvailableAsOfRight := true} == true)

-- credit available as of right, 1 cent (P03): to the extent of the credit given
#guard (hasSecurityInterest {creditGivenCents := 1, creditAvailableAsOfRight := true} == true)

-- advance only (P04): advance on or against the item
#guard (hasSecurityInterest {depositedInAccount := false, advanceMade := true} == true)

-- several items, part withdrawn (P05 P06): interest remains on all the items when credit withdrawn in part
#guard (hasSecurityInterest {creditForSeveralItems := true, creditGivenCents := 30000, creditWithdrawnOrAppliedCents := 5000} == true)

-- continues: withdrawn, no settlement, possession kept (P08 P09 P10 P11): interest exists and none of the ending events occurred
#guard (interestContinuesWithPriority {creditGivenCents := 10000, creditWithdrawnOrAppliedCents := 100} == true)

-- final settlement received (P07 P08): final settlement is realization; continues only so long as none received
#guard (interestContinuesWithPriority {creditGivenCents := 10000, creditWithdrawnOrAppliedCents := 100, finalSettlementReceived := true} == false)

-- gave up possession for non-collection (P08): giving up possession for other than collection ends continuation
#guard (interestContinuesWithPriority {creditGivenCents := 10000, creditWithdrawnOrAppliedCents := 100, gaveUpPossessionOtherThanCollection := true} == false)

-- advance, possession kept (P04 P08): interest from advance continues
#guard (interestContinuesWithPriority {advanceMade := true} == true)

-- advance, final settlement (P04 P07 P08): final settlement ends it
#guard (interestContinuesWithPriority {advanceMade := true, finalSettlementReceived := true} == false)

-- no interest at all (P08): no security interest to continue
#guard (interestContinuesWithPriority {} == false)

-- available as of right, both ending events (P03 P08): ended by final settlement
#guard (interestContinuesWithPriority {creditGivenCents := 500, creditAvailableAsOfRight := true, finalSettlementReceived := true, gaveUpPossessionOtherThanCollection := true} == false)

-- several items continue (P05 P08): interest on all items, nothing ended it
#guard (interestContinuesWithPriority {creditForSeveralItems := true, creditGivenCents := 30000, creditWithdrawnOrAppliedCents := 30000} == true)

end CaliforniaLaw.COM.S4210
