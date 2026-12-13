/-!
# Civil Code § 1954.206

Status: **passed**

## The law

Stats. 2016, Ch. 623, Sec. 2 (SB 7, 2015-16 session). In force from 2018-01-01.

**P01** (a) Submeters shall be read within three days of the same point in each billing cycle.

**P02** (b) Payments shall be due at the same point in each billing cycle.

**P03** A tenant may agree in writing to receive a bill electronically.

**P04** A tenant may rescind authorization for electronic delivery of bills at any time.

**P05** The landlord shall have 30 days to comply with any change in how a tenant requests to receive a
bill.

**P06** A tenant shall not be required to pay a bill electronically.

**P07** (c) A bill shall include and separately set forth the following information:

**P08** (1) The submeter reading for the beginning date and ending date of the billing cycle, the dates read, and the indicated consumption as determined by subtracting the amount of the beginning date submeter reading from the amount of the ending date submeter reading.

**P09** If the unit of measure is in something other than gallons, the indicated consumption shall be expressed in gallons.

**P10** (2) The amounts charged pursuant to subdivision (a) of Section 1954.205.

**P11** (3) The rate or rates charged for the volumetric charge per unit of measure.

**P12** (4) The amount, if any,
due from the previous month’s bill.

**P13** (5) The amount, if any, due from bills prior to the previous month’s bill.

**P14** (6) The late fee, if any, imposed on amounts specified in paragraph (4) or (5).

**P15** (7) The total amount due for the billing period.

**P16** (8) The due date for the payment.

**P17** (9) If a late fee is charged by the landlord, a statement of when the late fees would apply.

**P18** (10) The procedure to contact the landlord or billing agent with questions or concerns regarding the bill.

**P19** Upon request of the tenant, the landlord or billing agent shall respond in writing to any questions or disputes from the tenant.

**P20** If a billing agent is used,
the name of the billing agent shall be disclosed.

**P21** The tenant shall be provided a mailing address, email address, and telephone number, which shall be either a toll-free or a local number, and the time of regular telephone hours for contact regarding billing inquiries.

**P22** (11) A statement that the landlord or billing agent is not the water purveyor that includes the name of the local water purveyor providing the water service to the master meter.

**P23** (12) A mailing address, an email address, and a toll-free telephone number or a local telephone number for the tenant to use to contact the landlord, or an agent of the landlord, to report any leaks, drips, water fixtures that do not shut off properly, including, but not limited to, a toilet, or other problems with the water system, including, but not limited to, problems with water-saving devices.

**P24** (d) Notwithstanding paragraphs (4) and (5) of subdivision (c), a separate bill may be provided for past due amounts if past due amounts are not included on the current month’s bill.
-/

/-!
## Choices made where the text is open

- P01 "within three days of the same point": read as inclusive (a deviation of exactly 3 days is allowed).
- P03 only says a tenant "may agree in writing"; it does not say outright that electronic bills need that agreement. Read as: an electronic bill without written agreement is a violation.
- P05 "any change in how a tenant requests to receive a bill": read as covering any delivery change request, including rescission (P04). Whether it also covers payment method is not decided.
- P05 "30 days": a request implemented on day 30 is on time; day 31 is late.
- P12/P13 "if any": read as an amount greater than zero.
- P24 excuses only items (4) and (5) on the current bill. Whether the late fee (6) must still appear when past dues are on a separate bill is unclear; the header's reading (still required) is used. The separate past-due bill itself is not checked.
- P19 does not give a deadline for the written response; none is modelled.
- P21/P23 "toll-free or a local telephone number": any one telephone number is treated as enough.
- P07 "separately set forth" is a single yes/no fact; whether combining items counts is for a person to judge.
- The header has no fact for the billing-agent's mailing address/phone being those of the agent versus the landlord; I assume the four P21 items are always required.
- Whether a request implemented within 30 days but asked about at fewer days than daysToImplement (inconsistent data) is a violation.
- Whether the duty under P19 to respond to inquiries has any time limit.
-/

/-!
## Points a checker marked as unclear or missing

