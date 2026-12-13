/-!
# Code of Civil Procedure § 411.20

Status: **passed**

## The law

Stats. 2005, Ch. 75, Sec. 30 (AB 145, 2005-06 session). In force from 2006-01-01.

**P01** (a) If the clerk accepts for filing a complaint or other first paper, or any subsequent filing, and payment is made by check which is later returned without payment, the clerk shall, by mail, notify the party who tendered the check that (1) the check has been returned without payment, (2) the administrative charge specified in subdivision (g) has been imposed to reimburse the court for the costs of processing the returned check and providing the notice specified in this subdivision, and (3) the party has 20
days from the date of mailing of the notice within which to pay the filing fee and the administrative charge, except as provided in subdivision (e).

**P02** The notice also shall state that the administrative charge and the filing fee shall be paid in cash, by certified check, or by other means specified by the court, but not by traveler’s check or personal check.

**P03** If the person who tendered the check is not a party to the action or proposed action, but only is acting on behalf of a party, the clerk shall notify not only the person who tendered the check, but also the party or that party’s attorney if the party is represented.

**P04** The clerk’s certificate as to the mailing of notice pursuant to this section establishes a rebuttable presumption that the fees were not paid.

**P05** This presumption is a presumption affecting the burden of producing evidence.

**P06** (b) The clerk shall void the filing if the party who tendered a returned check or on whose behalf a returned
check was tendered has not paid the full amount of the fee and the administrative charge by a means specified in subdivision (a) within 20 days of the date on which the notice required by subdivision (a) was mailed.

**P07** Any filing voided by this section can be disposed of immediately after the 20 days have elapsed without preserving a copy in the court records, notwithstanding Section 68152 of the Government Code.

**P08** (c) If an adverse party files a response to a complaint, paper or filing referred to in subdivision (a), together with a filing fee, and the original filing is voided pursuant to subdivision (b), the responsive filing is not required and shall be voided.

**P09** The court shall, by mail, provide notice to the parties or their attorneys that the initial paper and the response have been voided.

**P10** The responding party’s filing fee shall be refunded upon request, provided that the request for a refund is made within 20 days from the date on which the
notice was mailed.

**P11** Upon receipt of the request, the court shall refund the responding party’s filing fee without imposing any administrative charge.

**P12** A refund under this subdivision is available if the adverse party has filed only a responsive pleading, but not if the party has also filed a cross-complaint or other first paper seeking affirmative relief for which there is a filing fee.

**P13** (d) If an adverse party, or a person acting on behalf of the adverse party, tenders a check for a required filing fee that is later returned without payment, the procedures in subdivisions (a) and (b) shall apply.

**P14** (e) If any trial or other hearing is scheduled to be heard prior to the expiration of the 20-day period provided for in subdivision (a), the fee shall be paid prior to the trial or hearing.

**P15** Failure of the party to pay the fee prior to the trial or hearing date shall cause the court to void
the filing and proceed as if it had not been filed.

**P16** (f) If the clerk performs a service or issues any document for which a fee is required and payment is made by check which is later returned without payment, the court may order further proceedings suspended as to the party for whom the check was tendered.

**P17** If the court so orders, the clerk shall, by mail, notify the party who tendered the check that proceedings have been suspended until the receipt of payment of the required fee and the administrative charge specified in subdivision (g), by cash cashier’s check, or other means specified by the court, but not by personal check or traveler’s check.

**P18** If the person who tendered the check is not a party to the action or proposed action, but only is acting on behalf of a party, the clerk shall notify not only the person who tendered the check, but also the party or that party’s attorney if the party is represented.

**P19** The clerk’s certificate as to the
mailing of notice pursuant to this section establishes a rebuttable presumption that the fees were not paid.

**P20** This presumption is a presumption affecting the burden of producing evidence.

**P21** (g) The clerk shall impose an administrative charge for providing notice that a check submitted for a filing fee has been returned without payment and for all related administrative, clerical, and other costs incurred under this section.

**P22** The administrative charge shall, in each instance, be either twenty-five dollars ($25) or a reasonable amount that does not exceed the actual cost incurred by the court, as determined by the court.

**P23** The notices provided by the court under subdivisions (a) and (f) shall state the specific amount of the administrative charge that shall be paid to the court.

**P24** Each administrative charge collected shall be distributed to the court that incurred the charge as described in Section 68085.1 of the Government Code.
-/

/-!
## Choices made where the text is open

- "Within 20 days" is read inclusively: payment on day 20 is timely, day 21 is late. Same for the refund request.
- Voiding (P06, P14-P15) is applied only when the notice was mailed; if no notice was mailed the function returns 0. The text does not say what happens then.
- P14-P15 (hearing before day 20): I treat the hearing rule as an additional ground for voiding. If paid before the hearing, P06's 20-day test still applies on its own.
- Whether the court-set charge is "reasonable" and within actual cost is the court's call; the courtAmountCents is taken as given.
- Header may be missing: the date the void notice was mailed vs. the date the original notice was mailed (P10 says "the notice was mailed"; header field refundRequestDays counts from the void notice). I used that field as given.
- P12 "only a responsive pleading": I treat the header's affirmative-relief flag as covering this.
- Responder refund when the original filing was voided under subdivision (e) (hearing before day 20, unpaid) rather than (b): P08 refers only to voiding "pursuant to subdivision (b)".
- Whether the filing is voided when the clerk never mailed the notice (noticeMailed = false): the 20 days run from mailing.
-/

