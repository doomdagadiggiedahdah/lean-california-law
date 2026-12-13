/-!
# Civil Code § 1788.14

Status: **passed**

## The law

Stats. 2024, Ch. 522, Sec. 7.5 (SB 1286, 2023-24 session). In force from 2025-01-01.

**P01** No debt collector shall collect or attempt to collect a covered debt by means of the following practices:

**P02** (a) Obtaining an affirmation from a debtor of a covered debt that has been discharged in bankruptcy, without clearly and conspicuously disclosing to the debtor, in writing, at the time the affirmation is sought, the fact that the debtor is not legally obligated to make an
affirmation.

**P03** (b) Collecting or attempting to collect from the debtor the whole or any part of the debt collector’s fee or charge for services rendered, or other expense incurred by the debt collector in the collection of the covered debt, except as permitted by law.

**P04** (c) Initiating communications, other than statements of account, with the debtor with regard to the covered debt, when the debt collector has been previously notified in writing by the debtor’s attorney that the debtor is
represented by the attorney with respect to the
covered debt and the notice includes the attorney’s name and address and a request by the attorney that all communications regarding the covered debt be addressed to the attorney, unless the attorney fails to answer correspondence, return telephone calls, or discuss the obligation in question.

**P05** This subdivision shall not apply if prior approval has been obtained from the debtor’s attorney, or if the communication is a response in the ordinary course of business to a debtor’s inquiry.

**P06** (d) Sending a written communication to a debtor in an attempt to collect a time-barred debt without providing the debtor with one of the following written notices:

**P07** (1) If the debt is not past the date for obsolescence set forth in Section 605(a) of the federal Fair Credit Reporting Act (15 U.S.C.

**P08** Sec. 1681c), the following notice shall be included in the first written communication provided to the debtor after the debt has become time-barred:
“The law limits how long you can be sued on a debt.

**P09** Because of the age of your debt, we will not sue you for it.

**P10** If you do not pay the debt, [insert name of debt collector] may [continue to] report it to the credit reporting agencies as unpaid for as long as the law permits this reporting.”

**P11** (2) If the debt is past the date for obsolescence set forth in Section 605(a) of the federal Fair Credit Reporting Act (15 U.S.C.

**P12** Sec. 1681c), the following notice shall be included in the first written communication provided to the debtor after the date for obsolescence:
“The law
limits how long you can be sued on a debt.

**P13** Because of the age of your debt, we will not sue you for it, and we will not report it to any credit reporting agency.”

**P14** (e) Collecting consumer debt that originated with a hospital licensed pursuant to subdivision (a) of Section 1250 of the Health and Safety Code without including in the first written communication to the debtor a copy of the notice required pursuant to subdivision (e) of Section 127425 of the Health and Safety Code and a statement that the debt collector will wait at least 180 days from the date the debtor was initially billed for the hospital services that are the basis of the debt before filing a lawsuit against the debtor.

**P15** (f) For purposes of this section, “first written
communication” means the first communication sent to the debtor in writing or by facsimile, email, or other similar means.
-/

/-!
## Choices made where the text is open

- (c): "unless the attorney fails to answer..." is read as attaching to the whole prohibition; the P05 exceptions (prior approval, response to inquiry) are likewise exceptions to the whole prohibition. Whether "initiating" is satisfied is left to the act facts.
- (d): the notice is required only in the first qualifying written communication; a later written communication without the notice is read as not prohibited. Please confirm, since the lead-in says "sending a written communication ... without providing" the notice.
- (e): likewise only the first written communication is checked; both the notice copy and the 180-day statement are needed ("and").
- (d)/(e): an act is counted as prohibited only if it is itself the first qualifying communication lacking the content; the header offers no fact for a collector who never sends a compliant first communication.
- (b): "except as permitted by law" is a single yes/no from the header; what the law permits is not decided here.
- P15 (definition of first written communication) is applied only through the header's boolean facts.
- A time-barred written communication that is not the first qualifying one and lacks the notice: (d) says notice goes in the first communication, but whether a later letter is itself prohibited depends on whether the first had it; left out.
- A hospital-debt act that is not the first written communication and lacks the items: same issue; left out.
-/

/-!
## Points a checker marked as unclear or missing

