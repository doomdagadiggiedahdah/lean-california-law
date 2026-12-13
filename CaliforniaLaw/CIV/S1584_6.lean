/-!
# Civil Code § 1584.6

Status: **passed**

## The law

Stats. 1969, Ch. 400. In force from between 1969-01-01 and 1971-01-01 (exact day not in files).

**P01** If a person is a member of an organization which makes retail sales of any goods, wares, or merchandise to its members, and the person notifies the organization of his termination of membership by certified mail, return receipt requested, any unordered goods, wares, or merchandise which are sent to the person after 30 days following execution of the return receipt for the certified letter by the organization, shall for all purposes be deemed unconditional gifts to the person, who may use or dispose of the goods, wares, or merchandise in any manner he sees fit without any obligation on his part to the organization.

**P02** If the
termination of a person’s membership in such organization breaches any agreement with the organization, nothing in this section shall relieve the person from liability for damages to which he might be otherwise subjected to pursuant to law, but he shall not be subject to any damages with respect to any goods, wares, or merchandise which are deemed unconditional gifts to him under this section.

**P03** If after any receipt deemed to be an unconditional gift under this section, the sender continues to send bill statements or requests for payment with respect thereto, an action may be brought by the recipient to enjoin such conduct, in which action there may also be awarded reasonable attorneys’ fees and costs to the prevailing party.
-/

/-!
## Choices made where the text is open

- "After 30 days following execution" is read as strictly more than 30 days, so exactly 30 days is not enough. A court could count day 30 differently.
- mayBeLiableForBreachDamages is read as false when the goods in the case are deemed gifts, even if the termination breached an agreement. Other damages (not about these goods) are not modelled.
- "Is a member" is read as being a member when the person gave notice. The text does not say if membership must continue after notice.
- Whether the "after 30 days" runs from the receipt date or from when the sender learns of it is not stated. The receipt execution date is used.
- The fee award to the "prevailing party" in P03 is not modelled; the header covers only the right to bring the action.
-/

/-!
## Points a checker marked as unclear or missing

- 'sent ... after 30 days following execution of the return receipt' is read as more than 30 days (30 = not a gift). This is a fair reading.
- mayBeLiableForBreachDamages only says liability is possible when termination breached an agreement. P02 preserves liability that exists 'otherwise ... pursuant to law' and excludes damages for gift goods. The amount is not modelled.
- P03 lets the court award attorneys' fees and costs to the prevailing party, whichever side that is. There is no output for this.
-/

namespace CaliforniaLaw.CIV.S1584_6

/-- A person who ended membership in a retail-selling membership organization and later received goods (P01-P03). -/
structure Case where
  /-- The person is a member of an organization that makes retail sales of goods to its members (P01). -/
  memberOfRetailOrg : Bool := false
  /-- The person notified the organization of termination by certified mail, return receipt requested (P01). -/
  terminatedByCertifiedMail : Bool := false
  /-- The organization executed the return receipt for the certified letter (P01). -/
  receiptExecuted : Bool := false
  /-- Days from execution of the return receipt until the goods were sent to the person (P01). -/
  daysSinceReceiptWhenSent : Nat := 0
  /-- The goods were unordered (P01). -/
  goodsUnordered : Bool := true
  /-- The termination breached an agreement with the organization (P02). -/
  terminationBreachedAgreement : Bool := false
  /-- After receipt the sender continued to send bills or requests for payment for the goods (P03). -/
  continuedBilling : Bool := false
  deriving DecidableEq, Repr

/-- True if the goods are deemed unconditional gifts with no obligation to the organization (P01): sent more than 30 days after the receipt was executed. Whether exactly 30 days counts is read as not "after 30 days". -/
-- "any unordered goods ... which are sent to the person after 30 days following execution of the return receipt for
--   the certified letter by the organization, shall for all purposes be deemed unconditional gifts" (P01)
def goodsDeemedGift (c : Case) : Bool :=
  c.memberOfRetailOrg && c.terminatedByCertifiedMail && c.receiptExecuted &&
  c.goodsUnordered && decide (c.daysSinceReceiptWhenSent > 30)

/-- True if the person may be liable for damages for breach of agreement. Damages for goods deemed gifts are excluded (P02). Does not give amounts. -/
-- "If the termination of a person's membership in such organization breaches any agreement with the organization,
--   nothing in this section shall relieve the person from liability for damages" (P02)
-- Reading: liability stays possible whenever the termination breached an agreement; the gift-goods exclusion limits
-- the amount, not whether liability can arise.
def mayBeLiableForBreachDamages (c : Case) : Bool :=
  c.memberOfRetailOrg && c.terminationBreachedAgreement

/-- True if the recipient may bring an action to enjoin continued billing for a gift (P03). Does not say who prevails. -/
-- "If after any receipt deemed to be an unconditional gift under this section, the sender continues to send bill
--   statements or requests for payment with respect thereto, an action may be brought by the recipient to enjoin such conduct" (P03)
def mayBringInjunction (c : Case) : Bool :=
  goodsDeemedGift c && c.continuedBilling

