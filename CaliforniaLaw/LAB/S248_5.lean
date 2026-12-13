/-!
# Labor Code § 248.5

Status: **passed**

## The law

Stats. 2020, Ch. 45, Sec. 5 (AB 1867, 2019-20 session). In force from 2020-09-09.

**P01** (a) The Labor Commissioner shall enforce this article, including investigating an alleged violation, and ordering appropriate temporary relief to mitigate the violation or to maintain the status quo pending the completion of a full investigation or hearing through the procedures set forth in Sections 98, 98.3, 98.7, 98.74, or 1197.1, including by issuance of a citation against an employer who violates this article, and by filing a civil action.

**P02** If a citation is issued, the procedures for issuing, contesting, and enforcing judgments for citations and civil penalties issued by the Labor Commissioner shall be the same as those set out in Section 98.74 or 1197.1, as appropriate.

**P03** (b) (1) If the Labor Commissioner, in any administrative proceeding
under subdivision (a), determines that a violation of this article has occurred, they may order any appropriate relief, including reinstatement, backpay, the payment of sick days unlawfully withheld, and the payment of an additional sum in the form of an administrative penalty to an employee or other person whose rights under this article were violated.

**P04** (2) If paid sick days were unlawfully withheld, the dollar amount of paid sick days withheld from the employee multiplied by three, or two hundred fifty dollars ($250), whichever amount is greater, but not to exceed an aggregate penalty of four thousand dollars ($4,000), shall be included in the administrative penalty.

**P05** (3) If a violation of this article results in other harm to the employee or person, such as discharge from employment, or otherwise results in a violation of the rights of the employee or person, the administrative
penalty shall include a sum of fifty dollars ($50) for each day or portion thereof that the violation occurred or continued, not to exceed an aggregate penalty of four thousand dollars ($4,000).

**P06** (c) Where prompt compliance by an employer is not forthcoming, the Labor Commissioner may take any appropriate enforcement action to secure compliance, including the filing of a civil action.

**P07** In compensation to the state for the costs of investigating and remedying the violation, the commissioner may order the violating employer to pay to the state a sum of not more than fifty dollars ($50) for each day or portion of a day a violation occurs or continues for each employee or other person whose rights under this article were violated.

**P08** (d) An employee or other person may report to the Labor Commissioner a suspected violation of this article.

**P09** The commissioner shall encourage reporting
pursuant to this subdivision by keeping confidential, to the maximum extent permitted by applicable law, the name and other identifying information of the employee or person reporting the violation.

**P10** However, the commissioner may disclose that person’s name and identifying information as necessary to enforce this article or for other appropriate purposes, upon the authorization of that person.

**P11** (e) The Labor Commissioner or the Attorney General may bring a civil action in a court of competent jurisdiction against the employer or other person violating this article and, upon prevailing, shall be entitled to collect legal or equitable relief on behalf of the aggrieved as may be appropriate to remedy the violation, including reinstatement, backpay, the payment of sick days unlawfully withheld, the payment of an additional sum, not to exceed an aggregate penalty of four thousand dollars ($4,000), as liquidated damages in the amount of fifty dollars
($50) to each employee or person whose rights under this article were violated for each day or portion thereof that the violation occurred or continued, plus, if the employer has unlawfully withheld paid sick days to an employee, the dollar amount of paid sick days withheld from the employee multiplied by three; or two hundred fifty dollars ($250), whichever amount is greater; and reinstatement in employment or injunctive relief; and further shall be awarded reasonable attorney’s fees and costs, provided, however, that any person or entity enforcing this article on behalf of the public as provided for under applicable state law shall, upon prevailing, be entitled only to equitable, injunctive, or restitutionary relief, and reasonable attorney’s fees and costs.

**P12** (f) In an administrative or civil action brought under this article, the Labor Commissioner or court, as the case may be, shall award interest on all amounts due and unpaid at the rate of
interest specified in subdivision (b) of Section 3289 of the Civil Code.

**P13** (g) The remedies, penalties, and procedures provided under this article are cumulative.

**P14** (h) An employer shall not be assessed any penalty or liquidated damages under this article due to an isolated and unintentional payroll error or written notice error that is a clerical or an inadvertent mistake regarding the accrual or available use of paid sick leave.

**P15** In reviewing for compliance with this section, the factfinder may consider as a relevant factor whether the employer, prior to an alleged violation, has adopted and is in compliance with a set of policies, procedures, and practices that fully comply with this section.
-/

/-!
## Choices made where the text is open

