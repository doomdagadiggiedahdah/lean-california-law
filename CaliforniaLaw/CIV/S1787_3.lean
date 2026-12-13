/-!
# Civil Code § 1787.3

Status: **passed**

## The law

Stats. 1976, Ch. 1072. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** (a) Any creditor who fails to comply with any requirement of Section 1787.2 shall be liable for any actual damages sustained by an applicant as a result of such failure.

**P02** (b) Any creditor, other than a government or governmental subdivision or agency, who fails to comply with any requirement imposed under this title shall be liable to the aggrieved applicant for punitive damages in an amount not greater than ten thousand dollars ($10,000), in addition to any actual damages provided in subdivision (a), except that in the case of a class action the total recovery under this subdivision
shall not exceed the lesser of five hundred thousand dollars ($500,000) or 1 percent of the net worth of the creditor.

**P03** In determining the amount of such damages in any action, the court shall consider, among other relevant factors, the amount of any actual damages awarded, the frequency and persistence of failures of compliance by the creditor, the resources of the creditor, the number of persons adversely affected, and the extent to which the creditor’s failure of compliance was intentional.

**P04** (c) In the case of any action brought by an aggrieved applicant under subdivision (a) or (b), the costs of the action, together with a reasonable attorney’s fee as determined by the court, shall be added to any damages awarded by the court.

**P05** (d) No provision of this title imposing liability shall apply to any act done or omitted in good faith in conformity with any official rule, regulation,
or interpretation thereby by the Board of Governors of the Federal Reserve System or in conformity with any interpretation or approval by an official or employee of the Federal Reserve System duly authorized by the board to issue such interpretations or approvals under such procedures as the board may prescribe therefor, notwithstanding that after such act or omission has occurred, such rule, regulation, interpretation, or approval is amended, rescinded, or determined by judicial or other authority to be invalid for any reason.

**P06** (e) Actions alleging a failure to comply with any requirement of Section 1787.2 shall be brought within two years from the date of the occurrence of the violation.
-/

/-!
## Choices made where the text is open

- P06 "within two years from the date of the occurrence": I counted exactly two years later (same month and day) as still timely. For a violation on February 29, the two-year date does not exist; my rule treats it as February 29 and so March 1 is late and February 28 is timely. Confirm.
- P02 class actions: the lesser of $500,000 or 1 percent of net worth replaces the $10,000 figure as the total cap; I did not also limit it to $10,000 per applicant. Confirm.
- P02 punitive damages apply to any failure under "this title", wider than Section 1787.2; I used failedTitleRequirement for that and failedSection1787_2 for P01.
- P05 defense is applied to both actual and punitive damages; it says "No provision of this title imposing liability".
- P02 applies the "other than a government" exclusion only to punitive damages; actual damages (P01) have no such exclusion.
- P03 (factors for the amount) is for the court; P04 (costs and attorney fees) has no function in the header.
- P06 only lists failures under Section 1787.2; no time limit is given here for other title violations under P02.
- Action brought exactly on the two-year anniversary of the violation: whether "within two years" includes that day.
- In a class action, whether the $10,000 per-applicant limit also applies in addition to the class-wide lesser-of cap (e.g. a class of one with large net worth).
- Punitive cap when failedSection1787_2 is true but failedTitleRequirement is false (inconsistent facts).
-/

/-!
## Points a checker marked as unclear or missing

- The punitive cap depends only on failedTitleRequirement. A case with failedSection1787_2 := true and failedTitleRequirement := false gets a cap of 0, but those facts contradict the field doc, which says title failures include 1787.2.
- The two-year limit is inclusive of the anniversary date. Government creditors stay liable for actual damages under P01, which is correct.
- actionTimely does not check whether the action alleges a 1787.2 failure. P06 limits only those actions, so the two-year limit would be wrongly applied to other title claims.
-/

namespace CaliforniaLaw.CIV.S1787_3

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one claim against a creditor. -/
structure Case where
  /-- Creditor failed to comply with a requirement of Section 1787.2 (P01). -/
  failedSection1787_2 : Bool := false
  /-- Creditor failed to comply with any requirement imposed under this title (includes 1787.2) (P02). -/
  failedTitleRequirement : Bool := false
  /-- Actual damages sustained by the applicant as a result, in cents (P01). -/
  actualDamagesCents : Nat := 0
  /-- Creditor is a government, governmental subdivision or agency (P02). -/
  creditorIsGovernment : Bool := false
  /-- The action is a class action (P02). -/
  isClassAction : Bool := false
  /-- Net worth of the creditor in cents (P02). -/
  creditorNetWorthCents : Nat := 0
  /-- The act or omission was in good faith conformity with an official rule, regulation, interpretation or approval of the Federal Reserve Board or its authorized official, even if later amended, rescinded or held invalid (P05). -/
  goodFaithFedReserveConformity : Bool := false
  /-- Date the violation occurred (P06). -/
  violationDate : Date := {}
  /-- Date the action was brought (P06). -/
  actionDate : Date := {}
  deriving DecidableEq, Repr

