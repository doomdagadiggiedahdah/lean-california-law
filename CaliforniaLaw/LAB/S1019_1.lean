/-!
# Labor Code § 1019.1

Status: **passed**

## The law

Stats. 2016, Ch. 782, Sec. 1 (SB 1001, 2015-16 session). In force from 2017-01-01.

**P01** (a) It is unlawful for an employer, in the course of satisfying the requirements of Section 1324a(b) of Title 8 of the United States Code, to do any of the following:

**P02** (1) Request more or different documents than are required under Section 1324a(b) of Title 8 of the United States Code.

**P03** (2) Refuse to honor documents tendered that on their face reasonably appear to be genuine.

**P04** (3) Refuse to honor documents or work authorization based upon the specific status or term of status that accompanies the authorization to work.

**P05** (4) Attempt to reinvestigate or reverify an incumbent employee’s authorization to
work using an unfair immigration-related practice.

**P06** (b) (1) Any person who violates this section shall be subject to a penalty imposed by the Labor Commissioner and liability for equitable relief.

**P07** (2) An applicant for employment or an employee who is subject to an unlawful act that is prohibited by this section, or a representative of that applicant for employment or employee, may file a complaint with the Division of Labor Standards Enforcement pursuant to Section 98.7.

**P08** (3) The penalty recoverable by the applicant or employee, or by the Labor Commissioner, for a violation of this section shall not exceed ten thousand dollars ($10,000) per violation.
-/

/-!
## Choices made where the text is open

- "Per violation" is read as one violation per unlawful act; the text does not say whether repeated acts against one person count once or separately.
- Items (2) and (3) are read as needing the act to be in the course of satisfying 1324a(b), as the lead-in says; the lead-in could be read as not attaching to item (4).
- Item (4) is read as an attempt to reverify using an unfair immigration-related practice; what that phrase means is not defined in the section.
- "On their face reasonably appear to be genuine" is a judgment left to a court; the model takes the act kind as a given fact.
- The $10,000 cap is a maximum, not a fixed amount; whether penalties go to the employee or the Labor Commissioner is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- each listed act counts as one violation for the $10,000-per-violation cap. The section doesn't define a 'violation', so this is a fair reading.
- P06's equitable relief and P07's DLSE complaint right are not modelled. The model covers only the penalty cap.
-/

namespace CaliforniaLaw.LAB.S1019_1

/-- Kind of act by an employer (P02-P05). -/
inductive ActKind where
  /-- Requested more or different documents than 8 USC 1324a(b) requires (P02). -/
  | requestExtraDocuments
  /-- Refused to honor documents that on their face reasonably appear genuine (P03). -/
  | refuseGenuineLooking
  /-- Refused to honor documents or work authorization based on the specific status or term of status accompanying the authorization (P04). -/
  | refuseBasedOnStatus
  /-- Attempted to reinvestigate or reverify an incumbent employee's work authorization using an unfair immigration-related practice (P05). -/
  | reverifyIncumbentUnfairly
  /-- Any other act. -/
  | other
  deriving DecidableEq, Repr

/-- One act by an employer. -/
structure Act where
  /-- What the act was (P02-P05). -/
  kind : ActKind := ActKind.other
  /-- The act was done in the course of satisfying the requirements of 8 USC 1324a(b) (P01). -/
  inCourseOfVerification : Bool := true
  deriving DecidableEq, Repr

/-- The employer's acts being considered. -/
structure Case where
  /-- All acts of the employer, each counted as a separate potential violation (P08). -/
  acts : List Act := []
  deriving DecidableEq, Repr

/- "It is unlawful for an employer, in the course of satisfying the requirements of Section
   1324a(b) ..., to do any of the following: (1) Request more or different documents ...
   (2) Refuse to honor documents tendered ... (3) Refuse to honor documents or work
   authorization based upon the specific status ... (4) Attempt to reinvestigate or reverify ..."
   An act is unlawful when it is of one of the four kinds AND done in the course of verification
   (the lead-in attaches to every item). -/
def isViolation (a : Act) : Bool :=
  a.inCourseOfVerification && a.kind != ActKind.other

/-- Maximum total penalty, in cents, recoverable by the applicant, employee or Labor Commissioner for all violations of this section in the case: $10,000 (1,000,000 cents) per violation (P08). Only acts that are unlawful under P01-P05 count. Does NOT cover equitable relief or the actual amount imposed. -/
/- "The penalty recoverable ... for a violation of this section shall not exceed ten thousand
   dollars ($10,000) per violation." Each unlawful act is one violation. -/
