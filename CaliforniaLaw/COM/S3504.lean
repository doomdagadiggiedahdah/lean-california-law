/-!
# Commercial Code § 3504

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) Presentment for payment or acceptance of an instrument is excused if (1) the person entitled to present the instrument cannot with reasonable diligence make presentment, (2) the maker or acceptor has repudiated an obligation to pay the instrument or is dead or in insolvency proceedings, (3) by the terms of the instrument presentment is not necessary to enforce the obligation of indorsers or the drawer, (4) the drawer or indorser whose obligation is being enforced has waived presentment or otherwise has no reason to expect or right to
require that the instrument be paid or accepted, or (5) the drawer instructed the drawee not to pay or accept the draft or the drawee was not obligated to the drawer to pay the draft.

**P02** (b) Notice of dishonor is excused if (1) by the terms of the instrument notice of dishonor is not necessary to enforce the obligation of a party to pay the instrument, or (2) the party whose obligation is being enforced waived notice of dishonor.

**P03** A waiver of presentment is also a waiver of notice of dishonor.

**P04** (c) Delay in giving notice of dishonor is excused if the delay was caused by circumstances beyond the control of the person giving the notice and the person giving the notice exercised reasonable diligence after the cause of the delay ceased to operate.
-/

/-!
## Choices made where the text is open

- P01(a)(2): I read "repudiated an obligation to pay the instrument or is dead or in insolvency proceedings" as three separate grounds, each enough alone. Confirm.
- P04: I require that notice was actually delayed (noticeDelayed) as well as the two conditions. Confirm.
- P03: the waiver of presentment (waivedPresentment) is made by the drawer or indorser being enforced against. I treat it as a waiver of notice whenever that field is true, whoever the party is. Confirm.
- Whether delayExcused should be true or false when notice was not delayed at all (noticeDelayed false): the section only speaks of excusing a delay that occurred.
-/

/-!
## Points a checker marked as unclear or missing

- P03 says a waiver of presentment is a waiver of notice. The single field waivedPresentment means the waiver by the party being enforced against, which is a fair reading.
-/

namespace CaliforniaLaw.COM.S3504

/-- Facts about a negotiable instrument and its presentment or dishonor (P01-P04). -/
structure Case where
  /-- The person entitled to present cannot with reasonable diligence make presentment (P01 a1). -/
  cannotPresentWithDiligence : Bool := false
  /-- The maker or acceptor has repudiated an obligation to pay the instrument (P01 a2). -/
  makerRepudiated : Bool := false
  /-- The maker or acceptor is dead or in insolvency proceedings (P01 a2). -/
  makerDeadOrInsolvent : Bool := false
  /-- By the instrument's terms, presentment is not necessary to enforce the obligation of indorsers or the drawer (P01 a3). -/
  termsDispensePresentment : Bool := false
  /-- The drawer or indorser being enforced against waived presentment (P01 a4, P03). -/
  waivedPresentment : Bool := false
  /-- The drawer or indorser being enforced against otherwise has no reason to expect or right to require payment or acceptance (P01 a4). -/
  noReasonToExpectPayment : Bool := false
  /-- The drawer instructed the drawee not to pay or accept the draft (P01 a5). -/
  drawerInstructedNotToPay : Bool := false
  /-- The drawee was not obligated to the drawer to pay the draft (P01 a5). -/
  draweeNotObligated : Bool := false
  /-- By the instrument's terms, notice of dishonor is not necessary to enforce the obligation of a party (P02 b1). -/
  termsDispenseNotice : Bool := false
  /-- The party being enforced against waived notice of dishonor (P02 b2). -/
  waivedNotice : Bool := false
  /-- Notice of dishonor was delayed (P04 c). -/
  noticeDelayed : Bool := false
  /-- The delay was caused by circumstances beyond the notice giver's control (P04 c). -/
  delayBeyondControl : Bool := false
  /-- The notice giver exercised reasonable diligence after the cause of delay ceased (P04 c). -/
  diligentAfterCauseCeased : Bool := false
  deriving DecidableEq, Repr

/-- True if presentment for payment or acceptance is excused under subdivision (a). -/
/- "Presentment for payment or acceptance of an instrument is excused if (1) the person entitled to
present the instrument cannot with reasonable diligence make presentment, (2) the maker or acceptor
has repudiated an obligation to pay the instrument or is dead or in insolvency proceedings, (3) by the
terms of the instrument presentment is not necessary ..., (4) the drawer or indorser ... has waived
presentment or otherwise has no reason to expect or right to require that the instrument be paid or
accepted, or (5) the drawer instructed the drawee not to pay or accept the draft or the drawee was not
obligated to the drawer to pay the draft." Any one ground suffices. -/
def presentmentExcused (c : Case) : Bool :=
  c.cannotPresentWithDiligence
  || c.makerRepudiated || c.makerDeadOrInsolvent
  || c.termsDispensePresentment
  || c.waivedPresentment || c.noReasonToExpectPayment
  || c.drawerInstructedNotToPay || c.draweeNotObligated

