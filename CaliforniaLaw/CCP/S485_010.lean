/-!
# Code of Civil Procedure § 485.010

Status: **passed**

## The law

Stats. 1988, Ch. 727, Sec. 1. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** (a) Except as otherwise provided by statute, no right to attach order or writ of attachment may be issued pursuant to this chapter unless it appears from facts shown by affidavit that great or irreparable injury would result to the plaintiff if issuance of the order were delayed until the matter could be heard on notice.

**P02** (b) The requirement of subdivision (a) is satisfied if any of the following are shown:

**P03** (1) Under the circumstances of the case, it may be inferred that there is a danger that the
property sought to be attached would be concealed, substantially impaired in value, or otherwise made unavailable to levy if issuance of the order were delayed until the matter could be heard on notice.

**P04** (2) Under the circumstances of the case, it may be inferred that the defendant has failed to pay the debt underlying the requested attachment and the defendant is insolvent in the sense that the defendant is generally not paying his or her debts as those debts become due, unless the debts are subject to a bona fide dispute.

**P05** Plaintiff’s affidavit filed in support of the ex parte attachment shall state, in addition to the requirements of Section 485.530, the known undisputed debts of the defendant, that the debts are not subject to bona fide dispute, and the basis for plaintiff’s determination that the defendant’s debts are undisputed.

**P06** (3) A bulk sales notice has been recorded and
published pursuant to Division 6 (commencing with Section 6101) of the Commercial Code with respect to a bulk transfer by the defendant.

**P07** (4) An escrow has been opened pursuant to the provisions of Section 24074 of the Business and Professions Code with respect to the sale by the defendant of a liquor license.

**P08** (5) Any other circumstance showing that great or irreparable injury would result to the plaintiff if issuance of the order were delayed until the matter could be heard on notice.

**P09** (c) Upon a writ being issued solely on a showing under paragraph (2) of subdivision (b), if the defendant requests the court to review the issuance of the writ, the court shall conduct a hearing within five court days after the plaintiff is served with notice of the defendant’s request.

**P10** A writ issued solely on a showing under paragraph

**P11** (3) of subdivision (b) shall be limited to the property covered by the bulk sales notice or the proceeds of the sale of such property.

**P12** In addition to any other service required by this title, such writ shall be served by the levying officer on the transferee or auctioneer identified by the bulk sales notice not more than five days after the levy of such writ.

**P13** A writ issued solely on a showing under paragraph (4) of subdivision (b) shall be limited to the plaintiff’s pro rata share of the proceeds of the sale in escrow.
-/

/-!
## Choices made where the text is open

- P05 (affidavit must state the known undisputed debts) sits after (b)(2); I applied it only to the (b)(2) ground, not to (b)(1), (3), (4), (5). Is that right?
- P12 "not more than five days" is read as calendar days, and service on the day of levy (0 days) counts as timely. Is that right?
- P09 "five court days" is read as running from service of notice of the defendant's request on the plaintiff; the function returns only the limit (5), not a date.
- "Unless the debts are subject to a bona fide dispute" in (b)(2) is read as removing disputed debts from the count, as the header fact does, not as defeating the whole ground.
- "Solely" (P09-P13) is taken from the header flags; if a writ rests on several grounds, none of the scope or hearing rules apply. Is that intended?
- The "statute provides otherwise" exception in (a) is read as waiving the affidavit requirement entirely.
-/

/-!
## Points a checker marked as unclear or missing

- P05 says the affidavit 'shall state' the known undisputed debts etc.; the code makes this a condition of the (b)(2) ground being shown. Treating it as a separate pleading requirement would be another fair reading, but the code's choice is defensible.
- P04 'unless the debts are subject to a bona fide dispute' is folded into defendantGenerallyNotPayingUndisputedDebts (disputed debts are left out of the count) instead of a dispute defeating the ground entirely; a fair reading, given P05 asks for the 'known undisputed debts'.
- P12 'five days' is read as calendar days, unlike the 'five court days' in P09; consistent with the text.
- 'Except as otherwise provided by statute' is one Bool; which statute, and how far it displaces (a), cannot be expressed.
-/

namespace CaliforniaLaw.CCP.S485_010

