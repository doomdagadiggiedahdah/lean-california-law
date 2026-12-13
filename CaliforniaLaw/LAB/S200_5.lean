/-!
# Labor Code § 200.5

Status: **passed**

## The law

Stats. 2011, Ch. 655, Sec. 3 (AB 469, 2011-12 session). In force from 2012-01-01.

**P01** (a) Notwithstanding any provision of this code or Section 340 of the Code of Civil Procedure, to collect a civil penalty, fee, or penalty fee under this division, the Division of Labor Standards Enforcement shall commence an action within three years from the date the penalty or fee became final.

**P02** Upon commencement of an action, the clerk of the superior court shall enter judgment immediately in conformity therewith.

**P03** (b) This section applies only to penalty assessments or fees that became final on or after the effective date of the act adding this section.

**P04** (c) For purposes of this
section, “commence an action” means to file a request for entry of judgment on a civil penalty or fee with the clerk of the superior court of the relevant county.

**P05** (d) For purposes of this section, “final” means the time to appeal has expired and there is no appeal pending.
-/

/-!
## Choices made where the text is open

- "Within three years from the date ... became final": I counted to the same month and day three years later, inclusive (filing on that anniversary is timely). Is the final day included?
- If the final date is 29 February, the anniversary does not exist in a non-leap year. I treated 28 February as the last timely day and 1 March as late. Should 1 March count as timely?
- A request filed before the final date is treated as timely (no lower bound). Should a premature filing count as commencing the action?
- P02 (clerk enters judgment immediately) is not modelled; it is a duty of the clerk and does not affect timeliness.
- The list of facts has no field for the filing being for the right amount or the right penalty ("on a civil penalty or fee"); I assume any filing in the relevant county counts.
- Final date of February 29 (e.g. 2016-02-29): the section does not say whether three years later ends on February 28 or March 1, 2019.
- Filing date earlier than the final date (request filed before the penalty became final): "within three years from the date the penalty became final" can be read as only an end limit, or as needing the filing to come on or after the final date.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'within three years from the date the penalty or fee became final' -- a filing dated before finalDate counts as timely in the Lean (dateLe g (f+3)). The text sets only an end limit and does not plainly say an early filing is untimely, so this is a fair reading. E.g. actionTimely {finalDate := some ⟨2013,5,10⟩, filingDate := some ⟨2013,1,1⟩} == true.
- P01 29 February final date -- the Lean takes the deadline in a non-leap year as 28 Feb (1 Mar late). The text does not say; 1 March would also be a defensible reading.
- P01 deadline counted inclusive of the same calendar date three years later. This is the natural reading, and the code does it.
- P02 (clerk shall enter judgment immediately) is not modeled. It is a duty of the clerk and does not change whether the section applies or the action was timely.
- P03 -- when the section does not apply (final before 2012-01-01, or not a penalty/fee under the division), actionTimely returns false. The section does not decide timeliness in those cases (another limit such as CCP §340 may govern). Callers must use sectionApplies to tell 'not timely' from 'not governed'; the docstring says so.
- Date has no validity check (e.g. month 13 or day 31 in February is accepted). Does not matter for valid inputs.
-/

namespace CaliforniaLaw.LAB.S200_5

/-- A calendar date (Gregorian). -/
structure Date where
  /-- Four-digit year, e.g. 2013. -/
  year : Nat
  /-- Month number, 1 to 12. -/
  month : Nat
  /-- Day of month, 1 to 31. -/
  day : Nat
  deriving DecidableEq, Repr

/-- The facts about one civil penalty or fee that the Division of Labor Standards Enforcement (DLSE) wants to collect. -/
structure Case where
  /-- P01: true if the amount is a civil penalty, fee, or penalty fee under the Labor Code division
  that contains this section (the amount the DLSE seeks to collect). -/
  isPenaltyOrFeeUnderDivision : Bool := true
  /-- P03, P05: the date on which the penalty assessment or fee became final, meaning the time to
  appeal has expired AND no appeal is pending (if an appeal was pending, the date that appeal
  ended and no further appeal time remained). `none` if it has not yet become final. -/
  finalDate : Option Date := none
  /-- P04: the date on which the DLSE filed a request for entry of judgment on the civil penalty
  or fee with the clerk of the superior court. `none` if no such request has been filed. -/
  filingDate : Option Date := none
  /-- P04: true if that request was filed with the clerk of the superior court of the relevant
  county; false if it was filed elsewhere (e.g. the wrong county or a different court).
  Ignored when `filingDate` is `none`. -/
  filedInRelevantCounty : Bool := true
  deriving DecidableEq, Repr

