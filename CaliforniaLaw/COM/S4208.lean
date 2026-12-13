/-!
# Commercial Code § 4208

Status: **passed**

## The law

Stats. 1996, Ch. 316, Sec. 6 (SB 1742, 1995-96 session). In force from 1997-01-01.

**P01** (a) If an unaccepted draft is presented to the drawee for payment or acceptance and the drawee pays or accepts the draft, (i) the person obtaining payment or acceptance, at the time of presentment, and (ii) a previous transferor of the draft, at the time of transfer, warrant to the drawee that pays or accepts the draft in good faith that all of the following apply:

**P02** (1) The warrantor is, or was, at the time the warrantor transferred the draft, a person entitled to enforce the draft or authorized to obtain payment or acceptance of the draft on behalf of a person entitled to enforce the draft.

**P03** (2) The draft has not been altered.

**P04** (3) The warrantor has no knowledge that the signature of the purported drawer of the draft is unauthorized.

**P05** (4) If the draft is a demand draft, creation of the demand draft according to the terms on its face was authorized by the
person identified as drawer.

**P06** (b) A drawee making payment may recover from a warrantor damages for breach of warranty equal to the amount paid by the drawee less the amount the drawee received or is entitled to receive from the drawer because of the payment.

**P07** In addition, the drawee is entitled to compensation for expenses and loss of interest resulting from the breach.

**P08** The right of the drawee to recover damages under this subdivision is not affected by any failure of the drawee to exercise ordinary care in making payment.

**P09** If the drawee accepts the draft (1) breach of warranty is a defense to the obligation of the acceptor, and (2) if the acceptor makes payment with respect to the draft, the acceptor is entitled to recover from a warrantor for breach of warranty the amounts stated in this subdivision.

**P10** (c) If a drawee asserts a claim for breach of warranty under subdivision (a) based on an unauthorized indorsement of the draft or an alteration of the
draft, the warrantor may defend by proving that the indorsement is effective under Section 3404 or 3405 or the drawer is precluded under Section 3406 or 4406 from asserting against the drawee the unauthorized indorsement or alteration.

**P11** (d) If (1) a dishonored draft is presented for payment to the drawer or an indorser or (2) any other item is presented for payment to a party obliged to pay the item, and the item is paid, the person obtaining payment and a prior transferor of the item warrant to the person making payment in good faith that the warrantor is, or was, at the time the warrantor transferred the item, a person entitled to enforce the item or authorized to obtain payment on behalf of a person entitled to enforce the item.

**P12** The person making payment may recover from any warrantor for breach of warranty an amount equal to the amount paid plus expenses and loss of interest resulting from the breach.

**P13** (e) The warranties stated in subdivisions (a)
and (d) cannot be disclaimed with respect to checks.

**P14** Unless notice of a claim for breach of warranty is given to the warrantor within 30 days after the claimant has reason to know of the breach and the identity of the warrantor, the warrantor is discharged to the extent of any loss caused by the delay in giving notice of the claim.

**P15** (f) A cause of action for breach of warranty under this section accrues when the claimant has reason to know of the breach.

**P16** (g) A demand draft is a check, as provided in subdivision (f) of Section 3104.

**P17** (h) If the warranty in paragraph (4) of subdivision (a) is not given by a transferor under applicable conflict of law rules, then the warranty is not given to that transferor when that transferor is a transferee.
-/

/-!
## Choices made where the text is open

- P10 defense: I let defenseProved defeat warranty (1) only when the lack of entitlement is due to an unauthorized indorsement, and defeat warranty (2) (alteration). It does not defeat (3) or (4).
- If notice was never given, I treat it as late and subtract lossCausedByDelayCents.
- Delay loss is subtracted from the total (paid minus received, plus expenses and interest), as the header says; the text does not say this precisely.
- If the amount received from the drawer is more than the amount paid, the difference is taken as 0 (not negative) before adding expenses and interest.
- Warranty (1) says "or authorized to obtain payment ... on behalf of a person entitled to enforce"; the header combines these into one fact.
- Header may be missing: a fact for P17 (conflict of law rules removing warranty (4) for a transferor-transferee). I do not model it.
- The acceptance branch of P09, subdivision (d) and the accrual rule are not modelled.
- Amount received from the drawer exceeding the amount paid (whether the difference floors at 0 before adding expenses).
- Delay loss larger than the total recovery (natural-number truncation).
- Whether a drawee's lack of ordinary care (P08) could ever reduce damages — not modeled; nothing tested.
-/

/-!
## Points a checker marked as unclear or missing

