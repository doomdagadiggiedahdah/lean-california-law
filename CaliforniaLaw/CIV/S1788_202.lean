/-!
# Civil Code § 1788.202

Status: **passed**

## The law

Stats. 2021, Ch. 559, Sec. 1 (AB 424, 2021-22 session). In force from 2022-07-01.

**P01** (a) A private education lender or a private education loan collector shall not make any written statement to a debtor in an attempt to collect a private education loan unless the private education lender or private education loan collector possesses the following information:

**P02** (1) The name of the owner of the private education loan.

**P03** (2) The creditor’s name at the time of default, if applicable.

**P04** (3) The creditor’s account number used to identify the private education loan at the time of default, if the original creditor used an account number to
identify the private education loan at the time of default.

**P05** (4) The amount due at default.

**P06** (5) An itemization of interest, if any, that has accrued on the private education loan.

**P07** (6) An itemization of fees, if any, claimed to be owed on the private education loan and whether those fees were imposed by the original creditor or any subsequent owners of the private education loan.

**P08** (7) The date that the private education loan was incurred.

**P09** (8) The date of the first partial payment or the first day that a payment was missed, whichever is earlier, that precipitated default.

**P10** (9) The date and amount of the last payment, if applicable.

**P11** (10) Any payments, settlement, or financial remuneration of any kind paid to the creditor by a guarantor, surety, or other party not obligated on the loan as compensation under a separate contract that provides coverage for financial losses incurred as a result of default, if applicable.

**P12** (11) The names of all persons or entities that owned the private education loan after the time of default, if applicable, and the date of each sale or transfer.

**P13** (12) A copy of the self-certification form and any other “needs analysis” conducted by the original creditor prior to origination of the loan.

**P14** (13) Documentation establishing that the creditor is the owner of the specific individual private education loan at issue.

**P15** If the private education loan was assigned more than once, the creditor shall possess each assignment or other writing evidencing the transfer of ownership of the specific individual private education loan to establish an unbroken chain of ownership, beginning with the original creditor to the first subsequent creditor and each additional creditor.

**P16** Each assignment or other writing evidencing transfer of ownership or the right to collect shall contain the original creditor’s account number (redacted for security purposes to show only the last four
digits) of the private education loan purchased or otherwise assigned, the date of purchase and assignment, and shall clearly show the borrower’s correct name associated with the original account number.

**P17** The assignment or other writing attached shall be that by which the creditor or other assignee acquired the private education loan, not a document prepared for litigation.

**P18** (14) A copy of all pages of the contract, application, or other documents evidencing the debtor’s liability for the private education loan, stating all terms and conditions applicable to the private education loan.

**P19** (15) A list of all
collection attempts made in the last 12 months, including date and time of all calls and written communications.

**P20** (16) A statement as to whether the creditor is willing to renegotiate the terms of the private student loan.

**P21** (17) Copies of all written settlement communications made in the last 12 months, or, in the alternative, a statement that the creditor has not attempted to settle or otherwise renegotiate the debt prior to suit.

**P22** (18) A statement as to whether the private education loan is eligible for an income-based repayment plan.

**P23** (b) (1) In
addition to any other information required under applicable federal or state law, a private education lender or private education loan collector shall provide the information set forth in subdivision (a) in the first written collection communication with a debtor after the first of either of the following:

**P24** (A) Default and acceleration.

**P25** (B) A period of 12 consecutive months of default.

**P26** (2) A private education lender or private education loan collector shall provide the information set forth in subdivision (a) to the debtor upon the debtor’s request if both of the following are true:

**P27** (A) An event described in subparagraph (A) or (B) of paragraph (1) has occurred.

**P28** (B) The debtor has not requested or received the information set forth in subdivision (a) within the previous 12 months.
-/

/-!
## Choices made where the text is open