- For (d) and (e), the code flags only the first qualifying written communication that lacks the notice. A later communication is not flagged even if the first one omitted the notice. The text puts the notice duty on the first written communication, so this is a fair reading.
- For a later communication, the code cannot record whether the earlier first written communication included the required notice.
-/

namespace CaliforniaLaw.CIV.S1788_14

/-- Which practice is attempted (P02-P14). -/
inductive Practice where
  /-- P02 (a): obtaining an affirmation of a debt discharged in bankruptcy. -/
  | affirmationOfDischargedDebt
  /-- P03 (b): collecting the collector's own fees, charges or expenses from the debtor. -/
  | collectingCollectorFees
  /-- P04-P05 (c): initiating communication (other than statements of account) with a represented debtor. -/
  | communicatingWithRepresentedDebtor
  /-- P06-P13 (d): written communication to collect a time-barred debt. -/
  | timeBarredWrittenCommunication
  /-- P14 (e): collecting consumer debt that originated with a licensed hospital. -/
  | hospitalDebtCollection
  deriving DecidableEq, Repr

/-- One collection act toward a debtor on a covered debt. -/
structure Act where
  /-- Which practice the act is. -/
  practice : Practice := Practice.affirmationOfDischargedDebt
  /-- P01: the act is part of collecting or attempting to collect a covered debt by a debt collector. -/
  isCollectionByDebtCollector : Bool := true
  /-- P02 (a): the written disclosure that the debtor is not legally obligated to make an affirmation was clearly and conspicuously given when the affirmation was sought. -/
  noObligationDisclosureGiven : Bool := false
  /-- P03 (b): the collection of the fee or expense is permitted by law. -/
  permittedByLaw : Bool := false
  /-- P04 (c): the collector was previously notified in writing by the debtor's attorney of representation, including attorney name and address and a request that communications go to the attorney. -/
  attorneyNoticeReceived : Bool := false
  /-- P04 (c): the attorney fails to answer correspondence, return calls, or discuss the obligation. -/
  attorneyUnresponsive : Bool := false
  /-- P05 (c): prior approval was obtained from the debtor's attorney. -/
  attorneyApproved : Bool := false
  /-- P05 (c): the communication is a response in the ordinary course of business to a debtor's inquiry. -/
  responseToDebtorInquiry : Bool := false
  /-- P04 (c): the communication is only a statement of account. -/
  isStatementOfAccount : Bool := false
  /-- P07-P13 (d): the debt is past the date for obsolescence under Section 605(a) of the federal Fair Credit Reporting Act. -/
  pastObsolescenceDate : Bool := false
  /-- P08-P13 (d): the act is the first written communication after the debt became time-barred (if not past obsolescence) or after the obsolescence date (if past). -/
  isFirstQualifyingWrittenCommunication : Bool := true
  /-- P08-P13 (d): the correct required notice text for that situation is included. -/
  requiredTimeBarredNoticeIncluded : Bool := false
  /-- P14 (e): the act is the first written communication (P15: sent in writing, or by fax, email or similar means). -/
  isFirstWrittenCommunication : Bool := true
  /-- P14 (e): that first written communication includes a copy of the notice required by Health and Safety Code 127425(e). -/
  includesHospitalNoticeCopy : Bool := false
  /-- P14 (e): that first written communication states the collector will wait at least 180 days from the initial billing before suing. -/
  includes180DayStatement : Bool := false
  deriving DecidableEq, Repr

/-- Facts: a debt collector's acts on a covered debt (whether the debt is a covered debt is assumed; the term is defined elsewhere). -/
structure Case where
  /-- The acts made. -/
  acts : List Act := []
  deriving DecidableEq, Repr

/- Helper: whether one act is a prohibited practice.
   P01: "No debt collector shall collect or attempt to collect a covered debt by means of the following practices"
   (a) affirmation "without clearly and conspicuously disclosing ... in writing";
   (b) fees "except as permitted by law";
   (c) initiating communications, "other than statements of account", after attorney notice, "unless the attorney
       fails to answer ..."; "shall not apply if prior approval ... or if the communication is a response in the
       ordinary course of business to a debtor's inquiry";
   (d) written communication on time-barred debt "without providing" the notice in the first communication;
   (e) hospital debt "without including in the first written communication" the notice and 180-day statement. -/