- P24 excuses only paragraphs (4) and (5). When past-due amounts are billed separately, the code still requires the (6) late fee on those amounts to appear on the current bill. The text supports this ('Notwithstanding paragraphs (4) and (5)'), although it is arguably odd.
- P21 and P23 allow a toll-free OR local number, and each is modeled as a single Bool. The phone-hours, agent-name and other items are also single Bools, so their correctness depends on how the caller sets them.
- P03 is modeled only as 'an electronic bill was sent without a written agreement'. Electronic bills after a rescission are covered only through the 30-day change-request timing (P05).
-/

namespace CaliforniaLaw.CIV.S1954_206

/-- A tenant's request to change how the bill is received, including rescinding electronic delivery (P04, P05). -/
structure ChangeRequest where
  /-- Days since the request was made, as of the date asked about (P05). -/
  daysSinceRequest : Nat := 0
  /-- Days from the request until the landlord put the change into effect; none if not yet done (P05). -/
  daysToImplement : Option Nat := none
  deriving DecidableEq, Repr

/-- A tenant's question or dispute about a bill (P19). -/
structure Inquiry where
  /-- The tenant asked the landlord or billing agent to respond in writing (P19). -/
  requestedWrittenResponse : Bool := true
  /-- The landlord or billing agent responded in writing (P19). -/
  respondedInWriting : Bool := false
  deriving DecidableEq, Repr

/-- One tenant's water submeter billing situation under CIV 1954.206. One Case holds one bill, plus the tenant's history. -/
structure Case where
  /-- P01: for each billing cycle, days (absolute) between the actual submeter read date and the same point in the billing cycle. -/
  readingDayDeviations : List Nat := []
  /-- P02: payments are due at the same point in each billing cycle. -/
  paymentDueSamePointEachCycle : Bool := true
  /-- P03: a bill was sent electronically to a tenant who never agreed in writing to receive bills electronically. -/
  electronicBillWithoutAgreement : Bool := false
  /-- P06: the tenant is required to pay a bill electronically. -/
  tenantRequiredToPayElectronically : Bool := false
  /-- P04, P05: the tenant's requests to change how bills are received (including rescission of electronic delivery). The landlord has 30 days to comply with each. -/
  changeRequests : List ChangeRequest := []
  /-- P19: tenant questions or disputes. -/
  inquiries : List Inquiry := []
  /-- P07: the items below are separately set forth on the bill (not lumped together). -/
  itemsSeparatelySetForth : Bool := true
  /-- P08: bill shows beginning and ending submeter readings. -/
  showsBeginEndReadings : Bool := false
  /-- P08: bill shows the dates the readings were taken. -/
  showsReadingDates : Bool := false
  /-- P08: bill shows indicated consumption (ending minus beginning reading). -/
  showsIndicatedConsumption : Bool := false
  /-- P09: the submeter's unit of measure is gallons. -/
  meterUnitIsGallons : Bool := true
  /-- P09: the indicated consumption is shown in gallons. -/
  consumptionShownInGallons : Bool := false
  /-- P10: bill shows the amounts charged under Civil Code 1954.205(a). -/
  showsSection1954205aAmounts : Bool := false
  /-- P11: bill shows the volumetric rate(s) per unit of measure. -/
  showsVolumetricRates : Bool := false
  /-- P12: amount due from the previous month's bill, in cents. -/
  previousMonthDueCents : Nat := 0
  /-- P12: bill shows the previous month's amount due. -/
  showsPreviousMonthDue : Bool := false
  /-- P13: amount due from bills before the previous month, in cents. -/
  priorBillsDueCents : Nat := 0
  /-- P13: bill shows the amount due from earlier bills. -/
  showsPriorBillsDue : Bool := false
  /-- P14: late fee imposed on past due amounts, in cents. -/
  lateFeeImposedCents : Nat := 0
  /-- P14: bill shows the late fee imposed. -/
  showsLateFeeImposed : Bool := false
  /-- P24: past due amounts are billed on a separate bill and not included on the current bill. -/
  pastDueOnSeparateBill : Bool := false
  /-- P15: bill shows total amount due for the billing period. -/
  showsTotalDue : Bool := false
  /-- P16: bill shows the payment due date. -/
  showsDueDate : Bool := false
  /-- P17: landlord charges a late fee. -/
  landlordChargesLateFee : Bool := false
  /-- P17: bill states when late fees would apply. -/
  showsWhenLateFeesApply : Bool := false
  /-- P18: bill shows the procedure to contact landlord or billing agent with questions or concerns. -/
  showsContactProcedure : Bool := false
  /-- P20: a billing agent is used. -/
  billingAgentUsed : Bool := false
  /-- P20: bill discloses the billing agent's name. -/
  showsBillingAgentName : Bool := false
  /-- P21: bill gives a mailing address for billing inquiries. -/
  showsBillingMailingAddress : Bool := false
  /-- P21: bill gives an email address for billing inquiries. -/
  showsBillingEmail : Bool := false
  /-- P21: bill gives a toll-free or local telephone number for billing inquiries. -/
  showsBillingPhone : Bool := false
  /-- P21: bill gives regular telephone hours for billing inquiries. -/
  showsBillingPhoneHours : Bool := false
  /-- P22: bill states the landlord or billing agent is not the water purveyor. -/
  showsNotPurveyorStatement : Bool := false
  /-- P22: bill names the local water purveyor serving the master meter. -/
  showsPurveyorName : Bool := false
  /-- P23: bill gives a mailing address for reporting leaks and water system problems. -/
  showsLeakMailingAddress : Bool := false
  /-- P23: bill gives an email address for reporting leaks and water system problems. -/
  showsLeakEmail : Bool := false
  /-- P23: bill gives a toll-free or local phone number for reporting leaks and water system problems. -/
  showsLeakPhone : Bool := false
  deriving DecidableEq, Repr