/-- Helper: `a` is on or before `b`. -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year) ||
  (a.year == b.year &&
    (decide (a.month < b.month) || (a.month == b.month && decide (a.day ≤ b.day))))

/-- Helper: the same month and day, `n` years later. A 29 February has no anniversary in a
non-leap year; it is kept as (year+n, 2, 29), so a filing on 1 March of that year is late
(plainest reading; see the open points above). -/
def addYears (d : Date) (n : Nat) : Date :=
  { year := d.year + n, month := d.month, day := d.day }

/-- P01: "to collect a civil penalty, fee, or penalty fee under this division".
P03: "This section applies only to penalty assessments or fees that became final on or after
the effective date of the act adding this section."
P05: "'final' means the time to appeal has expired and there is no appeal pending."
(The header's `finalDate` already encodes P05. Effective date: 2012-01-01.)

Whether this section's three-year limit governs the case at all (P01, P03): true only if the
amount is a civil penalty, fee, or penalty fee under the division and it became final on or
after 2012-01-01 (the effective date). It is false if it is not yet final. It does NOT say
whether the action was timely. -/
def sectionApplies (c : Case) : Bool :=
  c.isPenaltyOrFeeUnderDivision &&
  match c.finalDate with
  | none => false
  | some f => dateLe { year := 2012, month := 1, day := 1 } f

/-- P01: "the Division of Labor Standards Enforcement shall commence an action within three years
from the date the penalty or fee became final."
P04: "'commence an action' means to file a request for entry of judgment on a civil penalty or
fee with the clerk of the superior court of the relevant county."

Whether the DLSE commenced its action in time (P01, P04): true if the section applies and a
request for entry of judgment was filed with the proper superior court clerk no later than three
years after the final date. It is false if the section applies but no proper filing was made
within that time. It does NOT cover whether the underlying penalty was valid, nor cases where
the section does not apply (those return false too; use `sectionApplies` to tell them apart). -/
def actionTimely (c : Case) : Bool :=
  sectionApplies c &&
  match c.finalDate, c.filingDate with
  | some f, some g => c.filedInRelevantCounty && dateLe g (addYears f 3)
  | _, _ => false

-- Tests
-- exactly three years after the final date: timely
#guard actionTimely { finalDate := some ⟨2013, 5, 10⟩, filingDate := some ⟨2016, 5, 10⟩ } == true
-- one day over
#guard actionTimely { finalDate := some ⟨2013, 5, 10⟩, filingDate := some ⟨2016, 5, 11⟩ } == false
-- one day under
#guard actionTimely { finalDate := some ⟨2013, 5, 10⟩, filingDate := some ⟨2016, 5, 9⟩ } == true
-- wrong county
#guard actionTimely { finalDate := some ⟨2013, 5, 10⟩, filingDate := some ⟨2014, 1, 1⟩, filedInRelevantCounty := false } == false
-- no filing
#guard actionTimely { finalDate := some ⟨2013, 5, 10⟩ } == false
-- final on the effective date: applies
#guard sectionApplies { finalDate := some ⟨2012, 1, 1⟩ } == true
-- final one day before the effective date: does not apply
#guard sectionApplies { finalDate := some ⟨2011, 12, 31⟩ } == false
-- not final yet
#guard sectionApplies {} == false
-- not a penalty or fee under the division
#guard sectionApplies { isPenaltyOrFeeUnderDivision := false, finalDate := some ⟨2013, 1, 1⟩ } == false
-- section does not apply, so not timely even if filed
#guard actionTimely { finalDate := some ⟨2011, 6, 1⟩, filingDate := some ⟨2011, 7, 1⟩ } == false
-- 29 February final date: 1 March three years on is late
#guard actionTimely { finalDate := some ⟨2012, 2, 29⟩, filingDate := some ⟨2015, 3, 1⟩ } == false
#guard actionTimely { finalDate := some ⟨2012, 2, 29⟩, filingDate := some ⟨2015, 2, 28⟩ } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- final exactly on effective date (P03): final on or after 2012-01-01 applies
#guard (sectionApplies {finalDate := some ⟨2012, 1, 1⟩} == true)

-- final day before effective date (P03): became final before the effective date
#guard (sectionApplies {finalDate := some ⟨2011, 12, 31⟩} == false)

-- final day after effective date (P03): after the effective date
#guard (sectionApplies {finalDate := some ⟨2012, 1, 2⟩} == true)

-- not yet final (P03 P05): only penalties that became final are covered
#guard (sectionApplies {finalDate := none} == false)

-- not a penalty or fee under division (P01 P03): section covers only penalties/fees under this division
#guard (sectionApplies {isPenaltyOrFeeUnderDivision := false, finalDate := some ⟨2014, 5, 5⟩} == false)

-- not a penalty, filed in time (P01 P04): section does not apply, so false
#guard (actionTimely {isPenaltyOrFeeUnderDivision := false, finalDate := some ⟨2014, 5, 5⟩, filingDate := some ⟨2015, 5, 5⟩} == false)

-- filed one year after final (P01 P04): well within three years
#guard (actionTimely {finalDate := some ⟨2013, 6, 15⟩, filingDate := some ⟨2014, 6, 15⟩} == true)

-- filed day before 3-year anniversary (P01 P04): within three years
#guard (actionTimely {finalDate := some ⟨2012, 3, 10⟩, filingDate := some ⟨2015, 3, 9⟩} == true)

-- filed on 3-year anniversary (P01 P04): no later than three years after the final date
#guard (actionTimely {finalDate := some ⟨2012, 3, 10⟩, filingDate := some ⟨2015, 3, 10⟩} == true)

-- filed day after 3-year anniversary (P01 P04): more than three years
#guard (actionTimely {finalDate := some ⟨2012, 3, 10⟩, filingDate := some ⟨2015, 3, 11⟩} == false)

-- year-end deadline, next day (P01 P04): deadline 2015-12-31 passed
#guard (actionTimely {finalDate := some ⟨2012, 12, 31⟩, filingDate := some ⟨2016, 1, 1⟩} == false)

-- year-end deadline, on it (P01 P04): exactly three years
#guard (actionTimely {finalDate := some ⟨2012, 12, 31⟩, filingDate := some ⟨2015, 12, 31⟩} == true)

-- later year, earlier month (P01 P04): 2016-05-20 is before 2016-06-15
#guard (actionTimely {finalDate := some ⟨2013, 6, 15⟩, filingDate := some ⟨2016, 5, 20⟩} == true)

-- later month, smaller day (P01 P04): 2016-07-01 is after 2016-06-15
#guard (actionTimely {finalDate := some ⟨2013, 6, 15⟩, filingDate := some ⟨2016, 7, 1⟩} == false)

-- four years late (P01 P04): more than three years
#guard (actionTimely {finalDate := some ⟨2013, 6, 15⟩, filingDate := some ⟨2017, 6, 15⟩} == false)

-- no filing (P01 P04): action never commenced
#guard (actionTimely {finalDate := some ⟨2013, 6, 15⟩, filingDate := none} == false)

-- filed in wrong county, in time (P04): must be filed with clerk of relevant county
#guard (actionTimely {finalDate := some ⟨2013, 6, 15⟩, filingDate := some ⟨2014, 1, 1⟩, filedInRelevantCounty := false} == false)

-- wrong county and late (P01 P04): both defects
#guard (actionTimely {finalDate := some ⟨2013, 6, 15⟩, filingDate := some ⟨2017, 1, 1⟩, filedInRelevantCounty := false} == false)

-- final before effective date, filed promptly (P03): section does not apply, so false
#guard (actionTimely {finalDate := some ⟨2011, 12, 31⟩, filingDate := some ⟨2012, 6, 1⟩} == false)

-- final on effective date, filed on anniversary (P01 P03 P04): applies and exactly three years
#guard (actionTimely {finalDate := some ⟨2012, 1, 1⟩, filingDate := some ⟨2015, 1, 1⟩} == true)

-- final on effective date, filed day late (P01 P03 P04): applies but over three years
#guard (actionTimely {finalDate := some ⟨2012, 1, 1⟩, filingDate := some ⟨2015, 1, 2⟩} == false)

-- not final, filed (P01 P05): not final, section does not apply
#guard (actionTimely {finalDate := none, filingDate := some ⟨2014, 1, 1⟩} == false)

-- applies regardless of filing (P03): applicability depends only on type and final date
#guard (sectionApplies {finalDate := some ⟨2013, 6, 15⟩, filingDate := some ⟨2020, 1, 1⟩, filedInRelevantCounty := false} == true)

end CaliforniaLaw.LAB.S200_5
