/-!
# Labor Code § 1174.1

Status: **passed**

## The law

Stats. 2021, Ch. 329, Sec. 2 (SB 62, 2021-22 session). In force from 2022-01-01.

**P01** (a) Any employer, or other person or entity, who may be liable for a violation of any provision of this code shall be precluded from introducing as evidence, in an administrative proceeding contesting a citation or writ proceeding under Section 558, 1197.1, 2673.1, or 2673.2, books, documents, or records, as specified in subdivision (b), that are not provided pursuant to a duly served written request by the Labor Commissioner under this section within the time the Labor Commissioner requests those books, documents, or records be produced, pursuant to either of the following:

**P02** (1) When the Labor Commissioner provides for no less than 15 days to respond, subject to the exceptions under subdivision (c), (d), (e), or (g).

**P03** (2) When the Labor Commissioner provides for less than 15 days to respond, subject to the exceptions under subdivision (c) or (e), if the Labor Commissioner, in their discretion, determines that circumstances exist that make it necessary to require a shorter period of production for the Labor Commissioner to conduct a complete investigation.

**P04** In this instance, a statement indicating that determination of necessity shall be included with the written request from the Labor Commissioner.

**P05** (b) The books, documents, or records to which this section applies are payroll, time, and employment records that are required to be maintained at the place of employment or at a central location within the state by the employer, including, but not limited to, under Sections 226, 247.5, 1174, 2052, and 2673, and Section 6 or 7 (“Records”) of any order of the Industrial Welfare Commission.

**P06** (c) Subdivision (a) shall not apply in the event that the person or entity subject to the written request by the Labor Commissioner for the production of books, documents, or records opposes such a request in court, prior to the issuance of any citation under Section 558 or 1197.1, and a court determines that the books, documents, or records are not required to be produced.

**P07** (d) Paragraph (1) of subdivision (a) shall not apply to the failure to produce any books, documents, or records within the time requested by the Labor Commissioner if such failure is due to an inadvertent error, provided that such error is corrected and the books, documents, or records are produced to the Labor Commissioner no later than 20 days from the date originally requested.

**P08** For purposes of this section, “inadvertent error” means any clerical mistake causing an unintended delay in production of the requested
books, documents, or records.

**P09** (e) The Labor Commissioner shall take into consideration a reasonable request from the person or entity subject to subdivision (a) for an extension on the time for production of books, documents, or records.

**P10** The commissioner shall determine the reasonableness of the request and may consider, among other things, the location of the books, documents, or records and the volume of production.

**P11** The Labor Commissioner, in their discretion, may admit and consider books, documents, or records that are produced beyond the time limits provided for in this section upon a finding that both of the following conditions are satisfied:

**P12** (1) The person or entity cooperated with the underlying investigation and substantially complied with the request within the time limit prescribed.

**P13** (2) The person or
entity made good faith efforts to comply with the request, including discovery of the late-produced books, documents, or records.

**P14** (f) Service of a written request for books, documents, or records on a corporation or limited liability company shall be in the same manner as provided for service of a summons as described in Chapter 4 (commencing with Section 413.10) of Title 5 of Part 2 of the Code of Civil Procedure.

**P15** (g) For purposes of paragraph (1) of subdivision (a) and notwithstanding subdivision (e), a person or entity that provides a timely good faith response to the Labor Commissioner that additional time is needed to gather requested books, documents, or records, shall be provided an automatic extension of 15 days.
-/

/-!
## Choices made where the text is open

- (d) "no later than 20 days from the date originally requested": read as 20 days after the original due date (daysGiven + 20). The other reading is 20 days from the date the request was made, which would make (d) useless when 20 or more days were given. Please confirm.
- (g) with (e): "automatic extension of 15 days" and a reasonable extension granted under (e) are not added together; the larger one applies. A court might add them.
- If fewer than 15 days are given without the necessity statement, neither paragraph of (a) applies, so there is no preclusion. Please confirm.
- (e) Commissioner discretion to admit late records is modelled as the input commissionerAdmitsLate plus the two findings (cooperation and good faith); no admission happens unless the Commissioner chooses it.
- Whether an extension request is "reasonable" (P10) is left to the Commissioner and is an input (reasonableExtensionDaysGranted).
- (c) is applied only when a court has determined the records need not be produced; the "before any citation issued" timing is folded into the single input courtDeterminedNotRequired.
- The (e) extension of time is applied to both paragraphs (a)(1) and (a)(2), and (g) only to (a)(1), as the text says.
- Header does not say how a request for fewer than 15 days with an extension granted under (e) is counted; it is added to daysGiven.
- Inadvertent error (P07): "no later than 20 days from the date originally requested" may count from the request date (day 20) or from the originally requested production date (daysGiven + 20); productions on days 21-35 with 15 days given are left out.
- Commissioner admits late records but one of the two conditions (cooperation / good faith) is false.
- Automatic 15-day extension (P15) combined with a reasonable extension (P09), "notwithstanding subdivision (e)": whether they add.
- Extension granted under (e) when fewer than 15 days were given without a necessity statement.
-/

