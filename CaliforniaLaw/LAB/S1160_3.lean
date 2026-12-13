/-!
# Labor Code § 1160.3

Status: **passed**

## The law

Stats. 2023, Ch. 7, Sec. 14 (AB 113, 2023-24 session). In force from 2023-05-15.

**P01** The testimony taken by such member, agent, or agency, or the board in such hearing shall be reduced to writing and filed with the board.

**P02** Thereafter, in its discretion, the board, upon notice, may take further testimony or hear argument.

**P03** If, upon the preponderance of the testimony taken, the board shall be of the opinion that any person named in the complaint has engaged in or is engaging in any such unfair labor practice, the board shall state its findings of fact and shall issue and cause to be served on such person an order requiring such person to cease and desist from such unfair labor practice, to take affirmative action, including reinstatement of employees with or without backpay, and making employees whole, when the board deems such relief appropriate, for the loss of pay resulting from the
employer’s refusal to bargain, and to provide such other relief as will effectuate the policies of this part.

**P04** Where an order directs reinstatement of an employee, backpay may be required of the employer or labor organization, as the case may be, responsible for the discrimination suffered by the employee.

**P05** Such order may further require such person to make reports from time to time showing the extent to which it has complied with the order.

**P06** If, upon the preponderance of the testimony taken, the board shall be of the opinion that the person named in the complaint has not engaged in or is not engaging in any unfair labor practice, the board shall state its findings of fact and shall issue an order dismissing the complaint.

**P07** No order of the board shall require the reinstatement of any individual as an employee who has been suspended or discharged, or the payment to the employee of any backpay, if such individual was suspended or discharged for cause.

**P08** In case the evidence is presented before a member of the board, or before an administrative law officer thereof, such member, or such administrative law officer, as the case may be, shall issue and cause to be served on the parties to the proceedings a proposed report, together with a recommended order, which shall be filed with the board, and, if no exceptions are filed within 20 days after service thereof upon such parties, or within such further period as the board may authorize, such recommended order shall become the order of the board and become effective as therein prescribed.

**P09** If exceptions have been filed and the board issues an order finding that the person named in
the complaint has engaged in or is engaging in any unfair labor practice and directing payment of a monetary remedy, the board shall order further proceedings to determine the specific amount of the monetary remedy or, if the monetary remedy is continuing to accrue, the amount accrued as of the date of the board’s order.

**P10** In these cases, the board’s order does not become final for purposes of Section 1160.8 until the board has issued its determination of the specific amount of the monetary remedy.

**P11** Until the record in a case shall have been filed in a court, as provided in this chapter, the board may, at any time upon reasonable notice and in such manner as it shall deem proper, modify or set aside, in whole or in part, any finding or order made or issued by it.
-/

/-!
## Choices made where the text is open

- Is an exception filed on exactly day 20 (the last day) in time? I counted it as in time.
- reinstatementOrBackpayPermitted says only whether the board may order relief. The board also "deems such relief appropriate", which is a discretionary call I did not model.
- P04 allows backpay against an employer or a labor organization responsible for the discrimination. The header has no fact for who is responsible, so I did not model it.
- P07 refers to "for cause" without a definition; I take the input fact dischargedForCause as given.
-/

/-!
## Points a checker marked as unclear or missing

- P09 applies only when the board finds an unfair labor practice and directs a monetary remedy after exceptions were filed. The single flag monetaryRemedyWithExceptions combines these facts, so the parts cannot be varied separately.
- P04, which says who may be required to pay backpay (the employer or the labor organization), is not modelled.
-/

namespace CaliforniaLaw.LAB.S1160_3

/-- Facts about a board proceeding on an unfair labor practice complaint (P01-P11). -/
structure Case where
  /-- True if the board, on the preponderance of the testimony, is of the opinion that the person named engaged in the unfair labor practice (P03, P06). -/
  boardFindsViolation : Bool := false
  /-- True if the individual to be reinstated or paid backpay was suspended or discharged for cause (P07). -/
  dischargedForCause : Bool := false
  /-- True if the evidence was presented before a board member or administrative law officer who issued a proposed report and recommended order (P08). -/
  proposedReportIssued : Bool := false
  /-- Day, counted in days after service of the proposed report on the parties, on which exceptions were filed; none if never filed (P08). -/
  exceptionsFiledDay : Option Nat := none
  /-- Length in days of the exceptions period: 20, or longer if the board authorized a further period (P08). -/
  exceptionPeriodDays : Nat := 20
  /-- True if the record in the case has been filed in a court as provided in this chapter (P11). -/
  recordFiledInCourt : Bool := false
  /-- True if the order directs a monetary remedy and exceptions were filed (P09). -/
  monetaryRemedyWithExceptions : Bool := false
  /-- True if the board has issued its determination of the specific amount of the monetary remedy (P10). -/
  amountDetermined : Bool := false
  deriving DecidableEq, Repr

/-- Whether the recommended order becomes the board's order: a proposed report issued and no exceptions filed within the exceptions period (P08). -/
-- P08: "if no exceptions are filed within 20 days after service thereof upon such parties, or
-- within such further period as the board may authorize, such recommended order shall become
-- the order of the board". Exceptions on the last day are still "within" the period.
def recommendedOrderBecomesBoardOrder (c : Case) : Bool :=
  c.proposedReportIssued &&
  (match c.exceptionsFiledDay with
   | none => true
   | some d => decide (c.exceptionPeriodDays < d))

