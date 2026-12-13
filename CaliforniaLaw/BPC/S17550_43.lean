/-!
# Business and Professions Code § 17550.43

Status: **passed**

## The law

Stats. 2024, Ch. 853, Sec. 8 (AB 3281, 2023-24 session). In force from 2025-01-01.

**P01** (a) The Travel Consumer Restitution Corporation shall establish and maintain an operations fund for the payment of costs of operations and administration.

**P02** The corporation shall prepare, before its fiscal year end, an estimated annual operational budget projecting the costs of operations and administration for the succeeding fiscal year, excluding the amount paid for claims.

**P03** (b) (1) All participants making their initial payment of assessments shall pay to the Travel Consumer Restitution Corporation an initial, one-time seventy-five dollar ($75) assessment per location from which the participant does business in the state in order to provide additional funding for the operations of the corporation, as
those operations are authorized by the corporation’s board of directors.

**P04** (2) All participants making their initial payment of assessments shall pay to the Travel Consumer Restitution Corporation an initial, one-time two hundred dollar ($200) assessment per location from which the participant does business in this state in order to provide additional funding for the restitution fund.

**P05** (c) All participants who were sellers of travel in any year, and who did not pay a Travel Consumer Restitution Corporation assessment in that year shall, when making a payment of assessment in a subsequent year, pay the Travel Consumer Restitution Corporation all assessments for the operations of the corporation and the restitution fund for the years in which they were in business as were billed and paid by participants in those years.

**P06** (d) The Travel Consumer Restitution Corporation shall establish a restitution fund for the payment of claims.

**P07** All claims shall be paid from the restitution fund.

**P08** (1) The restitution fund shall be in the form of a trust account maintained in the State of California with a federally insured bank that shall be selected by the Board of Directors of the Travel Consumer Restitution Corporation and shall be approved by the office of the Attorney General.

**P09** The Board of Directors of the Travel Consumer Restitution Corporation or its delegate shall serve as trustee.

**P10** (2) The restitution fund shall meet the following criteria:

**P11** (A) The trustee shall deposit all restitution funds received into the trust account.

**P12** (B) The trustee shall maintain a separate
accounting for disbursements and collections on account of claims against each participant.

**P13** Quarterly reports shall be provided to the office of the Attorney General, Consumer Protection Section.

**P14** (C) The trustee shall disburse funds from the trust as directed by the Travel Consumer Restitution Corporation pursuant to Section 17550.47.

**P15** (D) The trustee may only invest the operations fund and trust funds in any of the securities described in subdivision (a) or (b) of Section 16430 of the Government Code.
-/

/-!
## Choices made where the text is open

- P05 "as were billed and paid by participants in those years": it is unclear whether this means what this participant would have been billed or the amounts other participants actually paid. I use the header's single total priorYearsAssessmentsCents as given.
- P05 "all assessments for the operations ... and the restitution fund": I assume the header total already covers both parts and is for the years this participant was in business.
- P03/P04: the back assessment (P05) and the initial one-time assessments are computed independently; I do not decide whether a participant owes both on the same payment.
- P03/P04 "per location from which the participant does business in the state": I use the header's locations count as is.
-/

/-!
## Points a checker marked as unclear or missing

- P05 only bites 'when making a payment of assessment in a subsequent year'. hadUnpaidYearsAsSeller folds that timing into its definition.
- the fund-administration duties (P01, P02, P06-P15: bank selection and AG approval, trustee, deposits, separate accounting, quarterly reports, disbursement, investment limits) are not modelled. They decide nothing about assessment amounts.
-/

namespace CaliforniaLaw.BPC.S17550_43

/-- Facts about a participant's assessments to the Travel Consumer Restitution Corporation (BPC 17550.43). Money in cents. -/
structure Case where
  /-- This is the participant's initial payment of assessments (P03, P04). -/
  isInitialPayment : Bool := false
  /-- Number of locations from which the participant does business in California (P03, P04). -/
  locations : Nat := 0
  /-- The participant was a seller of travel in an earlier year in which it paid no assessment, and is now making a payment in a subsequent year (P05). -/
  hadUnpaidYearsAsSeller : Bool := false
  /-- Total in cents of operations and restitution fund assessments that participants billed and paid in those earlier unpaid years in which this participant was in business (P05). -/
  priorYearsAssessmentsCents : Nat := 0
  deriving DecidableEq, Repr

-- P03: "All participants making their initial payment of assessments shall pay ... an initial,
-- one-time seventy-five dollar ($75) assessment per location from which the participant does
-- business in the state"
/-- Initial one-time operations assessment in cents: $75 per location, only on an initial payment (P03). Does NOT cover back assessments. -/
def initialOperationsAssessmentCents (c : Case) : Nat :=
  if c.isInitialPayment then 7500 * c.locations else 0

