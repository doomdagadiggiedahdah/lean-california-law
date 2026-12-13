/-!
# Labor Code § 238.3

Status: **passed**

## The law

Stats. 2015, Ch. 803, Sec. 7 (SB 588, 2015-16 session). In force from 2016-01-01.

**P01** (a) The Labor Commissioner may create a lien on any personal property in California of an employer that conducts business in violation of Section 238 for the full amount of any wages, interest, and penalties claimed to be owed to any employee.

**P02** To the extent attorney’s fees are specifically allowed to be recovered by this code, such as by, but not limited to, subdivision (f) of Section 2673.1 and Section 2802, during a hearing pursuant to Section 98, the Labor Commissioner may include that amount in the lien.

**P03** (b) The Labor Commissioner may create the lien provided in this section by filing a notice of lien with the Secretary of State on the standard form of initial financing statement pursuant to Section
9521 of the Commercial Code.

**P04** The standard form shall be completed in the following manner:

**P05** (1) The Labor Commissioner shall be identified as the secured party.

**P06** (2) The employer shall be identified as the debtor.

**P07** (3) The description of the collateral shall include the following statements:

**P08** (A) A statement of the Labor Commissioner’s demand for payment of the wages, penalties, interest, and attorney’s fees, if applicable.

**P09** The statement shall specify the amount owed to the employee, and if the amount is estimated, shall provide an explanation for the basis of the estimate.

**P10** (B) A general statement of the kind of work furnished by the employee and the dates of employment.

**P11** (c) For the purpose of the Secretary of State’s index pursuant to Sections 9515, 9516, and 9522 of the Commercial Code and for the purpose of the issuance of a certificate pursuant to Section 9519 or 9528 of the Commercial Code, the Secretary of State shall treat a notice of lien pursuant to this section as a financing statement.

**P12** (d) The lien attaches to all personal property that is owned by the employer at the time of the filing of the notice of lien, or that is subsequently acquired by the employer, that can be made subject to a security interest under the Commercial Code.

**P13** (e) The Labor Commissioner shall file a termination statement, releasing the lien created under this section, upon final satisfaction of any judgment entered in favor of the employee, upon adjudication of the claim in favor of the employer, upon
the filing of a surety bond in a form acceptable to the Labor Commissioner sufficient to secure the claim.

**P14** (f) The notice of claim of lien to which the termination statement relates ceases to be effective upon the filing of a termination statement with the office of the Secretary of State.

**P15** A termination statement for a notice of lien may be filed in the same manner as a termination statement for a financing statement filed pursuant to Section 9513 of the Commercial Code.

**P16** (g) Unless the lien is satisfied or released, a lien under this section shall continue until 10 years from the date of its creation.

**P17** (h) Prior to using this lien procedure in this section, the Labor Commissioner shall provide at least 20 days’ preliminary notice to the employer.

**P18** The preliminary notice shall advise the employer of the nature and
amount of the employee’s claim and of the Labor Commissioner’s authority to create a lien on the employer’s personal property to secure payment of the claim.

**P19** (i) The Labor Commissioner shall serve the preliminary notice on the employer by certified mail with return receipt requested, evidenced by a certificate of mailing, postage prepaid, addressed to the employer at the employer’s residence or place of business.

**P20** The Labor Commissioner shall serve a copy of any notice of lien on the employer in the same manner.

**P21** (j) Upon entry of a final order, decision, or award issued in an appeal pursuant to Section 98.2 against the employer for unpaid wages, or entry of a final judgment against the employer for unpaid wages in an action filed in the superior court, the Labor Commissioner may bring an action to foreclose on any lien created pursuant to this section.

**P22** (k) A lien created pursuant to this section in addition to any other lien rights available to an employee or to the Labor Commissioner shall not be construed to limit those rights.
-/

/-!
## Choices made where the text is open