- P15-P17: the chain, required details and acquisition-document duties are read as applying only when the loan was assigned more than once (as the header's description says). P16 and P17 speak of "each assignment" and could also apply when it was assigned just once. Which is right?
- P01-P22: an item marked notApplicable is accepted for every item, not only those the section qualifies with "if applicable" or "if any". Should a mandatory item marked notApplicable instead count as missing?
- P01: the rule treats a statement as blocked if any one of the 18 items is missing, and says nothing about the lender who does not possess an item that is "not applicable" in only part (e.g. fees imposed by one owner but not another).
- P23: "after the first of either" the two events is read as: either event having occurred is enough to start the first-communication duty. The header holds only a flag for whether this is the first written communication after the trigger.
- P24-P28: the 12-month request window is a single yes/no fact in the header; it is not computed from dates.
- Whether P16 (details in each assignment) and P17 (acquisition document, not litigation document) apply when the loan was assigned only once; their text says "each assignment" without limiting to multiple assignments.
- Items not marked "if applicable"/"if any" (e.g. owner name, contract copy) set to notApplicable: the section gives no exception, so the result depends on how the function treats an impossible status.
-/

/-!
## Points a checker marked as unclear or missing

- P16 ('Each assignment or other writing evidencing transfer of ownership or the right to collect shall contain ...') and P17 are worded generally. They could apply to a creditor holding a single assignment. The code checks them only when the loan was assigned more than once, following P15's placement. That is a fair structural reading but not the only one.
- P21 is satisfied by settlement copies or a statement of no settlement attempt; the code collapses this into one Item. That is fine.
- P16 and P17 ('Each assignment or other writing ... shall contain ...'; 'shall be that by which the creditor ... acquired') could apply to an assignment even when the loan was assigned only once. The code enforces them only when assignedMoreThanOnce, tying them to P15's chain. That is a fair reading, given where they sit.
- Whether P09's 'whichever is earlier' date was correctly identified is folded into the one item status.
-/

namespace CaliforniaLaw.CIV.S1788_202

/-- Status of one required item of information held by the lender or collector (P01-P22). -/
inductive Item where
  /-- The lender/collector possesses the information. -/
  | possessed
  /-- The lender/collector does not possess it, though it applies. -/
  | missing
  /-- The item does not apply to this loan (only for items the section says "if applicable" / "if any"). -/
  | notApplicable
  deriving DecidableEq, Repr

/-- The facts of one private education loan collection situation. -/
structure Case where
  /-- P01: the person acting is a private education lender or private education loan collector. -/
  isLenderOrCollector : Bool := true
  /-- P01: the communication is a written statement to a debtor in an attempt to collect a private education loan. -/
  isWrittenCollectionStatement : Bool := true
  /-- P02 (1): name of the owner of the loan. -/
  ownerName : Item := .possessed
  /-- P03 (2): creditor's name at default, if applicable. -/
  creditorNameAtDefault : Item := .possessed
  /-- P04 (3): creditor's account number at default (notApplicable if the original creditor used none). -/
  accountNumberAtDefault : Item := .possessed
  /-- P05 (4): amount due at default. -/
  amountDueAtDefault : Item := .possessed
  /-- P06 (5): itemization of accrued interest, if any (notApplicable if no interest). -/
  interestItemization : Item := .possessed
  /-- P07 (6): itemization of fees claimed, and whether imposed by original creditor or later owners (notApplicable if no fees). -/
  feesItemization : Item := .possessed
  /-- P08 (7): date the loan was incurred. -/
  dateIncurred : Item := .possessed
  /-- P09 (8): date of first partial payment or first missed payment, whichever is earlier, that precipitated default. -/
  dateOfFirstPaymentEvent : Item := .possessed
  /-- P10 (9): date and amount of last payment, if applicable. -/
  lastPayment : Item := .possessed
  /-- P11 (10): payments by a guarantor, surety or other non-obligated party to the creditor, if applicable. -/
  guarantorPayments : Item := .possessed
  /-- P12 (11): names of all owners after default and date of each sale/transfer, if applicable. -/
  ownersAfterDefault : Item := .possessed
  /-- P13 (12): copy of self-certification form and any other "needs analysis" by the original creditor before origination. -/
  selfCertAndNeedsAnalysis : Item := .possessed
  /-- P14 (13): documentation that the creditor owns this specific loan. -/
  ownershipDocumentation : Item := .possessed
  /-- P15: the loan was assigned more than once. -/
  assignedMoreThanOnce : Bool := false
  /-- P15: the creditor has every assignment or writing forming an unbroken chain from the original creditor. Matters only if assigned more than once. -/
  hasUnbrokenChainOfAssignments : Bool := true
  /-- P16: each assignment/writing shows the original account number (last four digits only), date of purchase and assignment, and the borrower's correct name. -/
  assignmentsShowRequiredDetails : Bool := true
  /-- P17: the assignment held is the one by which the creditor acquired the loan, not a document prepared for litigation. -/
  assignmentIsAcquisitionDocument : Bool := true
  /-- P18 (14): copy of all pages of the contract/application/documents showing the debtor's liability and all terms. -/
  contractCopy : Item := .possessed
  /-- P19 (15): list of all collection attempts in the last 12 months, with date and time of all calls and written communications. -/
  collectionAttemptsList : Item := .possessed
  /-- P20 (16): statement whether the creditor is willing to renegotiate. -/
  renegotiationStatement : Item := .possessed
  /-- P21 (17): copies of written settlement communications in the last 12 months, or a statement that no settlement was attempted before suit. -/
  settlementCommunicationsOrStatement : Item := .possessed
  /-- P22 (18): statement whether the loan is eligible for an income-based repayment plan. -/
  incomeBasedEligibilityStatement : Item := .possessed
  /-- P24 (b)(1)(A): default and acceleration has occurred. -/
  defaultAndAcceleration : Bool := false
  /-- P25 (b)(1)(B): a period of 12 consecutive months of default has occurred. -/
  twelveMonthsDefault : Bool := false
  /-- P23: this is the first written collection communication with the debtor after the first of the two triggering events. -/
  isFirstWrittenCommunicationAfterTrigger : Bool := false
  /-- P26: the debtor has requested the information. -/
  debtorRequested : Bool := false
  /-- P28 (b)(2)(B): the debtor requested or received the (a) information within the previous 12 months. -/
  requestedOrReceivedWithin12Months : Bool := false
  deriving DecidableEq, Repr

/-- Helper: an item is fine unless it applies and is missing. -/
def itemOk (i : Item) : Bool :=
  match i with
  | Item.missing => false
  | _ => true

/-- Helper: an item with no "if applicable"/"if any" qualifier in the text must be possessed; notApplicable does not satisfy it. -/
def itemPossessed (i : Item) : Bool :=
  match i with
  | Item.possessed => true
  | _ => false

/-- Whether the lender/collector may make the written collection statement, i.e. it possesses everything subdivision (a) requires
(each item possessed or not applicable; if assigned more than once, unbroken chain, required details, and acquisition document).
True if the statement is not a covered collection statement. Does NOT cover whether the information must be delivered. -/
/- "A private education lender or a private education loan collector shall not make any written statement to a debtor in an attempt to collect a private education loan unless [it] possesses the following information: (1)...(18)"
   "If the private education loan was assigned more than once, the creditor shall possess each assignment ... to establish an unbroken chain of ownership"; each assignment shall contain the account number (last four digits), date, borrower's name; it shall be the acquisition document, "not a document prepared for litigation."
   Only items (2),(3),(5),(6),(9),(10),(11) carry "if applicable"/"if any", so only they may be notApplicable.
   Reading (following the header): the chain, details and acquisition-document conditions apply only when assigned more than once. -/
def maySendWrittenStatement (c : Case) : Bool :=
  if c.isLenderOrCollector && c.isWrittenCollectionStatement then
    -- Items with "if applicable" / "if any" / "if ... used": (2),(3),(5),(6),(9),(10),(11)
    [c.creditorNameAtDefault, c.accountNumberAtDefault, c.interestItemization, c.feesItemization,
     c.lastPayment, c.guarantorPayments, c.ownersAfterDefault].all itemOk
    -- Items with no such qualifier must be possessed: (1),(4),(7),(8),(12),(13),(14),(15),(16),(17),(18)
    && [c.ownerName, c.amountDueAtDefault, c.dateIncurred, c.dateOfFirstPaymentEvent,
        c.selfCertAndNeedsAnalysis, c.ownershipDocumentation, c.contractCopy, c.collectionAttemptsList,
        c.renegotiationStatement, c.settlementCommunicationsOrStatement,
        c.incomeBasedEligibilityStatement].all itemPossessed
    && (!c.assignedMoreThanOnce ||
        (c.hasUnbrokenChainOfAssignments && c.assignmentsShowRequiredDetails && c.assignmentIsAcquisitionDocument))
  else true

/-- Whether the information in subdivision (a) must be provided in the communication at hand under (b)(1):
the trigger occurred and this is the first written collection communication after it. Does NOT cover the on-request duty. -/
/- "(b)(1) ... shall provide the information set forth in subdivision (a) in the first written collection communication with a debtor after the first of either of the following: (A) Default and acceleration. (B) A period of 12 consecutive months of default." -/
def mustProvideInFirstCommunication (c : Case) : Bool :=
  (c.defaultAndAcceleration || c.twelveMonthsDefault) && c.isFirstWrittenCommunicationAfterTrigger

/-- Whether the information must be provided on the debtor's request under (b)(2): trigger occurred, debtor requested,
and the debtor has not requested or received it within the previous 12 months. -/
/- "(2) ... shall provide the information ... upon the debtor's request if both of the following are true: (A) An event described in (1)(A) or (B) has occurred. (B) The debtor has not requested or received the information ... within the previous 12 months." -/
def mustProvideOnRequest (c : Case) : Bool :=
  (c.defaultAndAcceleration || c.twelveMonthsDefault) && c.debtorRequested && !c.requestedOrReceivedWithin12Months

#guard maySendWrittenStatement { } == true
#guard maySendWrittenStatement { ownerName := Item.missing } == false
#guard maySendWrittenStatement { interestItemization := Item.notApplicable } == true
#guard maySendWrittenStatement { ownerName := Item.notApplicable } == false
#guard maySendWrittenStatement { amountDueAtDefault := Item.notApplicable } == false
#guard maySendWrittenStatement { creditorNameAtDefault := Item.notApplicable, lastPayment := Item.notApplicable } == true
#guard maySendWrittenStatement { creditorNameAtDefault := Item.missing } == false
#guard maySendWrittenStatement { incomeBasedEligibilityStatement := Item.missing } == false
#guard maySendWrittenStatement { assignedMoreThanOnce := true } == true
#guard maySendWrittenStatement { assignedMoreThanOnce := true, hasUnbrokenChainOfAssignments := false } == false
#guard maySendWrittenStatement { assignedMoreThanOnce := true, assignmentsShowRequiredDetails := false } == false
#guard maySendWrittenStatement { assignedMoreThanOnce := true, assignmentIsAcquisitionDocument := false } == false
#guard maySendWrittenStatement { hasUnbrokenChainOfAssignments := false } == true
#guard maySendWrittenStatement { isWrittenCollectionStatement := false, ownerName := Item.missing } == true
#guard maySendWrittenStatement { isLenderOrCollector := false, ownerName := Item.missing } == true
#guard mustProvideInFirstCommunication { } == false
#guard mustProvideInFirstCommunication { defaultAndAcceleration := true, isFirstWrittenCommunicationAfterTrigger := true } == true
#guard mustProvideInFirstCommunication { twelveMonthsDefault := true, isFirstWrittenCommunicationAfterTrigger := true } == true
#guard mustProvideInFirstCommunication { isFirstWrittenCommunicationAfterTrigger := true } == false
#guard mustProvideInFirstCommunication { defaultAndAcceleration := true } == false
#guard mustProvideOnRequest { defaultAndAcceleration := true, debtorRequested := true } == true
#guard mustProvideOnRequest { twelveMonthsDefault := true, debtorRequested := true } == true
#guard mustProvideOnRequest { defaultAndAcceleration := true, debtorRequested := true, requestedOrReceivedWithin12Months := true } == false
#guard mustProvideOnRequest { defaultAndAcceleration := true } == false
#guard mustProvideOnRequest { debtorRequested := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- everything possessed (P01-P22): all information possessed
#guard (maySendWrittenStatement {} == true)

-- owner name missing (P01 P02): item (1) not possessed
#guard (maySendWrittenStatement {ownerName := .missing} == false)

-- amount due missing (P05): item (4) not possessed
#guard (maySendWrittenStatement {amountDueAtDefault := .missing} == false)

-- contract copy missing (P18): item (14) not possessed
#guard (maySendWrittenStatement {contractCopy := .missing} == false)

-- income-based statement missing (P22): item (18) not possessed
#guard (maySendWrittenStatement {incomeBasedEligibilityStatement := .missing} == false)

-- optional items not applicable (P03 P04 P06 P07 P10 P11 P12): if applicable / if any items need not be possessed
#guard (maySendWrittenStatement {creditorNameAtDefault := .notApplicable, accountNumberAtDefault := .notApplicable, interestItemization := .notApplicable, feesItemization := .notApplicable, lastPayment := .notApplicable, guarantorPayments := .notApplicable, ownersAfterDefault := .notApplicable} == true)

-- not a written collection statement (P01): prohibition covers only written collection statements
#guard (maySendWrittenStatement {isWrittenCollectionStatement := false, ownerName := .missing} == true)

-- not a lender or collector (P01): prohibition covers only lenders and collectors
#guard (maySendWrittenStatement {isLenderOrCollector := false, contractCopy := .missing} == true)

-- assigned twice, broken chain (P15): must possess each assignment
#guard (maySendWrittenStatement {assignedMoreThanOnce := true, hasUnbrokenChainOfAssignments := false} == false)

-- assigned twice, full chain (P15 P16 P17): chain, details and acquisition document all present
#guard (maySendWrittenStatement {assignedMoreThanOnce := true} == true)

-- assigned once, no chain (P15): chain requirement only if assigned more than once
#guard (maySendWrittenStatement {assignedMoreThanOnce := false, hasUnbrokenChainOfAssignments := false} == true)

-- assigned twice, details lacking (P16): assignments must show account number, date, name
#guard (maySendWrittenStatement {assignedMoreThanOnce := true, assignmentsShowRequiredDetails := false} == false)

-- assigned twice, litigation document (P17): must be acquisition document
#guard (maySendWrittenStatement {assignedMoreThanOnce := true, assignmentIsAcquisitionDocument := false} == false)

-- first communication after acceleration (P23 P24): trigger (A) and first communication
#guard (mustProvideInFirstCommunication {defaultAndAcceleration := true, isFirstWrittenCommunicationAfterTrigger := true} == true)

-- first communication after 12 months default (P23 P25): trigger (B) and first communication
#guard (mustProvideInFirstCommunication {twelveMonthsDefault := true, isFirstWrittenCommunicationAfterTrigger := true} == true)

-- no trigger (P23): no triggering event
#guard (mustProvideInFirstCommunication {isFirstWrittenCommunicationAfterTrigger := true} == false)

-- trigger, later communication (P23): not the first communication
#guard (mustProvideInFirstCommunication {defaultAndAcceleration := true, twelveMonthsDefault := true} == false)

-- request after trigger (P26 P27 P28): trigger, request, nothing within 12 months
#guard (mustProvideOnRequest {defaultAndAcceleration := true, debtorRequested := true} == true)

-- request after 12 months default (P26 P27 P28): trigger (B) suffices
#guard (mustProvideOnRequest {twelveMonthsDefault := true, debtorRequested := true} == true)

-- request, already received within 12 months (P28): (b)(2)(B) fails
#guard (mustProvideOnRequest {defaultAndAcceleration := true, debtorRequested := true, requestedOrReceivedWithin12Months := true} == false)

-- no request (P26): duty arises upon request
#guard (mustProvideOnRequest {defaultAndAcceleration := true} == false)

-- request, no trigger (P27): (b)(2)(A) fails
#guard (mustProvideOnRequest {debtorRequested := true} == false)

-- audit 1 case 0 (whole section): Item (1) has no "if applicable" qualifier, so the name of the owner is always required. Treating it as not applicable means it is not possessed, so the written statement may not be made.
#guard (maySendWrittenStatement { ownerName := Item.notApplicable } == false)

end CaliforniaLaw.CIV.S1788_202
