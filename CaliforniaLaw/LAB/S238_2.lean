/-!
# Labor Code § 238.2

Status: **passed**

## The law

Stats. 2015, Ch. 803, Sec. 6 (SB 588, 2015-16 session). In force from 2016-01-01.

**P01** (a) The Labor Commissioner may create a lien on any real property in California of an employer, or a successor employer pursuant to subdivision (e) of Section 238, that is conducting business in violation of Section 238 for the full amount of any wages, interest, and penalties claimed to be owed to any employee.

**P02** To the extent attorney’s fees are specifically allowed to be recovered by this code, such as by, but not limited to, subdivision (f) of Section 2673.1 and Section 2802, during a hearing pursuant to Section 98, the Labor Commissioner may include that amount in the lien.

**P03** (b) The Labor Commissioner may create the lien provided in this section by recording a certificate of lien using the same
procedure applicable under subdivision (g) of Section 98.2.

**P04** (c) The Labor Commissioner shall issue a certificate of release, releasing the lien created under this section, upon final satisfaction of any judgment entered in favor of the employee, upon adjudication of the claim in favor of the employer, upon the filing of a surety bond pursuant to Section 238.

**P05** The certificate of release may be recorded by the employer at the employer’s expense.

**P06** (d) Unless the lien is satisfied or released, a lien under this section shall continue until 10 years from the date of its creation.

**P07** (e) Prior to using the lien procedure in this section, the Labor Commissioner shall provide at least 20 days’ notice to the employer.

**P08** The notice shall advise the employer of the Labor Commissioner’s authority to create a lien on the property to
secure payment of the claim.

**P09** (f) The Labor Commissioner may serve the notice with and in the same manner as the order, decision, and award in accordance with Section 98.1.

**P10** (g) A lien created pursuant to this section is in addition to any other lien rights available to an employee or to the Labor Commissioner and shall not be construed to limit those rights.
-/

/-!
## Choices made where the text is open

- P04 lists three release triggers separated by commas with no "and"/"or"; I read them as alternatives (any one).
- P06 "until 10 years from the date of its creation": I return the same month and day 10 years later; a Feb 29 creation date gives Feb 29 in a non-leap year, which is not adjusted. Whether the lien lasts through or ends on that date is not clear.
- P02 attorney's fees may be included "to the extent ... allowed"; I take the header's attorneyFeesAllowedCents as already limited to what is allowed.
- P07 "at least 20 days' notice": counted as noticeDaysGiven >= 20.
- Successor-employer status (Section 238(e)) is taken as already folded into violatesSection238.
- P06 lien created on February 29: the date 10 years later does not exist in a non-leap year; the section does not say whether it ends Feb 28 or Mar 1.
-/

/-!
## Points a checker marked as unclear or missing

- A lien created on Feb 29 gets an end date of Feb 29 ten years later, which is not a real date. The section does not settle this.
- P04 lists the release triggers with no conjunction. Reading them as separate alternatives is fair.
-/

namespace CaliforniaLaw.LAB.S238_2

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2016. -/
  year : Nat := 2016
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a Labor Commissioner lien on an employer's real property (P01-P10). -/
structure Case where
  /-- The employer (or successor employer under Section 238(e)) is conducting business in violation of Section 238 (P01). -/
  violatesSection238 : Bool := false
  /-- Number of days' notice given to the employer before using the lien procedure (P07). -/
  noticeDaysGiven : Nat := 0
  /-- Wages claimed owed to the employee, in cents (P01). -/
  wagesCents : Nat := 0
  /-- Interest claimed owed, in cents (P01). -/
  interestCents : Nat := 0
  /-- Penalties claimed owed, in cents (P01). -/
  penaltiesCents : Nat := 0
  /-- Attorney's fees specifically allowed by the code and awarded during a Section 98 hearing, in cents; 0 if none (P02). -/
  attorneyFeesAllowedCents : Nat := 0
  /-- Date the lien was created (P06). -/
  creationDate : Date := {}
  /-- A judgment entered in favor of the employee has been finally satisfied (P04). -/
  judgmentFinallySatisfied : Bool := false
  /-- The claim has been adjudicated in favor of the employer (P04). -/
  adjudicatedForEmployer : Bool := false
  /-- A surety bond has been filed pursuant to Section 238 (P04). -/
  suretyBondFiled : Bool := false
  deriving DecidableEq, Repr

/-- Whether the Labor Commissioner may create the lien: employer violates Section 238 and at least 20 days' notice was given (P01, P07). Does NOT cover the recording procedure. -/
-- "The Labor Commissioner may create a lien on any real property ... of an employer ... that is
-- conducting business in violation of Section 238" and "Prior to using the lien procedure in this
-- section, the Labor Commissioner shall provide at least 20 days' notice to the employer."
def lienMayBeCreated (c : Case) : Bool :=
  c.violatesSection238 && decide (c.noticeDaysGiven ≥ 20)

