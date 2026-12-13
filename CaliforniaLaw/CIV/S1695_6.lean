/-!
# Civil Code § 1695.6

Status: **passed**

## The law

Stats. 1997, Ch. 50, Sec. 3 (AB 669, 1997-98 session). In force from 1998-01-01.

**P01** (a) The contract as required by Sections 1695.2, 1695.3, and 1695.5, shall be provided and completed in conformity with those sections by the equity purchaser.

**P02** (b) Until the time within which the equity seller may cancel the transaction has fully elapsed, the equity purchaser shall not do any of the following:

**P03** (1) Accept from any equity seller an execution of, or induce any equity seller to execute, any
instrument of conveyance of any interest in the residence in foreclosure.

**P04** (2) Record with the county recorder any document, including, but not limited to, any instrument of conveyance, signed by the equity seller.

**P05** (3) Transfer or encumber or purport to transfer or encumber any interest in the residence in foreclosure to any third party, provided no grant of any interest or encumbrance shall be defeated or affected as against a bona fide purchaser or encumbrancer for value and without notice of a violation of this chapter, and knowledge on the part of any such person or entity that the property was “residential real property in foreclosure” shall not constitute notice of a violation of this chapter.

**P06** This section shall not be deemed to abrogate any duty of inquiry which exists as to rights or interests of persons in possession of the residential real property in foreclosure.

**P07** (4) Pay the equity seller any consideration.

**P08** (c) Within 10 days following receipt of a notice of cancellation given in accordance with Sections 1695.4 and 1695.5, the equity purchaser shall return without condition any original contract and any other documents signed by the equity seller.

**P09** (d) An equity purchaser shall make no untrue or misleading statements regarding the value of the residence in foreclosure, the amount of proceeds the equity seller will receive after a foreclosure sale, any contract term, the equity seller’s rights or obligations incident to or arising out of the sale transaction, the nature of any document which the equity purchaser induces the equity seller to sign, or any other untrue or misleading statement concerning the sale of the residence in foreclosure to the equity purchaser.

**P10** (e) Whenever any equity purchaser purports to hold title as a result of any transaction in which the equity seller grants the residence in foreclosure by any instrument which purports to be an absolute conveyance and reserves or is given by the equity purchaser an option to repurchase such residence, the equity purchaser shall not cause any encumbrance or encumbrances to be placed on such property or grant any interest in such property to any other person without the written consent of the equity seller.

**P11** Nothing in this subdivision shall preclude the application of paragraph (3) of subdivision (b).
-/

/-!
## Choices made where the text is open

- P05/P10: I treat any transfer, encumbrance or grant to a third party as the single act transferOrEncumber, and apply (e) to it. Confirm that (e) should not also cover other acts such as recording.
- P11: "this subdivision" in (e) preserves (b)(3); I read that as consent never excusing a transfer during the cancellation period.
- P08: "within 10 days" is read as day 10 still in time and day 11 late. How days are counted is not stated.
- P01: the duty to provide and complete the contract under Sections 1695.2, 1695.3 and 1695.5 is not modelled, because the header has no act or fact for it.
- P09: I treat a misleading statement as prohibited at any time, not only during the cancellation period, as (d) has no time limit.
-/

/-!
## Points a checker marked as unclear or missing

- the P01 duty to provide and complete the contract per 1695.2/1695.3/1695.5 is not modeled.
- P05/P06 protection of bona fide purchasers and the duty of inquiry are not modeled. They affect third parties' interests, not whether the purchaser violated the section.
- P08 requires the return to be 'without condition'. A conditional return can only be expressed by setting daysToReturnDocuments to none, which the field doc implies.
-/

namespace CaliforniaLaw.CIV.S1695_6

/-- What the equity purchaser did (Civ. Code 1695.6). -/
inductive Act where
  /-- Accepted or induced an equity seller to execute an instrument of conveyance of an interest in the residence in foreclosure (P03). -/
  | acceptConveyance
  /-- Recorded any document signed by the equity seller (P04). -/
  | recordDocument
  /-- Transferred or encumbered, or purported to, any interest in the residence to a third party, or granted an interest to another person (P05, P10). -/
  | transferOrEncumber
  /-- Paid the equity seller any consideration (P07). -/
  | payConsideration
  /-- Made a statement about value, proceeds, contract terms, rights, document nature, or the sale (P09). Whether it was untrue or misleading is the field statementMisleading. -/
  | statement
  /-- Some other act not listed. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one act by an equity purchaser. -/
