/-!
# Vehicle Code § 22445.4

Status: **passed**

## The law

Stats. 2025, Ch. 684, Sec. 3 (AB 289, 2025-26 session). In force from 2026-01-01.

**P01** (a) The department shall offer the ability for indigent speed safety system violation recipients to pay applicable fines and penalties over a period of time under a payment plan with monthly installments of no more than twenty-five dollars ($25) and shall limit the processing fee to participate in a payment plan to five dollars ($5) or less.

**P02** (b) Notwithstanding subdivision (a), the department shall reduce the applicable fines and penalties by 80 percent for indigent persons, and by 50 percent for individuals up to 250 percent above the federal poverty level.

**P03** (c) The person may demonstrate that they are
indigent or make up to 250 percent above the poverty level or less by providing either of the following information, as applicable:

**P04** (1) Proof of income from a pay stub or another form of proof of earnings, such as a bank statement, that shows that the person meets the income criteria set forth in subdivision (b) of Section 68632 of the Government Code, subject to review and approval by the department or its designee.

**P05** The department or its designee shall not unreasonably withhold its approval.

**P06** (2) Proof of receipt of benefits under the programs described in subdivision (a) of Section 68632 of the Government Code, including, but not limited to, an electronic benefits transfer card or another card, subject to review and approval by the department.

**P07** The department or its designee
shall not unreasonably withhold its approval.
-/

/-!
## Choices made where the text is open

- "up to 250 percent above the federal poverty level" (P02) versus "up to 250 percent of the poverty level" (P03 wording "make up to 250 percent above the poverty level"): read as the same band, supplied by the header flag. Please confirm.
- Payment plan (P01) is read as available only to indigent recipients, as the header says. Does the 250-percent band group also get a plan? Not modelled.
- An indigent person who is also in the band gets the 80 percent reduction, not 50. "Notwithstanding subdivision (a)" is read as only giving (b) priority, not as removing the payment plan after a reduction.
- Whether approval was "unreasonably withheld" is a fact for the department or a court; the header folds it into one flag, which I treat as approval.
- Amount due is rounded down (fine x 20/100 or x 50/100), per the header; so the reduction itself rounds up in the state's favour.
- Either kind of proof (income or benefits) demonstrates either status (indigent or in the band), as the header describes.
- An indigent recipient who has given no approved proof: P01 offers the plan to indigent recipients without stating that P03 proof is required for the plan, so whether the installment and fee caps apply is not forced by the words.
- A person neither indigent nor in the band but with an approved proof flag set: contradictory facts.
- A non-recipient's amount due: there are no applicable fines to reduce.
-/

/-!
## Points a checker marked as unclear or missing

- the code gives the reductions and the payment plan only when status has been demonstrated by approved proof (or approval was unreasonably withheld). P03 says the person 'may demonstrate' by either kind of proof. That could mean proof is optional evidence rather than a precondition, but treating it as the means of establishing status is a fair reading.
- P02 '50 percent for individuals up to 250 percent above the federal poverty level' could literally mean up to 350% of FPL. The code takes the band as an input flag, so it is not committed either way.
-/

namespace CaliforniaLaw.VEH.S22445_4

/-- One person who received a speed safety system violation and asks the department about fines and a payment plan (VEH 22445.4). -/
structure Case where
  /-- The person is a recipient of a speed safety system violation (P01). -/
  isViolationRecipient : Bool := true
  /-- The person's applicable fines and penalties before any reduction, in cents (P01, P02). -/
  fineAndPenaltyCents : Nat := 0
  /-- The person is in fact indigent (P01, P02). -/
  isIndigent : Bool := false
  /-- The person's income is at most 250 percent above the federal poverty level, the band in P02 (P02, P03). Not set for an indigent person unless also true. -/
  incomeWithin250PercentAbovePoverty : Bool := false
  /-- The person gave proof of income (pay stub, bank statement or similar) meeting the income criteria of Gov. Code 68632(b), and the department or its designee approved it or unreasonably withheld approval (P04, P05). -/
  incomeProofApprovedOrUnreasonablyWithheld : Bool := false
  /-- The person gave proof of receipt of benefits under Gov. Code 68632(a) programs (such as an EBT card), and the department approved it or unreasonably withheld approval (P06, P07). -/
  benefitsProofApprovedOrUnreasonablyWithheld : Bool := false