/-- Helper: 1 if the condition (an item is missing or a duty is broken) holds, else 0. -/
def countIf (b : Bool) : Nat := if b then 1 else 0

/-- Number of billing cycles whose submeter reading was more than three days from the same point in the cycle (P01). Counts each entry of readingDayDeviations greater than 3. Does not cover due dates. -/
-- P01: "Submeters shall be read within three days of the same point in each billing cycle."
-- Exactly 3 days is "within three days"; 4 is outside.
def readingsOutsideWindow (c : Case) : Nat :=
  (c.readingDayDeviations.filter (fun d => decide (d > 3))).length

/-- Number of required bill items (P07-P23) missing from the bill; each missing field counts 1. Required: (c)(1) readings, dates, consumption, and gallons if the meter unit is not gallons; (2) 1954.205(a) amounts; (3) rates; (4) previous-month due only if previousMonthDueCents > 0 and not pastDueOnSeparateBill; (5) earlier-bills due only if priorBillsDueCents > 0 and not pastDueOnSeparateBill; (6) late fee whenever lateFeeImposedCents > 0 (P24 excuses only (4) and (5), not (6)); (7) total; (8) due date; (9) late-fee timing statement only if landlordChargesLateFee; (10) contact procedure, billing agent name only if an agent is used, and the four P21 contact items; (11) not-purveyor statement and purveyor name; (12) three leak-contact items. Also adds 1 if itemsSeparatelySetForth is false. Does NOT cover timing, delivery, or the duty to respond to inquiries. -/
-- P07: "A bill shall include and separately set forth the following information:"
-- P08: "(1) The submeter reading for the beginning date and ending date of the billing cycle, the dates
--   read, and the indicated consumption ..."  P09: "If the unit of measure is in something other than
--   gallons, the indicated consumption shall be expressed in gallons."
-- P10-P11: "(2) The amounts charged pursuant to subdivision (a) of Section 1954.205. (3) The rate or rates ..."
-- P12-P14: "(4) The amount, if any, due from the previous month's bill. (5) ... prior to the previous
--   month's bill. (6) The late fee, if any, imposed on amounts specified in paragraph (4) or (5)."
-- P15-P17: "(7) The total amount due ... (8) The due date ... (9) If a late fee is charged by the
--   landlord, a statement of when the late fees would apply."
-- P18-P21: "(10) The procedure to contact the landlord or billing agent ... If a billing agent is used,
--   the name of the billing agent shall be disclosed. The tenant shall be provided a mailing address,
--   email address, and telephone number ... and the time of regular telephone hours ..."
-- P22: "(11) A statement that the landlord or billing agent is not the water purveyor that includes
--   the name of the local water purveyor ..."
-- P23: "(12) A mailing address, an email address, and a toll-free telephone number or a local
--   telephone number ... to report any leaks, drips, ..."
-- P24: "Notwithstanding paragraphs (4) and (5) of subdivision (c), a separate bill may be provided for
--   past due amounts if past due amounts are not included on the current month's bill."
def missingBillItems (c : Case) : Nat :=
  countIf (!c.showsBeginEndReadings)
  + countIf (!c.showsReadingDates)
  + countIf (!c.showsIndicatedConsumption)
  + countIf (!c.meterUnitIsGallons && !c.consumptionShownInGallons)
  + countIf (!c.showsSection1954205aAmounts)
  + countIf (!c.showsVolumetricRates)
  + countIf (decide (c.previousMonthDueCents > 0) && !c.pastDueOnSeparateBill && !c.showsPreviousMonthDue)
  + countIf (decide (c.priorBillsDueCents > 0) && !c.pastDueOnSeparateBill && !c.showsPriorBillsDue)
  + countIf (decide (c.lateFeeImposedCents > 0) && !c.showsLateFeeImposed)
  + countIf (!c.showsTotalDue)
  + countIf (!c.showsDueDate)
  + countIf (c.landlordChargesLateFee && !c.showsWhenLateFeesApply)
  + countIf (!c.showsContactProcedure)
  + countIf (c.billingAgentUsed && !c.showsBillingAgentName)
  + countIf (!c.showsBillingMailingAddress)
  + countIf (!c.showsBillingEmail)
  + countIf (!c.showsBillingPhone)
  + countIf (!c.showsBillingPhoneHours)
  + countIf (!c.showsNotPurveyorStatement)
  + countIf (!c.showsPurveyorName)
  + countIf (!c.showsLeakMailingAddress)
  + countIf (!c.showsLeakEmail)
  + countIf (!c.showsLeakPhone)
  + countIf (!c.itemsSeparatelySetForth)

