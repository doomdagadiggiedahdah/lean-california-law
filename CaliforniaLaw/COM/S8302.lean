/-!
# Commercial Code § 8302

Status: **passed**

## The law

Stats. 1999, Ch. 991, Sec. 33.4 (SB 45, 1999-00 session). In force from 2001-07-01.

**P01** (a) Except as otherwise provided in subdivisions (b) and (c), a purchaser of a certificated or uncertificated security acquires all rights in the security that the transferor had or had power to transfer.

**P02** (b) A purchaser of a limited interest acquires rights only to the extent of the interest purchased.

**P03** (c) A purchaser of a certificated security who as a previous holder had notice of an adverse claim does not improve its position by taking from a protected purchaser.
-/

/-!
## Choices made where the text is open

- If a purchaser both bought a limited interest (b) and falls under (c), the section does not say which prevails; I chose (c) noImprovementOfPosition. Please confirm.
- Whether (c) requires the previous-holder notice to still exist at the time of the new purchase is not stated; I take the header fields as given.
- A certificated limited-interest purchase where P03 also applies (previous holder with notice, taking from a protected purchaser): the section does not say whether (b) or (c) controls.
-/

/-!
## Points a checker marked as unclear or missing

- If a purchaser of a limited interest in a certificated security also meets (c) (was a previous holder with notice and takes from a protected purchaser), both (b) and (c) apply together: rights are capped at the interest purchased AND there is no improvement of position. The Rights type can return only one value, and the code returns noImprovementOfPosition, which drops the (b) cap. The text does not rank the two, so this is an output-shape gap, not a counterexample.
-/

namespace CaliforniaLaw.COM.S8302

/-- What rights a purchaser of a security acquires (COM 8302). -/
inductive Rights where
  /-- All rights the transferor had or had power to transfer (P01). -/
  | allTransferorRights
  /-- Rights only to the extent of the limited interest purchased (P02). -/
  | onlyInterestPurchased
  /-- The purchaser does not improve its position by taking from a protected purchaser (P03). -/
  | noImprovementOfPosition
  deriving DecidableEq, Repr

/-- Facts about one purchase of a security. -/
structure Case where
  /-- P01: the security purchased is certificated (true) or uncertificated (false). -/
  isCertificated : Bool := false
  /-- P02: the purchaser purchased only a limited interest in the security. -/
  purchasedLimitedInterest : Bool := false
  /-- P03: the purchaser, as a previous holder of the security, had notice of an adverse claim. -/
  previousHolderWithNoticeOfAdverseClaim : Bool := false
  /-- P03: the purchaser now takes the security from a protected purchaser (status defined in another section; one yes/no). -/
  takesFromProtectedPurchaser : Bool := false
  deriving DecidableEq, Repr

/-- Which rights the purchaser acquires. P03 applies only to a certificated security. If more than one exception applies, the answer is the section's reading of (a) "except as provided in (b) and (c)"; it does not decide the size of the transferor's rights. -/
-- (a) "Except as otherwise provided in subdivisions (b) and (c), a purchaser of a certificated or
-- uncertificated security acquires all rights in the security that the transferor had or had power to transfer."
-- (b) "A purchaser of a limited interest acquires rights only to the extent of the interest purchased."
-- (c) "A purchaser of a certificated security who as a previous holder had notice of an adverse claim
-- does not improve its position by taking from a protected purchaser."
-- If both (b) and (c) apply the text does not rank them; I pick (c) (see the open points above).
def purchaserRights (c : Case) : Rights :=
  if c.isCertificated && c.previousHolderWithNoticeOfAdverseClaim && c.takesFromProtectedPurchaser then
    Rights.noImprovementOfPosition
  else if c.purchasedLimitedInterest then
    Rights.onlyInterestPurchased
  else
    Rights.allTransferorRights

#guard purchaserRights {} = Rights.allTransferorRights
#guard purchaserRights { isCertificated := true } = Rights.allTransferorRights
#guard purchaserRights { purchasedLimitedInterest := true } = Rights.onlyInterestPurchased
#guard purchaserRights { isCertificated := true, previousHolderWithNoticeOfAdverseClaim := true, takesFromProtectedPurchaser := true } = Rights.noImprovementOfPosition
#guard purchaserRights { isCertificated := false, previousHolderWithNoticeOfAdverseClaim := true, takesFromProtectedPurchaser := true } = Rights.allTransferorRights
#guard purchaserRights { isCertificated := true, previousHolderWithNoticeOfAdverseClaim := true } = Rights.allTransferorRights
#guard purchaserRights { isCertificated := true, takesFromProtectedPurchaser := true } = Rights.allTransferorRights
#guard purchaserRights { isCertificated := true, purchasedLimitedInterest := true, previousHolderWithNoticeOfAdverseClaim := true } = Rights.onlyInterestPurchased
#guard purchaserRights { isCertificated := true, purchasedLimitedInterest := true, previousHolderWithNoticeOfAdverseClaim := true, takesFromProtectedPurchaser := true } = Rights.noImprovementOfPosition

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain uncertificated purchase (P01): general rule
#guard (purchaserRights {} == Rights.allTransferorRights)

-- plain certificated purchase (P01): general rule
#guard (purchaserRights { isCertificated := true } == Rights.allTransferorRights)

-- limited interest uncertificated (P02): limited interest
#guard (purchaserRights { purchasedLimitedInterest := true } == Rights.onlyInterestPurchased)

-- limited interest certificated (P02): limited interest
#guard (purchaserRights { isCertificated := true, purchasedLimitedInterest := true } == Rights.onlyInterestPurchased)

-- shelter exception blocked (P03): previous holder with notice taking from protected purchaser
#guard (purchaserRights { isCertificated := true, previousHolderWithNoticeOfAdverseClaim := true, takesFromProtectedPurchaser := true } == Rights.noImprovementOfPosition)

-- P03 needs certificated (P01 P03): P03 limited to certificated securities
#guard (purchaserRights { previousHolderWithNoticeOfAdverseClaim := true, takesFromProtectedPurchaser := true } == Rights.allTransferorRights)

-- previous notice but not from protected purchaser (P01 P03): P03 requires taking from protected purchaser
#guard (purchaserRights { isCertificated := true, previousHolderWithNoticeOfAdverseClaim := true } == Rights.allTransferorRights)

-- from protected purchaser without prior notice (P01 P03): P03 requires prior notice as holder
#guard (purchaserRights { isCertificated := true, takesFromProtectedPurchaser := true } == Rights.allTransferorRights)

-- previous notice only uncertificated (P01): no exception applies
#guard (purchaserRights { previousHolderWithNoticeOfAdverseClaim := true } == Rights.allTransferorRights)

-- from protected purchaser only uncertificated (P01): no exception applies
#guard (purchaserRights { takesFromProtectedPurchaser := true } == Rights.allTransferorRights)

-- limited interest uncertificated with P03 facts (P02 P03): P03 not applicable to uncertificated; P02 applies
#guard (purchaserRights { purchasedLimitedInterest := true, previousHolderWithNoticeOfAdverseClaim := true, takesFromProtectedPurchaser := true } == Rights.onlyInterestPurchased)

-- limited interest certificated, notice not from PP (P02 P03): only P02 applies
#guard (purchaserRights { isCertificated := true, purchasedLimitedInterest := true, previousHolderWithNoticeOfAdverseClaim := true } == Rights.onlyInterestPurchased)

end CaliforniaLaw.COM.S8302
