/-!
# Commercial Code § 3416

Status: **passed**

## The law

Stats. 1996, Ch. 316, Sec. 3 (SB 1742, 1995-96 session). In force from 1997-01-01.

**P01** (a) A person who transfers an instrument for consideration warrants all of the following to the transferee and, if the transfer is by indorsement, to any subsequent transferee:

**P02** (1) The warrantor is a person entitled to enforce the instrument.

**P03** (2) All signatures on the instrument are authentic and authorized.

**P04** (3) The instrument has not been
altered.

**P05** (4) The instrument is not subject to a defense or claim in recoupment of any party which can be asserted against the warrantor.

**P06** (5) The warrantor has no knowledge of any insolvency proceeding commenced with respect to the maker or acceptor or, in the case of an unaccepted draft, the drawer.

**P07** (6) If the instrument is a demand draft, creation of the instrument according to the terms on its face was authorized by the person identified as drawer.

**P08** (b) A person to whom the warranties under subdivision (a) are made and who took the instrument in good faith may recover from the warrantor as damages for breach of warranty an amount equal to the loss suffered as a result of the breach, but not more than the amount of the instrument plus expenses and loss
of interest incurred as a result of the breach.

**P09** (c) The warranties stated in subdivision (a) cannot be disclaimed with respect to checks.

**P10** Unless notice of a claim for breach of warranty is given to the warrantor within 30 days after the claimant has reason to know of the breach and the identity of the warrantor, the liability of the warrantor under subdivision (b) is discharged to the extent of any loss caused by the delay in giving notice of the claim.

**P11** (d) A cause of action for breach of warranty under this section accrues when the claimant has reason to know of the breach.

**P12** (e) If the warranty in paragraph (6) of subdivision (a) is not given by a transferor under applicable conflict of law rules, then the warranty is not given to that transferor when that transferor is a transferee.
-/

/-!
## Choices made where the text is open

- P10: I took a notice that was never given (none) as late, so the loss caused by the delay is deducted. Is that right, or should no deduction apply until notice is actually given late?
- P10: I deduct the delay loss after applying the cap in (b), as the header says ("capped ... less loss caused by late notice"). The other order (deduct, then cap) gives a different number when the loss exceeds the cap.
- P10: notice on day 30 counts as in time ("within 30 days"); day 31 is late.
- P09: for instruments that are not checks, the section does not stop a disclaimer, so disclaimerEffective is true when one was attempted. I did not let an effective disclaimer reduce recoverableDamagesCents, since the header does not list it as a reason for zero. Should it?
- P01: the warranties go to the immediate transferee, and to later transferees only if the transfer was by indorsement. The header's claimantIsImmediateTransferee and transferByIndorsement are used for that.
- The header has no separate fact for who the claimant is beyond that, nor for whether the warranty in (a)(5) was breached by knowledge of an insolvency proceeding of the right kind (maker, acceptor or drawer of an unaccepted draft). I took warrantorKnowsOfInsolvency as already limited to those people.
- P07 and P12: the demand-draft warranty is broken only if the instrument is a demand draft, the warranty was given to this claimant (demandDraftWarrantyGiven), and the drawer did not authorize it.
- When the loss exceeds the cap and notice was late: whether the delay-caused loss is subtracted after capping (liability under (b)) or from the loss before capping.
- Meaning of P12 with the demandDraftWarrantyGiven flag: whether it describes the warrantor's or the claimant's position, and so whether a claimant who did not give the (6) warranty can recover for it.
- Whether an attempted disclaimer on a non-check instrument is effective; the section only says checks cannot be disclaimed.
- Whether a disclaimer on a non-check should reduce recoverable damages.
-/

/-!
## Points a checker marked as unclear or missing

- P08/P10 order — the code applies the cap first and then subtracts the delay-caused loss. Taking the delay loss out of the loss before applying the cap gives a different amount (loss 1500, cap 1000, delay 400: 600 vs 1000). The text doesn't settle this.
- P09 only bars disclaimers on checks. The code lets any attempted disclaimer on other instruments take effect, which this section allows.
- P12 says the (a)(6) warranty is not given TO a transferee who, as a transferor, would not give it under conflict-of-law rules. The single fact demandDraftWarrantyGiven covers only whether the warrantor gives it. No fact covers the claimant's own status, and that could change whether a demand-draft breach is recoverable.
-/

namespace CaliforniaLaw.COM.S3416