/-- True if notice of dishonor is excused under subdivision (b), including by a waiver of presentment. Does not cover delay. -/
/- "Notice of dishonor is excused if (1) by the terms of the instrument notice of dishonor is not
necessary ..., or (2) the party whose obligation is being enforced waived notice of dishonor."
"A waiver of presentment is also a waiver of notice of dishonor." -/
def noticeExcused (c : Case) : Bool :=
  c.termsDispenseNotice || c.waivedNotice || c.waivedPresentment

/-- True if delay in giving notice of dishonor is excused under subdivision (c). -/
/- "Delay in giving notice of dishonor is excused if the delay was caused by circumstances beyond the
control of the person giving the notice and the person giving the notice exercised reasonable
diligence after the cause of the delay ceased to operate." Both conditions needed (and). -/
def delayExcused (c : Case) : Bool :=
  c.noticeDelayed && c.delayBeyondControl && c.diligentAfterCauseCeased

#guard presentmentExcused {} = false
#guard presentmentExcused { cannotPresentWithDiligence := true } = true
#guard presentmentExcused { makerRepudiated := true } = true
#guard presentmentExcused { makerDeadOrInsolvent := true } = true
#guard presentmentExcused { draweeNotObligated := true } = true
#guard presentmentExcused { termsDispenseNotice := true, waivedNotice := true } = false
#guard noticeExcused {} = false
#guard noticeExcused { waivedPresentment := true } = true
#guard noticeExcused { waivedNotice := true } = true
#guard noticeExcused { termsDispensePresentment := true } = false
#guard delayExcused { noticeDelayed := true, delayBeyondControl := true, diligentAfterCauseCeased := true } = true
#guard delayExcused { noticeDelayed := true, delayBeyondControl := true } = false
#guard delayExcused { noticeDelayed := true, diligentAfterCauseCeased := true } = false
#guard delayExcused { delayBeyondControl := true, diligentAfterCauseCeased := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no excuse facts (P01): none of (1)-(5) applies
#guard (presentmentExcused {} == false)

-- cannot present with diligence (P01): (a)(1)
#guard (presentmentExcused {cannotPresentWithDiligence := true} == true)

-- maker repudiated (P01): (a)(2) repudiation
#guard (presentmentExcused {makerRepudiated := true} == true)

-- maker dead or insolvent (P01): (a)(2) dead or in insolvency proceedings
#guard (presentmentExcused {makerDeadOrInsolvent := true} == true)

-- terms dispense presentment (P01): (a)(3)
#guard (presentmentExcused {termsDispensePresentment := true} == true)

-- presentment waived (P01): (a)(4) waiver
#guard (presentmentExcused {waivedPresentment := true} == true)

-- no reason to expect payment (P01): (a)(4) otherwise no reason to expect payment
#guard (presentmentExcused {noReasonToExpectPayment := true} == true)

-- drawer instructed not to pay (P01): (a)(5) first branch
#guard (presentmentExcused {drawerInstructedNotToPay := true} == true)

-- drawee not obligated (P01): (a)(5) second branch
#guard (presentmentExcused {draweeNotObligated := true} == true)

-- notice waiver does not excuse presentment (P01 P02): notice facts are not among (a)(1)-(5)
#guard (presentmentExcused {waivedNotice := true, termsDispenseNotice := true} == false)

-- no notice excuse (P02): neither (b)(1) nor (b)(2)
#guard (noticeExcused {} == false)

-- terms dispense notice (P02): (b)(1)
#guard (noticeExcused {termsDispenseNotice := true} == true)

-- notice waived (P02): (b)(2)
#guard (noticeExcused {waivedNotice := true} == true)

-- presentment waiver waives notice (P02 P03): waiver of presentment is also waiver of notice of dishonor
#guard (noticeExcused {waivedPresentment := true} == true)

-- terms dispensing presentment only (P02 P03): only a waiver of presentment carries over to notice; terms must dispense with notice itself
#guard (noticeExcused {termsDispensePresentment := true} == false)

-- cannot present does not excuse notice (P02): presentment excuses are not notice excuses
#guard (noticeExcused {cannotPresentWithDiligence := true, makerDeadOrInsolvent := true} == false)

-- delay beyond control and diligent (P04): both conditions of (c) met
#guard (delayExcused {noticeDelayed := true, delayBeyondControl := true, diligentAfterCauseCeased := true} == true)

-- delay beyond control but not diligent (P04): diligence after cause ceased required
#guard (delayExcused {noticeDelayed := true, delayBeyondControl := true, diligentAfterCauseCeased := false} == false)

-- diligent but delay within control (P04): cause must be beyond control
#guard (delayExcused {noticeDelayed := true, delayBeyondControl := false, diligentAfterCauseCeased := true} == false)

-- delayed, neither condition (P04): neither condition of (c) met
#guard (delayExcused {noticeDelayed := true} == false)

end CaliforniaLaw.COM.S3504