deriving DecidableEq, Repr

/-- Helper: status is demonstrated.
"The person may demonstrate ... by providing either of the following information": proof of income
(1) or proof of benefits (2); approval may not be unreasonably withheld, which the fields already fold in. -/
def demonstrated (c : Case) : Bool :=
  c.incomeProofApprovedOrUnreasonablyWithheld || c.benefitsProofApprovedOrUnreasonablyWithheld

/-- Helper: a payment plan right exists (P01): a violation recipient who is indigent and has demonstrated it. -/
def planRight (c : Case) : Bool :=
  c.isViolationRecipient && c.isIndigent && demonstrated c

/-- Amount the person must pay after the reduction, in cents: 80 percent off for a person who is indigent, 50 percent off for a person within the 250-percent band who is not indigent, in each case only if the status is demonstrated by approved proof of either kind (P02, P03). The amount due is rounded down to whole cents. Does NOT cover payment-plan terms. -/
-- "(b) Notwithstanding subdivision (a), the department shall reduce the applicable fines and
-- penalties by 80 percent for indigent persons, and by 50 percent for individuals up to 250 percent
-- above the federal poverty level."
-- An indigent person who is also in the band gets the 80 percent (the larger, specific rule).
def amountDueCents (c : Case) : Nat :=
  if !c.isViolationRecipient || !demonstrated c then c.fineAndPenaltyCents
  else if c.isIndigent then c.fineAndPenaltyCents * 20 / 100
  else if c.incomeWithin250PercentAbovePoverty then c.fineAndPenaltyCents * 50 / 100
  else c.fineAndPenaltyCents

/-- Largest monthly installment, in cents, the department may require under a payment plan: some 2500 when the person is a violation recipient who is indigent and has demonstrated it by approved proof; none when no plan right applies under P01. Does NOT cover the plan's length or the amount owed. -/
-- "monthly installments of no more than twenty-five dollars ($25)"
def maxMonthlyInstallmentCents (c : Case) : Option Nat :=
  if planRight c then some 2500 else none

/-- Largest processing fee, in cents, the department may charge to join the payment plan: some 500 when the person is an indigent violation recipient who has demonstrated it by approved proof; none when no plan right applies under P01. -/
-- "limit the processing fee to participate in a payment plan to five dollars ($5) or less"
def maxPlanFeeCents (c : Case) : Option Nat :=
  if planRight c then some 500 else none

#guard amountDueCents { fineAndPenaltyCents := 10000, isIndigent := true, incomeProofApprovedOrUnreasonablyWithheld := true } == 2000
#guard amountDueCents { fineAndPenaltyCents := 10000, isIndigent := true, benefitsProofApprovedOrUnreasonablyWithheld := true } == 2000
#guard amountDueCents { fineAndPenaltyCents := 10000, isIndigent := true } == 10000
#guard amountDueCents { fineAndPenaltyCents := 10000, incomeWithin250PercentAbovePoverty := true, incomeProofApprovedOrUnreasonablyWithheld := true } == 5000
#guard amountDueCents { fineAndPenaltyCents := 10000, incomeWithin250PercentAbovePoverty := true } == 10000
#guard amountDueCents { fineAndPenaltyCents := 10000, incomeProofApprovedOrUnreasonablyWithheld := true } == 10000
#guard amountDueCents { fineAndPenaltyCents := 10000, isIndigent := true, incomeWithin250PercentAbovePoverty := true, incomeProofApprovedOrUnreasonablyWithheld := true } == 2000
#guard amountDueCents { fineAndPenaltyCents := 1001, isIndigent := true, incomeProofApprovedOrUnreasonablyWithheld := true } == 200
#guard amountDueCents { fineAndPenaltyCents := 1001, incomeWithin250PercentAbovePoverty := true, incomeProofApprovedOrUnreasonablyWithheld := true } == 500
#guard amountDueCents { isViolationRecipient := false, fineAndPenaltyCents := 10000, isIndigent := true, incomeProofApprovedOrUnreasonablyWithheld := true } == 10000
#guard maxMonthlyInstallmentCents { isIndigent := true, incomeProofApprovedOrUnreasonablyWithheld := true } == some 2500
#guard maxMonthlyInstallmentCents { isIndigent := true } == none
#guard maxMonthlyInstallmentCents { incomeWithin250PercentAbovePoverty := true, incomeProofApprovedOrUnreasonablyWithheld := true } == none
#guard maxPlanFeeCents { isIndigent := true, benefitsProofApprovedOrUnreasonablyWithheld := true } == some 500
#guard maxPlanFeeCents { isViolationRecipient := false, isIndigent := true, benefitsProofApprovedOrUnreasonablyWithheld := true } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- indigent with income proof (P02 P03 P04): 80 percent off
#guard (amountDueCents {fineAndPenaltyCents := 10000, isIndigent := true, incomeProofApprovedOrUnreasonablyWithheld := true} == 2000)