/-- Helper: a change request is overdue if not complied with within 30 days. -/
def changeOverdue (r : ChangeRequest) : Bool :=
  match r.daysToImplement with
  | some d => decide (d > 30)
  | none => decide (r.daysSinceRequest > 30)

/-- Number of delivery and payment-timing violations: 1 if payment is not due at the same point each cycle (P02); 1 if an electronic bill was sent without written agreement (P03); 1 if the tenant is required to pay electronically (P06); plus one for each change request (including rescission, P04) the landlord has not complied with within 30 days (implemented after more than 30 days, or not implemented and more than 30 days since the request) (P05). A request still within its 30 days is not a violation. Does NOT cover bill contents or inquiry responses. -/
-- P02: "Payments shall be due at the same point in each billing cycle."
-- P03: "A tenant may agree in writing to receive a bill electronically." (read: electronic bills need that agreement)
-- P04: "A tenant may rescind authorization for electronic delivery of bills at any time."
-- P05: "The landlord shall have 30 days to comply with any change in how a tenant requests to receive a bill."
-- P06: "A tenant shall not be required to pay a bill electronically."
def deliveryViolations (c : Case) : Nat :=
  countIf (!c.paymentDueSamePointEachCycle)
  + countIf c.electronicBillWithoutAgreement
  + countIf c.tenantRequiredToPayElectronically
  + (c.changeRequests.filter changeOverdue).length

/-- Number of tenant inquiries that asked for a written response and got none (P19). Does NOT cover other duties. -/
-- P19: "Upon request of the tenant, the landlord or billing agent shall respond in writing to any
-- questions or disputes from the tenant."
def unansweredInquiries (c : Case) : Nat :=
  (c.inquiries.filter (fun i => i.requestedWrittenResponse && !i.respondedInWriting)).length