/-- True if the creditor is liable for actual damages under P01: failed a 1787.2 requirement and the good faith Federal Reserve defense (P05) does not apply. Does NOT cover the amount, costs or fees. -/
/- P01: "Any creditor who fails to comply with any requirement of Section 1787.2 shall be liable for any actual
   damages sustained by an applicant as a result of such failure."
   P05: "No provision of this title imposing liability shall apply to any act done or omitted in good faith in
   conformity with any official rule, regulation, or interpretation ... of the Board of Governors of the Federal
   Reserve System" -/
def liableForActualDamages (c : Case) : Bool :=
  c.failedSection1787_2 && !c.goodFaithFedReserveConformity

/-- Maximum punitive damages in cents (P02): none (0) if the creditor is a government, there is no failure, or the P05 defense applies; $10,000 for an individual action; for a class action the lesser of $500,000 or 1 percent of the creditor's net worth (rounded down). It is a ceiling, not the amount awarded. Does NOT include actual damages, costs or fees. -/
/- P02: "Any creditor, other than a government or governmental subdivision or agency, who fails to comply with any
   requirement imposed under this title shall be liable to the aggrieved applicant for punitive damages in an
   amount not greater than ten thousand dollars ($10,000) ... except that in the case of a class action the
   total recovery under this subdivision shall not exceed the lesser of five hundred thousand dollars
   ($500,000) or 1 percent of the net worth of the creditor."
   $10,000 = 1000000 cents; $500,000 = 50000000 cents; 1 percent of net worth = net worth / 100 (rounded down).
   "Failure" is taken from failedTitleRequirement (which the header says includes 1787.2). -/
def punitiveDamagesCapCents (c : Case) : Nat :=
  if c.creditorIsGovernment || !c.failedTitleRequirement || c.goodFaithFedReserveConformity then 0
  else if c.isClassAction then min 50000000 (c.creditorNetWorthCents / 100)
  else 1000000

/-- True if an action for a 1787.2 failure was brought within two years of the violation date (P06). -/
/- P06: "Actions alleging a failure to comply with any requirement of Section 1787.2 shall be brought within two
   years from the date of the occurrence of the violation."
   Timely if the action date is on or before the violation date plus two years (same month and day). -/
def actionTimely (c : Case) : Bool :=
  let key := fun (d : Date) => d.year * 10000 + d.month * 100 + d.day
  decide (key c.actionDate ≤ key c.violationDate + 20000)

#guard liableForActualDamages { failedSection1787_2 := true } = true
#guard liableForActualDamages {} = false
#guard liableForActualDamages { failedSection1787_2 := true, goodFaithFedReserveConformity := true } = false
#guard punitiveDamagesCapCents { failedTitleRequirement := true } = 1000000
#guard punitiveDamagesCapCents {} = 0
#guard punitiveDamagesCapCents { failedTitleRequirement := true, creditorIsGovernment := true } = 0
#guard punitiveDamagesCapCents { failedTitleRequirement := true, goodFaithFedReserveConformity := true } = 0
#guard punitiveDamagesCapCents { failedTitleRequirement := true, isClassAction := true, creditorNetWorthCents := 100000000000 } = 50000000
#guard punitiveDamagesCapCents { failedTitleRequirement := true, isClassAction := true, creditorNetWorthCents := 1000000 } = 10000
#guard punitiveDamagesCapCents { failedTitleRequirement := true, isClassAction := true, creditorNetWorthCents := 199 } = 1
#guard punitiveDamagesCapCents { failedTitleRequirement := true, isClassAction := true, creditorNetWorthCents := 5000000000 } = 50000000
#guard punitiveDamagesCapCents { failedTitleRequirement := true, isClassAction := true, creditorNetWorthCents := 4999999999 } = 49999999
#guard actionTimely { violationDate := { year := 2020, month := 3, day := 10 }, actionDate := { year := 2022, month := 3, day := 10 } } = true
#guard actionTimely { violationDate := { year := 2020, month := 3, day := 10 }, actionDate := { year := 2022, month := 3, day := 11 } } = false
#guard actionTimely { violationDate := { year := 2020, month := 3, day := 10 }, actionDate := { year := 2022, month := 3, day := 9 } } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- liable actual (P01): failed 1787.2
#guard (liableForActualDamages {failedSection1787_2 := true, failedTitleRequirement := true, actualDamagesCents := 50000} == true)

