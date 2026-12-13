/-!
# Civil Code § 3346

Status: **passed**

## The law

Stats. 1957, Ch. 2346. In force from between 1957-01-01 and 1959-01-01 (exact day not in files).

**P01** (a) For wrongful injuries to timber, trees, or underwood upon the land of another, or removal thereof, the measure of damages is three times such sum as would compensate for the actual detriment, except that where the trespass was casual or involuntary, or that the defendant in any action brought under this section had probable cause to believe that the land on which the trespass was committed was his own or the land of the person in whose service or by whose direction the act was done, the measure of damages shall be twice the sum as would compensate for the actual detriment, and excepting further that where the wood was taken by the authority of
highway officers for the purpose of repairing a public highway or bridge upon the land or adjoining it, in which case judgment shall only be given in a sum equal to the actual detriment.

**P02** (b) The measure of damages to be assessed against a defendant for any trespass committed while acting in reliance upon a survey of boundary lines which improperly fixes the location of a boundary line, shall be the actual detriment incurred if both of the following conditions exist:

**P03** (1) The trespass was committed by a defendant who either himself procured, or whose principal, lessor, or immediate predecessor in title procured the survey to be made; and

**P04** (2) The survey was made by a person licensed under the laws of this State to practice land surveying.

**P05** (c) Any action
for the damages specified by subdivisions (a) and (b) of this section must be commenced within five years from the date of the trespass.
-/

/-!
## Choices made where the text is open

- P01 "casual or involuntary, or that the defendant ... had probable cause": the grammar is broken; I read it as two alternatives, either of which gives double damages.
- P01: if the trespass was casual and the wood was also taken by highway officers, I give single damages (the last exception).
- P01 final clause is worded as a fragment ("in which case judgment shall only be given in a sum equal to the actual detriment"); I read it as an exception giving single damages.
- (b) applies to "any trespass", not only timber injury. I apply it (single damages) even when injuredOrRemovedTimber is false; otherwise a non-timber trespass returns 0 (not covered by this section). Please confirm.
- (b) is not explicit about how it interacts with (a); I assume it overrides (a) when both conditions are met.
- P03 "defendant ... or whose principal, lessor, or immediate predecessor in title procured the survey": the header merges these into one flag.
- P05 "within five years from the date of the trespass": I count the fifth anniversary as the last timely day. For a trespass on Feb 29 the anniversary does not exist; the comparison by (year, month, day) then makes Feb 28 timely and Mar 1 not.
- P05 limit applies to (a) and (b) damages; for trespasses with no timber injury the limit is not modelled.
- The header has no fact for whether the defendant is a "defendant in any action" with a licensed surveyor being licensed at the time of survey; assumed supplied by surveyorLicensed.
- Action commenced exactly on the fifth anniversary of the trespass: whether "within five years from the date" includes that day is not settled by the words.
- Damages where the trespass did not injure or remove timber (injuredOrRemovedTimber false), with or without a faulty survey: (b) speaks of "any trespass", so whether damages are 0 or actual detriment is unclear.
-/

/-!
## Points a checker marked as unclear or missing

- P01: when highway-officer authority and casual/involuntary trespass coincide, the code gives 1x. The text ('judgment shall only be given in a sum equal to the actual detriment') supports this.
- P02: the survey rule (1x) is applied to 'any trespass', including non-timber trespass, and takes priority over (a). This follows the text.
- P05: 'within five years from the date of the trespass' is computed as inclusive of the fifth anniversary. For a trespass on Feb 29, a filing on Mar 1 five years later counts as late. Both are fair choices.
- the Date type allows invalid dates (e.g., month 13, day 0). dateKey ordering stays consistent for valid dates.
-/

namespace CaliforniaLaw.CIV.S3346

/-- A calendar date. -/
structure Date where
  /-- Four-digit year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a trespass injuring timber or trees (CIV 3346). -/
