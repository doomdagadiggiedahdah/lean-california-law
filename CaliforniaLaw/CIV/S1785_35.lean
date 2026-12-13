/-!
# Civil Code § 1785.35

Status: **passed**

## The law

Stats. 1999, Ch. 836, Sec. 2 (AB 758, 1999-00 session). In force from 2000-01-01.

**P01** This title does not apply to any consumer credit report that by its terms is limited to disclosures from public records relating to land and land titles and does not apply to any person whose records and files are maintained for the primary purpose of reporting those portions of the public records that impart constructive notice under the law of matters relating to land and land titles.
-/

/-!
## Choices made where the text is open

- The "and" between the report exclusion and the person exclusion: I read them as two independent exclusions, each applying to its own subject (report or person). If a person is both, the header's askingAboutReport flag decides which one is used.
- "by its terms is limited to" and "primary purpose" are questions of fact left to a court; they are taken as given facts.
- Asking about a report that is not limited to land records but was made by a person who is primarily a land-title reporter: whether the person exclusion also takes the report out of the title.
- Asking about a person who is not primarily a land-title reporter but made a report limited to land records: whether the title applies to that person for that report.
-/

/-!
## Points a checker marked as unclear or missing

- in report mode, the code ignores personPrimarilyLandTitleReporter. If the report was furnished by an excluded person, the title arguably does not reach that person's report either. The facts do not link the person to the report, so the code's choice of matching each exclusion to its own subject is a fair reading.
- the report exclusion requires that the report be limited 'by its terms'. One Bool combines 'by its terms' with 'limited to land public records'.
-/

namespace CaliforniaLaw.CIV.S1785_35

/-- Facts about whether the title applies to a report or person (CIV 1785.35). -/
structure Case where
  /-- The consumer credit report by its terms is limited to disclosures from public records relating to land and land titles (P01). -/
  reportLimitedToLandPublicRecords : Bool := false
  /-- The person's records and files are maintained for the primary purpose of reporting those portions of public records that impart constructive notice of matters relating to land and land titles (P01). -/
  personPrimarilyLandTitleReporter : Bool := false
  /-- The question concerns the report (true) rather than the person (false) (P01). -/
  askingAboutReport : Bool := true
  deriving DecidableEq, Repr

/-- Whether this title applies to the report or person in question (P01). False when the matching exclusion applies. -/
-- "This title does not apply to any consumer credit report that by its terms is limited to disclosures from public records relating to land and land titles and does not apply to any person whose records and files are maintained for the primary purpose of reporting those portions of the public records that impart constructive notice ..."
-- Reading: the "and" joins two separate exclusions, one for reports and one for persons; each applies only to its own subject.
def titleApplies (c : Case) : Bool :=
  if c.askingAboutReport then !c.reportLimitedToLandPublicRecords
  else !c.personPrimarilyLandTitleReporter

#guard titleApplies {} == true
#guard titleApplies { reportLimitedToLandPublicRecords := true } == false
#guard titleApplies { personPrimarilyLandTitleReporter := true } == true
#guard titleApplies { askingAboutReport := false, personPrimarilyLandTitleReporter := true } == false
#guard titleApplies { askingAboutReport := false, reportLimitedToLandPublicRecords := true } == true
#guard titleApplies { askingAboutReport := false } == true
#guard titleApplies { reportLimitedToLandPublicRecords := true, personPrimarilyLandTitleReporter := true } == false
#guard titleApplies { askingAboutReport := false, reportLimitedToLandPublicRecords := true, personPrimarilyLandTitleReporter := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- report limited to land records (P01): report exclusion
#guard (titleApplies {askingAboutReport := true, reportLimitedToLandPublicRecords := true, personPrimarilyLandTitleReporter := false} == false)

-- report limited, from land title reporter (P01): report exclusion applies
#guard (titleApplies {askingAboutReport := true, reportLimitedToLandPublicRecords := true, personPrimarilyLandTitleReporter := true} == false)

-- ordinary report (P01): no exclusion
#guard (titleApplies {askingAboutReport := true, reportLimitedToLandPublicRecords := false, personPrimarilyLandTitleReporter := false} == true)

-- land title reporter person (P01): person exclusion
#guard (titleApplies {askingAboutReport := false, personPrimarilyLandTitleReporter := true, reportLimitedToLandPublicRecords := false} == false)

-- land title reporter person, limited report (P01): person exclusion
#guard (titleApplies {askingAboutReport := false, personPrimarilyLandTitleReporter := true, reportLimitedToLandPublicRecords := true} == false)

-- ordinary person (P01): no exclusion
#guard (titleApplies {askingAboutReport := false, personPrimarilyLandTitleReporter := false, reportLimitedToLandPublicRecords := false} == true)

-- defaults (P01): ordinary report
#guard (titleApplies {} == true)

-- report limited, defaults otherwise (P01): report exclusion
#guard (titleApplies {reportLimitedToLandPublicRecords := true} == false)

-- person exclusion, defaults otherwise (P01): person exclusion
#guard (titleApplies {askingAboutReport := false, personPrimarilyLandTitleReporter := true} == false)

-- ordinary person, defaults (P01): no exclusion
#guard (titleApplies {askingAboutReport := false} == true)

-- report exclusion decides (P01): flipping the report flag flips the answer
#guard ((titleApplies {reportLimitedToLandPublicRecords := false} && !titleApplies {reportLimitedToLandPublicRecords := true}))

-- person exclusion decides (P01): flipping the person flag flips the answer
#guard ((titleApplies {askingAboutReport := false, personPrimarilyLandTitleReporter := false} && !titleApplies {askingAboutReport := false, personPrimarilyLandTitleReporter := true}))

end CaliforniaLaw.CIV.S1785_35