-- no failure not liable (P01): no failure
#guard (liableForActualDamages {failedSection1787_2 := false, actualDamagesCents := 50000} == false)

-- good faith defense actual (P01 P05): good faith Fed conformity
#guard (liableForActualDamages {failedSection1787_2 := true, failedTitleRequirement := true, goodFaithFedReserveConformity := true} == false)

-- government still liable actual (P01): government exclusion is only in (b)
#guard (liableForActualDamages {failedSection1787_2 := true, failedTitleRequirement := true, creditorIsGovernment := true} == true)

-- individual punitive cap (P02): not greater than $10,000
#guard (punitiveDamagesCapCents {failedSection1787_2 := true, failedTitleRequirement := true} == 1000000)

-- government no punitive (P02): other than a government
#guard (punitiveDamagesCapCents {failedSection1787_2 := true, failedTitleRequirement := true, creditorIsGovernment := true} == 0)

-- government class no punitive (P02): government excluded
#guard (punitiveDamagesCapCents {failedSection1787_2 := true, failedTitleRequirement := true, creditorIsGovernment := true, isClassAction := true, creditorNetWorthCents := 10000000000} == 0)

-- good faith no punitive (P02 P05): P05 defense
#guard (punitiveDamagesCapCents {failedSection1787_2 := true, failedTitleRequirement := true, goodFaithFedReserveConformity := true} == 0)

-- no failure no punitive (P02): no failure
#guard (punitiveDamagesCapCents {} == 0)

-- class big net worth (P02): 1% of $100M = $1M; lesser is $500,000
#guard (punitiveDamagesCapCents {failedSection1787_2 := true, failedTitleRequirement := true, isClassAction := true, creditorNetWorthCents := 10000000000} == 50000000)

-- class small net worth (P02): 1% of $20M = $200,000
#guard (punitiveDamagesCapCents {failedSection1787_2 := true, failedTitleRequirement := true, isClassAction := true, creditorNetWorthCents := 2000000000} == 20000000)

-- class exactly at crossover (P02): 1% of $50M = $500,000 equal
#guard (punitiveDamagesCapCents {failedSection1787_2 := true, failedTitleRequirement := true, isClassAction := true, creditorNetWorthCents := 5000000000} == 50000000)

-- class one dollar over crossover (P02): 1% = 50,000,001 cents, capped at $500,000
#guard (punitiveDamagesCapCents {failedSection1787_2 := true, failedTitleRequirement := true, isClassAction := true, creditorNetWorthCents := 5000000100} == 50000000)

-- class one dollar under crossover (P02): 1% = 49,999,999 cents
#guard (punitiveDamagesCapCents {failedSection1787_2 := true, failedTitleRequirement := true, isClassAction := true, creditorNetWorthCents := 4999999900} == 49999999)

-- class rounding down (P02): 1% of 12345 = 123.45, rounded down
#guard (punitiveDamagesCapCents {failedSection1787_2 := true, failedTitleRequirement := true, isClassAction := true, creditorNetWorthCents := 12345} == 123)

-- class zero net worth (P02): 1% of zero
#guard (punitiveDamagesCapCents {failedSection1787_2 := true, failedTitleRequirement := true, isClassAction := true, creditorNetWorthCents := 0} == 0)

-- timely one day before two years (P06): within two years
#guard (actionTimely {failedSection1787_2 := true, violationDate := {year := 2020, month := 3, day := 15}, actionDate := {year := 2022, month := 3, day := 14}} == true)

-- untimely one day after two years (P06): beyond two years
#guard (actionTimely {failedSection1787_2 := true, violationDate := {year := 2020, month := 3, day := 15}, actionDate := {year := 2022, month := 3, day := 16}} == false)

-- same day (P06): within two years
#guard (actionTimely {failedSection1787_2 := true, violationDate := {year := 2020, month := 3, day := 15}, actionDate := {year := 2020, month := 3, day := 15}} == true)

-- one year later (P06): within two years
#guard (actionTimely {failedSection1787_2 := true, violationDate := {year := 2020, month := 3, day := 15}, actionDate := {year := 2021, month := 3, day := 15}} == true)

-- three years later (P06): beyond two years
#guard (actionTimely {failedSection1787_2 := true, violationDate := {year := 2020, month := 3, day := 15}, actionDate := {year := 2023, month := 3, day := 15}} == false)

end CaliforniaLaw.CIV.S1787_3