/-- Facts about one transfer of an instrument and a warranty claim (COM 3416). -/
structure Case where
  /-- The warrantor transferred the instrument for consideration (P01). -/
  transferredForConsideration : Bool := false
  /-- The transfer was by indorsement (P01). -/
  transferByIndorsement : Bool := false
  /-- The claimant is the immediate transferee (P01). -/
  claimantIsImmediateTransferee : Bool := true
  /-- The warrantor is a person entitled to enforce the instrument (P02). -/
  warrantorEntitledToEnforce : Bool := true
  /-- All signatures are authentic and authorized (P03). -/
  allSignaturesAuthentic : Bool := true
  /-- The instrument has not been altered (P04). -/
  notAltered : Bool := true
  /-- The instrument is free of any defense or claim in recoupment assertable against the warrantor (P05). -/
  noDefenseOrRecoupment : Bool := true
  /-- The warrantor has knowledge of an insolvency proceeding of the maker, acceptor or (unaccepted draft) drawer (P06). -/
  warrantorKnowsOfInsolvency : Bool := false
  /-- The instrument is a demand draft (P07). -/
  isDemandDraft : Bool := false
  /-- Creation of the demand draft per its face terms was authorized by the drawer (P07). -/
  demandDraftAuthorizedByDrawer : Bool := true
  /-- The warranty in subdivision (a)(6) is given under applicable conflict of law rules (P12). -/
  demandDraftWarrantyGiven : Bool := true
  /-- The claimant took the instrument in good faith (P08). -/
  claimantGoodFaith : Bool := true
  /-- The claimant's loss from the breach, in cents (P08). -/
  lossCents : Nat := 0
  /-- Amount of the instrument, in cents (P08). -/
  instrumentAmountCents : Nat := 0
  /-- Expenses and loss of interest incurred because of the breach, in cents (P08). -/
  expensesAndInterestLossCents : Nat := 0
  /-- Days after the claimant had reason to know of the breach and the warrantor's identity that notice was given; none if never given (P10). -/
  noticeGivenAfterDays : Option Nat := none
  /-- Part of the loss, in cents, caused by the delay in giving notice (P10). -/
  lossFromDelayCents : Nat := 0
  /-- The instrument is a check (P09). -/
  isCheck : Bool := false
  /-- The warrantor tried to disclaim the warranties (P09). -/
  disclaimerAttempted : Bool := false
  deriving DecidableEq, Repr

-- Helper: the warranties reach this claimant.
-- "A person who transfers an instrument for consideration warrants all of the following to the
-- transferee and, if the transfer is by indorsement, to any subsequent transferee"
def warrantyReachesClaimant (c : Case) : Bool :=
  c.transferredForConsideration && (c.claimantIsImmediateTransferee || c.transferByIndorsement)

-- Helper: one of the warranties (a)(1)-(a)(6) is untrue.
-- (1) entitled to enforce; (2) signatures authentic; (3) not altered; (4) no defense or recoupment;
-- (5) "no knowledge of any insolvency proceeding"; (6) demand draft authorized by the drawer, and
-- per (e) the (6) warranty is not given if conflict-of-law rules say it is not.
def warrantyBreached (c : Case) : Bool :=
  !c.warrantorEntitledToEnforce
  || !c.allSignaturesAuthentic
  || !c.notAltered
  || !c.noDefenseOrRecoupment
  || c.warrantorKnowsOfInsolvency
  || (c.isDemandDraft && c.demandDraftWarrantyGiven && !c.demandDraftAuthorizedByDrawer)

-- Helper: loss caused by late notice that discharges liability.
-- "Unless notice of a claim for breach of warranty is given to the warrantor within 30 days after the
-- claimant has reason to know of the breach and the identity of the warrantor, the liability of the
-- warrantor under subdivision (b) is discharged to the extent of any loss caused by the delay"
-- Never given (none) counts as late.
def delayDischarge (c : Case) : Nat :=
  match c.noticeGivenAfterDays with
  | some d => if d ≤ 30 then 0 else c.lossFromDelayCents
  | none => c.lossFromDelayCents

