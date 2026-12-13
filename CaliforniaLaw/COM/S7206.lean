/-!
# Commercial Code § 7206

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) A warehouse, by giving notice to the person on whose account the goods are held and any other person known to claim an interest in the goods, may require payment of any charges and removal of the goods from the warehouse at the termination of the period of storage fixed by the document of title or, if a period is not fixed, within a stated period not less than 30 days after the warehouse gives notice.

**P02** If the goods are not removed before the date specified in the notice, the warehouse may sell them pursuant to Section 7210.

**P03** (b) If a warehouse in good faith believes that goods are about to deteriorate or decline in value to less than the amount of its lien within the time provided in subdivision (a) and Section 7210, the warehouse may specify in the notice given under subdivision (a) any
reasonable shorter time for removal of the goods and, if the goods are not removed, may sell them at public sale held not less than one week after a single advertisement or posting.

**P04** (c) If, as a result of a quality or condition of the goods of which the warehouse did not have notice at the time of deposit, the goods are a hazard to other property, the warehouse facilities, or other persons, the warehouse may sell the goods at public or private sale without advertisement or posting on reasonable notification to all persons known to claim an interest in the goods.

**P05** If the warehouse, after a reasonable effort, is unable to sell the goods, it may dispose of them in any lawful manner and does not incur liability by reason of that disposition.

**P06** (d) A warehouse shall deliver the goods to any person entitled to them under this division upon due demand made at any time before sale or other disposition under this section.

**P07** (e) A warehouse
may satisfy its lien from the proceeds of any sale or disposition under this section but shall hold the balance for delivery on the demand of any person to which the warehouse would have been bound to deliver the goods.
-/

/-!
## Choices made where the text is open

- "One week" is read as 7 days and "not less than 30 days" as >= 30. Confirm how days are counted.
- "Reasonable shorter time" (b) and "reasonable effort" / "reasonable notification" (c) are court questions; they are taken as given yes/no facts.
- For (b), must the shorter time still be reasonable relative to the 7-day advertisement period? Not stated; not modelled.
- With a fixed storage period, can the warehouse set a removal date before the period ends other than under (b)? Modelled no.
- P06 (duty to deliver on due demand before sale) and P05 (disposal after a failed sale) are not modelled; header has no facts for them. Header may be missing a due-demand fact.
- The (b) sale must also satisfy Section 7210 notice rules (not in this section); not modelled.
- Whether a sale under (b) also requires that the shorter removal date in the notice has passed, separately from "goods not removed" — no such fact in the header, left out.
- Whether a stated removal period under (a) may be used when the document fixes a period that has not ended but the stated period is 30 days or more — treated as not allowed (period fixed governs); no test of a fixed-and-ended period combined with daysNoticeToRemovalDate below 30 beyond the basic case.
-/

/-!
## Points a checker marked as unclear or missing

- the general sale under 7210 after non-removal (P02), the duty to deliver on due demand before sale (P06), and lawful disposal without liability after a failed sale (P05) have no functions or facts.
- goodsAreHazard folds 'no notice at time of deposit' into one Bool, so goods the warehouse knew were hazardous cannot be expressed separately.
-/

namespace CaliforniaLaw.COM.S7206

/-- Facts about one warehouse and goods it holds. -/
structure Case where
  /-- P01 (a): the warehouse gave notice to the person on whose account the goods are held AND to every other person known to claim an interest. -/
  noticeGivenToAllInterested : Bool := false
  /-- P01 (a): the document of title fixes a storage period. -/
  storagePeriodFixed : Bool := false
  /-- P01 (a): the fixed storage period has ended by the removal date named in the notice (only meaningful if a period is fixed). -/
  fixedPeriodEnded : Bool := false
  /-- P01 (a): days from the warehouse giving notice to the removal date stated in it. -/
  daysNoticeToRemovalDate : Nat := 0
  /-- P01 (a): the goods were not removed by the date in the notice. -/
  goodsNotRemoved : Bool := false
  /-- P03 (b): the warehouse in good faith believes the goods are about to deteriorate or fall in value below its lien within the normal time. -/
  goodFaithBeliefOfDecline : Bool := false
  /-- P03 (b): the shorter removal time specified in the notice is reasonable (one yes/no). -/
  shorterTimeReasonable : Bool := false
  /-- P03 (b): the sale is a public sale. -/
  saleIsPublic : Bool := false
  /-- P03 (b): days between a single advertisement or posting and the sale. -/
  daysAdvertisementToSale : Nat := 0
  /-- P04 (c): because of a quality or condition of which the warehouse lacked notice at deposit, the goods are a hazard to other property, the warehouse facilities, or persons. -/
  goodsAreHazard : Bool := false
  /-- P04 (c): the warehouse reasonably notified all persons known to claim an interest before selling. -/
  reasonableNotificationToClaimants : Bool := false
  /-- P07 (e): sale or disposition proceeds, in cents. -/
  proceedsCents : Nat := 0
  /-- P07 (e): the amount of the warehouse's lien (charges), in cents. -/
  lienCents : Nat := 0
  deriving DecidableEq, Repr

