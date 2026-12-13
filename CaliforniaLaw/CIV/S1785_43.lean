/-!
# Civil Code § 1785.43

Status: **passed**

## The law

Stats. 1992, Ch. 101, Sec. 1 (SB 652, 1991-92 session). In force from 1993-01-01.

**P01** (a) Commercial credit reporting agencies may protect the identity of sources of information to be used in commercial credit reports.

**P02** (b) Upon the request of a representative of the subject of a report, the commercial credit reporting agency shall provide one printed copy of the subject’s commercial credit report in a format routinely made available to third parties, at a cost no greater than the cost usually charged to third parties.

**P03** (c) In the event that the subject of a commercial credit report believes the report contains an inaccurate statement of fact, a representative of the subject of the report may, within 30 days of receipt of the report pursuant to subdivision (b), file with the commercial credit reporting agency a written summary statement of not more than 50 words identifying the particular statement of fact that is disputed, and indicating the nature of the disagreement with the statement in the report.

**P04** Within 30 days of receipt of a subject’s summary statement of disagreement, the commercial credit reporting agency shall either delete the disputed item of information from the report, or include in the report an indication that the subject’s summary statement of disagreement will be provided upon request.
-/

/-!
## Choices made where the text is open

- "Within 30 days of receipt" is read as inclusive: day 30 after receipt is still timely, and a filing before receipt is not timely. Please confirm.
- P04's 30 days run from the day the summary is filed (receipt by the agency is taken to be the filing day). Please confirm.
- P04's deadline is given only for a summary valid under P03. Is the agency still bound if the summary is late or over 50 words?
- Does the 50-word limit have a counting rule, such as how hyphenated terms or numbers are counted?
- A summary filed before the day the report was received: whether "within 30 days of receipt" covers it is not stated.
- A summary of 0 words: whether it can "identify" the disputed statement is not settled by the word limit alone.
-/

/-!
## Points a checker marked as unclear or missing

- The code treats the day of filing as the day the agency received the summary (P04) and counts 'within 30 days' as inclusive of day 30. Both are fair readings.
- summaryIdentifiesDispute combines the subject's belief that the report is inaccurate with the statement's content requirements (P03). That is acceptable.
- No fact for whether the request (P02) or filing (P03) is made by a representative of the subject, or whether the statement is written; these conditions cannot change the computed answers.
- P04's choice between deleting the item or noting the statement is available is not modeled; only the deadline is computed. P01 (source protection is optional) is not modeled.
-/

namespace CaliforniaLaw.CIV.S1785_43

/-- Facts about a subject's commercial credit report (CIV 1785.43). Days are day numbers on one shared calendar count; money in cents. -/
structure Case where
  /-- P02: the cost in cents the agency usually charges third parties for the same report format. -/
  thirdPartyChargeCents : Nat := 0
  /-- P03: day the subject's representative received the report under subdivision (b). -/
  reportReceivedDay : Nat := 0
  /-- P03: day the written summary statement of disagreement was filed, if any. -/
  summaryFiledDay : Option Nat := none
  /-- P03: number of words in the summary statement. -/
  summaryWords : Nat := 0
  /-- P03: the subject believes the report contains an inaccurate statement of fact, and the summary identifies the disputed statement and the nature of the disagreement. -/
  summaryIdentifiesDispute : Bool := true
  deriving DecidableEq, Repr

/-- P02: the most the agency may charge, in cents, for one printed copy to the subject's representative. -/
-- "at a cost no greater than the cost usually charged to third parties."
def maxCopyChargeCents (c : Case) : Nat :=
  c.thirdPartyChargeCents

/-- P03: whether the summary statement is valid and timely (filed within 30 days of receipt, 50 words or fewer, identifying the dispute). 1 = yes, 0 = no. -/
-- "within 30 days of receipt of the report ... a written summary statement of not more
-- than 50 words identifying the particular statement of fact that is disputed"
-- Reading: filed on a day from receipt day up to receipt day + 30 inclusive.
def summaryValid (c : Case) : Nat :=
  match c.summaryFiledDay with
  | none => 0
  | some d =>
    if c.reportReceivedDay ≤ d && d ≤ c.reportReceivedDay + 30
        && c.summaryWords ≤ 50 && c.summaryIdentifiesDispute then 1 else 0

/-- P04: the last day by which the agency must delete the disputed item or note that the summary is available on request (30 days after summaryFiledDay); `none` if no valid summary was filed. -/
-- "Within 30 days of receipt of a subject's summary statement of disagreement, the
-- commercial credit reporting agency shall either delete the disputed item ..."
-- Reading: receipt of the summary = the filing day.
def agencyActionDeadlineDay (c : Case) : Option Nat :=
  match c.summaryFiledDay with
  | none => none
  | some d => if summaryValid c = 1 then some (d + 30) else none