/-- Maximum damages in cents the claimant may recover for breach of warranty: the loss, capped at the instrument amount plus expenses and lost interest, less loss caused by late notice (P08, P10). Zero if there is no breach, no warranty to this claimant, or the claimant lacked good faith. Does not cover accrual timing. -/
-- (b): "A person to whom the warranties under subdivision (a) are made and who took the instrument in
-- good faith may recover from the warrantor as damages for breach of warranty an amount equal to the
-- loss suffered as a result of the breach, but not more than the amount of the instrument plus
-- expenses and loss of interest incurred as a result of the breach."
-- Order: cap first, then subtract the delay loss.
def recoverableDamagesCents (c : Case) : Nat :=
  if warrantyReachesClaimant c && warrantyBreached c && c.claimantGoodFaith then
    Nat.min c.lossCents (c.instrumentAmountCents + c.expensesAndInterestLossCents) - delayDischarge c
  else 0

/-- True if an attempted disclaimer of the warranties is effective; warranties on checks cannot be disclaimed (P09). -/
-- "(c) The warranties stated in subdivision (a) cannot be disclaimed with respect to checks."
-- Plainest reading: for other instruments the section does not stop a disclaimer.
def disclaimerEffective (c : Case) : Bool :=
  c.disclaimerAttempted && !c.isCheck

/-- Test base: a breach of the no-alteration warranty with a loss of 100. -/
def warrBase : Case :=
  { transferredForConsideration := true, notAltered := false, lossCents := 100,
    instrumentAmountCents := 1000 }

#guard recoverableDamagesCents warrBase == 100
#guard recoverableDamagesCents { warrBase with notAltered := true } == 0
#guard recoverableDamagesCents { warrBase with transferredForConsideration := false } == 0
#guard recoverableDamagesCents { warrBase with claimantGoodFaith := false } == 0
#guard recoverableDamagesCents { warrBase with lossCents := 1000 } == 1000
#guard recoverableDamagesCents { warrBase with lossCents := 1001 } == 1000
#guard recoverableDamagesCents { warrBase with lossCents := 1001, expensesAndInterestLossCents := 1 } == 1001
#guard recoverableDamagesCents { warrBase with lossCents := 1500, expensesAndInterestLossCents := 200 } == 1200
#guard recoverableDamagesCents { warrBase with noticeGivenAfterDays := some 30, lossFromDelayCents := 40 } == 100
#guard recoverableDamagesCents { warrBase with noticeGivenAfterDays := some 31, lossFromDelayCents := 40 } == 60
#guard recoverableDamagesCents { warrBase with noticeGivenAfterDays := some 31, lossFromDelayCents := 400 } == 0
#guard recoverableDamagesCents { warrBase with noticeGivenAfterDays := some 0, lossFromDelayCents := 40 } == 100
#guard recoverableDamagesCents { warrBase with noticeGivenAfterDays := none, lossFromDelayCents := 40 } == 60
#guard recoverableDamagesCents { warrBase with claimantIsImmediateTransferee := false } == 0
#guard recoverableDamagesCents { warrBase with claimantIsImmediateTransferee := false, transferByIndorsement := true } == 100
#guard recoverableDamagesCents { warrBase with notAltered := true, warrantorEntitledToEnforce := false } == 100
#guard recoverableDamagesCents { warrBase with notAltered := true, warrantorKnowsOfInsolvency := true } == 100
#guard recoverableDamagesCents { warrBase with notAltered := true, isDemandDraft := true, demandDraftAuthorizedByDrawer := false } == 100
#guard recoverableDamagesCents { warrBase with notAltered := true, isDemandDraft := true, demandDraftAuthorizedByDrawer := false, demandDraftWarrantyGiven := false } == 0
#guard recoverableDamagesCents { warrBase with notAltered := true, isDemandDraft := false, demandDraftAuthorizedByDrawer := false } == 0
#guard disclaimerEffective { disclaimerAttempted := true, isCheck := true } == false
#guard disclaimerEffective { disclaimerAttempted := true, isCheck := false } == true
#guard disclaimerEffective { disclaimerAttempted := false, isCheck := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- forged signature, loss under cap (P01 P03 P08): loss suffered, below cap
#guard (recoverableDamagesCents {transferredForConsideration := true, allSignaturesAuthentic := false, lossCents := 1000, instrumentAmountCents := 5000} == 1000)

-- no consideration (P01): warranties only on transfer for consideration
#guard (recoverableDamagesCents {allSignaturesAuthentic := false, lossCents := 1000, instrumentAmountCents := 5000} == 0)

-- no breach (P01 P08): all warranties true
#guard (recoverableDamagesCents {transferredForConsideration := true, lossCents := 1000, instrumentAmountCents := 5000} == 0)

-- claimant not in good faith (P08): recovery requires good faith
#guard (recoverableDamagesCents {transferredForConsideration := true, allSignaturesAuthentic := false, claimantGoodFaith := false, lossCents := 1000, instrumentAmountCents := 5000} == 0)