- P13: the triggers for filing a termination statement (final satisfaction of judgment, adjudication for the employer, filing of a surety bond) are listed with no "or"/"and". I treated release as the header's satisfiedOrReleased input and did not model the duty.
- P16: is the lien still in effect on the exact 10-year anniversary? I read "until 10 years from" as ending on that date (in effect only if strictly earlier).
- P21: may the Commissioner foreclose only while the lien is still in effect (not released or expired)? I applied only the P21 condition (final order or judgment entered) and did not check lienInEffect.
- P17: "at least 20 days" counted as whole days given, 20 being enough; how days are counted from service is not stated.
- P18/P19: I required both the notice content and the certified-mail service before the lien procedure may be used; I read "prior to using this lien procedure" as covering both.
- Whether the lien is still in effect on the exact 10-year anniversary of its creation ("continue until 10 years from the date of its creation").
- Whether foreclosure (P21) also requires that the lien still be in effect or was validly created.
-/

/-!
## Points a checker marked as unclear or missing

- P16 'continue until 10 years from the date of its creation'. The code treats the lien as ended on the 10-year anniversary day itself; 'until' could also include that day. Either is a fair reading.
- The P13 triggers for when the Commissioner must file a termination statement are not modelled; only the satisfiedOrReleased and terminationStatementFiled outcomes are inputs.
- The P03-P12 filing form contents and attachment scope are not modelled.
-/

namespace CaliforniaLaw.LAB.S238_3

/-- A calendar date (year, month 1-12, day 1-31). -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a Labor Commissioner lien for unpaid wages (Labor Code 238.3). -/
structure Case where
  /-- The employer conducts business in violation of Section 238 (P01). -/
  employerViolatesSection238 : Bool := false
  /-- The employer has personal property in California (P01). -/
  employerHasCaliforniaPersonalProperty : Bool := true
  /-- Whole days of preliminary notice given to the employer before using the lien procedure (P17). -/
  preliminaryNoticeDays : Nat := 0
  /-- The preliminary notice advised the employer of the nature and amount of the claim and of the authority to create a lien (P18). -/
  noticeContentComplete : Bool := false
  /-- The preliminary notice was served by certified mail, return receipt requested, with certificate of mailing, postage prepaid, to the employer's residence or place of business (P19). -/
  servedByCertifiedMail : Bool := false
  /-- Wages claimed owed to the employee, in cents (P01). -/
  wagesCents : Nat := 0
  /-- Interest claimed, in cents (P01). -/
  interestCents : Nat := 0
  /-- Penalties claimed, in cents (P01). -/
  penaltiesCents : Nat := 0
  /-- Attorney's fees claimed in the Section 98 hearing, in cents (P02). Counted in the lien only if `feesSpecificallyAllowedByCode` is true. -/
  attorneyFeesCents : Nat := 0
  /-- This code specifically allows these attorney's fees to be recovered (e.g. Section 2673.1(f) or 2802), and they arise during a hearing under Section 98 (P02). Whether already awarded is not required. -/
  feesSpecificallyAllowedByCode : Bool := false
  /-- Date the lien was created (P16). -/
  creationDate : Date := {}
  /-- The date on which the question is asked (P16). -/
  currentDate : Date := {}
  /-- The lien has been satisfied or released (P13, P16). -/
  satisfiedOrReleased : Bool := false
  /-- A termination statement has been filed with the Secretary of State (P14). -/
  terminationStatementFiled : Bool := false
  /-- A final order, decision, or award on an appeal under Section 98.2 for unpaid wages, or a final superior court judgment for unpaid wages, has been entered against the employer (P21). -/
  finalOrderOrJudgmentEntered : Bool := false
  deriving DecidableEq, Repr

/-- Helper: date a is strictly before date b. -/
def dateLt (a b : Date) : Bool :=
  if a.year != b.year then decide (a.year < b.year)
  else if a.month != b.month then decide (a.month < b.month)
  else decide (a.day < b.day)

/-- True if the Labor Commissioner may use the lien procedure: employer violates Section 238, has California personal property, and at least 20 days' preliminary notice with required content was served by certified mail (P01, P17-P19). -/
-- P01: "may create a lien on any personal property in California of an employer that conducts business in violation of Section 238"
-- P17: "at least 20 days' preliminary notice"
-- P18: notice "shall advise the employer of the nature and amount of the employee's claim and of the ... authority to create a lien"
-- P19: "serve the preliminary notice on the employer by certified mail with return receipt requested"
def lienMayBeCreated (c : Case) : Bool :=
  c.employerViolatesSection238 && c.employerHasCaliforniaPersonalProperty &&
    decide (c.preliminaryNoticeDays ≥ 20) && c.noticeContentComplete && c.servedByCertifiedMail

