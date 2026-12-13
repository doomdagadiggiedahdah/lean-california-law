/-!
# Civil Code § 1785.41

Status: **passed**

## The law

Stats. 1992, Ch. 101, Sec. 1 (SB 652, 1991-92 session). In force from 1993-01-01.

**P01** Consumer credit reporting is subject to the regulations of the Consumer Credit Reporting Agencies Act.

**P02** Commercial credit reports, which differ significantly, are not subject to that act.

**P03** The circumstances, business practices, and reports themselves differ sufficiently to make it impractical to include commercial credit reports under the Consumer Credit Reporting Agencies Act.
-/

namespace CaliforniaLaw.CIV.S1785_41

/-- Which kind of credit reporting. -/
inductive ReportKind where
  /-- P01: consumer credit reporting. -/
  | consumer
  /-- P02: a commercial credit report. -/
  | commercial
  deriving DecidableEq, Repr

/-- A credit report or reporting activity. -/
structure Case where
  /-- P01-P02: the kind of credit reporting involved. -/
  kind : ReportKind := ReportKind.consumer
  deriving DecidableEq, Repr

/-- True if the reporting is subject to the Consumer Credit Reporting Agencies Act (consumer: true; commercial: false). Does NOT cover any other law. -/
-- "Consumer credit reporting is subject to the regulations of the Consumer Credit Reporting Agencies Act."
-- "Commercial credit reports, which differ significantly, are not subject to that act."
def subjectToAct (c : Case) : Bool :=
  match c.kind with
  | ReportKind.consumer => true
  | ReportKind.commercial => false

#guard subjectToAct {} == true
#guard subjectToAct { kind := ReportKind.consumer } == true
#guard subjectToAct { kind := ReportKind.commercial } == false
#guard (subjectToAct { kind := ReportKind.commercial } || subjectToAct { kind := ReportKind.consumer }) == true
#guard (subjectToAct { kind := ReportKind.commercial } && subjectToAct { kind := ReportKind.consumer }) == false
#guard (!subjectToAct { kind := ReportKind.commercial }) == true
#guard (!subjectToAct { kind := ReportKind.consumer }) == false
#guard subjectToAct ({} : Case) == subjectToAct { kind := ReportKind.consumer }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- consumer reporting (P01): consumer credit reporting is subject to the act
#guard (subjectToAct {kind := ReportKind.consumer} == true)

-- commercial report (P02): commercial credit reports are not subject to the act
#guard (subjectToAct {kind := ReportKind.commercial} == false)

-- default is consumer (P01): default kind is consumer
#guard (subjectToAct {} == true)

-- consumer via decide (P01): consumer reporting subject to act
#guard (decide (subjectToAct {kind := ReportKind.consumer} = true))

-- commercial via decide (P02 P03): impractical to include commercial reports; not subject
#guard (decide (subjectToAct {kind := ReportKind.commercial} = false))

-- commercial negated (P02): commercial not subject
#guard ((!subjectToAct {kind := ReportKind.commercial}) == true)

-- consumer negated (P01): consumer is subject
#guard ((!subjectToAct {kind := ReportKind.consumer}) == false)

-- kinds differ (P01 P02): one is subject, the other not
#guard ((subjectToAct {kind := ReportKind.consumer} != subjectToAct {kind := ReportKind.commercial}) == true)

-- both consumer and commercial not both subject (P01 P02): commercial excluded
#guard ((subjectToAct {kind := ReportKind.consumer} && subjectToAct {kind := ReportKind.commercial}) == false)

-- either subject (P01 P02): consumer included
#guard ((subjectToAct {kind := ReportKind.consumer} || subjectToAct {kind := ReportKind.commercial}) == true)

-- commercial differs significantly (P02 P03): commercial reports not under the act
#guard (subjectToAct ({kind := ReportKind.commercial} : Case) == false)

-- consumer typed (P01): consumer reporting regulated by the act
#guard (subjectToAct ({kind := ReportKind.consumer} : Case) == true)

end CaliforniaLaw.CIV.S1785_41