/-- True when the warehouse may by notice require payment and removal: notice given to all interested persons (noticeGivenToAllInterested), and the removal date is either (P01) the end of the fixed period, or at least 30 days after notice if no period is fixed, or (P03) a reasonable shorter time when the warehouse in good faith believes the goods will decline (goodFaithBeliefOfDecline and shorterTimeReasonable). Does NOT cover the sale itself (Section 7210). -/
-- "A warehouse, by giving notice to the person on whose account the goods are held and any
-- other person known to claim an interest in the goods, may require payment of any charges
-- and removal of the goods ... at the termination of the period of storage fixed by the
-- document of title or, if a period is not fixed, within a stated period not less than 30
-- days after the warehouse gives notice."
-- "(b) ... the warehouse may specify in the notice given under subdivision (a) any
-- reasonable shorter time for removal of the goods"
-- The 30-day minimum applies only when no period is fixed. "Not less than 30" means >= 30.
def mayRequireRemoval (c : Case) : Bool :=
  c.noticeGivenToAllInterested &&
    ((c.storagePeriodFixed && c.fixedPeriodEnded)
      || (!c.storagePeriodFixed && c.daysNoticeToRemovalDate >= 30)
      || (c.goodFaithBeliefOfDecline && c.shorterTimeReasonable))

/-- True when the warehouse may sell goods that are about to deteriorate under subdivision (b) (P03): the (a) notice was given to all interested persons (noticeGivenToAllInterested), good faith belief, reasonable shorter time in notice, goods not removed, public sale at least 7 days after a single advertisement or posting. -/
-- "If a warehouse in good faith believes that goods are about to deteriorate or decline in
-- value ... the warehouse may specify in the notice ... any reasonable shorter time for
-- removal of the goods and, if the goods are not removed, may sell them at public sale held
-- not less than one week after a single advertisement or posting."
-- "One week" read as 7 days; "not less than" means >= 7.
def maySellDecliningGoods (c : Case) : Bool :=
  c.noticeGivenToAllInterested && c.goodFaithBeliefOfDecline && c.shorterTimeReasonable
    && c.goodsNotRemoved && c.saleIsPublic && c.daysAdvertisementToSale >= 7

/-- True when the warehouse may sell hazardous goods without advertisement under subdivision (c) (P04): hazard from an unnoticed condition and reasonable notification to claimants. Does NOT cover other lawful disposal after a failed sale. -/
-- "If, as a result of a quality or condition of the goods of which the warehouse did not
-- have notice at the time of deposit, the goods are a hazard ..., the warehouse may sell the
-- goods at public or private sale without advertisement or posting on reasonable
-- notification to all persons known to claim an interest in the goods."
def maySellHazardousGoods (c : Case) : Bool :=
  c.goodsAreHazard && c.reasonableNotificationToClaimants

/-- Cents of sale proceeds the warehouse must hold for delivery to persons entitled (P07): proceeds minus lien, 0 if lien is not less than proceeds. -/
-- "A warehouse may satisfy its lien from the proceeds of any sale or disposition under this
-- section but shall hold the balance for delivery on the demand of any person to which the
-- warehouse would have been bound to deliver the goods."
-- Nat subtraction gives 0 when the lien is not less than the proceeds.
def balanceToHoldCents (c : Case) : Nat :=
  c.proceedsCents - c.lienCents