/-- Facts about an application for an ex parte right to attach order / writ of attachment. -/
structure Case where
  /-- P01: a statute otherwise provides an exception to the requirement of subdivision (a). -/
  statuteProvidesOtherwise : Bool := false
  /-- P01: the facts supporting the (b) ground(s) relied on appear in the plaintiff's affidavit. This is only whether the facts are shown by affidavit, not whether the affidavit uses the words "great or irreparable injury" and not a conclusion that the requirement is met. -/
  groundFactsShownByAffidavit : Bool := false
  /-- P03 (b)(1): it may be inferred that the property would be concealed, substantially impaired in value, or made unavailable to levy if issuance were delayed. -/
  dangerPropertyUnavailable : Bool := false
  /-- P04 (b)(2): it may be inferred that the defendant has failed to pay the debt underlying the attachment. -/
  defendantFailedToPay : Bool := false
  /-- P04 (b)(2): it may be inferred that the defendant is generally not paying his or her debts as they become due, counting only debts not subject to bona fide dispute (disputed debts are left out, so a defendant with some disputed debts can still be true here). -/
  defendantGenerallyNotPayingUndisputedDebts : Bool := false
  /-- P05: the affidavit states the known undisputed debts, that they are not subject to bona fide dispute, and the basis for that determination. -/
  affidavitStatesUndisputedDebts : Bool := false
  /-- P06 (b)(3): a bulk sales notice has been recorded and published under Division 6 of the Commercial Code for a bulk transfer by the defendant. -/
  bulkSalesNoticeRecorded : Bool := false
  /-- P07 (b)(4): an escrow has been opened under B&P Code 24074 for the defendant's sale of a liquor license. -/
  liquorLicenseEscrowOpened : Bool := false
  /-- P08 (b)(5): any other circumstance showing great or irreparable injury if issuance were delayed (one yes/no, for the court). -/
  otherCircumstanceShowingInjury : Bool := false
  /-- P09: the writ was issued solely on a showing under (b)(2). -/
  writIssuedSolelyUnderB2 : Bool := false
  /-- P10-P12: the writ was issued solely on a showing under (b)(3). -/
  writIssuedSolelyUnderB3 : Bool := false
  /-- P13: the writ was issued solely on a showing under (b)(4). -/
  writIssuedSolelyUnderB4 : Bool := false
  /-- P09: the defendant requested the court to review issuance of the writ. -/
  defendantRequestedReview : Bool := false
  /-- P12: days from levy of the writ until the levying officer served the transferee or auctioneer identified by the bulk sales notice; none if never served. -/
  daysLevyToServiceOnTransferee : Option Nat := none
  /-- P11: the levy reaches property beyond the property covered by the bulk sales notice or its sale proceeds. -/
  levyReachesBeyondBulkSalesProperty : Bool := false
  /-- P13: the levy reaches beyond the plaintiff's pro rata share of the escrowed sale proceeds. -/
  levyReachesBeyondProRataShare : Bool := false
  deriving DecidableEq, Repr

/-- True when the requirement of subdivision (a) is satisfied (P01-P08): a statute provides otherwise, or the facts are shown by affidavit and at least one (b) ground holds ((b)(2) needs both nonpayment facts and the P05 affidavit statements). Does NOT cover other requirements of the chapter. -/
-- (a) "Except as otherwise provided by statute, no right to attach order or writ of attachment may be
-- issued ... unless it appears from facts shown by affidavit that great or irreparable injury would result"
-- (b) "The requirement of subdivision (a) is satisfied if any of the following are shown:"
-- (1) danger of concealment/impairment/unavailability; (2) "failed to pay the debt ... and the defendant is
-- insolvent ..."; P05 "Plaintiff's affidavit ... shall state ... the known undisputed debts ..." (read as
-- attached to (b)(2) only, since it follows it); (3) bulk sales notice; (4) liquor license escrow; (5) other.
def injuryRequirementSatisfied (c : Case) : Bool :=
  c.statuteProvidesOtherwise ||
  (c.groundFactsShownByAffidavit &&
    (c.dangerPropertyUnavailable ||
     (c.defendantFailedToPay && c.defendantGenerallyNotPayingUndisputedDebts &&
        c.affidavitStatesUndisputedDebts) ||
     c.bulkSalesNoticeRecorded ||
     c.liquorLicenseEscrowOpened ||
     c.otherCircumstanceShowingInjury))

/-- Maximum court days after the plaintiff is served with the defendant's review request within which the court must hold a hearing (P09); 0 if no such hearing is required. -/
-- (c) "Upon a writ being issued solely on a showing under paragraph (2) of subdivision (b), if the
-- defendant requests the court to review the issuance of the writ, the court shall conduct a hearing
-- within five court days after the plaintiff is served with notice of the defendant's request."
def reviewHearingDeadlineCourtDays (c : Case) : Nat :=
  if c.writIssuedSolelyUnderB2 && c.defendantRequestedReview then 5 else 0