/-- Maximum lien amount in cents: wages + interest + penalties + allowed attorney's fees (P01, P02). Does NOT test whether the lien may be created. -/
-- P01: "for the full amount of any wages, interest, and penalties claimed"
-- P02: "To the extent attorney's fees are specifically allowed to be recovered by this code ... the Labor Commissioner may include that amount in the lien."
def lienAmountCents (c : Case) : Nat :=
  c.wagesCents + c.interestCents + c.penaltiesCents +
    (if c.feesSpecificallyAllowedByCode then c.attorneyFeesCents else 0)

/-- True if an existing lien is still in effect on the current date: not satisfied or released, no termination statement filed, and less than 10 years from its creation date (P14, P16). -/
-- P14: "ceases to be effective upon the filing of a termination statement"
-- P16: "Unless the lien is satisfied or released, a lien under this section shall continue until 10 years from the date of its creation."
-- P13 (when the Commissioner must file termination) is unclear; satisfaction/release is taken as given by the input flag.
-- At exactly 10 years from creation the lien is no longer in effect (header: "less than 10 years").
def lienInEffect (c : Case) : Bool :=
  let expiry : Date := { year := c.creationDate.year + 10, month := c.creationDate.month, day := c.creationDate.day }
  !c.satisfiedOrReleased && !c.terminationStatementFiled && dateLt c.currentDate expiry

/-- True if the Labor Commissioner may bring an action to foreclose on the lien (P21). Does NOT cover the outcome of the action. -/
-- P21: "Upon entry of a final order, decision, or award ... or entry of a final judgment against the employer for unpaid wages ..., the Labor Commissioner may bring an action to foreclose on any lien"
def mayForeclose (c : Case) : Bool :=
  c.finalOrderOrJudgmentEntered

#guard lienMayBeCreated { employerViolatesSection238 := true, preliminaryNoticeDays := 20, noticeContentComplete := true, servedByCertifiedMail := true }
#guard !lienMayBeCreated { employerViolatesSection238 := true, preliminaryNoticeDays := 19, noticeContentComplete := true, servedByCertifiedMail := true }
#guard lienMayBeCreated { employerViolatesSection238 := true, preliminaryNoticeDays := 21, noticeContentComplete := true, servedByCertifiedMail := true }
#guard !lienMayBeCreated { employerViolatesSection238 := false, preliminaryNoticeDays := 30, noticeContentComplete := true, servedByCertifiedMail := true }
#guard !lienMayBeCreated { employerViolatesSection238 := true, preliminaryNoticeDays := 30, noticeContentComplete := false, servedByCertifiedMail := true }
#guard !lienMayBeCreated { employerViolatesSection238 := true, preliminaryNoticeDays := 30, noticeContentComplete := true, servedByCertifiedMail := false }
#guard !lienMayBeCreated { employerViolatesSection238 := true, employerHasCaliforniaPersonalProperty := false, preliminaryNoticeDays := 30, noticeContentComplete := true, servedByCertifiedMail := true }
#guard lienAmountCents { wagesCents := 1000, interestCents := 100, penaltiesCents := 200, attorneyFeesCents := 50, feesSpecificallyAllowedByCode := true } == 1350
#guard lienAmountCents { wagesCents := 1000, interestCents := 100, penaltiesCents := 200, attorneyFeesCents := 50 } == 1300
#guard lienInEffect { creationDate := { year := 2016, month := 1, day := 1 }, currentDate := { year := 2025, month := 12, day := 31 } }
#guard !lienInEffect { creationDate := { year := 2016, month := 1, day := 1 }, currentDate := { year := 2026, month := 1, day := 1 } }
#guard !lienInEffect { creationDate := { year := 2016, month := 1, day := 1 }, currentDate := { year := 2026, month := 1, day := 2 } }
#guard !lienInEffect { creationDate := { year := 2016, month := 1, day := 1 }, currentDate := { year := 2020, month := 1, day := 1 }, satisfiedOrReleased := true }
#guard !lienInEffect { creationDate := { year := 2016, month := 1, day := 1 }, currentDate := { year := 2020, month := 1, day := 1 }, terminationStatementFiled := true }
#guard mayForeclose { finalOrderOrJudgmentEntered := true }
#guard !mayForeclose {}

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- lien ok at 20 days notice (P01 P17 P18 P19): at least 20 days
#guard (lienMayBeCreated {employerViolatesSection238 := true, preliminaryNoticeDays := 20, noticeContentComplete := true, servedByCertifiedMail := true} == true)

