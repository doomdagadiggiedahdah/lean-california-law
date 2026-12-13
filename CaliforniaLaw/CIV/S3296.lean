/-!
# Civil Code § 3296

Status: **passed**

## The law

Stats. 2000, Ch. 857, Sec. 5 (AB 2903, 1999-00 session). In force from 2001-01-01.

**P01** (a) Whenever a judgment for punitive damages is entered against an insurer or health care service plan licensed pursuant to Chapter 2.2 (commencing with Section 1340) of Division 2 of the Health and Safety Code, the plaintiff in the action shall, within 10 days of entry of judgment, provide all of the following to the Commissioner of the Department of Insurance or the Director of the Department of Managed Health Care, whichever commissioner has regulatory jurisdiction over the insurer or health care service plan:

**P02** (1) A copy of the judgment.

**P03** (2) A brief recitation of the facts of the case.

**P04** (3) Copies of relevant pleadings, as determined by the plaintiff.

**P05** (b) The willful failure to comply with this section may, at the discretion of the trial court, result in the imposition of sanctions against the plaintiff or his or her attorney.

**P06** (c) This section shall apply to all judgments entered on or after January 1, 1995.

**P07** (d) “Insurer,” for purposes of this section, means any person or entity transacting any of the classes of insurance described in Chapter 1 (commencing with Section 100) of Part 1 of Division 1 of the Insurance
Code.
-/

/-!
## Choices made where the text is open

- P01: "an insurer or health care service plan licensed pursuant to Chapter 2.2": does the licensing requirement apply to insurers too, or only to plans? Chapter 2.2 is a Health and Safety Code chapter for plans, and P07 defines insurer by the Insurance Code. The header uses one combined flag, so the rule just uses that flag.
- "within 10 days" is modelled as 10 calendar days from entry; how the days are counted (for example, weekends) is not decided here.
- Sanctions: the rule only says whether the court may sanction; whether it does is up to the court.
-/

/-!
## Points a checker marked as unclear or missing

- the three required items (P02-P04) and the recipient choice are not modeled as compliance facts, so whether a partial submission complies cannot be evaluated.
-/

namespace CaliforniaLaw.CIV.S3296

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 1995. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Which regulator has regulatory jurisdiction over the defendant (P01). -/
inductive Regulator where
  /-- Commissioner of the Department of Insurance. -/
  | insuranceCommissioner
  /-- Director of the Department of Managed Health Care. -/
  | managedHealthCareDirector
  deriving DecidableEq, Repr

/-- A judgment and the facts about it. -/
structure Case where
  /-- The judgment awards punitive damages (P01). -/
  punitiveDamagesAwarded : Bool := false
  /-- Defendant is an insurer (a person or entity transacting any class of insurance described in Insurance Code Chapter 1, Part 1, Div. 1; P07) or a health care service plan, licensed under Health & Safety Code Chapter 2.2 (P01). -/
  defendantIsLicensedInsurerOrPlan : Bool := false
  /-- Regulator with jurisdiction over the defendant (P01). -/
  regulator : Regulator := Regulator.insuranceCommissioner
  /-- Date the judgment was entered (P01, P06). -/
  entryDate : Date := {}
  /-- The plaintiff willfully failed to comply with the section (P05). -/
  willfulNonCompliance : Bool := false
  deriving DecidableEq, Repr