def isProhibited (a : Act) : Bool :=
  a.isCollectionByDebtCollector &&
  match a.practice with
  | Practice.affirmationOfDischargedDebt => !a.noObligationDisclosureGiven
  | Practice.collectingCollectorFees => !a.permittedByLaw
  | Practice.communicatingWithRepresentedDebtor =>
      a.attorneyNoticeReceived && !a.isStatementOfAccount && !a.attorneyUnresponsive &&
      !a.attorneyApproved && !a.responseToDebtorInquiry
  | Practice.timeBarredWrittenCommunication =>
      a.isFirstQualifyingWrittenCommunication && !a.requiredTimeBarredNoticeIncluded
  | Practice.hospitalDebtCollection =>
      a.isFirstWrittenCommunication && !(a.includesHospitalNoticeCopy && a.includes180DayStatement)

/-- Number of acts in the case that are prohibited practices under (a)-(e) (P01-P15). Counts each act once. Does NOT cover other law or remedies. -/
def prohibitedActCount (c : Case) : Nat :=
  (c.acts.filter isProhibited).length

#guard prohibitedActCount {} == 0
#guard prohibitedActCount { acts := [{}] } == 1
#guard prohibitedActCount { acts := [{ noObligationDisclosureGiven := true }] } == 0
#guard prohibitedActCount { acts := [{ practice := Practice.collectingCollectorFees }] } == 1
#guard prohibitedActCount { acts := [{ practice := Practice.collectingCollectorFees, permittedByLaw := true }] } == 0
#guard prohibitedActCount { acts := [{ practice := Practice.communicatingWithRepresentedDebtor, attorneyNoticeReceived := true }] } == 1
#guard prohibitedActCount { acts := [{ practice := Practice.communicatingWithRepresentedDebtor, attorneyNoticeReceived := true, isStatementOfAccount := true }] } == 0
#guard prohibitedActCount { acts := [{ practice := Practice.communicatingWithRepresentedDebtor, attorneyNoticeReceived := true, attorneyUnresponsive := true }] } == 0
#guard prohibitedActCount { acts := [{ practice := Practice.communicatingWithRepresentedDebtor, attorneyNoticeReceived := true, attorneyApproved := true }] } == 0
#guard prohibitedActCount { acts := [{ practice := Practice.communicatingWithRepresentedDebtor, attorneyNoticeReceived := true, responseToDebtorInquiry := true }] } == 0
#guard prohibitedActCount { acts := [{ practice := Practice.communicatingWithRepresentedDebtor }] } == 0
#guard prohibitedActCount { acts := [{ practice := Practice.timeBarredWrittenCommunication }] } == 1
#guard prohibitedActCount { acts := [{ practice := Practice.timeBarredWrittenCommunication, requiredTimeBarredNoticeIncluded := true }] } == 0
#guard prohibitedActCount { acts := [{ practice := Practice.timeBarredWrittenCommunication, isFirstQualifyingWrittenCommunication := false }] } == 0
#guard prohibitedActCount { acts := [{ practice := Practice.hospitalDebtCollection, includesHospitalNoticeCopy := true }] } == 1
#guard prohibitedActCount { acts := [{ practice := Practice.hospitalDebtCollection, includesHospitalNoticeCopy := true, includes180DayStatement := true }] } == 0
#guard prohibitedActCount { acts := [{ isCollectionByDebtCollector := false }] } == 0
#guard prohibitedActCount { acts := [{}, { practice := Practice.collectingCollectorFees }, { practice := Practice.collectingCollectorFees, permittedByLaw := true }] } == 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no acts (P01): nothing done
#guard (prohibitedActCount {acts := []} == 0)

-- affirmation without disclosure (P02): (a) no disclosure
#guard (prohibitedActCount {acts := [{practice := Practice.affirmationOfDischargedDebt}]} == 1)

-- affirmation with disclosure (P02): (a) disclosure given
#guard (prohibitedActCount {acts := [{practice := Practice.affirmationOfDischargedDebt, noObligationDisclosureGiven := true}]} == 0)

-- collector fees not permitted (P03): (b)
#guard (prohibitedActCount {acts := [{practice := Practice.collectingCollectorFees}]} == 1)