-- indigent with benefits proof (P02 P03 P06): 80 percent off
#guard (amountDueCents {fineAndPenaltyCents := 10000, isIndigent := true, benefitsProofApprovedOrUnreasonablyWithheld := true} == 2000)

-- indigent and in band (P02): indigent gets 80 percent
#guard (amountDueCents {fineAndPenaltyCents := 10000, isIndigent := true, incomeWithin250PercentAbovePoverty := true, incomeProofApprovedOrUnreasonablyWithheld := true} == 2000)

-- band with proof (P02 P03 P04): 50 percent off
#guard (amountDueCents {fineAndPenaltyCents := 10000, incomeWithin250PercentAbovePoverty := true, incomeProofApprovedOrUnreasonablyWithheld := true} == 5000)

-- band with benefits proof (P02 P03 P06): 50 percent off
#guard (amountDueCents {fineAndPenaltyCents := 10000, incomeWithin250PercentAbovePoverty := true, benefitsProofApprovedOrUnreasonablyWithheld := true} == 5000)

-- indigent no proof (P02 P03): status not demonstrated
#guard (amountDueCents {fineAndPenaltyCents := 10000, isIndigent := true} == 10000)

-- band no proof (P02 P03): status not demonstrated
#guard (amountDueCents {fineAndPenaltyCents := 10000, incomeWithin250PercentAbovePoverty := true} == 10000)

-- neither (P02): no reduction
#guard (amountDueCents {fineAndPenaltyCents := 10000} == 10000)

-- indigent rounding (P02): 2000.2 rounded down
#guard (amountDueCents {fineAndPenaltyCents := 10001, isIndigent := true, incomeProofApprovedOrUnreasonablyWithheld := true} == 2000)

-- band rounding (P02): 5000.5 rounded down
#guard (amountDueCents {fineAndPenaltyCents := 10001, incomeWithin250PercentAbovePoverty := true, incomeProofApprovedOrUnreasonablyWithheld := true} == 5000)

-- indigent installment cap (P01): no more than $25 monthly
#guard (maxMonthlyInstallmentCents {fineAndPenaltyCents := 10000, isIndigent := true, incomeProofApprovedOrUnreasonablyWithheld := true} == some 2500)

-- indigent fee cap (P01): fee $5 or less
#guard (maxPlanFeeCents {fineAndPenaltyCents := 10000, isIndigent := true, benefitsProofApprovedOrUnreasonablyWithheld := true} == some 500)

-- band not indigent installment (P01): plan only for indigent
#guard (maxMonthlyInstallmentCents {fineAndPenaltyCents := 10000, incomeWithin250PercentAbovePoverty := true, incomeProofApprovedOrUnreasonablyWithheld := true} == (none : Option Nat))

-- band not indigent fee (P01): plan only for indigent
#guard (maxPlanFeeCents {fineAndPenaltyCents := 10000, incomeWithin250PercentAbovePoverty := true, incomeProofApprovedOrUnreasonablyWithheld := true} == (none : Option Nat))

-- not recipient installment (P01): plan for violation recipients
#guard (maxMonthlyInstallmentCents {isViolationRecipient := false, isIndigent := true, incomeProofApprovedOrUnreasonablyWithheld := true} == (none : Option Nat))

-- not recipient fee (P01): plan for violation recipients
#guard (maxPlanFeeCents {isViolationRecipient := false, isIndigent := true, incomeProofApprovedOrUnreasonablyWithheld := true} == (none : Option Nat))

-- not indigent no band installment (P01): not indigent
#guard (maxMonthlyInstallmentCents {fineAndPenaltyCents := 10000} == (none : Option Nat))

end CaliforniaLaw.VEH.S22445_4
