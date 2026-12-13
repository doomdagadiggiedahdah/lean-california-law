/-!
# Labor Code § 1411

Status: **passed**

## The law

Stats. 2022, Ch. 752, Sec. 4 (AB 1601, 2021-22 session). In force from 2023-01-01.

**P01** (a) Except as provided in subdivision (b), and notwithstanding any other law, a call center employer that appears on the list described in subdivision (b) of Section 1410, or who should have appeared on the list but did not provide notice as specified, shall be ineligible to be awarded or have renewed any direct or indirect state grants or state-guaranteed loans to that call center employer for five years after the date that the list is published, and that call center employer shall be ineligible to claim a tax credit for five taxable years beginning on and after the date that the list is published.

**P02** (b) The appropriate agency, after receiving a written request from a call center employer detailing the reasons for waiving the call center
employer’s ineligibility under subdivision (a), and after consulting the list described in subdivision (b) of Section 1410, may waive the ineligibility provisions prescribed in subdivision (a) if the agency determines that the applicant call center employer demonstrates good cause to do so, which may include job loss or adverse impact on the state.

**P03** (c) As used in this section, “appropriate agency” means the agency that administers the relevant direct or indirect state grants, state-guaranteed loans, or tax credits referenced in subdivision (a).
-/

/-!
## Choices made where the text is open

- Does the five-year period still run when the list publication date is already long past? The rule returns 5 whenever the employer is listed (or should have been) and not waived, with no date check.
- Is a waiver for one benefit effective for other benefits? The header ties waiver facts to one benefit, so the rule treats each case alone.
- Does "should have appeared on the list but did not provide notice" need a separate fact from the list flag? The rule uses shouldHaveBeenOnList as given.
-/

/-!
## Points a checker marked as unclear or missing

- whether an award or renewal on exactly the fifth anniversary of publication is still barred. The code does not decide this.
- there is no date or taxable-year input. The model returns a count of 5 years. It cannot answer whether a particular award, renewal or tax-credit claim on a given date falls inside the bar. The bar runs 'five years after the date the list is published' for grants and loans, and 'five taxable years beginning on and after' publication for tax credits. These are counted differently, and the model does not capture that.
- the model has no input for whether the agency that granted the waiver is the 'appropriate agency' (P03) for that benefit. The field docs simply assume it is.
-/

namespace CaliforniaLaw.LAB.S1411

/-- Which kind of state benefit is in question (P01, P03). -/
inductive Benefit where
  /-- A direct or indirect state grant, award or renewal of one (P01). -/
  | grant
  /-- A state-guaranteed loan (P01). -/
  | guaranteedLoan
  /-- A tax credit (P01). -/
  | taxCredit
  deriving DecidableEq, Repr

/-- Facts about a call center employer and ONE benefit. The waiver fields concern the agency that administers that particular grant, loan or tax credit (P03). -/
structure Case where
  /-- The benefit asked about (P01). -/
  benefit : Benefit := Benefit.grant
  /-- P01: the employer appears on the list published under Section 1410(b). -/
  onPublishedList : Bool := false
  /-- P01: the employer should have appeared on the list but did not provide notice as specified. -/
  shouldHaveBeenOnList : Bool := false
  /-- P02: the employer made a written request, to the appropriate agency for this benefit, detailing the reasons for waiving ineligibility. -/
  waiverRequestedInWriting : Bool := false
  /-- P02: that agency consulted the Section 1410(b) list before deciding. -/
  agencyConsultedList : Bool := false
  /-- P02: that agency determined the employer demonstrated good cause (may include job loss or adverse impact on the state). -/
  agencyFoundGoodCause : Bool := false
  /-- P02: that agency, which has discretion ("may"), actually granted the waiver for this benefit. -/
  agencyGrantedWaiver : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the employer is on the list or should have been. -/
/- (a) "a call center employer that appears on the list described in subdivision (b) of Section 1410, or who
   should have appeared on the list but did not provide notice as specified" -/
def listedOrShouldBe (c : Case) : Bool :=
  c.onPublishedList || c.shouldHaveBeenOnList

/-- Helper: the waiver was validly granted. -/
/- (b) "The appropriate agency, after receiving a written request ... and after consulting the list ..., may
   waive the ineligibility provisions ... if the agency determines that the applicant call center employer
   demonstrates good cause". All four facts are required; "may" means a waiver needs the agency to grant it. -/
def waiverGranted (c : Case) : Bool :=
  c.waiverRequestedInWriting && c.agencyConsultedList && c.agencyFoundGoodCause && c.agencyGrantedWaiver