structure Case where
  /-- Wrongful injury to timber, trees or underwood on another's land, or removal of them. P01 -/
  injuredOrRemovedTimber : Bool := false
  /-- Sum that would compensate for the actual detriment, in cents. P01 -/
  actualDetrimentCents : Nat := 0
  /-- The trespass was casual or involuntary. P01 -/
  casualOrInvoluntary : Bool := false
  /-- Defendant had probable cause to believe the land was his own or that of the person in whose service or at whose direction he acted. P01 -/
  probableCauseBelievedOwnLand : Bool := false
  /-- The wood was taken by authority of highway officers to repair a public highway or bridge on or adjoining the land. P01 -/
  takenByHighwayOfficers : Bool := false
  /-- The trespass was committed in reliance on a survey that improperly fixed a boundary line. P02 -/
  relianceOnFaultySurvey : Bool := false
  /-- The defendant, or his principal, lessor or immediate predecessor in title, procured the survey. P03 -/
  defendantSideProcuredSurvey : Bool := false
  /-- The survey was made by a person licensed in California to practice land surveying. P04 -/
  surveyorLicensed : Bool := false
  /-- Date of the trespass. P05 -/
  trespassDate : Date := {}
  /-- Date the action was commenced. P05 -/
  actionCommencedDate : Date := {}
  deriving DecidableEq, Repr

/-- Helper: the survey rule of (b) applies: reliance on a faulty survey, procured by the defendant side (P03) AND made by a licensed surveyor (P04). -/
-- P02-P04: "shall be the actual detriment incurred if both of the following conditions exist:
-- (1) ... procured the survey ...; and (2) The survey was made by a person licensed ..."
def surveyRuleApplies (c : Case) : Bool :=
  c.relianceOnFaultySurvey && c.defendantSideProcuredSurvey && c.surveyorLicensed

/-- Damages in cents under subdivisions (a) and (b): triple, double, or single the actual detriment. Ignores the time limit of (c). -/
-- P02 (b): "The measure of damages ... for any trespass committed while acting in reliance
-- upon a survey ... shall be the actual detriment" when both conditions hold. Checked first:
-- it covers "any trespass" and is not limited to timber. Flagged in the open points above.
-- P01 (a): "three times such sum as would compensate for the actual detriment, except that
-- where the trespass was casual or involuntary, or that the defendant ... had probable cause
-- to believe that the land ... was his own ..., the measure of damages shall be twice the
-- sum ..., and excepting further that where the wood was taken by the authority of highway
-- officers for the purpose of repairing a public highway or bridge ..., judgment shall only
-- be given in a sum equal to the actual detriment."
-- Highway officers (single) is the most favourable exception, so it is checked before double.
def damagesCents (c : Case) : Nat :=
  if surveyRuleApplies c then c.actualDetrimentCents
  else if !c.injuredOrRemovedTimber then 0
  else if c.takenByHighwayOfficers then c.actualDetrimentCents
  else if c.casualOrInvoluntary || c.probableCauseBelievedOwnLand then 2 * c.actualDetrimentCents
  else 3 * c.actualDetrimentCents

/-- Helper: a numeric key for ordering dates (year, month, day). -/
def dateKey (d : Date) : Nat :=
  d.year * 10000 + d.month * 100 + d.day

/-- Was the action commenced within five years from the date of the trespass (P05)? true = timely. -/
-- P05: "must be commenced within five years from the date of the trespass."
-- The last timely day is the fifth anniversary of the trespass date (inclusive). Flagged.
def timely (c : Case) : Bool :=
  decide (dateKey c.actionCommencedDate ≤ dateKey c.trespassDate + 50000)

#guard damagesCents { injuredOrRemovedTimber := true, actualDetrimentCents := 10000 } == 30000
#guard damagesCents { injuredOrRemovedTimber := true, actualDetrimentCents := 10000, casualOrInvoluntary := true } == 20000
#guard damagesCents { injuredOrRemovedTimber := true, actualDetrimentCents := 10000, probableCauseBelievedOwnLand := true } == 20000
#guard damagesCents { injuredOrRemovedTimber := true, actualDetrimentCents := 10000, takenByHighwayOfficers := true } == 10000
#guard damagesCents { injuredOrRemovedTimber := true, actualDetrimentCents := 10000, takenByHighwayOfficers := true, casualOrInvoluntary := true } == 10000
#guard damagesCents { injuredOrRemovedTimber := true, actualDetrimentCents := 10000, relianceOnFaultySurvey := true, defendantSideProcuredSurvey := true, surveyorLicensed := true } == 10000
#guard damagesCents { injuredOrRemovedTimber := true, actualDetrimentCents := 10000, relianceOnFaultySurvey := true, defendantSideProcuredSurvey := true, surveyorLicensed := false } == 30000
#guard damagesCents { injuredOrRemovedTimber := true, actualDetrimentCents := 10000, relianceOnFaultySurvey := true, defendantSideProcuredSurvey := false, surveyorLicensed := true } == 30000
#guard damagesCents { injuredOrRemovedTimber := false, actualDetrimentCents := 10000 } == 0
#guard timely { trespassDate := { year := 2000, month := 6, day := 15 }, actionCommencedDate := { year := 2005, month := 6, day := 15 } } == true
#guard timely { trespassDate := { year := 2000, month := 6, day := 15 }, actionCommencedDate := { year := 2005, month := 6, day := 16 } } == false
#guard timely { trespassDate := { year := 2000, month := 6, day := 15 }, actionCommencedDate := { year := 2005, month := 6, day := 14 } } == true
#guard timely { trespassDate := { year := 2000, month := 12, day := 31 }, actionCommencedDate := { year := 2006, month := 1, day := 1 } } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- willful timber trespass triple (P01): three times actual detriment
#guard (damagesCents {injuredOrRemovedTimber := true, actualDetrimentCents := 100000} == 300000)