/-!
## Points a checker marked as unclear or missing

- P07 'no later than 20 days from the date originally requested' – the model counts 20 days from the original production due date (daysGiven + 20). Counting from the date the request was made (day 20) is also a fair reading and would preclude e.g. daysGiven 15, produced day 30, inadvertent error, which the model does not preclude.
- P15 (g) 15-day automatic extension and an (e) extension granted by the Commissioner are combined as max, not summed; 'notwithstanding subdivision (e)' does not settle whether they stack.
- P03/P04 – fewer than 15 days without a necessity determination/statement yields no preclusion; the model treats the determination and statement as a single Bool (necessityStatementIncluded).
- P09/P10 reasonableness of the extension request is supplied only as days granted; P14 manner of service is merged into duly_served.
-/

namespace CaliforniaLaw.LAB.S1174_1

/-- Facts about a Labor Commissioner written request for records and the response. All times are in days from the date the request was made. -/
structure Case where
  /-- The proceeding is an administrative proceeding contesting a citation, or a writ proceeding, under Section 558, 1197.1, 2673.1 or 2673.2 (P01). -/
  inCoveredProceeding : Bool := true
  /-- The records are payroll, time and employment records required to be maintained by the employer (P05). -/
  recordsAreRequiredRecords : Bool := true
  /-- The written request was duly served (for a corporation or LLC, as a summons would be) (P01, P14). -/
  duly_served : Bool := true
  /-- Number of days the request gave to respond (P02, P03). -/
  daysGiven : Nat := 15
  /-- If fewer than 15 days were given: the Commissioner determined shorter time necessary and the request included a statement of that necessity (P03, P04). -/
  necessityStatementIncluded : Bool := false
  /-- Day on which the records were produced, counted from the request date; none if never produced (P01, P07). -/
  producedOnDay : Option Nat := none
  /-- Person opposed the request in court before any citation issued, and a court determined the records need not be produced (P06). -/
  courtDeterminedNotRequired : Bool := false
  /-- The late production was due to an inadvertent clerical mistake causing unintended delay (P07, P08). -/
  inadvertentClericalError : Bool := false
  /-- Extra days of extension the Commissioner granted on a request the Commissioner found reasonable (P09, P10). -/
  reasonableExtensionDaysGranted : Nat := 0
  /-- Person gave a timely good faith response that more time was needed (P15). -/
  timelyGoodFaithMoreTimeResponse : Bool := false
  /-- Person cooperated with investigation and substantially complied with the request within the time limit (P12). -/
  cooperatedAndSubstantiallyComplied : Bool := false
  /-- Person made good faith efforts to comply, including discovering late-produced records (P13). -/
  goodFaithEfforts : Bool := false
  /-- The Commissioner, in their discretion, chose to admit the late records after finding both conditions (P11-P13). -/
  commissionerAdmitsLate : Bool := false
  deriving DecidableEq, Repr