/-- Maximum amount the lien may secure, in cents: wages + interest + penalties + allowed attorney's fees (P01-P02). -/
-- "for the full amount of any wages, interest, and penalties claimed to be owed to any employee."
-- "the Labor Commissioner may include that amount [attorney's fees] in the lien."
def lienMaxAmountCents (c : Case) : Nat :=
  c.wagesCents + c.interestCents + c.penaltiesCents + c.attorneyFeesAllowedCents

/-- Whether the Labor Commissioner must issue a certificate of release: judgment finally satisfied, or adjudication for the employer, or surety bond filed (P04). -/
-- "shall issue a certificate of release ... upon final satisfaction of any judgment entered in
-- favor of the employee, upon adjudication of the claim in favor of the employer, upon the filing
-- of a surety bond pursuant to Section 238." Read as any one of the three (list without "or").
def mustIssueRelease (c : Case) : Bool :=
  c.judgmentFinallySatisfied || c.adjudicatedForEmployer || c.suretyBondFiled

/-- Date through which an unsatisfied, unreleased lien continues: 10 years after the creation date, same month and day (P06). Does NOT account for earlier release. -/
-- "Unless the lien is satisfied or released, a lien under this section shall continue until 10
-- years from the date of its creation."
def lienEndDate (c : Case) : Date :=
  { year := c.creationDate.year + 10, month := c.creationDate.month, day := c.creationDate.day }

#guard lienMayBeCreated { violatesSection238 := true, noticeDaysGiven := 20 } = true
#guard lienMayBeCreated { violatesSection238 := true, noticeDaysGiven := 19 } = false
#guard lienMayBeCreated { violatesSection238 := true, noticeDaysGiven := 21 } = true
#guard lienMayBeCreated { noticeDaysGiven := 30 } = false
#guard lienMaxAmountCents { wagesCents := 100, interestCents := 20, penaltiesCents := 30, attorneyFeesAllowedCents := 5 } = 155
#guard lienMaxAmountCents {} = 0
#guard mustIssueRelease {} = false
#guard mustIssueRelease { judgmentFinallySatisfied := true } = true
#guard mustIssueRelease { adjudicatedForEmployer := true } = true
#guard mustIssueRelease { suretyBondFiled := true } = true
#guard lienEndDate { creationDate := Date.mk 2016 3 4 } = Date.mk 2026 3 4
#guard lienEndDate {} = Date.mk 2026 1 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violation, exactly 20 days notice (P01 P07): at least 20 days
#guard (lienMayBeCreated {violatesSection238 := true, noticeDaysGiven := 20} == true)

-- violation, 19 days notice (P01 P07): less than 20 days
#guard (lienMayBeCreated {violatesSection238 := true, noticeDaysGiven := 19} == false)

-- violation, 21 days notice (P01 P07): more than 20 days
#guard (lienMayBeCreated {violatesSection238 := true, noticeDaysGiven := 21} == true)

-- no violation, 30 days notice (P01): lien only against employer violating Section 238
#guard (lienMayBeCreated {violatesSection238 := false, noticeDaysGiven := 30} == false)

-- violation, no notice (P07): 0 days notice
#guard (lienMayBeCreated {violatesSection238 := true} == false)

-- full amount with fees (P01 P02): 100000+5000+20000+30000
#guard (lienMaxAmountCents {wagesCents := 100000, interestCents := 5000, penaltiesCents := 20000, attorneyFeesAllowedCents := 30000} == 155000)

-- full amount no fees (P01): wages, interest and penalties
#guard (lienMaxAmountCents {wagesCents := 100000, interestCents := 5000, penaltiesCents := 20000} == 125000)

-- wages only (P01): full amount of wages
#guard (lienMaxAmountCents {wagesCents := 250000} == 250000)

-- judgment satisfied (P04): release upon final satisfaction of judgment
#guard (mustIssueRelease {judgmentFinallySatisfied := true} == true)

-- adjudicated for employer (P04): release upon adjudication for employer
#guard (mustIssueRelease {adjudicatedForEmployer := true} == true)

-- surety bond filed (P04): release upon filing of surety bond
#guard (mustIssueRelease {suretyBondFiled := true} == true)

-- no release event (P04): none of the release events
#guard (mustIssueRelease {violatesSection238 := true, noticeDaysGiven := 30} == false)

-- lien end date (P06): 10 years from creation
#guard (lienEndDate {creationDate := {year := 2016, month := 3, day := 15}} == ({year := 2026, month := 3, day := 15} : Date))

-- lien end date year end (P06): 10 years from creation
#guard (lienEndDate {creationDate := {year := 2019, month := 12, day := 31}} == ({year := 2029, month := 12, day := 31} : Date))

end CaliforniaLaw.LAB.S238_2