/-- Whether the board may order reinstatement or backpay: it must find a violation (P03) and the individual must not have been suspended or discharged for cause (P07). Does NOT cover amount. -/
-- P03: "If, upon the preponderance of the testimony taken, the board shall be of the opinion
-- that any person ... has engaged in ... any such unfair labor practice, ... [the order may
-- require] reinstatement of employees with or without backpay"
-- P07: "No order of the board shall require the reinstatement of any individual ... or the
-- payment to the employee of any backpay, if such individual was suspended or discharged for cause."
def reinstatementOrBackpayPermitted (c : Case) : Bool :=
  c.boardFindsViolation && !c.dischargedForCause

/-- Whether the board may still modify or set aside its finding or order: true until the record is filed in a court (P11). -/
-- P11: "Until the record in a case shall have been filed in a court ..., the board may, at any
-- time upon reasonable notice ..., modify or set aside, in whole or in part, any finding or order"
def boardMayModify (c : Case) : Bool := !c.recordFiledInCourt

/-- Whether the board's order is final for purposes of Section 1160.8 as far as this section goes: false while a monetary remedy with exceptions awaits its amount determination (P09-P10). Does NOT cover other finality rules. -/
-- P10: "the board's order does not become final for purposes of Section 1160.8 until the board
-- has issued its determination of the specific amount of the monetary remedy."
def orderFinalForJudicialReview (c : Case) : Bool :=
  !(c.monetaryRemedyWithExceptions && !c.amountDetermined)

#guard recommendedOrderBecomesBoardOrder { proposedReportIssued := true } = true
#guard recommendedOrderBecomesBoardOrder {} = false
#guard recommendedOrderBecomesBoardOrder { proposedReportIssued := true, exceptionsFiledDay := some 20 } = false
#guard recommendedOrderBecomesBoardOrder { proposedReportIssued := true, exceptionsFiledDay := some 21 } = true
#guard recommendedOrderBecomesBoardOrder { proposedReportIssued := true, exceptionsFiledDay := some 25, exceptionPeriodDays := 30 } = false
#guard recommendedOrderBecomesBoardOrder { proposedReportIssued := true, exceptionsFiledDay := some 31, exceptionPeriodDays := 30 } = true
#guard reinstatementOrBackpayPermitted { boardFindsViolation := true } = true
#guard reinstatementOrBackpayPermitted { boardFindsViolation := true, dischargedForCause := true } = false
#guard reinstatementOrBackpayPermitted { dischargedForCause := false } = false
#guard boardMayModify {} = true
#guard boardMayModify { recordFiledInCourt := true } = false
#guard orderFinalForJudicialReview {} = true
#guard orderFinalForJudicialReview { monetaryRemedyWithExceptions := true } = false
#guard orderFinalForJudicialReview { monetaryRemedyWithExceptions := true, amountDetermined := true } = true
#guard orderFinalForJudicialReview { amountDetermined := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no exceptions filed (P08): no exceptions within 20 days
#guard (recommendedOrderBecomesBoardOrder {proposedReportIssued := true} == true)

-- exceptions on day 20 (P08): filed within 20 days
#guard (recommendedOrderBecomesBoardOrder {proposedReportIssued := true, exceptionsFiledDay := some 20} == false)

-- exceptions on day 19 (P08): filed within 20 days
#guard (recommendedOrderBecomesBoardOrder {proposedReportIssued := true, exceptionsFiledDay := some 19} == false)

-- exceptions on day 21 (P08): no exceptions filed within 20 days
#guard (recommendedOrderBecomesBoardOrder {proposedReportIssued := true, exceptionsFiledDay := some 21} == true)

-- day 21 within extended 30-day period (P08): within further period authorized by board
#guard (recommendedOrderBecomesBoardOrder {proposedReportIssued := true, exceptionsFiledDay := some 21, exceptionPeriodDays := 30} == false)

-- day 31 after extended 30-day period (P08): outside the further period
#guard (recommendedOrderBecomesBoardOrder {proposedReportIssued := true, exceptionsFiledDay := some 31, exceptionPeriodDays := 30} == true)

-- no proposed report (P08): nothing recommended
#guard (recommendedOrderBecomesBoardOrder {} == false)

-- violation found, not for cause (P03 P07): board may order reinstatement with backpay
#guard (reinstatementOrBackpayPermitted {boardFindsViolation := true} == true)

-- violation found, discharged for cause (P07): no reinstatement or backpay if discharged for cause
#guard (reinstatementOrBackpayPermitted {boardFindsViolation := true, dischargedForCause := true} == false)

-- no violation found (P06): complaint dismissed
#guard (reinstatementOrBackpayPermitted {} == false)

-- record not filed in court (P11): may modify until record filed
#guard (boardMayModify {} == true)

-- record filed in court (P11): power ends when record filed
#guard (boardMayModify {recordFiledInCourt := true} == false)

-- monetary remedy, exceptions, amount pending (P09 P10): not final until amount determined
#guard (orderFinalForJudicialReview {boardFindsViolation := true, monetaryRemedyWithExceptions := true} == false)

-- monetary remedy, amount determined (P10): amount determination issued
#guard (orderFinalForJudicialReview {boardFindsViolation := true, monetaryRemedyWithExceptions := true, amountDetermined := true} == true)

-- no monetary remedy with exceptions (P10): P10 delay does not apply
#guard (orderFinalForJudicialReview {boardFindsViolation := true} == true)

end CaliforniaLaw.LAB.S1160_3