/-- True if the employer or person is precluded from introducing the records as evidence in the proceeding.
Does NOT cover any other penalty or the merits of the citation. -/
/- "(a) ... shall be precluded from introducing as evidence, in an administrative proceeding contesting
a citation or writ proceeding under Section 558, 1197.1, 2673.1, or 2673.2, books, documents, or
records, as specified in subdivision (b), that are not provided pursuant to a duly served written
request ... within the time the Labor Commissioner requests ... (1) When the Labor Commissioner
provides for no less than 15 days to respond, subject to the exceptions under subdivision (c), (d),
(e), or (g). (2) When the Labor Commissioner provides for less than 15 days to respond, subject to the
exceptions under subdivision (c) or (e), if the Labor Commissioner ... determines that circumstances
exist that make it necessary ... a statement indicating that determination of necessity shall be
included with the written request."
"(c) Subdivision (a) shall not apply in the event that the person ... opposes such a request in court,
prior to the issuance of any citation ... and a court determines that the ... records are not
required to be produced."
"(d) Paragraph (1) of subdivision (a) shall not apply ... if such failure is due to an inadvertent
error, provided that such error is corrected and the ... records are produced ... no later than 20 days
from the date originally requested."
"(e) ... The Labor Commissioner, in their discretion, may admit and consider ... records that are
produced beyond the time limits ... upon a finding that both of the following conditions are
satisfied: (1) The person or entity cooperated ... and substantially complied ... (2) ... made good
faith efforts to comply ..."
"(g) For purposes of paragraph (1) of subdivision (a) and notwithstanding subdivision (e), a person or
entity that provides a timely good faith response ... that additional time is needed ... shall be
provided an automatic extension of 15 days."
Readings: (1) fewer than 15 days without the necessity statement -> neither paragraph applies, so no
preclusion; (2) the (d) 20 days run from the original due date (daysGiven), not the request date;
(3) the (g) 15-day extension and a granted (e) extension do not stack: the larger applies; (4) the (e)
extension of time applies to both paragraphs, (g) only to paragraph (1). -/
def precludedFromIntroducing (c : Case) : Bool :=
  let para1 := decide (15 ≤ c.daysGiven)
  let para2 := decide (c.daysGiven < 15) && c.necessityStatementIncluded
  let extension :=
    if para1 && c.timelyGoodFaithMoreTimeResponse
    then max 15 c.reasonableExtensionDaysGranted
    else c.reasonableExtensionDaysGranted
  let deadline := c.daysGiven + extension
  let onTime :=
    match c.producedOnDay with
    | some d => decide (d ≤ deadline)
    | none => false
  let inadvertentCured :=
    para1 && c.inadvertentClericalError &&
      (match c.producedOnDay with
       | some d => decide (d ≤ c.daysGiven + 20)
       | none => false)
  let lateAdmitted :=
    c.commissionerAdmitsLate && c.cooperatedAndSubstantiallyComplied && c.goodFaithEfforts
  c.inCoveredProceeding && c.recordsAreRequiredRecords && c.duly_served &&
    (para1 || para2) && !onTime && !c.courtDeterminedNotRequired &&
    !inadvertentCured && !lateAdmitted

#guard precludedFromIntroducing {}
#guard !precludedFromIntroducing { producedOnDay := some 15 }
#guard precludedFromIntroducing { producedOnDay := some 16 }
#guard !precludedFromIntroducing { producedOnDay := some 30, timelyGoodFaithMoreTimeResponse := true }
#guard precludedFromIntroducing { producedOnDay := some 31, timelyGoodFaithMoreTimeResponse := true }
#guard !precludedFromIntroducing { daysGiven := 10 }
#guard precludedFromIntroducing { daysGiven := 10, necessityStatementIncluded := true, producedOnDay := some 11 }
#guard !precludedFromIntroducing { daysGiven := 10, necessityStatementIncluded := true, producedOnDay := some 10 }
#guard !precludedFromIntroducing { producedOnDay := some 35, inadvertentClericalError := true }
#guard precludedFromIntroducing { producedOnDay := some 36, inadvertentClericalError := true }
#guard precludedFromIntroducing { daysGiven := 10, necessityStatementIncluded := true, producedOnDay := some 20, inadvertentClericalError := true, timelyGoodFaithMoreTimeResponse := true }
#guard !precludedFromIntroducing { courtDeterminedNotRequired := true }
#guard !precludedFromIntroducing { inCoveredProceeding := false }
#guard !precludedFromIntroducing { duly_served := false }
#guard !precludedFromIntroducing { producedOnDay := some 40, commissionerAdmitsLate := true, cooperatedAndSubstantiallyComplied := true, goodFaithEfforts := true }
#guard precludedFromIntroducing { producedOnDay := some 40, commissionerAdmitsLate := true, cooperatedAndSubstantiallyComplied := true }
#guard !precludedFromIntroducing { producedOnDay := some 25, reasonableExtensionDaysGranted := 10 }
#guard precludedFromIntroducing { producedOnDay := some 26, reasonableExtensionDaysGranted := 10 }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- never produced, 15 days (P01 P02): records not provided within time
#guard (precludedFromIntroducing {} == true)