- P04/P05: each of the two penalty parts is capped at $4,000 separately, as the header says. The text says "aggregate penalty" in each place; could the cap be shared across both parts?
- P04: the cap is applied to the greater of three times the withheld amount or $250.
- P07: the state cost sum is not capped other than by $50 per day per person; it is also set to zero when no violation occurred.
- P14: "isolated and unintentional ... error" is taken as the header flag; the section has no test for it.
- P11: the civil action amounts (liquidated damages) are not modelled and may differ from the administrative penalty.
- Withholding and other harm together where the sum exceeds $4,000 (e.g. $4,000 + $4,000): P04 and P05 each say "not to exceed an aggregate penalty of $4,000", which may cap each part or the whole administrative penalty.
- Whether the P07 state cost payment is a "penalty" barred by P14 for an isolated clerical error.
-/

/-!
## Points a checker marked as unclear or missing

- P04 and P05 each say 'not to exceed an aggregate penalty of four thousand dollars'. The code caps each component separately (up to $8,000 combined). A single combined $4,000 cap is also a possible reading.
- P15 (prior compliant policies) is only a factor for the factfinder and is rightly not modeled as decisive.
- audit 1 case 0: Reading 1: P14 bars only 'penalty or liquidated damages', and P07 expressly calls its sum compensation to the state for costs, not a penalty. On that reading the cap stays at $50 x 3 days x 2 persons = $300 (30000 cents), so the claim is true. Reading 2: the P07 sum is a flat $50 per day per person, with no link to actual costs, so in substance it is a civil penalty that 'any penalty' in P14 reaches. On that reading the amount is zero and the claim is false. Both readings can be defended from the text.
- Civil-action remedies (P11), the public-enforcer limit to equitable relief, interest (P12), and the fact that P14 does not bar backpay or the withheld sick pay itself are not modeled.
-/

namespace CaliforniaLaw.LAB.S248_5

/-- Facts about one violation of the paid sick days article, for one employee or person. -/
structure Case where
  /-- P03-P04: a violation of the article was determined to have occurred. -/
  violationOccurred : Bool := false
  /-- P14: the violation is only an isolated and unintentional clerical or inadvertent payroll or written-notice error about accrual or use of paid sick leave. -/
  isolatedUnintentionalClericalError : Bool := false
  /-- P04: paid sick days were unlawfully withheld from the employee. -/
  sickDaysWithheld : Bool := false
  /-- P04: dollar value of paid sick days withheld, in cents. -/
  withheldAmountCents : Nat := 0
  /-- P05: the violation resulted in other harm to the employee (e.g. discharge) or otherwise violated their rights. -/
  otherHarm : Bool := false
  /-- P05, P07: days (counting any portion of a day as a day) the violation occurred or continued. -/
  violationDays : Nat := 0
  /-- P07: number of employees or other persons whose rights were violated. -/
  affectedPersons : Nat := 1
  deriving DecidableEq, Repr

/-- P03-P05, P14: the administrative penalty in cents the Labor Commissioner includes for one person: if sick days withheld, the greater of 3 times the withheld amount or $250; plus, if other harm, $50 per day; each part capped at $4,000 (read separately per P04 and P05). Zero if P14 applies. Does not cover back pay, the withheld amount itself, reinstatement or interest. -/
/- P04: "the dollar amount of paid sick days withheld from the employee multiplied by three, or two hundred fifty dollars ($250), whichever amount is greater, but not to exceed an aggregate penalty of four thousand dollars ($4,000)".
   P05: "a sum of fifty dollars ($50) for each day or portion thereof ..., not to exceed an aggregate penalty of four thousand dollars ($4,000)".
   P14: "shall not be assessed any penalty ... due to an isolated and unintentional payroll error or written notice error". -/
def adminPenaltyCents (c : Case) : Nat :=
  let withheldPart : Nat :=
    if c.sickDaysWithheld then min 400000 (max (3 * c.withheldAmountCents) 25000) else 0
  let harmPart : Nat :=
    if c.otherHarm then min 400000 (5000 * c.violationDays) else 0
  if c.violationOccurred && !c.isolatedUnintentionalClericalError then withheldPart + harmPart else 0

/-- P07: the most, in cents, the commissioner may order the employer to pay the state for investigation costs: $50 per day or portion for each affected person. Zero if P14 applies. -/
/- P07: "a sum of not more than fifty dollars ($50) for each day or portion of a day a violation occurs or continues for each employee or other person whose rights under this article were violated." -/
def maxStateCostCents (c : Case) : Nat :=
  if c.violationOccurred && !c.isolatedUnintentionalClericalError then
    5000 * c.violationDays * c.affectedPersons
  else 0