-- lien 19 days notice (P17): under 20 days
#guard (lienMayBeCreated {employerViolatesSection238 := true, preliminaryNoticeDays := 19, noticeContentComplete := true, servedByCertifiedMail := true} == false)

-- lien 21 days notice (P17): over 20 days
#guard (lienMayBeCreated {employerViolatesSection238 := true, preliminaryNoticeDays := 21, noticeContentComplete := true, servedByCertifiedMail := true} == true)

-- no 238 violation (P01): employer must violate 238
#guard (lienMayBeCreated {employerViolatesSection238 := false, preliminaryNoticeDays := 30, noticeContentComplete := true, servedByCertifiedMail := true} == false)

-- no California property (P01): lien on personal property in California
#guard (lienMayBeCreated {employerViolatesSection238 := true, employerHasCaliforniaPersonalProperty := false, preliminaryNoticeDays := 30, noticeContentComplete := true, servedByCertifiedMail := true} == false)

-- notice content incomplete (P18): notice must advise of claim and authority
#guard (lienMayBeCreated {employerViolatesSection238 := true, preliminaryNoticeDays := 30, noticeContentComplete := false, servedByCertifiedMail := true} == false)

-- not certified mail (P19): must serve by certified mail
#guard (lienMayBeCreated {employerViolatesSection238 := true, preliminaryNoticeDays := 30, noticeContentComplete := true, servedByCertifiedMail := false} == false)

-- amount with allowed fees (P01 P02): 100000+5000+20000+30000
#guard (lienAmountCents {wagesCents := 100000, interestCents := 5000, penaltiesCents := 20000, attorneyFeesCents := 30000, feesSpecificallyAllowedByCode := true} == 155000)

-- amount fees not allowed (P01 P02): fees only if code allows
#guard (lienAmountCents {wagesCents := 100000, interestCents := 5000, penaltiesCents := 20000, attorneyFeesCents := 30000, feesSpecificallyAllowedByCode := false} == 125000)

-- in effect day before 10 years (P16): less than 10 years
#guard (lienInEffect {creationDate := {year := 2016, month := 1, day := 15}, currentDate := {year := 2026, month := 1, day := 14}} == true)

-- after 10 years (P16): beyond 10 years
#guard (lienInEffect {creationDate := {year := 2016, month := 1, day := 15}, currentDate := {year := 2026, month := 1, day := 16}} == false)

-- in effect after 4 years (P16): well within 10 years
#guard (lienInEffect {creationDate := {year := 2016, month := 1, day := 15}, currentDate := {year := 2020, month := 6, day := 1}} == true)

-- satisfied (P16): unless satisfied or released
#guard (lienInEffect {creationDate := {year := 2016, month := 1, day := 15}, currentDate := {year := 2020, month := 6, day := 1}, satisfiedOrReleased := true} == false)

-- termination filed (P14): ceases on termination statement
#guard (lienInEffect {creationDate := {year := 2016, month := 1, day := 15}, currentDate := {year := 2020, month := 6, day := 1}, terminationStatementFiled := true} == false)

-- foreclose after final judgment (P21): final order or judgment entered
#guard (mayForeclose {employerViolatesSection238 := true, preliminaryNoticeDays := 20, noticeContentComplete := true, servedByCertifiedMail := true, creationDate := {year := 2020, month := 1, day := 1}, currentDate := {year := 2022, month := 1, day := 1}, finalOrderOrJudgmentEntered := true} == true)

-- no foreclosure without final judgment (P21): needs final order or judgment
#guard (mayForeclose {employerViolatesSection238 := true, preliminaryNoticeDays := 20, noticeContentComplete := true, servedByCertifiedMail := true, creationDate := {year := 2020, month := 1, day := 1}, currentDate := {year := 2022, month := 1, day := 1}, finalOrderOrJudgmentEntered := false} == false)

end CaliforniaLaw.LAB.S238_3