#guard readingsOutsideWindow { readingDayDeviations := [3, 4, 0, 5] } == 2
#guard readingsOutsideWindow { readingDayDeviations := [3] } == 0
#guard readingsOutsideWindow { readingDayDeviations := [4] } == 1
#guard readingsOutsideWindow {} == 0
#guard missingBillItems {} == 17
#guard missingBillItems { previousMonthDueCents := 100 } == 18
#guard missingBillItems { previousMonthDueCents := 100, pastDueOnSeparateBill := true } == 17
#guard missingBillItems { priorBillsDueCents := 1, showsPriorBillsDue := true } == 17
#guard missingBillItems { lateFeeImposedCents := 5, pastDueOnSeparateBill := true } == 18
#guard missingBillItems { meterUnitIsGallons := false } == 18
#guard missingBillItems { meterUnitIsGallons := false, consumptionShownInGallons := true } == 17
#guard missingBillItems { itemsSeparatelySetForth := false } == 18
#guard missingBillItems { landlordChargesLateFee := true, billingAgentUsed := true } == 19
#guard deliveryViolations {} == 0
#guard deliveryViolations { changeRequests := [{ daysSinceRequest := 30 }] } == 0
#guard deliveryViolations { changeRequests := [{ daysSinceRequest := 31 }] } == 1
#guard deliveryViolations { changeRequests := [{ daysSinceRequest := 40, daysToImplement := some 30 }] } == 0
#guard deliveryViolations { changeRequests := [{ daysSinceRequest := 40, daysToImplement := some 31 }] } == 1
#guard deliveryViolations { paymentDueSamePointEachCycle := false, electronicBillWithoutAgreement := true, tenantRequiredToPayElectronically := true } == 3
#guard unansweredInquiries { inquiries := [{ respondedInWriting := false }, { respondedInWriting := true }, { requestedWrittenResponse := false }] } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- readings 3,4,0,10 days off (P01): within three days allowed; 4 and 10 exceed
#guard (readingsOutsideWindow {readingDayDeviations := [3, 4, 0, 10]} == 2)

-- no readings (P01): nothing to count
#guard (readingsOutsideWindow {} == 0)

-- exactly 3 days (P01): within three days
#guard (readingsOutsideWindow {readingDayDeviations := [3]} == 0)

-- 4 days and 2 days (P01): 4 is outside, 2 within
#guard (readingsOutsideWindow {readingDayDeviations := [4, 2]} == 1)

-- empty bill, gallons meter (P08 P10 P11 P15 P16 P18 P21 P22 P23): readings, dates, consumption, 1954.205 amounts, rates, total, due date, contact procedure, 4 billing contacts, 2 purveyor items, 3 leak contacts = 17
#guard (missingBillItems {} == 17)

-- empty bill, non-gallon meter (P09): 17 plus consumption in gallons
#guard (missingBillItems {meterUnitIsGallons := false} == 18)

-- empty bill, items lumped (P07): 17 plus separately-set-forth failure
#guard (missingBillItems {itemsSeparatelySetForth := false} == 18)

-- empty bill with previous month due (P12): 17 plus previous-month due
#guard (missingBillItems {previousMonthDueCents := 500} == 18)

-- past due on separate bill (P12 P13 P24): P24 excuses (4) and (5)
#guard (missingBillItems {previousMonthDueCents := 500, priorBillsDueCents := 300, pastDueOnSeparateBill := true} == 17)

-- late fee with separate past-due bill (P14 P24): P24 does not excuse the late fee item
#guard (missingBillItems {lateFeeImposedCents := 100, pastDueOnSeparateBill := true} == 18)

-- late fee charged and billing agent used (P17 P20): 17 plus late-fee statement plus agent name
#guard (missingBillItems {landlordChargesLateFee := true, billingAgentUsed := true} == 19)

-- complete bill (P07-P23): everything required is shown
#guard (missingBillItems {showsBeginEndReadings := true, showsReadingDates := true, showsIndicatedConsumption := true, showsSection1954205aAmounts := true, showsVolumetricRates := true, showsTotalDue := true, showsDueDate := true, showsContactProcedure := true, showsBillingMailingAddress := true, showsBillingEmail := true, showsBillingPhone := true, showsBillingPhoneHours := true, showsNotPurveyorStatement := true, showsPurveyorName := true, showsLeakMailingAddress := true, showsLeakEmail := true, showsLeakPhone := true} == 0)

-- complete bill but late fee statement missing (P17): landlord charges late fees but no statement of when they apply
#guard (missingBillItems {landlordChargesLateFee := true, showsBeginEndReadings := true, showsReadingDates := true, showsIndicatedConsumption := true, showsSection1954205aAmounts := true, showsVolumetricRates := true, showsTotalDue := true, showsDueDate := true, showsContactProcedure := true, showsBillingMailingAddress := true, showsBillingEmail := true, showsBillingPhone := true, showsBillingPhoneHours := true, showsNotPurveyorStatement := true, showsPurveyorName := true, showsLeakMailingAddress := true, showsLeakEmail := true, showsLeakPhone := true} == 1)