/-!
## Points a checker marked as unclear or missing

- When noticeMailed = false, the code never voids, even under P15 with a hearing held and the fee unpaid. P14 ties the hearing rule to the 20-day period 'provided for in subdivision (a)', which runs from mailing, so this is a fair reading.
- courtAmountCents is not capped at actual cost; P22 leaves that to the court's determination, so it is an input.
- P16–P20 (discretionary suspension for other returned fee checks), notice contents (P01–P03, P23) and P07 disposal are not modelled.
-/

namespace CaliforniaLaw.CCP.S411_20

/-- Facts about a check for a filing fee that was returned without payment (CCP 411.20). -/
structure Case where
  /-- P01: the clerk accepted the filing and payment was by a check later returned unpaid. -/
  checkReturned : Bool := true
  /-- P01: the clerk mailed the required notice. -/
  noticeMailed : Bool := true
  /-- P01, P06: days from the date of mailing of the notice until the full filing fee and administrative charge were paid by a permitted means (cash, certified check, or other court-specified means; not personal or traveler's check). None = not paid. -/
  daysToFullPayment : Option Nat := none
  /-- P14: a trial or other hearing was scheduled before the 20-day period expires. -/
  hearingBeforeDay20 : Bool := false
  /-- P14-P15: the fee was paid before that trial or hearing. -/
  paidBeforeHearing : Bool := false
  /-- P22: true if the court set the charge at a reasonable amount not exceeding its actual cost instead of $25. -/
  courtSetOwnAmount : Bool := false
  /-- P22: the amount in cents the court determined, used only when courtSetOwnAmount is true. -/
  courtAmountCents : Nat := 0
  /-- P08: an adverse party filed a response together with a filing fee. -/
  responderFiledWithFee : Bool := false
  /-- P12: the responder also filed a cross-complaint or other first paper seeking affirmative relief with a filing fee. -/
  responderAlsoSoughtAffirmativeRelief : Bool := false
  /-- P10: days from the mailing of the void notice until the responder requested a refund. None = no request. -/
  refundRequestDays : Option Nat := none
  /-- P10: the responding party's filing fee in cents. -/
  responderFeeCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the original filing is voided (1 = voided, 0 = not): P06 (not fully paid within 20 days of mailing) and P14-P15 (hearing before day 20 and not paid before it). Does not cover suspension of proceedings under P16. -/
/- P06: "The clerk shall void the filing if the party ... has not paid the full amount of the fee and the administrative charge ... within 20 days of the date on which the notice ... was mailed."
   P15: "Failure of the party to pay the fee prior to the trial or hearing date shall cause the court to void the filing".
   P13: the same procedures apply to an adverse party's returned check (same facts).
   Reading: voided only if a check was returned and notice mailed; then voided if unpaid or paid after day 20, or if a hearing was set before day 20 and payment was not made before it. -/
def filingVoided (c : Case) : Nat :=
  if c.checkReturned && c.noticeMailed then
    let latePay :=
      match c.daysToFullPayment with
      | none => true
      | some d => decide (d > 20)
    let missedHearing := c.hearingBeforeDay20 && !c.paidBeforeHearing
    if latePay || missedHearing then 1 else 0
  else 0

/-- The administrative charge in cents (P22): $25 = 2500, or the court-determined amount if courtSetOwnAmount. Does not cover distribution of the charge. -/
/- P22: "The administrative charge shall, in each instance, be either twenty-five dollars ($25) or a reasonable amount that does not exceed the actual cost incurred by the court, as determined by the court." -/
def adminChargeCents (c : Case) : Nat :=
  if c.courtSetOwnAmount then c.courtAmountCents else 2500

/-- Cents of the responding party's filing fee that must be refunded on request (P08-P12): zero if not eligible. No administrative charge is deducted. Eligible only if the original filing is voided, the responder filed a fee with a response, did not seek affirmative relief with a fee, and requested within 20 days of mailing. -/
/- P10: "The responding party's filing fee shall be refunded upon request, provided that the request for a refund is made within 20 days from the date on which the notice was mailed."
   P11: "without imposing any administrative charge."
   P12: "not if the party has also filed a cross-complaint or other first paper seeking affirmative relief for which there is a filing fee." -/
def responderRefundCents (c : Case) : Nat :=
  let inTime :=
    match c.refundRequestDays with
    | none => false
    | some d => decide (d ≤ 20)
  if filingVoided c == 1 && c.responderFiledWithFee && !c.responderAlsoSoughtAffirmativeRelief && inTime then
    c.responderFeeCents
  else 0

#guard filingVoided ({} : Case) == 1
#guard filingVoided ({ daysToFullPayment := some 20 } : Case) == 0
#guard filingVoided ({ daysToFullPayment := some 21 } : Case) == 1
#guard filingVoided ({ daysToFullPayment := some 0 } : Case) == 0
#guard filingVoided ({ daysToFullPayment := some 10, hearingBeforeDay20 := true, paidBeforeHearing := false } : Case) == 1
#guard filingVoided ({ daysToFullPayment := some 10, hearingBeforeDay20 := true, paidBeforeHearing := true } : Case) == 0
#guard filingVoided ({ checkReturned := false } : Case) == 0
#guard filingVoided ({ noticeMailed := false } : Case) == 0
#guard adminChargeCents ({} : Case) == 2500
#guard adminChargeCents ({ courtSetOwnAmount := true, courtAmountCents := 1800 } : Case) == 1800
#guard responderRefundCents ({ responderFiledWithFee := true, refundRequestDays := some 20, responderFeeCents := 43500 } : Case) == 43500
#guard responderRefundCents ({ responderFiledWithFee := true, refundRequestDays := some 21, responderFeeCents := 43500 } : Case) == 0
#guard responderRefundCents ({ responderFiledWithFee := true, responderAlsoSoughtAffirmativeRelief := true, refundRequestDays := some 5, responderFeeCents := 43500 } : Case) == 0
#guard responderRefundCents ({ daysToFullPayment := some 20, responderFiledWithFee := true, refundRequestDays := some 5, responderFeeCents := 43500 } : Case) == 0
#guard responderRefundCents ({ responderFiledWithFee := true, responderFeeCents := 43500 } : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- paid on day 20 (P01 P06): paid within 20 days of mailing
#guard (filingVoided {daysToFullPayment := some 20} == 0)

-- paid on day 19 (P06): within 20 days
#guard (filingVoided {daysToFullPayment := some 19} == 0)

-- paid on day 21 (P06): not paid within 20 days
#guard (filingVoided {daysToFullPayment := some 21} == 1)

-- never paid (P06): not paid
#guard (filingVoided {daysToFullPayment := none} == 1)

-- check not returned (P01 P06): voiding applies only to returned checks
#guard (filingVoided {checkReturned := false, daysToFullPayment := none} == 0)

-- hearing before day 20, paid before hearing (P14 P15): paid before hearing and within 20 days
#guard (filingVoided {daysToFullPayment := some 10, hearingBeforeDay20 := true, paidBeforeHearing := true} == 0)

-- hearing before day 20, not paid before hearing, paid day 15 (P14 P15): failure to pay before hearing voids
#guard (filingVoided {daysToFullPayment := some 15, hearingBeforeDay20 := true, paidBeforeHearing := false} == 1)

-- hearing before day 20, never paid (P14 P15 P06): voided
#guard (filingVoided {daysToFullPayment := none, hearingBeforeDay20 := true, paidBeforeHearing := false} == 1)

-- default charge (P22): $25
#guard (adminChargeCents {} == 2500)

-- court set 1800 (P22): court-determined amount
#guard (adminChargeCents {courtSetOwnAmount := true, courtAmountCents := 1800} == 1800)

-- court set 4000 (P22): court-determined amount used
#guard (adminChargeCents {courtSetOwnAmount := true, courtAmountCents := 4000} == 4000)

-- court amount ignored when not set (P22): $25 unless court sets own amount
#guard (adminChargeCents {courtSetOwnAmount := false, courtAmountCents := 1800} == 2500)

-- refund requested day 20 (P08 P10 P11): within 20 days, full fee, no charge
#guard (responderRefundCents {daysToFullPayment := none, responderFiledWithFee := true, refundRequestDays := some 20, responderFeeCents := 43500} == 43500)

-- refund requested day 19 (P10): within 20 days
#guard (responderRefundCents {daysToFullPayment := none, responderFiledWithFee := true, refundRequestDays := some 19, responderFeeCents := 43500} == 43500)

-- refund requested day 21 (P10): too late
#guard (responderRefundCents {daysToFullPayment := none, responderFiledWithFee := true, refundRequestDays := some 21, responderFeeCents := 43500} == 0)

-- no refund request (P10): refund only upon request
#guard (responderRefundCents {daysToFullPayment := none, responderFiledWithFee := true, refundRequestDays := none, responderFeeCents := 43500} == 0)

-- responder sought affirmative relief (P12): not available with cross-complaint
#guard (responderRefundCents {daysToFullPayment := none, responderFiledWithFee := true, responderAlsoSoughtAffirmativeRelief := true, refundRequestDays := some 5, responderFeeCents := 43500} == 0)

-- original not voided (P08): original filing must be voided
#guard (responderRefundCents {daysToFullPayment := some 10, responderFiledWithFee := true, refundRequestDays := some 5, responderFeeCents := 43500} == 0)

-- responder filed no fee (P08): no response with fee
#guard (responderRefundCents {daysToFullPayment := none, responderFiledWithFee := false, refundRequestDays := some 5, responderFeeCents := 43500} == 0)

end CaliforniaLaw.CCP.S411_20