-- P04: "... an initial, one-time two hundred dollar ($200) assessment per location ..."
/-- Initial one-time restitution fund assessment in cents: $200 per location, only on an initial payment (P04). Does NOT cover back assessments. -/
def initialRestitutionAssessmentCents (c : Case) : Nat :=
  if c.isInitialPayment then 20000 * c.locations else 0

-- P05: "All participants who were sellers of travel in any year, and who did not pay ... an
-- assessment in that year shall, when making a payment of assessment in a subsequent year, pay ...
-- all assessments for the operations of the corporation and the restitution fund for the years in
-- which they were in business as were billed and paid by participants in those years."
/-- Back assessments in cents owed when paying in a subsequent year after unpaid years as a seller (P05). 0 if none. -/
def backAssessmentCents (c : Case) : Nat :=
  if c.hadUnpaidYearsAsSeller then c.priorYearsAssessmentsCents else 0

#guard initialOperationsAssessmentCents { isInitialPayment := true, locations := 1 } == 7500
#guard initialOperationsAssessmentCents { isInitialPayment := true, locations := 3 } == 22500
#guard initialOperationsAssessmentCents { isInitialPayment := true, locations := 0 } == 0
#guard initialOperationsAssessmentCents { locations := 3 } == 0
#guard initialRestitutionAssessmentCents { isInitialPayment := true, locations := 1 } == 20000
#guard initialRestitutionAssessmentCents { isInitialPayment := true, locations := 3 } == 60000
#guard initialRestitutionAssessmentCents { locations := 3 } == 0
#guard backAssessmentCents { hadUnpaidYearsAsSeller := true, priorYearsAssessmentsCents := 12345 } == 12345
#guard backAssessmentCents { priorYearsAssessmentsCents := 12345 } == 0
#guard backAssessmentCents { hadUnpaidYearsAsSeller := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ops, initial, 1 location (P03): $75 x 1
#guard (initialOperationsAssessmentCents {isInitialPayment := true, locations := 1} == 7500)

-- restitution, initial, 1 location (P04): $200 x 1
#guard (initialRestitutionAssessmentCents {isInitialPayment := true, locations := 1} == 20000)

-- ops, initial, 3 locations (P03): $75 x 3 = $225
#guard (initialOperationsAssessmentCents {isInitialPayment := true, locations := 3} == 22500)

-- restitution, initial, 3 locations (P04): $200 x 3 = $600
#guard (initialRestitutionAssessmentCents {isInitialPayment := true, locations := 3} == 60000)

-- ops, initial, 10 locations (P03): $75 x 10 = $750
#guard (initialOperationsAssessmentCents {isInitialPayment := true, locations := 10} == 75000)

-- restitution, initial, 10 locations (P04): $200 x 10 = $2000
#guard (initialRestitutionAssessmentCents {isInitialPayment := true, locations := 10} == 200000)

-- ops, initial, 0 locations (P03): per location, none
#guard (initialOperationsAssessmentCents {isInitialPayment := true, locations := 0} == 0)

-- ops, not initial (P03): one-time, initial payment only
#guard (initialOperationsAssessmentCents {isInitialPayment := false, locations := 3} == 0)

-- restitution, not initial (P04): one-time, initial payment only
#guard (initialRestitutionAssessmentCents {isInitialPayment := false, locations := 3} == 0)

-- back assessments owed (P05): pay all assessments billed and paid in those years
#guard (backAssessmentCents {hadUnpaidYearsAsSeller := true, priorYearsAssessmentsCents := 50000} == 50000)

-- no unpaid years (P05): P05 applies only after unpaid years
#guard (backAssessmentCents {hadUnpaidYearsAsSeller := false, priorYearsAssessmentsCents := 50000} == 0)

-- unpaid years, zero billed (P05): nothing billed
#guard (backAssessmentCents {hadUnpaidYearsAsSeller := true, priorYearsAssessmentsCents := 0} == 0)

-- initial and back: ops (P03 P05): $75 x 2, back assessments separate
#guard (initialOperationsAssessmentCents {isInitialPayment := true, locations := 2, hadUnpaidYearsAsSeller := true, priorYearsAssessmentsCents := 123456} == 15000)

-- initial and back: restitution (P04 P05): $200 x 2
#guard (initialRestitutionAssessmentCents {isInitialPayment := true, locations := 2, hadUnpaidYearsAsSeller := true, priorYearsAssessmentsCents := 123456} == 40000)

-- initial and back: back (P05): back amount equals prior billed total
#guard (backAssessmentCents {isInitialPayment := true, locations := 2, hadUnpaidYearsAsSeller := true, priorYearsAssessmentsCents := 123456} == 123456)

-- back not affected by locations (P05): back amount is prior billed total
#guard (backAssessmentCents {locations := 5, hadUnpaidYearsAsSeller := true, priorYearsAssessmentsCents := 99} == 99)

end CaliforniaLaw.BPC.S17550_43