- P14 says the warrantor is 'discharged to the extent of any loss caused by the delay'. The code subtracts the delay loss from the whole recovery, saturating at 0. That is a fair reading.
- P14 discharge 'to the extent of any loss caused by the delay' is modeled as subtracting that loss from the total, including expenses and interest, with a floor of 0. That is a fair reading.
- isCheck and isDemandDraft are separate inputs. The disclaimer rule treats either one as a check, which matches P13 and P16.
- defenseProved is a single Bool covering both the unauthorized-indorsement defense and the alteration preclusion (P10). When a draft is both altered and lacks entitlement through an unauthorized indorsement, a defense proved for only one of them cannot be expressed; the model defeats both.
- subdivision (d) (P11-P12: dishonored drafts or other items paid by a party obliged to pay, recovery = amount paid + expenses + interest with no deduction) is not modeled.
- acceptance without payment (P09(1): breach is a defense to the acceptor's obligation) is not modeled. Recovery after the acceptor pays is covered through draweePaid.
- P17 (the demand-draft warranty is not given to a transferor who, under conflict-of-law rules, did not give it) cannot be expressed. The Case has no transferee-claimant or choice-of-law facts.
- P15 accrual is not modeled.
-/

namespace CaliforniaLaw.COM.S4208

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- How the warrantor stands to the draft (P01). -/
inductive WarrantorRole where
  /-- The person who obtained payment or acceptance from the drawee at presentment (P01 (i)). -/
  | obtainedPayment
  /-- A previous transferor of the draft, warranting at the time of transfer (P01 (ii)). -/
  | previousTransferor
  /-- Neither of those. -/
  | neither
  deriving DecidableEq, Repr

/-- Facts about a paying drawee's claim for breach of presentment warranty against one warrantor, under
subdivisions (a), (b), (c), (e) (P01-P14). -/
structure Case where
  /-- Date of the presentment (for the person obtaining payment) or of the transfer (for a previous
  transferor). The section is in force from 1997-01-01 (P01). -/
  eventDate : Date := { year := 2000 }
  /-- The draft was unaccepted when presented to the drawee for payment or acceptance (P01). -/
  draftUnaccepted : Bool := true
  /-- The drawee actually paid the draft (P06). Acceptance without payment gives only a defense, not
  money damages. -/
  draweePaid : Bool := true
  /-- The drawee paid in good faith (P01). -/
  draweeGoodFaith : Bool := true
  /-- The role of the defendant warrantor (P01). -/
  role : WarrantorRole := .obtainedPayment
  /-- The warrantor is, or at the time of transfer was, a person entitled to enforce the draft or
  authorized to obtain payment for one (P02). -/
  warrantorEntitledOrAuthorized : Bool := true
  /-- Only meaningful when `warrantorEntitledOrAuthorized` is false: the lack of entitlement is because
  of an unauthorized indorsement (P10). False if lack of entitlement has some other cause. -/
  lackOfEntitlementIsUnauthorizedIndorsement : Bool := false
  /-- The draft has been altered (P03). -/
  draftAltered : Bool := false
  /-- The warrantor had knowledge that the signature of the purported drawer is unauthorized (P04).
  A forged drawer signature the warrantor did not know of is false here. -/
  warrantorKnewDrawerSignatureUnauthorized : Bool := false
  /-- The draft is a demand draft (P05). -/
  isDemandDraft : Bool := false
  /-- For a demand draft: its creation according to the terms on its face was authorized by the
  person identified as drawer (P05). Ignored if not a demand draft. -/
  demandDraftCreationAuthorized : Bool := true
  /-- The warrantor proved that the unauthorized indorsement is effective under Section 3404 or 3405, or
  that the drawer is precluded under Section 3406 or 4406 from asserting the unauthorized indorsement or
  alteration against the drawee (P10). It defeats only claims based on an unauthorized indorsement or
  an alteration. -/
  defenseProved : Bool := false
  /-- The draft is a check (a demand draft is a check) (P13, P16). -/
  isCheck : Bool := false
  /-- The warranties were disclaimed by a valid disclaimer. Has no effect if the draft is a check (P13). -/
  warrantiesDisclaimed : Bool := false
  /-- Amount the drawee paid, in cents (P06). -/
  amountPaidCents : Nat := 0
  /-- Amount the drawee received or is entitled to receive from the drawer because of the payment, in
  cents (P06). -/
  receivedFromDrawerCents : Nat := 0
  /-- Expenses resulting from the breach, in cents (P07). -/
  expensesCents : Nat := 0
  /-- Loss of interest resulting from the breach, in cents (P07). -/
  interestLossCents : Nat := 0
  /-- Notice of the claim was given to the warrantor (P14). -/
  noticeGiven : Bool := true
  /-- Days from when the claimant had reason to know of the breach and the warrantor's identity until
  notice was given (P14). -/
  noticeDays : Nat := 0
  /-- Part of the loss, in cents, caused by the delay in giving notice (P14). -/
  lossCausedByDelayCents : Nat := 0
  deriving DecidableEq, Repr

/-- Event date is on or after 1997-01-01 (in-force date). -/
def inForce (d : Date) : Bool :=
  decide (1997 < d.year)
    || (d.year == 1997 && (decide (1 < d.month) || (d.month == 1 && decide (1 ≤ d.day))))

/-- P13, P16: a demand draft is a check; checks' warranties cannot be disclaimed. -/
def effectivelyDisclaimed (c : Case) : Bool :=
  c.warrantiesDisclaimed && !(c.isCheck || c.isDemandDraft)

/-- P02-P05, P10: at least one warranty in (a)(1)-(4) is breached and not defeated by the P10 defense.
The defense reaches only the entitlement breach caused by an unauthorized indorsement, and alteration. -/
def effectiveBreach (c : Case) : Bool :=
  (!c.warrantorEntitledOrAuthorized
      && !(c.defenseProved && c.lackOfEntitlementIsUnauthorizedIndorsement))
    || (c.draftAltered && !c.defenseProved)
    || c.warrantorKnewDrawerSignatureUnauthorized
    || (c.isDemandDraft && !c.demandDraftCreationAuthorized)

/-- Damages in cents the paying drawee can recover from this warrantor under subdivision (b).
Defined as: if the section applies (event on or after 1997-01-01, unaccepted draft, drawee paid in good
faith, warrantor is a person obtaining payment or previous transferor, not validly disclaimed), and at
least one warranty in (a)(1)-(4) is breached and not defeated by the P10 defense (the P10 defense
defeats only breaches based on an unauthorized indorsement or alteration), then: amount paid minus
amount received or receivable from the drawer, plus expenses and lost interest; then reduced by the loss
caused by delay if notice was not given within 30 days (the delay loss is subtracted from the total).
Otherwise 0. Does NOT cover subdivision (d) claims, acceptance, or (h). -/
/- P06: "damages for breach of warranty equal to the amount paid by the drawee less the amount the drawee received or is entitled to receive from the drawer because of the payment."
   P07: "the drawee is entitled to compensation for expenses and loss of interest resulting from the breach." P08: not affected by failure to exercise ordinary care (so no field is used).
   P14: "Unless notice ... is given ... within 30 days ..., the warrantor is discharged to the extent of any loss caused by the delay" (day 30 is in time). -/
def draweeRecoveryCents (c : Case) : Nat :=
  if inForce c.eventDate && c.draftUnaccepted && c.draweePaid && c.draweeGoodFaith
      && c.role != WarrantorRole.neither && !effectivelyDisclaimed c && effectiveBreach c
  then
    let total := (c.amountPaidCents - c.receivedFromDrawerCents) + c.expensesCents + c.interestLossCents
    let late := !c.noticeGiven || decide (30 < c.noticeDays)
    if late then total - c.lossCausedByDelayCents else total
  else 0

#guard draweeRecoveryCents { draftAltered := true, amountPaidCents := 1000, receivedFromDrawerCents := 200, expensesCents := 50, interestLossCents := 25 } = 875
#guard draweeRecoveryCents { draftAltered := true, amountPaidCents := 1000, receivedFromDrawerCents := 200, noticeDays := 30, lossCausedByDelayCents := 100 } = 800
#guard draweeRecoveryCents { draftAltered := true, amountPaidCents := 1000, receivedFromDrawerCents := 200, noticeDays := 31, lossCausedByDelayCents := 100 } = 700
#guard draweeRecoveryCents { draftAltered := true, amountPaidCents := 1000, noticeGiven := false, noticeDays := 0, lossCausedByDelayCents := 100 } = 900
#guard draweeRecoveryCents { draftAltered := true, amountPaidCents := 1000, lossCausedByDelayCents := 5000, noticeDays := 40 } = 0
#guard draweeRecoveryCents { amountPaidCents := 1000 } = 0
#guard draweeRecoveryCents { draftAltered := true, amountPaidCents := 1000, eventDate := { year := 1996, month := 12, day := 31 } } = 0
#guard draweeRecoveryCents { draftAltered := true, amountPaidCents := 1000, eventDate := { year := 1997, month := 1, day := 1 } } = 1000
#guard draweeRecoveryCents { draftAltered := true, amountPaidCents := 1000, warrantiesDisclaimed := true } = 0
#guard draweeRecoveryCents { draftAltered := true, amountPaidCents := 1000, warrantiesDisclaimed := true, isCheck := true } = 1000
#guard draweeRecoveryCents { draftAltered := true, amountPaidCents := 1000, defenseProved := true } = 0
#guard draweeRecoveryCents { warrantorEntitledOrAuthorized := false, lackOfEntitlementIsUnauthorizedIndorsement := true, defenseProved := true, amountPaidCents := 1000 } = 0
#guard draweeRecoveryCents { warrantorEntitledOrAuthorized := false, defenseProved := true, amountPaidCents := 1000 } = 1000
#guard draweeRecoveryCents { warrantorKnewDrawerSignatureUnauthorized := true, defenseProved := true, amountPaidCents := 1000 } = 1000
#guard draweeRecoveryCents { isDemandDraft := true, demandDraftCreationAuthorized := false, warrantiesDisclaimed := true, amountPaidCents := 1000 } = 1000
#guard draweeRecoveryCents { draftAltered := true, amountPaidCents := 1000, role := .neither } = 0
#guard draweeRecoveryCents { draftAltered := true, amountPaidCents := 1000, role := .previousTransferor } = 1000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no breach (P01 P02 P03 P04 P05 P06): no warranty breached
#guard (draweeRecoveryCents {amountPaidCents := 10000, receivedFromDrawerCents := 2000, expensesCents := 300, interestLossCents := 200} == 0)

-- altered draft, basic damages (P03 P06 P07): 10000 - 2000 + 300 + 200 = 8500
#guard (draweeRecoveryCents {draftAltered := true, amountPaidCents := 10000, receivedFromDrawerCents := 2000, expensesCents := 300, interestLossCents := 200} == 8500)

-- paid fully reimbursed by drawer (P06 P07): 0 + 300 + 200 = 500
#guard (draweeRecoveryCents {draftAltered := true, amountPaidCents := 10000, receivedFromDrawerCents := 10000, expensesCents := 300, interestLossCents := 200} == 500)

-- notice at exactly 30 days (P14): notice within 30 days: no discharge
#guard (draweeRecoveryCents {draftAltered := true, amountPaidCents := 10000, receivedFromDrawerCents := 2000, expensesCents := 300, interestLossCents := 200, noticeDays := 30, lossCausedByDelayCents := 1000} == 8500)

-- notice at 31 days (P14): discharged to extent of 1000 delay loss: 8500 - 1000
#guard (draweeRecoveryCents {draftAltered := true, amountPaidCents := 10000, receivedFromDrawerCents := 2000, expensesCents := 300, interestLossCents := 200, noticeDays := 31, lossCausedByDelayCents := 1000} == 7500)

-- notice never given (P14): no notice within 30 days: 8500 - 1000
#guard (draweeRecoveryCents {draftAltered := true, amountPaidCents := 10000, receivedFromDrawerCents := 2000, expensesCents := 300, interestLossCents := 200, noticeGiven := false, lossCausedByDelayCents := 1000} == 7500)

-- event the day before in force (P01): before 1997-01-01
#guard (draweeRecoveryCents {eventDate := {year := 1996, month := 12, day := 31}, draftAltered := true, amountPaidCents := 10000, receivedFromDrawerCents := 2000, expensesCents := 300, interestLossCents := 200} == 0)

-- event on in-force date (P01): on 1997-01-01
#guard (draweeRecoveryCents {eventDate := {year := 1997, month := 1, day := 1}, draftAltered := true, amountPaidCents := 10000, receivedFromDrawerCents := 2000, expensesCents := 300, interestLossCents := 200} == 8500)

-- previous transferor (P01 P06): previous transferor also warrants
#guard (draweeRecoveryCents {role := .previousTransferor, draftAltered := true, amountPaidCents := 10000, receivedFromDrawerCents := 2000, expensesCents := 300, interestLossCents := 200} == 8500)

-- neither role (P01): not a warrantor
#guard (draweeRecoveryCents {role := .neither, draftAltered := true, amountPaidCents := 10000, receivedFromDrawerCents := 2000, expensesCents := 300, interestLossCents := 200} == 0)

-- drawee not in good faith (P01): warranty runs to drawee paying in good faith
#guard (draweeRecoveryCents {draweeGoodFaith := false, draftAltered := true, amountPaidCents := 10000, receivedFromDrawerCents := 2000, expensesCents := 300, interestLossCents := 200} == 0)

-- drawee did not pay (P06 P09): damages only for drawee making payment
#guard (draweeRecoveryCents {draweePaid := false, draftAltered := true, amountPaidCents := 10000, receivedFromDrawerCents := 2000, expensesCents := 300, interestLossCents := 200} == 0)

-- draft already accepted (P01): (a) covers unaccepted drafts
#guard (draweeRecoveryCents {draftUnaccepted := false, draftAltered := true, amountPaidCents := 10000, receivedFromDrawerCents := 2000, expensesCents := 300, interestLossCents := 200} == 0)

-- alteration with P10 defense (P10): defense to claim based on alteration
#guard (draweeRecoveryCents {draftAltered := true, defenseProved := true, amountPaidCents := 10000, receivedFromDrawerCents := 2000, expensesCents := 300, interestLossCents := 200} == 0)

-- unauthorized indorsement with defense (P02 P10): defense to claim based on unauthorized indorsement
#guard (draweeRecoveryCents {warrantorEntitledOrAuthorized := false, lackOfEntitlementIsUnauthorizedIndorsement := true, defenseProved := true, amountPaidCents := 10000, receivedFromDrawerCents := 2000, expensesCents := 300, interestLossCents := 200} == 0)

-- unauthorized indorsement without defense (P02 P06 P07): breach of (a)(1), 8500
#guard (draweeRecoveryCents {warrantorEntitledOrAuthorized := false, lackOfEntitlementIsUnauthorizedIndorsement := true, amountPaidCents := 10000, receivedFromDrawerCents := 2000, expensesCents := 300, interestLossCents := 200} == 8500)

-- non-indorsement lack of entitlement, defense irrelevant (P02 P10): P10 defense only for indorsement or alteration claims
#guard (draweeRecoveryCents {warrantorEntitledOrAuthorized := false, defenseProved := true, amountPaidCents := 10000, receivedFromDrawerCents := 2000, expensesCents := 300, interestLossCents := 200} == 8500)

-- knew drawer signature forged, defense irrelevant (P04 P10): breach of (a)(3) not defeated by P10
#guard (draweeRecoveryCents {warrantorKnewDrawerSignatureUnauthorized := true, defenseProved := true, amountPaidCents := 10000, receivedFromDrawerCents := 2000, expensesCents := 300, interestLossCents := 200} == 8500)

-- alteration defended but other breach remains (P02 P03 P10): (a)(1) breach on other grounds survives
#guard (draweeRecoveryCents {draftAltered := true, warrantorEntitledOrAuthorized := false, defenseProved := true, amountPaidCents := 10000, receivedFromDrawerCents := 2000, expensesCents := 300, interestLossCents := 200} == 8500)

-- unauthorized demand draft (P05 P16): breach of (a)(4)
#guard (draweeRecoveryCents {isDemandDraft := true, isCheck := true, demandDraftCreationAuthorized := false, amountPaidCents := 10000, receivedFromDrawerCents := 2000, expensesCents := 300, interestLossCents := 200} == 8500)

-- creation flag ignored for non-demand draft (P05): (a)(4) applies only to demand drafts
#guard (draweeRecoveryCents {demandDraftCreationAuthorized := false, amountPaidCents := 10000, receivedFromDrawerCents := 2000, expensesCents := 300, interestLossCents := 200} == 0)

-- disclaimer on non-check (P13): validly disclaimed
#guard (draweeRecoveryCents {warrantiesDisclaimed := true, draftAltered := true, amountPaidCents := 10000, receivedFromDrawerCents := 2000, expensesCents := 300, interestLossCents := 200} == 0)

-- disclaimer on check ineffective (P13): cannot be disclaimed for checks
#guard (draweeRecoveryCents {isCheck := true, warrantiesDisclaimed := true, draftAltered := true, amountPaidCents := 10000, receivedFromDrawerCents := 2000, expensesCents := 300, interestLossCents := 200} == 8500)

-- audit 1 case 0 (whole section): A demand draft is a check under (g), so the disclaimer has no effect. The unauthorized creation breaches warranty (a)(4), and the drawee recovers 1000 paid less 0 received from the drawer, which is 1000. The isCheck default does not change what the statute itself says.
#guard (draweeRecoveryCents { isDemandDraft := true, demandDraftCreationAuthorized := false, warrantiesDisclaimed := true, amountPaidCents := 1000 } == 1000)

end CaliforniaLaw.COM.S4208