#guard maxCopyChargeCents { thirdPartyChargeCents := 1500 } == 1500
#guard maxCopyChargeCents {} == 0
#guard summaryValid { reportReceivedDay := 100, summaryFiledDay := some 130, summaryWords := 50 } == 1
#guard summaryValid { reportReceivedDay := 100, summaryFiledDay := some 131, summaryWords := 50 } == 0
#guard summaryValid { reportReceivedDay := 100, summaryFiledDay := some 130, summaryWords := 51 } == 0
#guard summaryValid { reportReceivedDay := 100, summaryFiledDay := some 100, summaryWords := 49 } == 1
#guard summaryValid { reportReceivedDay := 100, summaryFiledDay := some 99, summaryWords := 10 } == 0
#guard summaryValid { reportReceivedDay := 100, summaryFiledDay := some 110, summaryWords := 10, summaryIdentifiesDispute := false } == 0
#guard summaryValid { reportReceivedDay := 100 } == 0
#guard agencyActionDeadlineDay { reportReceivedDay := 100, summaryFiledDay := some 130, summaryWords := 50 } == some 160
#guard agencyActionDeadlineDay { reportReceivedDay := 100, summaryFiledDay := some 131 } == none
#guard agencyActionDeadlineDay {} == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- copy charge equals third-party charge (P02): cost no greater than the cost usually charged to third parties
#guard (maxCopyChargeCents {thirdPartyChargeCents := 1500} == 1500)

-- copy charge zero when third parties pay zero (P02): no greater than third-party cost of 0
#guard (maxCopyChargeCents {thirdPartyChargeCents := 0} == 0)

-- filed exactly day 30, 50 words (P03): within 30 days of receipt and not more than 50 words
#guard (summaryValid {reportReceivedDay := 100, summaryFiledDay := some 130, summaryWords := 50, summaryIdentifiesDispute := true} == 1)

-- filed day 31 (P03): beyond 30 days of receipt
#guard (summaryValid {reportReceivedDay := 100, summaryFiledDay := some 131, summaryWords := 40, summaryIdentifiesDispute := true} == 0)

-- filed day 29 (P03): within 30 days
#guard (summaryValid {reportReceivedDay := 100, summaryFiledDay := some 129, summaryWords := 40, summaryIdentifiesDispute := true} == 1)

-- 51 words (P03): more than 50 words
#guard (summaryValid {reportReceivedDay := 100, summaryFiledDay := some 110, summaryWords := 51, summaryIdentifiesDispute := true} == 0)

-- 49 words same day (P03): within 30 days, under 50 words
#guard (summaryValid {reportReceivedDay := 100, summaryFiledDay := some 100, summaryWords := 49, summaryIdentifiesDispute := true} == 1)

-- no summary filed (P03): nothing filed
#guard (summaryValid {reportReceivedDay := 100, summaryFiledDay := none, summaryWords := 20, summaryIdentifiesDispute := true} == 0)

-- summary does not identify dispute (P03): must identify the disputed statement and nature of disagreement
#guard (summaryValid {reportReceivedDay := 100, summaryFiledDay := some 110, summaryWords := 20, summaryIdentifiesDispute := false} == 0)

-- late and too long (P03): both limits exceeded
#guard (summaryValid {reportReceivedDay := 100, summaryFiledDay := some 131, summaryWords := 51, summaryIdentifiesDispute := true} == 0)

-- deadline 30 days after filing (P03 P04): 120 + 30 = 150
#guard (agencyActionDeadlineDay {reportReceivedDay := 100, summaryFiledDay := some 120, summaryWords := 30, summaryIdentifiesDispute := true} == some 150)

-- deadline when filed on last day with 50 words (P03 P04): valid summary; 130 + 30 = 160
#guard (agencyActionDeadlineDay {reportReceivedDay := 100, summaryFiledDay := some 130, summaryWords := 50, summaryIdentifiesDispute := true} == some 160)

-- no deadline when filed late (P03 P04): summary not timely
#guard (agencyActionDeadlineDay {reportReceivedDay := 100, summaryFiledDay := some 131, summaryWords := 30, summaryIdentifiesDispute := true} == (none : Option Nat))

-- no deadline when 51 words (P03 P04): summary too long
#guard (agencyActionDeadlineDay {reportReceivedDay := 100, summaryFiledDay := some 110, summaryWords := 51, summaryIdentifiesDispute := true} == (none : Option Nat))

-- no deadline when nothing filed (P04): no summary
#guard (agencyActionDeadlineDay {reportReceivedDay := 100, summaryFiledDay := none} == (none : Option Nat))

-- no deadline when dispute not identified (P03 P04): summary invalid
#guard (agencyActionDeadlineDay {reportReceivedDay := 100, summaryFiledDay := some 110, summaryWords := 30, summaryIdentifiesDispute := false} == (none : Option Nat))

end CaliforniaLaw.CIV.S1785_43