#guard mayRequireRemoval { noticeGivenToAllInterested := true, daysNoticeToRemovalDate := 30 } = true
#guard mayRequireRemoval { noticeGivenToAllInterested := true, daysNoticeToRemovalDate := 29 } = false
#guard mayRequireRemoval { noticeGivenToAllInterested := true, daysNoticeToRemovalDate := 31 } = true
#guard mayRequireRemoval { daysNoticeToRemovalDate := 45 } = false
#guard mayRequireRemoval { noticeGivenToAllInterested := true, storagePeriodFixed := true, fixedPeriodEnded := true } = true
#guard mayRequireRemoval { noticeGivenToAllInterested := true, storagePeriodFixed := true, daysNoticeToRemovalDate := 40 } = false
#guard mayRequireRemoval { noticeGivenToAllInterested := true, goodFaithBeliefOfDecline := true, shorterTimeReasonable := true, daysNoticeToRemovalDate := 5 } = true
#guard mayRequireRemoval { noticeGivenToAllInterested := true, goodFaithBeliefOfDecline := true, daysNoticeToRemovalDate := 5 } = false
#guard maySellDecliningGoods { noticeGivenToAllInterested := true, goodFaithBeliefOfDecline := true, shorterTimeReasonable := true, goodsNotRemoved := true, saleIsPublic := true, daysAdvertisementToSale := 7 } = true
#guard maySellDecliningGoods { noticeGivenToAllInterested := true, goodFaithBeliefOfDecline := true, shorterTimeReasonable := true, goodsNotRemoved := true, saleIsPublic := true, daysAdvertisementToSale := 6 } = false
#guard maySellDecliningGoods { noticeGivenToAllInterested := true, goodFaithBeliefOfDecline := true, shorterTimeReasonable := true, goodsNotRemoved := true, saleIsPublic := false, daysAdvertisementToSale := 8 } = false
#guard maySellDecliningGoods { noticeGivenToAllInterested := true, goodFaithBeliefOfDecline := true, shorterTimeReasonable := true, goodsNotRemoved := false, saleIsPublic := true, daysAdvertisementToSale := 8 } = false
#guard maySellHazardousGoods { goodsAreHazard := true, reasonableNotificationToClaimants := true } = true
#guard maySellHazardousGoods { goodsAreHazard := true } = false
#guard maySellHazardousGoods { reasonableNotificationToClaimants := true } = false
#guard balanceToHoldCents { proceedsCents := 1000, lienCents := 999 } = 1
#guard balanceToHoldCents { proceedsCents := 1000, lienCents := 1000 } = 0
#guard balanceToHoldCents { proceedsCents := 1000, lienCents := 1001 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no fixed period, exactly 30 days notice (P01): stated period not less than 30 days after notice; 30 is not less than 30
#guard (mayRequireRemoval {noticeGivenToAllInterested := true, daysNoticeToRemovalDate := 30} == true)

-- no fixed period, 29 days notice (P01): 29 days is less than 30
#guard (mayRequireRemoval {noticeGivenToAllInterested := true, daysNoticeToRemovalDate := 29} == false)

-- no fixed period, 31 days notice (P01): over 30 days
#guard (mayRequireRemoval {noticeGivenToAllInterested := true, daysNoticeToRemovalDate := 31} == true)

-- 30 days but notice not given to all (P01): power arises only by giving notice to the account holder and other known claimants
#guard (mayRequireRemoval {noticeGivenToAllInterested := false, daysNoticeToRemovalDate := 30} == false)

-- fixed period ended (P01): removal at termination of the fixed storage period
#guard (mayRequireRemoval {noticeGivenToAllInterested := true, storagePeriodFixed := true, fixedPeriodEnded := true} == true)

-- fixed period not ended, 40 days (P01): when a period is fixed, removal is at its termination; 30-day rule applies only if no period fixed
#guard (mayRequireRemoval {noticeGivenToAllInterested := true, storagePeriodFixed := true, fixedPeriodEnded := false, daysNoticeToRemovalDate := 40} == false)

-- good faith decline, reasonable shorter time 10 days (P01 P03): (b) allows a reasonable shorter time in the notice
#guard (mayRequireRemoval {noticeGivenToAllInterested := true, daysNoticeToRemovalDate := 10, goodFaithBeliefOfDecline := true, shorterTimeReasonable := true} == true)