def maxPenaltyCents (c : Case) : Nat :=
  1000000 * (c.acts.filter isViolation).length

#guard maxPenaltyCents {} = 0
#guard maxPenaltyCents { acts := [{ kind := ActKind.requestExtraDocuments }] } = 1000000
#guard maxPenaltyCents { acts := [{ kind := ActKind.refuseGenuineLooking }, { kind := ActKind.refuseBasedOnStatus }] } = 2000000
#guard maxPenaltyCents { acts := [{ kind := ActKind.reverifyIncumbentUnfairly }] } = 1000000
#guard maxPenaltyCents { acts := [{ kind := ActKind.other }] } = 0
#guard maxPenaltyCents { acts := [{ kind := ActKind.requestExtraDocuments, inCourseOfVerification := false }] } = 0
#guard maxPenaltyCents { acts := [{ kind := ActKind.requestExtraDocuments }, { kind := ActKind.other }, { kind := ActKind.refuseBasedOnStatus, inCourseOfVerification := false }] } = 1000000
#guard maxPenaltyCents { acts := [{ kind := ActKind.requestExtraDocuments }, { kind := ActKind.requestExtraDocuments }, { kind := ActKind.requestExtraDocuments }] } = 3000000
#guard isViolation { kind := ActKind.refuseGenuineLooking } = true
#guard isViolation {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no acts (P08): no violation
#guard (maxPenaltyCents {} == 0)

-- extra documents (P02 P08): $10,000 per violation
#guard (maxPenaltyCents {acts := [{kind := ActKind.requestExtraDocuments}]} == 1000000)

-- refuse genuine-looking (P03 P08): $10,000
#guard (maxPenaltyCents {acts := [{kind := ActKind.refuseGenuineLooking}]} == 1000000)

-- refuse based on status (P04 P08): $10,000
#guard (maxPenaltyCents {acts := [{kind := ActKind.refuseBasedOnStatus}]} == 1000000)

-- reverify incumbent unfairly (P05 P08): $10,000
#guard (maxPenaltyCents {acts := [{kind := ActKind.reverifyIncumbentUnfairly}]} == 1000000)

-- other act (P01): not a listed unlawful act
#guard (maxPenaltyCents {acts := [{kind := ActKind.other}]} == 0)

-- not in course of verification (P01): only unlawful in course of satisfying 1324a(b)
#guard (maxPenaltyCents {acts := [{kind := ActKind.requestExtraDocuments, inCourseOfVerification := false}]} == 0)

-- all four kinds plus other (P02 P03 P04 P05 P08): 4 x $10,000
#guard (maxPenaltyCents {acts := [{kind := ActKind.requestExtraDocuments}, {kind := ActKind.refuseGenuineLooking}, {kind := ActKind.refuseBasedOnStatus}, {kind := ActKind.reverifyIncumbentUnfairly}, {kind := ActKind.other}]} == 4000000)

-- two of same kind (P03 P08): each act a separate violation
#guard (maxPenaltyCents {acts := [{kind := ActKind.refuseGenuineLooking}, {kind := ActKind.refuseGenuineLooking}]} == 2000000)

-- mixed in course and not (P01 P08): two qualifying acts
#guard (maxPenaltyCents {acts := [{kind := ActKind.refuseBasedOnStatus}, {kind := ActKind.reverifyIncumbentUnfairly, inCourseOfVerification := false}, {kind := ActKind.requestExtraDocuments}]} == 2000000)

-- only other acts (P01): none unlawful
#guard (maxPenaltyCents {acts := [{kind := ActKind.other}, {kind := ActKind.other, inCourseOfVerification := false}]} == 0)

-- three extra-document requests (P02 P08): 3 x $10,000
#guard (maxPenaltyCents {acts := [{kind := ActKind.requestExtraDocuments}, {kind := ActKind.requestExtraDocuments}, {kind := ActKind.requestExtraDocuments}]} == 3000000)

-- all outside verification (P01): not in course of 1324a(b)
#guard (maxPenaltyCents {acts := [{kind := ActKind.refuseGenuineLooking, inCourseOfVerification := false}, {kind := ActKind.refuseBasedOnStatus, inCourseOfVerification := false}]} == 0)

end CaliforniaLaw.LAB.S1019_1
