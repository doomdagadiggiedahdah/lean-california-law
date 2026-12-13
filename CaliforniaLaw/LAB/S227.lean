/-!
# Labor Code § 227

Status: **passed**

## The law

Stats. 2013, Ch. 718, Sec. 1 (SB 390, 2013-14 session). In force from 2014-01-01.

**P01** If an employer has made withholdings from an employee’s wages pursuant to state, local, or federal law, or has agreed with any employee to make payments to a health or welfare fund, pension fund, or vacation plan, or other similar plan for the benefit of the employees, or a negotiated industrial promotion fund, or has entered into a collective bargaining agreement providing for these payments, it shall be unlawful for that employer willfully or with intent to defraud to fail to remit the withholdings to the proper agency or to fail to make the payments required by the terms of that agreement.

**P02** A violation of any provision of this section when the amount the employer failed to pay into the fund or funds exceeds five hundred dollars ($500) shall be punishable by imprisonment pursuant to subdivision (h) of Section
1170 of the Penal Code, or in a county jail for a period of not more than one year, by a fine of not more than one thousand dollars ($1,000), or by both that imprisonment and fine.

**P03** All other violations shall be punishable as a misdemeanor.

**P04** In a criminal proceeding under this section, any withholdings that are recovered from an employer shall be forwarded to the appropriate fund or plan and, if restitution is imposed, the court shall direct to which agency, entity, or person it shall be paid.
-/

/-!
## Choices made where the text is open

- P02 "the amount the employer failed to pay into the fund or funds": it speaks of funds, but the offense also covers failing to remit withholdings to an agency. I apply the $500 threshold to any unpaid amount. Should it apply only to fund payments?
- P01: any one of the three triggers (withholdings, agreement, collective bargaining agreement) is enough, and the failure need not match the trigger (e.g. withholdings made but only a plan payment missed). The header has one failure flag, so I cannot tell them apart.
- P01 "willfully or with intent to defraud": read as either one being enough.
- P03 "All other violations ... misdemeanor": applies to any offense at $500 or less, including exactly $500.
- P02 imprisonment, fine, "or both" are alternatives; only the maximum fine is modelled.
- Whether unremitted withholdings (owed to an "agency", not a "fund") over $500 count toward the P02 "amount the employer failed to pay into the fund or funds" threshold.
-/

/-!
## Points a checker marked as unclear or missing

- madeWithholdings and hasPaymentAgreement share one failedToPay flag, so a case where the employer has both kinds of duty but failed only the one it does not have cannot be told apart; the plain reading (failure of an applicable duty) is what the code assumes.
- P04 (forwarding recovered withholdings, restitution direction) is not modelled; it does not affect the punishment outputs.
-/

namespace CaliforniaLaw.LAB.S227

/-- How the offense is punished (P02, P03). -/
inductive Punishment where
  /-- No offense under this section. -/
  | noOffense
  /-- Violation with unpaid amount over $500: imprisonment under PC 1170(h) or county jail up to one year, fine up to $1,000, or both (P02). -/
  | seriousPenalty
  /-- All other violations: misdemeanor (P03). -/
  | misdemeanor
  deriving DecidableEq, Repr

/-- Facts about an employer's failure to remit withholdings or make agreed payments. -/
structure Case where
  /-- Employer made withholdings from wages under state, local or federal law. P01 -/
  madeWithholdings : Bool := false
  /-- Employer agreed with an employee, or in a collective bargaining agreement, to make payments to a health/welfare fund, pension, vacation or similar plan, or negotiated industrial promotion fund. P01 -/
  hasPaymentAgreement : Bool := false
  /-- Employer failed to remit withholdings to the proper agency or failed to make the agreed payments. P01 -/
  failedToPay : Bool := false
  /-- The failure was willful or with intent to defraud. P01 -/
  willfulOrIntentToDefraud : Bool := false
  /-- Amount the employer failed to pay, in cents. P02 -/
  amountUnpaidCents : Nat := 0
  deriving DecidableEq, Repr

/- P01: "If an employer has made withholdings ..., or has agreed with any employee to make payments
to a health or welfare fund ... or has entered into a collective bargaining agreement providing for
these payments, it shall be unlawful for that employer willfully or with intent to defraud to fail to
remit the withholdings ... or to fail to make the payments" -/
def isOffense (c : Case) : Bool :=
  (c.madeWithholdings || c.hasPaymentAgreement) && c.failedToPay && c.willfulOrIntentToDefraud

/-- Punishment category for the employer. Does not cover restitution or where recovered funds go (P04). -/
/- P02: "when the amount the employer failed to pay into the fund or funds exceeds five hundred
dollars ($500)" (strictly more than 50000 cents)
P03: "All other violations shall be punishable as a misdemeanor." -/
def punishment (c : Case) : Punishment :=
  if isOffense c then
    if decide (50000 < c.amountUnpaidCents) then Punishment.seriousPenalty
    else Punishment.misdemeanor
  else Punishment.noOffense