-- good faith decline, shorter time not reasonable (P01 P03): shorter time must be reasonable, and 10 < 30
#guard (mayRequireRemoval {noticeGivenToAllInterested := true, daysNoticeToRemovalDate := 10, goodFaithBeliefOfDecline := true, shorterTimeReasonable := false} == false)

-- fixed period not ended but good faith reasonable shorter time (P01 P03): (b) lets a reasonable shorter time replace the time in (a)
#guard (mayRequireRemoval {noticeGivenToAllInterested := true, storagePeriodFixed := true, fixedPeriodEnded := false, goodFaithBeliefOfDecline := true, shorterTimeReasonable := true} == true)

-- declining goods sale 7 days after ad (P03): public sale not less than one week after single advertisement
#guard (maySellDecliningGoods {noticeGivenToAllInterested := true, goodFaithBeliefOfDecline := true, shorterTimeReasonable := true, goodsNotRemoved := true, saleIsPublic := true, daysAdvertisementToSale := 7} == true)

-- declining goods sale 6 days after ad (P03): less than one week
#guard (maySellDecliningGoods {noticeGivenToAllInterested := true, goodFaithBeliefOfDecline := true, shorterTimeReasonable := true, goodsNotRemoved := true, saleIsPublic := true, daysAdvertisementToSale := 6} == false)

-- declining goods sale 8 days after ad (P03): more than one week
#guard (maySellDecliningGoods {noticeGivenToAllInterested := true, goodFaithBeliefOfDecline := true, shorterTimeReasonable := true, goodsNotRemoved := true, saleIsPublic := true, daysAdvertisementToSale := 8} == true)

-- declining goods private sale (P03): (b) allows only public sale
#guard (maySellDecliningGoods {noticeGivenToAllInterested := true, goodFaithBeliefOfDecline := true, shorterTimeReasonable := true, goodsNotRemoved := true, saleIsPublic := false, daysAdvertisementToSale := 10} == false)

-- declining goods were removed (P03): may sell only if the goods are not removed
#guard (maySellDecliningGoods {noticeGivenToAllInterested := true, goodFaithBeliefOfDecline := true, shorterTimeReasonable := true, goodsNotRemoved := false, saleIsPublic := true, daysAdvertisementToSale := 10} == false)

-- declining sale without good faith belief (P03): (b) requires good faith belief of decline
#guard (maySellDecliningGoods {noticeGivenToAllInterested := true, goodFaithBeliefOfDecline := false, shorterTimeReasonable := true, goodsNotRemoved := true, saleIsPublic := true, daysAdvertisementToSale := 10} == false)

-- declining sale, notice not given to all (P01 P03): shorter time is specified in the notice given under (a)
#guard (maySellDecliningGoods {noticeGivenToAllInterested := false, goodFaithBeliefOfDecline := true, shorterTimeReasonable := true, goodsNotRemoved := true, saleIsPublic := true, daysAdvertisementToSale := 10} == false)

-- hazard with reasonable notification (P04): (c) sale on reasonable notification
#guard (maySellHazardousGoods {goodsAreHazard := true, reasonableNotificationToClaimants := true} == true)

-- hazard without notification (P04): reasonable notification to known claimants required
#guard (maySellHazardousGoods {goodsAreHazard := true, reasonableNotificationToClaimants := false} == false)

-- no hazard, notified (P04): goods must be a hazard
#guard (maySellHazardousGoods {goodsAreHazard := false, reasonableNotificationToClaimants := true} == false)

-- balance after lien (P07): 10000 - 3000 = 7000
#guard (balanceToHoldCents {proceedsCents := 10000, lienCents := 3000} == 7000)

-- lien equals proceeds (P07): no balance
#guard (balanceToHoldCents {proceedsCents := 5000, lienCents := 5000} == 0)

-- lien exceeds proceeds (P07): no balance
#guard (balanceToHoldCents {proceedsCents := 3000, lienCents := 5000} == 0)

-- proceeds one cent over lien (P07): balance 1 cent
#guard (balanceToHoldCents {proceedsCents := 5001, lienCents := 5000} == 1)

end CaliforniaLaw.COM.S7206
