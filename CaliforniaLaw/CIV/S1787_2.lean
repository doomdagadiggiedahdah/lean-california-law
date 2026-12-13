/-!
# Civil Code § 1787.2

Status: **passed**

## The law

Stats. 1976, Ch. 1072. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** (a) Within 30 days, or at a later reasonable time as specified in federal law or regulations, after receipt of a completed written application for credit, a creditor shall notify the applicant of its action on the application.

**P02** (b) Each applicant denied credit shall be entitled to a statement of reasons for such action from the creditor.

**P03** A creditor satisfies this obligation by:

**P04** (1) Providing statements of reasons in writing as a matter of course to applicants denied credit; or

**P05** (2) Giving written notification of credit denial which discloses:

**P06** (i) The applicant’s right to a statement of reasons within 30 days after receipt by the creditor of a request made within 60 days after such notification; and

**P07** (ii) The identity and address of the person or office from which the statement of reasons may be obtained.

**P08** (3) The statement of reasons may be given orally if the written notification advises the applicant of the right to have the statement of reasons confirmed in writing on written request.

**P09** (c) A statement of reasons meets the requirements of this section only if it contains the specific reasons for the credit denial.

**P10** (d) Where a creditor has been requested by a third party to make a specific extension of credit directly or indirectly to an applicant, the notification and statement of reasons required by this section may be made directly by such creditor, or indirectly through the third party, provided in either case that the identity of the creditor is disclosed.

**P11** (e) For purposes of this section:

**P12** (1) The term “applicant” means a natural person who applies for credit primarily for personal, family or household purposes.

**P13** (2) The term “credit denial” means a denial or revocation of credit, a change in the terms of an existing credit arrangement, or a refusal to grant credit in substantially the amount or on substantially the terms requested.

**P14** Such term does not include a refusal to extend additional credit under an
existing credit arrangement where the applicant is delinquent or otherwise in default, or where such additional credit would exceed a previously established credit limit without a specific written application or written request for an increase in the credit limit.

**P15** (3) The term “creditor” refers only to creditors who regularly extend, or arrange for the extension of, credit whether in connection with loans, sales of property or services, or otherwise.

**P16** (f) Nothing in this section shall be construed to limit any authority, derived from other provisions of law, of any state department or agency.
-/

/-!
## Choices made where the text is open

- P01 "at a later reasonable time as specified in federal law": I took the deadline as the greater of 30 and the federal time; "reasonable" is not tested.
- P01 notice duty: I required consumer applicant, regular creditor and written completed application, as the header says. P01 does not itself say "natural person"; that comes from P12.
- P02 entitlement: header does not require a written application for the statement of reasons; I did not require it.
- P14 "without a specific written application ...": I read it as attaching only to the over-limit exclusion, as the header's separate action values do.
- P03-P08 compliance methods: the header has no field for oral statement with written-confirmation notice (P08), so P08 is not modelled. Missing field.
- P06: the 60-day request window is a fact (requestWithin60Days); the header has no field for the 30-day statement being given on time.
- P04 vs P05: when the creditor gives written reasons as a matter of course, no request deadline applies; I return none. Confirm.
- P09 (statement must be specific) and P10 (third-party notice with creditor identity) have no output in the header, so they are not modelled.
- Federal law specifying a time shorter than (or equal to) 30 days: P01 only speaks of "a later reasonable time", so whether the result is 30 or the federal figure is not stated.
- Whether entitlement to reasons (P02) requires a completed written application, e.g. a revocation of existing credit with no new application.
-/

/-!
## Points a checker marked as unclear or missing

- In P14, the code attaches 'without a specific written application or written request for an increase' only to the over-limit exclusion, through the definition of the refusalOverLimit constructor. A refusal to go over the limit after a written request has to be coded as refusalSubstantially. That is a fair reading.
- P01's federal 'later reasonable time' is modeled as max(30, federal days), so a federal time shorter than 30 days is ignored.
- The fields statementSpecific (P09) and thirdPartyRequestIdentityDisclosed (P10), plus the oral-statement option (P08), are never used. No function decides whether the creditor complied, so the conditions in P09 and P10 and the disclosure contents in P06/P07 never affect any output.
-/

namespace CaliforniaLaw.CIV.S1787_2

/-- What the creditor did to the application (P13, P14). -/
inductive Action where
  /-- Denied or revoked credit (P13). -/
  | denialOrRevocation
  /-- Changed terms of an existing credit arrangement (P13). -/
  | changeOfTerms
  /-- Refused credit in substantially the amount or terms requested (P13). -/
  | refusalSubstantially
  /-- Refused additional credit under an existing arrangement because the applicant is delinquent or in default (P14, excluded). -/
  | refusalDelinquent
  /-- Refused additional credit that would exceed an established limit, with no specific written application or request for increase (P14, excluded). -/
  | refusalOverLimit
  /-- Approved as requested; no adverse action. -/
  | approved
  deriving DecidableEq, Repr