#guard adminPenaltyCents {} = 0
#guard adminPenaltyCents { violationOccurred := true, sickDaysWithheld := true, withheldAmountCents := 1000 } = 25000
#guard adminPenaltyCents { violationOccurred := true, sickDaysWithheld := true, withheldAmountCents := 8333 } = 25000
#guard adminPenaltyCents { violationOccurred := true, sickDaysWithheld := true, withheldAmountCents := 8334 } = 25002
#guard adminPenaltyCents { violationOccurred := true, sickDaysWithheld := true, withheldAmountCents := 133333 } = 399999
#guard adminPenaltyCents { violationOccurred := true, sickDaysWithheld := true, withheldAmountCents := 133334 } = 400000
#guard adminPenaltyCents { violationOccurred := true, otherHarm := true, violationDays := 79 } = 395000
#guard adminPenaltyCents { violationOccurred := true, otherHarm := true, violationDays := 80 } = 400000
#guard adminPenaltyCents { violationOccurred := true, otherHarm := true, violationDays := 81 } = 400000
#guard adminPenaltyCents { violationOccurred := true, sickDaysWithheld := true, withheldAmountCents := 1000, otherHarm := true, violationDays := 2 } = 35000
#guard adminPenaltyCents { violationOccurred := true, sickDaysWithheld := true, withheldAmountCents := 1000, isolatedUnintentionalClericalError := true } = 0
#guard maxStateCostCents { violationOccurred := true, violationDays := 3, affectedPersons := 2 } = 30000
#guard maxStateCostCents { violationOccurred := true, violationDays := 0 } = 0
#guard maxStateCostCents { violationOccurred := true, violationDays := 3, isolatedUnintentionalClericalError := true } = 0
#guard maxStateCostCents { violationDays := 3 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- small withholding gets $250 floor (P04): 3 x $50 = $150 < $250
#guard (adminPenaltyCents {violationOccurred := true, sickDaysWithheld := true, withheldAmountCents := 5000} == 25000)

-- withholding just under floor (P04): 3 x 83.33 = 249.99 < 250
#guard (adminPenaltyCents {violationOccurred := true, sickDaysWithheld := true, withheldAmountCents := 8333} == 25000)

-- withholding just over floor (P04): 3 x 83.34 = 250.02
#guard (adminPenaltyCents {violationOccurred := true, sickDaysWithheld := true, withheldAmountCents := 8334} == 25002)

-- withholding $1000 (P04): 3 x $1000
#guard (adminPenaltyCents {violationOccurred := true, sickDaysWithheld := true, withheldAmountCents := 100000} == 300000)

-- withholding just under cap (P04): 3 x 1333.33 = 3999.99
#guard (adminPenaltyCents {violationOccurred := true, sickDaysWithheld := true, withheldAmountCents := 133333} == 399999)

-- withholding over cap (P04): 4000.02 capped at $4000
#guard (adminPenaltyCents {violationOccurred := true, sickDaysWithheld := true, withheldAmountCents := 133334} == 400000)

-- withholding of zero dollars (P04): greater of 0 or $250
#guard (adminPenaltyCents {violationOccurred := true, sickDaysWithheld := true, withheldAmountCents := 0} == 25000)

-- other harm 10 days (P05): $50 x 10
#guard (adminPenaltyCents {violationOccurred := true, otherHarm := true, violationDays := 10} == 50000)

-- other harm 79 days (P05): $50 x 79 = $3950
#guard (adminPenaltyCents {violationOccurred := true, otherHarm := true, violationDays := 79} == 395000)

-- other harm 80 days (P05): $4000 exactly at cap
#guard (adminPenaltyCents {violationOccurred := true, otherHarm := true, violationDays := 80} == 400000)

-- other harm 81 days (P05): capped at $4000
#guard (adminPenaltyCents {violationOccurred := true, otherHarm := true, violationDays := 81} == 400000)

-- withholding and harm together, small (P04 P05): $300 + $150
#guard (adminPenaltyCents {violationOccurred := true, sickDaysWithheld := true, withheldAmountCents := 10000, otherHarm := true, violationDays := 3} == 45000)

-- clerical error (P14): no penalty for isolated clerical error
#guard (adminPenaltyCents {violationOccurred := true, isolatedUnintentionalClericalError := true, sickDaysWithheld := true, withheldAmountCents := 100000, otherHarm := true, violationDays := 10} == 0)

-- no violation (P03): no violation found, no penalty
#guard (adminPenaltyCents {violationOccurred := false} == 0)

-- state costs 3 days 2 persons (P07): $50 x 3 x 2
#guard (maxStateCostCents {violationOccurred := true, violationDays := 3, affectedPersons := 2} == 30000)

-- state costs 100 days 1 person, no cap (P07): $50 x 100; no aggregate cap in P07
#guard (maxStateCostCents {violationOccurred := true, violationDays := 100, affectedPersons := 1} == 500000)

-- state costs 1 day 1 person (P07): $50
#guard (maxStateCostCents {violationOccurred := true, violationDays := 1, affectedPersons := 1} == 5000)

end CaliforniaLaw.LAB.S248_5