/-- Maximum fine in cents the section states: `some 100000` for the serious category, `none` where the section states no fine (misdemeanor or no offense). -/
/- P02: "by a fine of not more than one thousand dollars ($1,000)" -/
def maxFineCents (c : Case) : Option Nat :=
  match punishment c with
  | Punishment.seriousPenalty => Option.some 100000
  | _ => Option.none

#guard punishment {} == Punishment.noOffense
#guard punishment { madeWithholdings := true, failedToPay := true, willfulOrIntentToDefraud := true, amountUnpaidCents := 50000 } == Punishment.misdemeanor
#guard punishment { madeWithholdings := true, failedToPay := true, willfulOrIntentToDefraud := true, amountUnpaidCents := 50001 } == Punishment.seriousPenalty
#guard punishment { madeWithholdings := true, failedToPay := true, willfulOrIntentToDefraud := true, amountUnpaidCents := 49999 } == Punishment.misdemeanor
#guard punishment { hasPaymentAgreement := true, failedToPay := true, willfulOrIntentToDefraud := true, amountUnpaidCents := 100000 } == Punishment.seriousPenalty
#guard punishment { hasPaymentAgreement := true, failedToPay := true, willfulOrIntentToDefraud := false, amountUnpaidCents := 100000 } == Punishment.noOffense
#guard punishment { failedToPay := true, willfulOrIntentToDefraud := true, amountUnpaidCents := 100000 } == Punishment.noOffense
#guard punishment { madeWithholdings := true, failedToPay := false, willfulOrIntentToDefraud := true, amountUnpaidCents := 100000 } == Punishment.noOffense
#guard maxFineCents { madeWithholdings := true, failedToPay := true, willfulOrIntentToDefraud := true, amountUnpaidCents := 50001 } == some 100000
#guard maxFineCents { madeWithholdings := true, failedToPay := true, willfulOrIntentToDefraud := true, amountUnpaidCents := 50000 } == none
#guard maxFineCents {} == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- agreement, willful, $500.01 unpaid (P01 P02): exceeds $500
#guard (punishment {hasPaymentAgreement := true, failedToPay := true, willfulOrIntentToDefraud := true, amountUnpaidCents := 50001} == Punishment.seriousPenalty)

-- agreement, willful, exactly $500 (P01 P02 P03): $500 does not exceed $500
#guard (punishment {hasPaymentAgreement := true, failedToPay := true, willfulOrIntentToDefraud := true, amountUnpaidCents := 50000} == Punishment.misdemeanor)

-- agreement, willful, $499.99 (P01 P03): under $500
#guard (punishment {hasPaymentAgreement := true, failedToPay := true, willfulOrIntentToDefraud := true, amountUnpaidCents := 49999} == Punishment.misdemeanor)

-- agreement, willful, $10,000 (P01 P02): well over $500
#guard (punishment {hasPaymentAgreement := true, failedToPay := true, willfulOrIntentToDefraud := true, amountUnpaidCents := 1000000} == Punishment.seriousPenalty)

-- not willful (P01): only willful or fraudulent failure is unlawful
#guard (punishment {hasPaymentAgreement := true, failedToPay := true, willfulOrIntentToDefraud := false, amountUnpaidCents := 1000000} == Punishment.noOffense)

-- paid in full (P01): no failure to pay
#guard (punishment {hasPaymentAgreement := true, failedToPay := false, willfulOrIntentToDefraud := true, amountUnpaidCents := 0} == Punishment.noOffense)

-- no withholding and no agreement (P01): duty arises only from withholdings or agreement
#guard (punishment {failedToPay := true, willfulOrIntentToDefraud := true, amountUnpaidCents := 1000000} == Punishment.noOffense)

-- withholdings, willful, small amount (P01 P03): unlawful failure to remit, $100 not over $500
#guard (punishment {madeWithholdings := true, failedToPay := true, willfulOrIntentToDefraud := true, amountUnpaidCents := 10000} == Punishment.misdemeanor)

-- fine cap serious (P02): fine not more than $1,000
#guard (maxFineCents {hasPaymentAgreement := true, failedToPay := true, willfulOrIntentToDefraud := true, amountUnpaidCents := 50001} == some 100000)

-- fine cap at $500 (P03): misdemeanor, section states no fine
#guard (maxFineCents {hasPaymentAgreement := true, failedToPay := true, willfulOrIntentToDefraud := true, amountUnpaidCents := 50000} == (none : Option Nat))

-- fine cap no offense (P01): not willful, no offense
#guard (maxFineCents {hasPaymentAgreement := true, failedToPay := true, amountUnpaidCents := 1000000} == (none : Option Nat))

-- both withholdings and agreement, willful, $600 (P01 P02): agreement payments over $500
#guard (punishment {madeWithholdings := true, hasPaymentAgreement := true, failedToPay := true, willfulOrIntentToDefraud := true, amountUnpaidCents := 60000} == Punishment.seriousPenalty)

end CaliforniaLaw.LAB.S227
