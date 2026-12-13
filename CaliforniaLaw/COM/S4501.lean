/-!
# Commercial Code § 4501

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 47 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** A bank that takes a documentary draft for collection shall present or send the draft and accompanying documents for presentment and, upon learning that the draft has not been paid or accepted in due course, shall seasonably notify its customer of the fact even though it may have discounted or bought the draft or extended credit available for withdrawal as of right.
-/

/-!
## Choices made where the text is open

- What counts as "seasonably" notifying, and "in due course"? Left to a court; not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P01 - discountedOrBought and extendedCredit do not affect either duty. That matches 'even though', which removes them as reasons to skip the notice.
- P01 - 'seasonably' (how quickly notice is due) and 'in due course' are not modelled. Both are left to the input fact learnedNotPaidOrAccepted and to the user.
-/

namespace CaliforniaLaw.COM.S4501

/-- A bank's handling of a documentary draft. -/
structure Case where
  /-- The bank took a documentary draft for collection (P01). -/
  tookDraftForCollection : Bool := true
  /-- The bank has learned that the draft has not been paid or accepted in due course (P01). -/
  learnedNotPaidOrAccepted : Bool := false
  /-- The bank discounted or bought the draft (P01). Does not change the duties. -/
  discountedOrBought : Bool := false
  /-- The bank extended credit available for withdrawal as of right (P01). Does not change the duties. -/
  extendedCredit : Bool := false
  deriving DecidableEq, Repr

/-- Whether the bank must seasonably notify its customer of non-payment/non-acceptance (P01). Does not say how fast "seasonably" is. -/
-- "...upon learning that the draft has not been paid or accepted in due course, shall seasonably notify its customer of the fact even though it may have discounted or bought the draft or extended credit..."
-- Discounting, buying, or extending credit do not affect the duty.
def mustNotifyCustomer (c : Case) : Bool :=
  c.tookDraftForCollection && c.learnedNotPaidOrAccepted

/-- Whether the bank must present or send the draft and documents for presentment (P01). -/
-- "A bank that takes a documentary draft for collection shall present or send the draft and accompanying documents for presentment"
def mustPresentDraft (c : Case) : Bool :=
  c.tookDraftForCollection

#guard mustPresentDraft {} = true
#guard mustPresentDraft { tookDraftForCollection := false } = false
#guard mustPresentDraft { discountedOrBought := true, extendedCredit := true } = true
#guard mustNotifyCustomer {} = false
#guard mustNotifyCustomer { learnedNotPaidOrAccepted := true } = true
#guard mustNotifyCustomer { learnedNotPaidOrAccepted := true, discountedOrBought := true } = true
#guard mustNotifyCustomer { learnedNotPaidOrAccepted := true, extendedCredit := true } = true
#guard mustNotifyCustomer { tookDraftForCollection := false, learnedNotPaidOrAccepted := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- took draft, must present (P01): bank that takes documentary draft for collection shall present or send it
#guard (mustPresentDraft {} == true)

-- did not take draft, present (P01): duty applies only to bank taking draft for collection
#guard (mustPresentDraft {tookDraftForCollection := false} == false)

-- took and discounted, present (P01): discount does not change the duty
#guard (mustPresentDraft {discountedOrBought := true} == true)

-- took and extended credit, present (P01): credit does not change the duty
#guard (mustPresentDraft {extendedCredit := true} == true)

-- took, learned, must notify (P01): upon learning of non-payment, shall notify
#guard (mustNotifyCustomer {learnedNotPaidOrAccepted := true} == true)

-- took, not learned (P01): duty arises upon learning
#guard (mustNotifyCustomer {} == false)

-- learned, discounted (P01): even though it may have discounted or bought the draft
#guard (mustNotifyCustomer {learnedNotPaidOrAccepted := true, discountedOrBought := true} == true)

-- learned, extended credit (P01): even though it extended credit available for withdrawal
#guard (mustNotifyCustomer {learnedNotPaidOrAccepted := true, extendedCredit := true} == true)

-- learned, discounted and credit (P01): both together still do not remove the duty
#guard (mustNotifyCustomer {learnedNotPaidOrAccepted := true, discountedOrBought := true, extendedCredit := true} == true)

-- not learned, discounted (P01): no knowledge, no duty yet
#guard (mustNotifyCustomer {discountedOrBought := true} == false)

-- learned but did not take draft (P01): duty applies only to bank that takes draft for collection
#guard (mustNotifyCustomer {tookDraftForCollection := false, learnedNotPaidOrAccepted := true} == false)

-- neither took nor learned (P01): no duty
#guard (mustNotifyCustomer {tookDraftForCollection := false} == false)

end CaliforniaLaw.COM.S4501