-- loss over cap (P08): cap = 5000 + 500
#guard (recoverableDamagesCents {transferredForConsideration := true, allSignaturesAuthentic := false, lossCents := 6000, instrumentAmountCents := 5000, expensesAndInterestLossCents := 500} == 5500)

-- loss exactly at cap (P08): equal to cap
#guard (recoverableDamagesCents {transferredForConsideration := true, allSignaturesAuthentic := false, lossCents := 5500, instrumentAmountCents := 5000, expensesAndInterestLossCents := 500} == 5500)

-- loss one under cap (P08): below cap
#guard (recoverableDamagesCents {transferredForConsideration := true, allSignaturesAuthentic := false, lossCents := 5499, instrumentAmountCents := 5000, expensesAndInterestLossCents := 500} == 5499)

-- notice on day 30 (P04 P10): within 30 days, no discharge
#guard (recoverableDamagesCents {transferredForConsideration := true, notAltered := false, lossCents := 1000, instrumentAmountCents := 5000, noticeGivenAfterDays := some 30, lossFromDelayCents := 200} == 1000)

-- notice on day 31 (P04 P10): discharged to extent of delay loss
#guard (recoverableDamagesCents {transferredForConsideration := true, notAltered := false, lossCents := 1000, instrumentAmountCents := 5000, noticeGivenAfterDays := some 31, lossFromDelayCents := 200} == 800)

-- notice never given (P10): not given within 30 days
#guard (recoverableDamagesCents {transferredForConsideration := true, notAltered := false, lossCents := 1000, instrumentAmountCents := 5000, lossFromDelayCents := 200} == 800)

-- delay loss exceeds damages (P10): fully discharged
#guard (recoverableDamagesCents {transferredForConsideration := true, allSignaturesAuthentic := false, lossCents := 100, instrumentAmountCents := 5000, lossFromDelayCents := 200} == 0)

-- subsequent transferee by indorsement (P01): indorsement extends warranty to subsequent transferees
#guard (recoverableDamagesCents {transferredForConsideration := true, allSignaturesAuthentic := false, claimantIsImmediateTransferee := false, transferByIndorsement := true, lossCents := 1000, instrumentAmountCents := 5000} == 1000)

-- subsequent transferee, no indorsement (P01): warranty only to transferee
#guard (recoverableDamagesCents {transferredForConsideration := true, allSignaturesAuthentic := false, claimantIsImmediateTransferee := false, lossCents := 1000, instrumentAmountCents := 5000} == 0)

-- warrantor not entitled to enforce (P02): breach of (1)
#guard (recoverableDamagesCents {transferredForConsideration := true, warrantorEntitledToEnforce := false, lossCents := 1000, instrumentAmountCents := 5000} == 1000)

-- defense against warrantor (P05): breach of (4)
#guard (recoverableDamagesCents {transferredForConsideration := true, noDefenseOrRecoupment := false, lossCents := 1000, instrumentAmountCents := 5000} == 1000)

-- knows of insolvency (P06): breach of (5)
#guard (recoverableDamagesCents {transferredForConsideration := true, warrantorKnowsOfInsolvency := true, lossCents := 1000, instrumentAmountCents := 5000} == 1000)

-- unauthorized demand draft (P07): breach of (6)
#guard (recoverableDamagesCents {transferredForConsideration := true, isDemandDraft := true, demandDraftAuthorizedByDrawer := false, lossCents := 1000, instrumentAmountCents := 5000} == 1000)

-- unauthorized but not a demand draft (P07): (6) applies only to demand drafts
#guard (recoverableDamagesCents {transferredForConsideration := true, demandDraftAuthorizedByDrawer := false, lossCents := 1000, instrumentAmountCents := 5000} == 0)

-- disclaimer on check ineffective (P09): cannot be disclaimed for checks
#guard (disclaimerEffective {isCheck := true, disclaimerAttempted := true} == false)

-- no disclaimer attempted (P09): nothing to be effective
#guard (disclaimerEffective {isCheck := true} == false)

-- check disclaimer does not bar recovery (P08 P09): disclaimer on a check is ineffective
#guard (recoverableDamagesCents {transferredForConsideration := true, allSignaturesAuthentic := false, isCheck := true, disclaimerAttempted := true, lossCents := 1000, instrumentAmountCents := 5000} == 1000)

end CaliforniaLaw.COM.S3416