-- produced on day 15 of 15 (P01 P02): produced within time requested
#guard (precludedFromIntroducing {daysGiven := 15, producedOnDay := some 15} == false)

-- produced on day 16 of 15 (P01 P02): one day late
#guard (precludedFromIntroducing {daysGiven := 15, producedOnDay := some 16} == true)

-- 30 days given, produced day 30 / 31 (P01 P02): deadline is the time requested
#guard (precludedFromIntroducing {daysGiven := 30, producedOnDay := some 30} == false && precludedFromIntroducing {daysGiven := 30, producedOnDay := some 31} == true)

-- 14 days, no necessity statement (P01 P03 P04): less than 15 days applies only with determination and statement
#guard (precludedFromIntroducing {daysGiven := 14} == false)

-- 14 days with necessity statement, never produced (P03 P04): paragraph (2) applies
#guard (precludedFromIntroducing {daysGiven := 14, necessityStatementIncluded := true} == true)

-- 14 days with statement, produced day 14 (P03): timely
#guard (precludedFromIntroducing {daysGiven := 14, necessityStatementIncluded := true, producedOnDay := some 14} == false)

-- court determined not required (P06): subdivision (c) exception
#guard (precludedFromIntroducing {courtDeterminedNotRequired := true} == false)

-- court determined, short period (P03 P06): (c) applies to paragraph (2)
#guard (precludedFromIntroducing {daysGiven := 10, necessityStatementIncluded := true, courtDeterminedNotRequired := true} == false)

-- not a covered proceeding (P01): only proceedings under 558, 1197.1, 2673.1, 2673.2
#guard (precludedFromIntroducing {inCoveredProceeding := false} == false)

-- not required records (P05): only records specified in (b)
#guard (precludedFromIntroducing {recordsAreRequiredRecords := false} == false)

-- not duly served (P01 P14): requires duly served written request
#guard (precludedFromIntroducing {duly_served := false} == false)

-- inadvertent error, produced day 20 (P07 P08): corrected within 20 days
#guard (precludedFromIntroducing {daysGiven := 15, producedOnDay := some 20, inadvertentClericalError := true} == false)

-- inadvertent error, produced day 36 (P07): beyond 20 days under any counting
#guard (precludedFromIntroducing {daysGiven := 15, producedOnDay := some 36, inadvertentClericalError := true} == true)

-- inadvertent error, never produced (P07): error never corrected
#guard (precludedFromIntroducing {inadvertentClericalError := true} == true)

-- inadvertent error, short period (P03 P07): (d) does not apply to paragraph (2)
#guard (precludedFromIntroducing {daysGiven := 10, necessityStatementIncluded := true, producedOnDay := some 12, inadvertentClericalError := true} == true)

-- automatic extension, produced day 30 (P15): 15 + 15 automatic extension
#guard (precludedFromIntroducing {daysGiven := 15, producedOnDay := some 30, timelyGoodFaithMoreTimeResponse := true} == false)

-- automatic extension, produced day 31 (P15): past 30 days
#guard (precludedFromIntroducing {daysGiven := 15, producedOnDay := some 31, timelyGoodFaithMoreTimeResponse := true} == true)

-- automatic extension, short period (P03 P15): (g) only for paragraph (1)
#guard (precludedFromIntroducing {daysGiven := 10, necessityStatementIncluded := true, producedOnDay := some 12, timelyGoodFaithMoreTimeResponse := true} == true)

-- reasonable extension granted (P09 P10): time extended by 10 days
#guard (precludedFromIntroducing {daysGiven := 15, reasonableExtensionDaysGranted := 10, producedOnDay := some 25} == false && precludedFromIntroducing {daysGiven := 15, reasonableExtensionDaysGranted := 10, producedOnDay := some 26} == true)

-- commissioner admits late records (P11 P12 P13): discretionary admission after both findings
#guard (precludedFromIntroducing {daysGiven := 15, producedOnDay := some 40, cooperatedAndSubstantiallyComplied := true, goodFaithEfforts := true, commissionerAdmitsLate := true} == false)

-- commissioner admits late, short period (P03 P11): (e) applies to paragraph (2)
#guard (precludedFromIntroducing {daysGiven := 10, necessityStatementIncluded := true, producedOnDay := some 20, cooperatedAndSubstantiallyComplied := true, goodFaithEfforts := true, commissionerAdmitsLate := true} == false)

end CaliforniaLaw.LAB.S1174_1