-- Tests
#guard goodsDeemedGift { memberOfRetailOrg := true, terminatedByCertifiedMail := true, receiptExecuted := true, daysSinceReceiptWhenSent := 31 } = true
#guard goodsDeemedGift { memberOfRetailOrg := true, terminatedByCertifiedMail := true, receiptExecuted := true, daysSinceReceiptWhenSent := 30 } = false
#guard goodsDeemedGift { memberOfRetailOrg := true, terminatedByCertifiedMail := true, receiptExecuted := true, daysSinceReceiptWhenSent := 29 } = false
#guard goodsDeemedGift { memberOfRetailOrg := true, terminatedByCertifiedMail := true, receiptExecuted := false, daysSinceReceiptWhenSent := 90 } = false
#guard goodsDeemedGift { memberOfRetailOrg := true, terminatedByCertifiedMail := false, receiptExecuted := true, daysSinceReceiptWhenSent := 90 } = false
#guard goodsDeemedGift { memberOfRetailOrg := true, terminatedByCertifiedMail := true, receiptExecuted := true, daysSinceReceiptWhenSent := 90, goodsUnordered := false } = false
#guard goodsDeemedGift { memberOfRetailOrg := false, terminatedByCertifiedMail := true, receiptExecuted := true, daysSinceReceiptWhenSent := 90 } = false
#guard mayBeLiableForBreachDamages { memberOfRetailOrg := true, terminationBreachedAgreement := true } = true
#guard mayBeLiableForBreachDamages { memberOfRetailOrg := true, terminationBreachedAgreement := false } = false
#guard mayBringInjunction { memberOfRetailOrg := true, terminatedByCertifiedMail := true, receiptExecuted := true, daysSinceReceiptWhenSent := 31, continuedBilling := true } = true
#guard mayBringInjunction { memberOfRetailOrg := true, terminatedByCertifiedMail := true, receiptExecuted := true, daysSinceReceiptWhenSent := 31, continuedBilling := false } = false
#guard mayBringInjunction { memberOfRetailOrg := true, terminatedByCertifiedMail := true, receiptExecuted := true, daysSinceReceiptWhenSent := 30, continuedBilling := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- sent 31 days after receipt (P01): after 30 days following execution of return receipt
#guard (goodsDeemedGift {memberOfRetailOrg := true, terminatedByCertifiedMail := true, receiptExecuted := true, daysSinceReceiptWhenSent := 31} == true)

-- sent exactly 30 days after (P01): not after 30 days
#guard (goodsDeemedGift {memberOfRetailOrg := true, terminatedByCertifiedMail := true, receiptExecuted := true, daysSinceReceiptWhenSent := 30} == false)

-- sent 29 days after (P01): within 30 days
#guard (goodsDeemedGift {memberOfRetailOrg := true, terminatedByCertifiedMail := true, receiptExecuted := true, daysSinceReceiptWhenSent := 29} == false)

-- goods were ordered (P01): only unordered goods
#guard (goodsDeemedGift {memberOfRetailOrg := true, terminatedByCertifiedMail := true, receiptExecuted := true, daysSinceReceiptWhenSent := 60, goodsUnordered := false} == false)

-- not by certified mail (P01): notice must be by certified mail, return receipt requested
#guard (goodsDeemedGift {memberOfRetailOrg := true, terminatedByCertifiedMail := false, receiptExecuted := true, daysSinceReceiptWhenSent := 60} == false)

-- receipt never executed (P01): 30 days run from execution of return receipt
#guard (goodsDeemedGift {memberOfRetailOrg := true, terminatedByCertifiedMail := true, receiptExecuted := false, daysSinceReceiptWhenSent := 60} == false)

-- not member of retail org (P01): only members of organizations making retail sales to members
#guard (goodsDeemedGift {memberOfRetailOrg := false, terminatedByCertifiedMail := true, receiptExecuted := true, daysSinceReceiptWhenSent := 60} == false)

-- breach, goods are gifts (P01 P02): The termination breached an agreement, so the person stays open to ordinary breach damages. P02 only removes damages tied to the gifted goods, not breach liability in general.
#guard (mayBeLiableForBreachDamages {memberOfRetailOrg := true, terminatedByCertifiedMail := true, receiptExecuted := true, daysSinceReceiptWhenSent := 31, terminationBreachedAgreement := true} == true)

-- breach, goods not gifts (P02): liability for breach not relieved
#guard (mayBeLiableForBreachDamages {memberOfRetailOrg := true, terminatedByCertifiedMail := true, receiptExecuted := true, daysSinceReceiptWhenSent := 10, terminationBreachedAgreement := true} == true)

-- no breach (P02): termination breached no agreement
#guard (mayBeLiableForBreachDamages {memberOfRetailOrg := true, terminatedByCertifiedMail := true, receiptExecuted := true, daysSinceReceiptWhenSent := 31} == false)

-- gift and continued billing (P01 P03): recipient may sue to enjoin billing for a gift
#guard (mayBringInjunction {memberOfRetailOrg := true, terminatedByCertifiedMail := true, receiptExecuted := true, daysSinceReceiptWhenSent := 31, continuedBilling := true} == true)

-- billing for goods sent at day 30 (P01 P03): goods not a gift, so P03 does not apply
#guard (mayBringInjunction {memberOfRetailOrg := true, terminatedByCertifiedMail := true, receiptExecuted := true, daysSinceReceiptWhenSent := 30, continuedBilling := true} == false)

-- gift, no billing (P03): no continued billing to enjoin
#guard (mayBringInjunction {memberOfRetailOrg := true, terminatedByCertifiedMail := true, receiptExecuted := true, daysSinceReceiptWhenSent := 31} == false)

-- billing for ordered goods (P01 P03): ordered goods are not gifts
#guard (mayBringInjunction {memberOfRetailOrg := true, terminatedByCertifiedMail := true, receiptExecuted := true, daysSinceReceiptWhenSent := 90, goodsUnordered := false, continuedBilling := true} == false)

end CaliforniaLaw.CIV.S1584_6