-- casual trespass double (P01): casual or involuntary: twice
#guard (damagesCents {injuredOrRemovedTimber := true, actualDetrimentCents := 100000, casualOrInvoluntary := true} == 200000)

-- probable cause double (P01): probable cause land was his own: twice
#guard (damagesCents {injuredOrRemovedTimber := true, actualDetrimentCents := 100000, probableCauseBelievedOwnLand := true} == 200000)

-- casual and probable cause still double (P01): either ground gives twice; not cumulative
#guard (damagesCents {injuredOrRemovedTimber := true, actualDetrimentCents := 100000, casualOrInvoluntary := true, probableCauseBelievedOwnLand := true} == 200000)

-- highway officers single (P01): only actual detriment
#guard (damagesCents {injuredOrRemovedTimber := true, actualDetrimentCents := 100000, takenByHighwayOfficers := true} == 100000)

-- highway officers and casual single (P01): highway exception: judgment only equal to actual detriment
#guard (damagesCents {injuredOrRemovedTimber := true, actualDetrimentCents := 100000, takenByHighwayOfficers := true, casualOrInvoluntary := true} == 100000)

-- faulty survey, both conditions (P02 P03 P04): (b): actual detriment when both conditions exist
#guard (damagesCents {injuredOrRemovedTimber := true, actualDetrimentCents := 100000, relianceOnFaultySurvey := true, defendantSideProcuredSurvey := true, surveyorLicensed := true} == 100000)

-- faulty survey, unlicensed surveyor (P01 P02 P04): (b) needs both conditions; falls back to triple
#guard (damagesCents {injuredOrRemovedTimber := true, actualDetrimentCents := 100000, relianceOnFaultySurvey := true, defendantSideProcuredSurvey := true, surveyorLicensed := false} == 300000)

-- faulty survey, not procured by defendant side, casual (P01 P02 P03): (b) fails; casual gives double
#guard (damagesCents {injuredOrRemovedTimber := true, actualDetrimentCents := 100000, relianceOnFaultySurvey := true, defendantSideProcuredSurvey := false, surveyorLicensed := true, casualOrInvoluntary := true} == 200000)

-- zero detriment (P01): three times zero
#guard (damagesCents {injuredOrRemovedTimber := true, actualDetrimentCents := 0} == 0)

-- odd cents triple (P01): 3 x 12345 = 37035
#guard (damagesCents {injuredOrRemovedTimber := true, actualDetrimentCents := 12345} == 37035)

-- same day filing timely (P05): within five years
#guard (timely {trespassDate := {year := 2020, month := 3, day := 15}, actionCommencedDate := {year := 2020, month := 3, day := 15}} == true)

-- 4 years later timely (P05): within five years
#guard (timely {trespassDate := {year := 2020, month := 3, day := 15}, actionCommencedDate := {year := 2024, month := 12, day := 31}} == true)

-- day before 5-year anniversary timely (P05): under five years
#guard (timely {trespassDate := {year := 2020, month := 3, day := 15}, actionCommencedDate := {year := 2025, month := 3, day := 14}} == true)

-- day after 5-year anniversary late (P05): beyond five years
#guard (timely {trespassDate := {year := 2020, month := 3, day := 15}, actionCommencedDate := {year := 2025, month := 3, day := 16}} == false)

-- 6 years later late (P05): beyond five years
#guard (timely {trespassDate := {year := 2020, month := 3, day := 15}, actionCommencedDate := {year := 2026, month := 1, day := 1}} == false)

-- month boundary: earlier month in 5th year timely (P05): less than five years
#guard (timely {trespassDate := {year := 2020, month := 6, day := 1}, actionCommencedDate := {year := 2025, month := 5, day := 31}} == true)

end CaliforniaLaw.CIV.S3346