/-- True when the levying officer's service on the transferee or auctioneer (P12) was made not more than five days after levy; applies only to a writ issued solely under (b)(3); true if not applicable, false if applicable and never served. -/
-- "such writ shall be served by the levying officer on the transferee or auctioneer identified by the
-- bulk sales notice not more than five days after the levy of such writ."
-- "days" read as calendar days (plainest reading).
def transfereeServiceTimely (c : Case) : Bool :=
  if c.writIssuedSolelyUnderB3 then
    match c.daysLevyToServiceOnTransferee with
    | none => false
    | some d => decide (d ≤ 5)
  else true

/-- True when the writ stays within the scope limits (P11, P13) for a writ issued solely under (b)(3) or solely under (b)(4); true if neither applies. -/
-- (3) "A writ issued solely on a showing under paragraph (3) of subdivision (b) shall be limited to the
-- property covered by the bulk sales notice or the proceeds of the sale of such property."
-- (4) "A writ issued solely on a showing under paragraph (4) of subdivision (b) shall be limited to the
-- plaintiff's pro rata share of the proceeds of the sale in escrow."
def writScopeWithinLimits (c : Case) : Bool :=
  !(c.writIssuedSolelyUnderB3 && c.levyReachesBeyondBulkSalesProperty) &&
  !(c.writIssuedSolelyUnderB4 && c.levyReachesBeyondProRataShare)

#guard injuryRequirementSatisfied {} = false
#guard injuryRequirementSatisfied { statuteProvidesOtherwise := true } = true
#guard injuryRequirementSatisfied { groundFactsShownByAffidavit := true, dangerPropertyUnavailable := true } = true
#guard injuryRequirementSatisfied { dangerPropertyUnavailable := true } = false
#guard injuryRequirementSatisfied { groundFactsShownByAffidavit := true, defendantFailedToPay := true, defendantGenerallyNotPayingUndisputedDebts := true } = false
#guard injuryRequirementSatisfied { groundFactsShownByAffidavit := true, defendantFailedToPay := true, defendantGenerallyNotPayingUndisputedDebts := true, affidavitStatesUndisputedDebts := true } = true
#guard injuryRequirementSatisfied { groundFactsShownByAffidavit := true, defendantFailedToPay := true, affidavitStatesUndisputedDebts := true } = false
#guard injuryRequirementSatisfied { groundFactsShownByAffidavit := true, bulkSalesNoticeRecorded := true } = true
#guard injuryRequirementSatisfied { groundFactsShownByAffidavit := true, liquorLicenseEscrowOpened := true } = true
#guard reviewHearingDeadlineCourtDays { writIssuedSolelyUnderB2 := true, defendantRequestedReview := true } = 5
#guard reviewHearingDeadlineCourtDays { writIssuedSolelyUnderB2 := true } = 0
#guard reviewHearingDeadlineCourtDays { defendantRequestedReview := true } = 0
#guard transfereeServiceTimely { writIssuedSolelyUnderB3 := true, daysLevyToServiceOnTransferee := some 5 } = true
#guard transfereeServiceTimely { writIssuedSolelyUnderB3 := true, daysLevyToServiceOnTransferee := some 6 } = false
#guard transfereeServiceTimely { writIssuedSolelyUnderB3 := true, daysLevyToServiceOnTransferee := some 0 } = true
#guard transfereeServiceTimely { writIssuedSolelyUnderB3 := true } = false
#guard transfereeServiceTimely {} = true
#guard writScopeWithinLimits { writIssuedSolelyUnderB3 := true, levyReachesBeyondBulkSalesProperty := true } = false
#guard writScopeWithinLimits { writIssuedSolelyUnderB4 := true, levyReachesBeyondProRataShare := true } = false
#guard writScopeWithinLimits { levyReachesBeyondBulkSalesProperty := true, levyReachesBeyondProRataShare := true } = true
#guard writScopeWithinLimits { writIssuedSolelyUnderB3 := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing shown (P01): no ground
#guard (injuryRequirementSatisfied {} == false)

-- statute provides otherwise (P01): except as otherwise provided by statute
#guard (injuryRequirementSatisfied {statuteProvidesOtherwise := true} == true)

-- danger to property, by affidavit (P03): (b)(1)
#guard (injuryRequirementSatisfied {groundFactsShownByAffidavit := true, dangerPropertyUnavailable := true} == true)