/-- How the creditor gives reasons (P03-P08). -/
inductive Method where
  /-- Written statement of reasons as a matter of course to every denied applicant (P04). -/
  | writtenAsMatterOfCourse
  /-- Written denial notice disclosing the right to reasons within 30 days of a request made within 60 days, and the identity and address of who to ask (P05-P07). -/
  | noticeWithDisclosure
  /-- Neither of the above. -/
  | neither
  deriving DecidableEq, Repr

/-- Facts about one application for credit. -/
structure Case where
  /-- Applicant is a natural person who applies primarily for personal, family or household purposes (P12). -/
  applicantIsConsumer : Bool := true
  /-- Creditor regularly extends or arranges for the extension of credit (P15). -/
  creditorRegular : Bool := true
  /-- Application was written and completed (P01). -/
  writtenCompletedApplication : Bool := true
  /-- Action the creditor took (P13, P14). -/
  action : Action := Action.approved
  /-- Later notice time in days after receipt specified by federal law or regulation, if any (P01). -/
  federalLaterDays : Option Nat := none
  /-- How the creditor gives reasons (P03-P08). -/
  method : Method := Method.neither
  /-- Applicant made a request for reasons within 60 days after the notification (P06). -/
  requestWithin60Days : Bool := false
  /-- The statement of reasons contains the specific reasons for the denial (P09). -/
  statementSpecific : Bool := false
  /-- Creditor was asked by a third party to make the extension of credit, and the creditor's identity is disclosed in the notice (P10). -/
  thirdPartyRequestIdentityDisclosed : Bool := true
  deriving DecidableEq, Repr

/-- Days after receipt of the completed written application by which the creditor must notify the applicant of its action (P01: 30, or the later federal time). `none` if the section does not apply (not a consumer applicant, not a regular creditor, or application not written and completed). Does NOT cover remedies (Section 1787.3). -/
/- P01: "Within 30 days, or at a later reasonable time as specified in federal law or regulations, after receipt
   of a completed written application for credit, a creditor shall notify the applicant of its action"
   P12: "applicant" means a natural person applying primarily for personal, family or household purposes.
   P15: "creditor" refers only to creditors who regularly extend credit.
   Plainest reading: a federal time only counts if it is later than 30; so the deadline is the greater of 30 and it. -/
def notifyDeadlineDays (c : Case) : Option Nat :=
  if c.applicantIsConsumer && c.creditorRegular && c.writtenCompletedApplication then
    match c.federalLaterDays with
    | none => some 30
    | some d => some (max 30 d)
  else none

/-- Whether the applicant is entitled to a statement of reasons (P02): the applicant is a consumer, the creditor is regular, and the action is a credit denial under P13 and not excluded by P14. -/
/- P02: "Each applicant denied credit shall be entitled to a statement of reasons for such action from the creditor."
   P13: "credit denial" means a denial or revocation of credit, a change in the terms of an existing credit
   arrangement, or a refusal to grant credit in substantially the amount or on substantially the terms requested.
   P14: "Such term does not include a refusal to extend additional credit under an existing credit arrangement
   where the applicant is delinquent or otherwise in default, or where such additional credit would exceed a
   previously established credit limit without a specific written application or written request for an
   increase in the credit limit." (the two excluded actions are their own constructors) -/
def entitledToReasons (c : Case) : Bool :=
  c.applicantIsConsumer && c.creditorRegular &&
    (match c.action with
     | Action.denialOrRevocation => true
     | Action.changeOfTerms => true
     | Action.refusalSubstantially => true
     | Action.refusalDelinquent => false
     | Action.refusalOverLimit => false
     | Action.approved => false)

/-- Days after the creditor receives the applicant's request within which a statement of reasons must be given (P06: 30). `none` if no entitlement, if the method is not the notice-with-disclosure method, or if the request was not made within 60 days. -/
/- P06: "The applicant's right to a statement of reasons within 30 days after receipt by the creditor of a request
   made within 60 days after such notification" -/
def reasonsDeadlineDays (c : Case) : Option Nat :=
  if entitledToReasons c && decide (c.method = Method.noticeWithDisclosure) && c.requestWithin60Days then
    some 30
  else none