-- complete bill, non-gallon meter shown in gallons (P09): consumption expressed in gallons
#guard (missingBillItems {meterUnitIsGallons := false, consumptionShownInGallons := true, showsBeginEndReadings := true, showsReadingDates := true, showsIndicatedConsumption := true, showsSection1954205aAmounts := true, showsVolumetricRates := true, showsTotalDue := true, showsDueDate := true, showsContactProcedure := true, showsBillingMailingAddress := true, showsBillingEmail := true, showsBillingPhone := true, showsBillingPhoneHours := true, showsNotPurveyorStatement := true, showsPurveyorName := true, showsLeakMailingAddress := true, showsLeakEmail := true, showsLeakPhone := true} == 0)

-- complete bill but past due and late fee omitted (P12 P13 P14): previous month, prior bills, late fee each missing
#guard (missingBillItems {previousMonthDueCents := 500, priorBillsDueCents := 300, lateFeeImposedCents := 100, showsBeginEndReadings := true, showsReadingDates := true, showsIndicatedConsumption := true, showsSection1954205aAmounts := true, showsVolumetricRates := true, showsTotalDue := true, showsDueDate := true, showsContactProcedure := true, showsBillingMailingAddress := true, showsBillingEmail := true, showsBillingPhone := true, showsBillingPhoneHours := true, showsNotPurveyorStatement := true, showsPurveyorName := true, showsLeakMailingAddress := true, showsLeakEmail := true, showsLeakPhone := true} == 3)

-- complete bill, lumped, agent unnamed (P07 P20): not separately set forth, agent name missing
#guard (missingBillItems {itemsSeparatelySetForth := false, billingAgentUsed := true, showsBeginEndReadings := true, showsReadingDates := true, showsIndicatedConsumption := true, showsSection1954205aAmounts := true, showsVolumetricRates := true, showsTotalDue := true, showsDueDate := true, showsContactProcedure := true, showsBillingMailingAddress := true, showsBillingEmail := true, showsBillingPhone := true, showsBillingPhoneHours := true, showsNotPurveyorStatement := true, showsPurveyorName := true, showsLeakMailingAddress := true, showsLeakEmail := true, showsLeakPhone := true} == 2)

-- no delivery violations (P02 P03 P05 P06): defaults comply
#guard (deliveryViolations {} == 0)

-- three flag violations (P02 P03 P06): one each
#guard (deliveryViolations {paymentDueSamePointEachCycle := false, electronicBillWithoutAgreement := true, tenantRequiredToPayElectronically := true} == 3)

-- request pending 30 days (P05): landlord has 30 days
#guard (deliveryViolations {changeRequests := [({daysSinceRequest := 30} : ChangeRequest)]} == 0)

-- mixed change requests (P04 P05): unimplemented after 31 days and implemented on day 31 violate; day 30 complies
#guard (deliveryViolations {changeRequests := [({daysSinceRequest := 31} : ChangeRequest), ({daysSinceRequest := 40, daysToImplement := some 30} : ChangeRequest), ({daysSinceRequest := 40, daysToImplement := some 31} : ChangeRequest)]} == 2)

-- payment point plus late request (P02 P05): 1 for P02, 1 for overdue request; 5-day request still within time
#guard (deliveryViolations {paymentDueSamePointEachCycle := false, changeRequests := [({daysSinceRequest := 31} : ChangeRequest), ({daysSinceRequest := 5} : ChangeRequest)]} == 2)

-- inquiries mixed (P19): only the requested-but-unanswered one counts
#guard (unansweredInquiries {inquiries := [({requestedWrittenResponse := true, respondedInWriting := false} : Inquiry), ({requestedWrittenResponse := true, respondedInWriting := true} : Inquiry), ({requestedWrittenResponse := false, respondedInWriting := false} : Inquiry)]} == 1)

-- no inquiries (P19): none
#guard (unansweredInquiries {} == 0)

-- two unanswered (P19): default requested written response, none given
#guard (unansweredInquiries {inquiries := [({} : Inquiry), ({} : Inquiry)]} == 2)

end CaliforniaLaw.CIV.S1954_206