structure Case where
  /-- The act done (P03-P10). -/
  act : Act := Act.other
  /-- The act was done BEFORE the time within which the equity seller may cancel had fully elapsed (judged as of the moment the act was done, not as of when the case is assessed). True for an act done on day 2 of the period even if the period ended later (P02). -/
  actDoneBeforeCancelPeriodEnded : Bool := false
  /-- The transaction is one where the seller granted the residence by an instrument purporting to be an absolute conveyance and reserved, or was given, an option to repurchase, and the purchaser purports to hold title (P10). -/
  repurchaseOptionDeal : Bool := false
  /-- The equity seller gave written consent to the act (P10). -/
  sellerWrittenConsent : Bool := false
  /-- The statement made was untrue or misleading (P09). -/
  statementMisleading : Bool := false
  /-- A valid notice of cancellation (given per Sections 1695.4 and 1695.5) has been received by the purchaser (P08). -/
  cancelNoticeReceived : Bool := false
  /-- Days from the purchaser's receipt of the cancellation notice until the assessment moment. Unit: days (P08). -/
  daysSinceCancelNotice : Nat := 0
  /-- Days from receipt of the cancellation notice until the purchaser actually returned, without condition, the original contract and other signed documents; none if not yet returned. Unit: days (P08). -/
  daysToReturnDocuments : Option Nat := none
  deriving DecidableEq, Repr

/-- Whether the act is prohibited by subdivision (b) (only if done before the cancellation period ended), (d), or (e) (repurchase-option deal, absent written consent, any time). Under (b)(3), consent does not excuse a transfer or encumbrance during the period (P11). Does NOT cover the bona fide purchaser protection of third parties (P05), or remedies. -/
/- (b) "Until the time within which the equity seller may cancel the transaction has fully elapsed, the
equity purchaser shall not ... (1) Accept ... or induce ... any instrument of conveyance ... (2) Record
... any document ... (3) Transfer or encumber ... (4) Pay the equity seller any consideration."
(d) "An equity purchaser shall make no untrue or misleading statements ..."
(e) "... the equity purchaser shall not cause any encumbrance ... or grant any interest ... to any other
person without the written consent of the equity seller." "Nothing in this subdivision shall preclude
the application of paragraph (3) of subdivision (b)." So for transfers: (b)(3) applies during the period
regardless of consent; (e) applies at any time absent written consent. -/
def actProhibited (c : Case) : Bool :=
  match c.act with
  | Act.acceptConveyance => c.actDoneBeforeCancelPeriodEnded
  | Act.recordDocument => c.actDoneBeforeCancelPeriodEnded
  | Act.transferOrEncumber =>
      c.actDoneBeforeCancelPeriodEnded
      || (c.repurchaseOptionDeal && !c.sellerWrittenConsent)
  | Act.payConsideration => c.actDoneBeforeCancelPeriodEnded
  | Act.statement => c.statementMisleading
  | Act.other => false

/-- Whether the purchaser violated the duty to return documents within 10 days after receipt of a cancellation notice (P08): returned after more than 10 days, or not returned and more than 10 days have passed. -/
/- (c) "Within 10 days following receipt of a notice of cancellation ..., the equity purchaser shall
return without condition any original contract and any other documents signed by the equity seller."
Day 10 is still in time; day 11 is late. -/
def returnOverdue (c : Case) : Bool :=
  c.cancelNoticeReceived &&
    (match c.daysToReturnDocuments with
     | some d => decide (d > 10)
     | none => decide (c.daysSinceCancelNotice > 10))

#guard actProhibited { act := Act.acceptConveyance, actDoneBeforeCancelPeriodEnded := true } = true
#guard actProhibited { act := Act.acceptConveyance, actDoneBeforeCancelPeriodEnded := false } = false
#guard actProhibited { act := Act.recordDocument, actDoneBeforeCancelPeriodEnded := true } = true
#guard actProhibited { act := Act.payConsideration, actDoneBeforeCancelPeriodEnded := true } = true
#guard actProhibited { act := Act.payConsideration } = false
#guard actProhibited { act := Act.transferOrEncumber, actDoneBeforeCancelPeriodEnded := true, sellerWrittenConsent := true } = true
#guard actProhibited { act := Act.transferOrEncumber, repurchaseOptionDeal := true } = true
#guard actProhibited { act := Act.transferOrEncumber, repurchaseOptionDeal := true, sellerWrittenConsent := true } = false
#guard actProhibited { act := Act.transferOrEncumber } = false
#guard actProhibited { act := Act.statement, statementMisleading := true } = true
#guard actProhibited { act := Act.statement } = false
#guard actProhibited { act := Act.other, actDoneBeforeCancelPeriodEnded := true } = false
#guard returnOverdue { cancelNoticeReceived := true, daysToReturnDocuments := some 10 } = false
#guard returnOverdue { cancelNoticeReceived := true, daysToReturnDocuments := some 11 } = true
#guard returnOverdue { cancelNoticeReceived := true, daysToReturnDocuments := some 9 } = false
#guard returnOverdue { cancelNoticeReceived := true, daysSinceCancelNotice := 10 } = false
#guard returnOverdue { cancelNoticeReceived := true, daysSinceCancelNotice := 11 } = true
#guard returnOverdue { daysSinceCancelNotice := 30 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- accept conveyance during period (P02 P03): (b)(1)
#guard (actProhibited {act := Act.acceptConveyance, actDoneBeforeCancelPeriodEnded := true} == true)