#guard notifyDeadlineDays {} = some 30
#guard notifyDeadlineDays { federalLaterDays := some 45 } = some 45
#guard notifyDeadlineDays { federalLaterDays := some 30 } = some 30
#guard notifyDeadlineDays { federalLaterDays := some 29 } = some 30
#guard notifyDeadlineDays { applicantIsConsumer := false } = none
#guard notifyDeadlineDays { creditorRegular := false } = none
#guard notifyDeadlineDays { writtenCompletedApplication := false } = none
#guard entitledToReasons { action := Action.denialOrRevocation } = true
#guard entitledToReasons { action := Action.changeOfTerms } = true
#guard entitledToReasons { action := Action.refusalSubstantially } = true
#guard entitledToReasons { action := Action.refusalDelinquent } = false
#guard entitledToReasons { action := Action.refusalOverLimit } = false
#guard entitledToReasons {} = false
#guard entitledToReasons { action := Action.denialOrRevocation, applicantIsConsumer := false } = false
#guard reasonsDeadlineDays { action := Action.denialOrRevocation, method := Method.noticeWithDisclosure, requestWithin60Days := true } = some 30
#guard reasonsDeadlineDays { action := Action.denialOrRevocation, method := Method.noticeWithDisclosure, requestWithin60Days := false } = none
#guard reasonsDeadlineDays { action := Action.denialOrRevocation, method := Method.writtenAsMatterOfCourse, requestWithin60Days := true } = none
#guard reasonsDeadlineDays { action := Action.approved, method := Method.noticeWithDisclosure, requestWithin60Days := true } = none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default 30 days (P01): within 30 days after receipt
#guard (notifyDeadlineDays {action := Action.denialOrRevocation} == some 30)

-- approved still 30 days (P01): must notify of its action whatever it is
#guard (notifyDeadlineDays {action := Action.approved} == some 30)

-- federal later 45 days (P01): later time specified in federal law
#guard (notifyDeadlineDays {action := Action.denialOrRevocation, federalLaterDays := some 45} == some 45)

-- not consumer no deadline (P01 P12): not an applicant as defined
#guard (notifyDeadlineDays {applicantIsConsumer := false, action := Action.denialOrRevocation} == (none : Option Nat))

-- not regular creditor (P01 P15): creditor means only regular creditors
#guard (notifyDeadlineDays {creditorRegular := false, action := Action.denialOrRevocation} == (none : Option Nat))

-- not written completed application (P01): clock runs from completed written application
#guard (notifyDeadlineDays {writtenCompletedApplication := false, action := Action.denialOrRevocation} == (none : Option Nat))

-- denial entitled (P02 P13): denial is credit denial
#guard (entitledToReasons {action := Action.denialOrRevocation} == true)

-- change of terms entitled (P02 P13): change in terms is credit denial
#guard (entitledToReasons {action := Action.changeOfTerms} == true)

-- refusal substantially entitled (P02 P13): refusal in substantially amount/terms requested
#guard (entitledToReasons {action := Action.refusalSubstantially} == true)

-- delinquent refusal excluded (P14): excluded when delinquent or in default
#guard (entitledToReasons {action := Action.refusalDelinquent} == false)

-- over limit refusal excluded (P14): excluded over-limit refusal without written request
#guard (entitledToReasons {action := Action.refusalOverLimit} == false)

-- approved not entitled (P02): no denial
#guard (entitledToReasons {action := Action.approved} == false)

-- non-consumer denial not entitled (P02 P12): not an applicant
#guard (entitledToReasons {applicantIsConsumer := false, action := Action.denialOrRevocation} == false)

-- non-regular creditor denial not entitled (P02 P15): not a creditor under section
#guard (entitledToReasons {creditorRegular := false, action := Action.denialOrRevocation} == false)

-- notice method request in time (P05 P06): statement within 30 days after receipt of timely request
#guard (reasonsDeadlineDays {action := Action.denialOrRevocation, method := Method.noticeWithDisclosure, requestWithin60Days := true} == some 30)

-- notice method late request (P06): request must be within 60 days
#guard (reasonsDeadlineDays {action := Action.denialOrRevocation, method := Method.noticeWithDisclosure, requestWithin60Days := false} == (none : Option Nat))

-- written as matter of course (P04): 30-day request rule only for notice method
#guard (reasonsDeadlineDays {action := Action.denialOrRevocation, method := Method.writtenAsMatterOfCourse, requestWithin60Days := true} == (none : Option Nat))

-- neither method (P03): not the notice method
#guard (reasonsDeadlineDays {action := Action.changeOfTerms, method := Method.neither, requestWithin60Days := true} == (none : Option Nat))

-- change of terms notice method (P06 P13): credit denial and timely request
#guard (reasonsDeadlineDays {action := Action.changeOfTerms, method := Method.noticeWithDisclosure, requestWithin60Days := true} == some 30)

-- delinquent refusal no deadline (P06 P14): no entitlement
#guard (reasonsDeadlineDays {action := Action.refusalDelinquent, method := Method.noticeWithDisclosure, requestWithin60Days := true} == (none : Option Nat))

-- approved no deadline (P02 P06): no denial
#guard (reasonsDeadlineDays {action := Action.approved, method := Method.noticeWithDisclosure, requestWithin60Days := true} == (none : Option Nat))

-- non-consumer no reasons deadline (P06 P12): not an applicant
#guard (reasonsDeadlineDays {applicantIsConsumer := false, action := Action.denialOrRevocation, method := Method.noticeWithDisclosure, requestWithin60Days := true} == (none : Option Nat))

end CaliforniaLaw.CIV.S1787_2