/-- Number of days after entry of judgment within which the plaintiff must give the regulator the judgment copy, a brief recitation of facts, and relevant pleadings. Returns 0 if the plaintiff has no such duty (not punitive, not a licensed insurer/plan, or judgment entered before 1995-01-01, P06). Does NOT cover sanctions (court's discretion, P05) or who the recipient is. -/
/- (a) "Whenever a judgment for punitive damages is entered against an insurer or health care
   service plan licensed pursuant to Chapter 2.2 ... the plaintiff in the action shall, within
   10 days of entry of judgment, provide all of the following to the Commissioner ... or the
   Director ..."
   (c) "This section shall apply to all judgments entered on or after January 1, 1995."
   (d) "Insurer" means any person or entity transacting any of the classes of insurance described
   in Chapter 1 of Part 1 of Division 1 of the Insurance Code. -/
def reportingDays (c : Case) : Nat :=
  if c.punitiveDamagesAwarded && c.defendantIsLicensedInsurerOrPlan && decide (1995 ≤ c.entryDate.year)
  then 10 else 0

/-- Whether the trial court has power (at its discretion; it need not) to sanction the plaintiff or their attorney: true only when the duty applies and the failure was willful (P05). -/
/- (b) "The willful failure to comply with this section may, at the discretion of the trial
   court, result in the imposition of sanctions against the plaintiff or his or her attorney." -/
def sanctionsPermitted (c : Case) : Bool :=
  decide (0 < reportingDays c) && c.willfulNonCompliance

-- Tests
#guard reportingDays ({ punitiveDamagesAwarded := true, defendantIsLicensedInsurerOrPlan := true, entryDate := { year := 1995, month := 1, day := 1 } } : Case) == 10
#guard reportingDays ({ punitiveDamagesAwarded := true, defendantIsLicensedInsurerOrPlan := true, entryDate := { year := 1994, month := 12, day := 31 } } : Case) == 0
#guard reportingDays ({ punitiveDamagesAwarded := true, defendantIsLicensedInsurerOrPlan := true, entryDate := { year := 2020, month := 6, day := 15 } } : Case) == 10
#guard reportingDays ({ punitiveDamagesAwarded := false, defendantIsLicensedInsurerOrPlan := true, entryDate := { year := 2020, month := 6, day := 15 } } : Case) == 0
#guard reportingDays ({ punitiveDamagesAwarded := true, defendantIsLicensedInsurerOrPlan := false, entryDate := { year := 2020, month := 6, day := 15 } } : Case) == 0
#guard reportingDays ({ punitiveDamagesAwarded := true, defendantIsLicensedInsurerOrPlan := true, regulator := Regulator.managedHealthCareDirector, entryDate := { year := 2001, month := 1, day := 1 } } : Case) == 10
#guard sanctionsPermitted ({ punitiveDamagesAwarded := true, defendantIsLicensedInsurerOrPlan := true, entryDate := { year := 2020, month := 6, day := 15 }, willfulNonCompliance := true } : Case) == true
#guard sanctionsPermitted ({ punitiveDamagesAwarded := true, defendantIsLicensedInsurerOrPlan := true, entryDate := { year := 2020, month := 6, day := 15 }, willfulNonCompliance := false } : Case) == false
#guard sanctionsPermitted ({ punitiveDamagesAwarded := true, defendantIsLicensedInsurerOrPlan := true, entryDate := { year := 1994, month := 12, day := 31 }, willfulNonCompliance := true } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- entered exactly 1995-01-01 (P01 P06): applies to judgments on or after Jan 1 1995
#guard (reportingDays {punitiveDamagesAwarded := true, defendantIsLicensedInsurerOrPlan := true, entryDate := {year := 1995, month := 1, day := 1}} == 10)

-- entered 1994-12-31 (P06): one day before applicability
#guard (reportingDays {punitiveDamagesAwarded := true, defendantIsLicensedInsurerOrPlan := true, entryDate := {year := 1994, month := 12, day := 31}} == 0)

-- entered 1995-01-02 (P01 P06): after start date
#guard (reportingDays {punitiveDamagesAwarded := true, defendantIsLicensedInsurerOrPlan := true, entryDate := {year := 1995, month := 1, day := 2}} == 10)

-- entered 2020, insurer (P01): within 10 days of entry
#guard (reportingDays {punitiveDamagesAwarded := true, defendantIsLicensedInsurerOrPlan := true, entryDate := {year := 2020, month := 6, day := 15}} == 10)

-- health plan, DMHC (P01): regulator does not change the deadline
#guard (reportingDays {punitiveDamagesAwarded := true, defendantIsLicensedInsurerOrPlan := true, regulator := Regulator.managedHealthCareDirector, entryDate := {year := 2010, month := 3, day := 1}} == 10)

-- no punitive damages (P01): only punitive damages judgments
#guard (reportingDays {punitiveDamagesAwarded := false, defendantIsLicensedInsurerOrPlan := true, entryDate := {year := 2020, month := 1, day := 1}} == 0)

-- defendant not insurer/plan (P01 P07): only against insurers or plans
#guard (reportingDays {punitiveDamagesAwarded := true, defendantIsLicensedInsurerOrPlan := false, entryDate := {year := 2020, month := 1, day := 1}} == 0)

-- 1994 year end not punitive (P06): no duty
#guard (reportingDays {entryDate := {year := 1994, month := 6, day := 1}} == 0)

-- willful, duty applies (P05): willful failure may result in sanctions
#guard (sanctionsPermitted {punitiveDamagesAwarded := true, defendantIsLicensedInsurerOrPlan := true, entryDate := {year := 2005, month := 1, day := 1}, willfulNonCompliance := true} == true)

-- not willful (P05): only willful failure
#guard (sanctionsPermitted {punitiveDamagesAwarded := true, defendantIsLicensedInsurerOrPlan := true, entryDate := {year := 2005, month := 1, day := 1}, willfulNonCompliance := false} == false)

-- willful but pre-1995 judgment (P05 P06): section does not apply
#guard (sanctionsPermitted {punitiveDamagesAwarded := true, defendantIsLicensedInsurerOrPlan := true, entryDate := {year := 1994, month := 12, day := 31}, willfulNonCompliance := true} == false)

-- willful, at 1995-01-01 (P05 P06): applies on start date
#guard (sanctionsPermitted {punitiveDamagesAwarded := true, defendantIsLicensedInsurerOrPlan := true, entryDate := {year := 1995, month := 1, day := 1}, willfulNonCompliance := true} == true)

-- willful but not punitive (P05): no duty to fail
#guard (sanctionsPermitted {punitiveDamagesAwarded := false, defendantIsLicensedInsurerOrPlan := true, entryDate := {year := 2005, month := 1, day := 1}, willfulNonCompliance := true} == false)

-- willful but not insurer (P05): no duty to fail
#guard (sanctionsPermitted {punitiveDamagesAwarded := true, defendantIsLicensedInsurerOrPlan := false, entryDate := {year := 2005, month := 1, day := 1}, willfulNonCompliance := true} == false)

end CaliforniaLaw.CIV.S3296