/-- Number of years or taxable years (5 or 0) for which the employer is ineligible for the benefit in the case, counted from the list's publication date (P01-P02). For a grant or guaranteed loan: years of ineligibility to be awarded or renewed; for a tax credit: taxable years of ineligibility to claim. A waiver counts only if requested in writing, the list consulted, good cause found and the waiver granted by the agency for that benefit. -/
/- (a) "shall be ineligible to be awarded or have renewed any direct or indirect state grants or state-guaranteed
   loans ... for five years after the date that the list is published, and that call center employer shall be
   ineligible to claim a tax credit for five taxable years". "Except as provided in subdivision (b)": a waiver
   removes it. Five applies to every benefit kind, so the benefit field does not change the number. -/
def ineligibleYears (c : Case) : Nat :=
  if listedOrShouldBe c && !waiverGranted c then 5 else 0

def listed : Case := { onPublishedList := true }
def fullWaiver : Case :=
  { onPublishedList := true, waiverRequestedInWriting := true, agencyConsultedList := true,
    agencyFoundGoodCause := true, agencyGrantedWaiver := true }

#guard ineligibleYears {} = 0
#guard ineligibleYears listed = 5
#guard ineligibleYears { shouldHaveBeenOnList := true } = 5
#guard ineligibleYears { listed with benefit := Benefit.taxCredit } = 5
#guard ineligibleYears { listed with benefit := Benefit.guaranteedLoan } = 5
#guard ineligibleYears fullWaiver = 0
#guard ineligibleYears { fullWaiver with waiverRequestedInWriting := false } = 5
#guard ineligibleYears { fullWaiver with agencyConsultedList := false } = 5
#guard ineligibleYears { fullWaiver with agencyFoundGoodCause := false } = 5
#guard ineligibleYears { fullWaiver with agencyGrantedWaiver := false } = 5
#guard ineligibleYears { waiverRequestedInWriting := true, agencyConsultedList := true, agencyFoundGoodCause := true, agencyGrantedWaiver := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not on list (P01): not listed and not required to be
#guard (ineligibleYears {} == 0)

-- on list, grant (P01): five years
#guard (ineligibleYears {benefit := Benefit.grant, onPublishedList := true} == 5)

-- on list, guaranteed loan (P01): five years
#guard (ineligibleYears {benefit := Benefit.guaranteedLoan, onPublishedList := true} == 5)

-- on list, tax credit (P01): five taxable years
#guard (ineligibleYears {benefit := Benefit.taxCredit, onPublishedList := true} == 5)

-- should have been on list, tax credit (P01): should have appeared but no notice
#guard (ineligibleYears {benefit := Benefit.taxCredit, shouldHaveBeenOnList := true} == 5)

-- should have been on list, grant (P01): same as listed
#guard (ineligibleYears {benefit := Benefit.grant, shouldHaveBeenOnList := true} == 5)

-- on list, full waiver (P02): waiver granted
#guard (ineligibleYears {onPublishedList := true, waiverRequestedInWriting := true, agencyConsultedList := true, agencyFoundGoodCause := true, agencyGrantedWaiver := true} == 0)

-- should have been on list, full waiver, tax credit (P02 P03): waiver granted
#guard (ineligibleYears {benefit := Benefit.taxCredit, shouldHaveBeenOnList := true, waiverRequestedInWriting := true, agencyConsultedList := true, agencyFoundGoodCause := true, agencyGrantedWaiver := true} == 0)

-- waiver granted without written request (P02): written request required
#guard (ineligibleYears {onPublishedList := true, waiverRequestedInWriting := false, agencyConsultedList := true, agencyFoundGoodCause := true, agencyGrantedWaiver := true} == 5)

-- waiver granted without consulting list (P02): must consult list
#guard (ineligibleYears {onPublishedList := true, waiverRequestedInWriting := true, agencyConsultedList := false, agencyFoundGoodCause := true, agencyGrantedWaiver := true} == 5)

-- waiver granted without good cause (P02): good cause required
#guard (ineligibleYears {onPublishedList := true, waiverRequestedInWriting := true, agencyConsultedList := true, agencyFoundGoodCause := false, agencyGrantedWaiver := true} == 5)

-- all conditions but waiver not granted (P02): agency may, but did not, waive
#guard (ineligibleYears {onPublishedList := true, waiverRequestedInWriting := true, agencyConsultedList := true, agencyFoundGoodCause := true, agencyGrantedWaiver := false} == 5)

-- loan, on list, full waiver (P02 P03): waiver granted
#guard (ineligibleYears {benefit := Benefit.guaranteedLoan, onPublishedList := true, waiverRequestedInWriting := true, agencyConsultedList := true, agencyFoundGoodCause := true, agencyGrantedWaiver := true} == 0)

end CaliforniaLaw.LAB.S1411