-- collector fees permitted by law (P03): (b) except as permitted by law
#guard (prohibitedActCount {acts := [{practice := Practice.collectingCollectorFees, permittedByLaw := true}]} == 0)

-- contact represented debtor after notice (P04): (c)
#guard (prohibitedActCount {acts := [{practice := Practice.communicatingWithRepresentedDebtor, attorneyNoticeReceived := true}]} == 1)

-- contact debtor, no attorney notice (P04): (c) needs prior written attorney notice
#guard (prohibitedActCount {acts := [{practice := Practice.communicatingWithRepresentedDebtor}]} == 0)

-- statement of account to represented debtor (P04): statements of account excluded
#guard (prohibitedActCount {acts := [{practice := Practice.communicatingWithRepresentedDebtor, attorneyNoticeReceived := true, isStatementOfAccount := true}]} == 0)

-- attorney unresponsive (P04): unless attorney fails to answer
#guard (prohibitedActCount {acts := [{practice := Practice.communicatingWithRepresentedDebtor, attorneyNoticeReceived := true, attorneyUnresponsive := true}]} == 0)

-- attorney approved (P05): prior approval
#guard (prohibitedActCount {acts := [{practice := Practice.communicatingWithRepresentedDebtor, attorneyNoticeReceived := true, attorneyApproved := true}]} == 0)

-- response to debtor inquiry (P05): ordinary-course response
#guard (prohibitedActCount {acts := [{practice := Practice.communicatingWithRepresentedDebtor, attorneyNoticeReceived := true, responseToDebtorInquiry := true}]} == 0)

-- time-barred, first letter, no notice (P06 P07 P08): (d)(1) notice missing
#guard (prohibitedActCount {acts := [{practice := Practice.timeBarredWrittenCommunication}]} == 1)

-- time-barred, first letter, notice included (P06 P08): notice given
#guard (prohibitedActCount {acts := [{practice := Practice.timeBarredWrittenCommunication, requiredTimeBarredNoticeIncluded := true}]} == 0)

-- past obsolescence, first letter, no notice (P11 P12 P13): (d)(2) notice missing
#guard (prohibitedActCount {acts := [{practice := Practice.timeBarredWrittenCommunication, pastObsolescenceDate := true}]} == 1)

-- past obsolescence, notice included (P11 P12 P13): (d)(2) notice given
#guard (prohibitedActCount {acts := [{practice := Practice.timeBarredWrittenCommunication, pastObsolescenceDate := true, requiredTimeBarredNoticeIncluded := true}]} == 0)

-- hospital debt, first letter missing both (P14 P15): (e)
#guard (prohibitedActCount {acts := [{practice := Practice.hospitalDebtCollection}]} == 1)

-- hospital debt, both included (P14): (e) satisfied
#guard (prohibitedActCount {acts := [{practice := Practice.hospitalDebtCollection, includesHospitalNoticeCopy := true, includes180DayStatement := true}]} == 0)

-- hospital debt, no 180-day statement (P14): both items needed
#guard (prohibitedActCount {acts := [{practice := Practice.hospitalDebtCollection, includesHospitalNoticeCopy := true}]} == 1)

-- hospital debt, no notice copy (P14): both items needed
#guard (prohibitedActCount {acts := [{practice := Practice.hospitalDebtCollection, includes180DayStatement := true}]} == 1)

-- not collection by debt collector (P01): applies only to debt collectors collecting covered debt
#guard (prohibitedActCount {acts := [{practice := Practice.collectingCollectorFees, isCollectionByDebtCollector := false}]} == 0)

-- mixed three acts (P02 P03 P14): fees 1 + disclosed affirmation 0 + hospital 1
#guard (prohibitedActCount {acts := [{practice := Practice.collectingCollectorFees}, {practice := Practice.affirmationOfDischargedDebt, noObligationDisclosureGiven := true}, {practice := Practice.hospitalDebtCollection}]} == 2)

-- two identical prohibited acts (P03): each act counted
#guard (prohibitedActCount {acts := [{practice := Practice.collectingCollectorFees}, {practice := Practice.collectingCollectorFees}]} == 2)

end CaliforniaLaw.CIV.S1788_14