-- accept conveyance after period (P02 P03): (b) only until the period has fully elapsed
#guard (actProhibited {act := Act.acceptConveyance, actDoneBeforeCancelPeriodEnded := false} == false)

-- record document during period (P02 P04): (b)(2)
#guard (actProhibited {act := Act.recordDocument, actDoneBeforeCancelPeriodEnded := true} == true)

-- record document after period (P02 P04): (b) period over
#guard (actProhibited {act := Act.recordDocument, actDoneBeforeCancelPeriodEnded := false} == false)

-- pay consideration during period (P02 P07): (b)(4)
#guard (actProhibited {act := Act.payConsideration, actDoneBeforeCancelPeriodEnded := true} == true)

-- pay consideration after period (P02 P07): (b) period over
#guard (actProhibited {act := Act.payConsideration, actDoneBeforeCancelPeriodEnded := false} == false)

-- transfer during period with consent in repurchase deal (P05 P10 P11): (e) consent does not preclude (b)(3)
#guard (actProhibited {act := Act.transferOrEncumber, actDoneBeforeCancelPeriodEnded := true, repurchaseOptionDeal := true, sellerWrittenConsent := true} == true)

-- transfer during period, ordinary deal (P05): (b)(3)
#guard (actProhibited {act := Act.transferOrEncumber, actDoneBeforeCancelPeriodEnded := true} == true)

-- transfer after period, ordinary deal (P05 P10): (b) over and (e) does not apply
#guard (actProhibited {act := Act.transferOrEncumber, actDoneBeforeCancelPeriodEnded := false, repurchaseOptionDeal := false} == false)

-- transfer after period, repurchase deal, no consent (P10): (e) without written consent
#guard (actProhibited {act := Act.transferOrEncumber, actDoneBeforeCancelPeriodEnded := false, repurchaseOptionDeal := true, sellerWrittenConsent := false} == true)

-- transfer after period, repurchase deal, written consent (P10): (e) allows it with written consent; (b) over
#guard (actProhibited {act := Act.transferOrEncumber, actDoneBeforeCancelPeriodEnded := false, repurchaseOptionDeal := true, sellerWrittenConsent := true} == false)

-- misleading statement after period (P09): (d) not time-limited
#guard (actProhibited {act := Act.statement, statementMisleading := true, actDoneBeforeCancelPeriodEnded := false} == true)

-- truthful statement during period (P09): (d) only untrue or misleading; statements not in (b)
#guard (actProhibited {act := Act.statement, statementMisleading := false, actDoneBeforeCancelPeriodEnded := true} == false)

-- other act during period (P02): not a listed act
#guard (actProhibited {act := Act.other, actDoneBeforeCancelPeriodEnded := true, repurchaseOptionDeal := true} == false)

-- returned on day 10 (P08): within 10 days
#guard (returnOverdue {cancelNoticeReceived := true, daysSinceCancelNotice := 30, daysToReturnDocuments := some 10} == false)

-- returned on day 11 (P08): more than 10 days
#guard (returnOverdue {cancelNoticeReceived := true, daysSinceCancelNotice := 30, daysToReturnDocuments := some 11} == true)

-- returned on day 9 (P08): within 10 days
#guard (returnOverdue {cancelNoticeReceived := true, daysSinceCancelNotice := 9, daysToReturnDocuments := some 9} == false)

-- not returned, day 10 (P08): 10 days not yet exceeded
#guard (returnOverdue {cancelNoticeReceived := true, daysSinceCancelNotice := 10, daysToReturnDocuments := (none : Option Nat)} == false)

-- not returned, day 11 (P08): more than 10 days without return
#guard (returnOverdue {cancelNoticeReceived := true, daysSinceCancelNotice := 11, daysToReturnDocuments := (none : Option Nat)} == true)

-- not returned, day 9 (P08): still within period
#guard (returnOverdue {cancelNoticeReceived := true, daysSinceCancelNotice := 9} == false)

-- no cancellation notice (P08): duty runs only after receipt of a notice
#guard (returnOverdue {cancelNoticeReceived := false, daysSinceCancelNotice := 50} == false)

end CaliforniaLaw.CIV.S1695_6