-- danger to property, no affidavit (P01 P03): facts must be shown by affidavit
#guard (injuryRequirementSatisfied {dangerPropertyUnavailable := true} == false)

-- insolvency ground complete (P04 P05): (b)(2) with P05 statements
#guard (injuryRequirementSatisfied {groundFactsShownByAffidavit := true, defendantFailedToPay := true, defendantGenerallyNotPayingUndisputedDebts := true, affidavitStatesUndisputedDebts := true} == true)

-- insolvency, affidavit lacks debt statements (P05): P05 statements required
#guard (injuryRequirementSatisfied {groundFactsShownByAffidavit := true, defendantFailedToPay := true, defendantGenerallyNotPayingUndisputedDebts := true, affidavitStatesUndisputedDebts := false} == false)

-- insolvency, debt underlying paid (P04): both nonpayment facts needed
#guard (injuryRequirementSatisfied {groundFactsShownByAffidavit := true, defendantFailedToPay := false, defendantGenerallyNotPayingUndisputedDebts := true, affidavitStatesUndisputedDebts := true} == false)

-- insolvency, not generally not paying (P04): insolvency needed
#guard (injuryRequirementSatisfied {groundFactsShownByAffidavit := true, defendantFailedToPay := true, defendantGenerallyNotPayingUndisputedDebts := false, affidavitStatesUndisputedDebts := true} == false)

-- bulk sales notice (P06): (b)(3)
#guard (injuryRequirementSatisfied {groundFactsShownByAffidavit := true, bulkSalesNoticeRecorded := true} == true)

-- liquor license escrow (P07): (b)(4)
#guard (injuryRequirementSatisfied {groundFactsShownByAffidavit := true, liquorLicenseEscrowOpened := true} == true)

-- other circumstance (P08): (b)(5)
#guard (injuryRequirementSatisfied {groundFactsShownByAffidavit := true, otherCircumstanceShowingInjury := true} == true)

-- affidavit but no ground (P02): no (b) ground
#guard (injuryRequirementSatisfied {groundFactsShownByAffidavit := true} == false)

-- review of (b)(2) writ requested (P09): hearing within five court days
#guard (reviewHearingDeadlineCourtDays {writIssuedSolelyUnderB2 := true, defendantRequestedReview := true} == 5)

-- (b)(2) writ, no review requested (P09): hearing only on request
#guard (reviewHearingDeadlineCourtDays {writIssuedSolelyUnderB2 := true} == 0)

-- review requested, (b)(3) writ (P09): P09 only for writs solely under (b)(2)
#guard (reviewHearingDeadlineCourtDays {writIssuedSolelyUnderB3 := true, defendantRequestedReview := true} == 0)

-- transferee served day 5 (P12): not more than five days
#guard (transfereeServiceTimely {writIssuedSolelyUnderB3 := true, daysLevyToServiceOnTransferee := some 5} == true)

-- transferee served day 6 (P12): more than five days
#guard (transfereeServiceTimely {writIssuedSolelyUnderB3 := true, daysLevyToServiceOnTransferee := some 6} == false)

-- transferee served day 4 (P12): within five days
#guard (transfereeServiceTimely {writIssuedSolelyUnderB3 := true, daysLevyToServiceOnTransferee := some 4} == true)

-- transferee never served (P12): service required
#guard (transfereeServiceTimely {writIssuedSolelyUnderB3 := true, daysLevyToServiceOnTransferee := none} == false)

-- not (b)(3) writ, never served (P12): P12 not applicable
#guard (transfereeServiceTimely {writIssuedSolelyUnderB2 := true, daysLevyToServiceOnTransferee := none} == true)

-- (b)(3) writ reaching beyond bulk property (P11): limited to bulk sale property or proceeds
#guard (writScopeWithinLimits {writIssuedSolelyUnderB3 := true, levyReachesBeyondBulkSalesProperty := true} == false)

-- (b)(3) writ within bulk property (P11): within limit
#guard (writScopeWithinLimits {writIssuedSolelyUnderB3 := true} == true)

-- (b)(4) writ beyond pro rata share (P13): limited to pro rata share
#guard (writScopeWithinLimits {writIssuedSolelyUnderB4 := true, levyReachesBeyondProRataShare := true} == false)

-- neither (b)(3) nor (b)(4) solely (P11 P13): limits do not apply
#guard (writScopeWithinLimits {levyReachesBeyondBulkSalesProperty := true, levyReachesBeyondProRataShare := true} == true)

end CaliforniaLaw.CCP.S485_010
