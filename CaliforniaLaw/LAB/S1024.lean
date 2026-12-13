/-!
# Labor Code § 1024

Status: **passed**

## The law

Stats. 2013, Ch. 28, Sec. 38 (SB 71, 2013-14 session). In force from 2013-06-27.

**P01** (a) It is the intent of the Legislature in enacting this section to provide for the prompt and effective enforcement of labor laws relating to the construction industry.

**P02** (b) Before July 1, 2013, all civil penalties collected pursuant to this chapter shall be deposited in the Industrial Relations Construction Industry Enforcement Fund.

**P03** All moneys in the fund shall be used for the purpose of enforcing this chapter, as appropriated by the Legislature.

**P04** (c) On or after July 1, 2013, all civil penalties collected pursuant to this chapter shall be deposited in the Labor Enforcement and Compliance
Fund.
-/

/-!
## Choices made where the text is open

- The section is in force from 2013-06-27, but P02 speaks of penalties before July 1, 2013. For collection dates before 2013-06-27 I still return the construction fund, following the text.
- Dates are not checked for validity (e.g. month 13).
- Which date counts as "collected" is taken as given by the header.
-/

namespace CaliforniaLaw.LAB.S1024

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2013
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Fund into which a civil penalty is deposited. -/
inductive Fund where
  /-- Industrial Relations Construction Industry Enforcement Fund (P02). -/
  | constructionIndustryEnforcementFund
  /-- Labor Enforcement and Compliance Fund (P04). -/
  | laborEnforcementAndComplianceFund
  /-- Not a civil penalty collected under this chapter; the section does not say. -/
  | notCovered
  deriving DecidableEq, Repr

/-- Facts about a collected civil penalty (LAB 1024). -/
structure Case where
  /-- The civil penalty was collected pursuant to this chapter (P02, P04). -/
  collectedUnderThisChapter : Bool := true
  /-- Date the penalty was collected (P02, P04). -/
  collectionDate : Date := {}
  deriving DecidableEq, Repr

/-- Which fund the collected civil penalty must be deposited in: before July 1, 2013 the construction fund (P02), on or after that date the Labor Enforcement and Compliance Fund (P04). Does NOT cover how the money is later spent. -/
-- P02: "(b) Before July 1, 2013, all civil penalties collected pursuant to this chapter shall be
-- deposited in the Industrial Relations Construction Industry Enforcement Fund."
-- P04: "(c) On or after July 1, 2013, all civil penalties collected pursuant to this chapter shall be
-- deposited in the Labor Enforcement and Compliance Fund."
-- Before July 1, 2013 means year < 2013, or year 2013 with month < 7 (the day does not matter then).
def depositFund (c : Case) : Fund :=
  if !c.collectedUnderThisChapter then Fund.notCovered
  else if decide (c.collectionDate.year < 2013)
      || (decide (c.collectionDate.year = 2013) && decide (c.collectionDate.month < 7))
  then Fund.constructionIndustryEnforcementFund
  else Fund.laborEnforcementAndComplianceFund

#guard depositFund { collectionDate := { year := 2013, month := 6, day := 30 } } == Fund.constructionIndustryEnforcementFund
#guard depositFund { collectionDate := { year := 2013, month := 7, day := 1 } } == Fund.laborEnforcementAndComplianceFund
#guard depositFund { collectionDate := { year := 2013, month := 7, day := 2 } } == Fund.laborEnforcementAndComplianceFund
#guard depositFund { collectionDate := { year := 2012, month := 12, day := 31 } } == Fund.constructionIndustryEnforcementFund
#guard depositFund { collectionDate := { year := 2014, month := 1, day := 1 } } == Fund.laborEnforcementAndComplianceFund
#guard depositFund { collectionDate := { year := 2013, month := 1, day := 1 } } == Fund.constructionIndustryEnforcementFund
#guard depositFund { collectionDate := { year := 2012, month := 8, day := 15 } } == Fund.constructionIndustryEnforcementFund
#guard depositFund { collectionDate := { year := 2020, month := 3, day := 5 } } == Fund.laborEnforcementAndComplianceFund
#guard depositFund { collectedUnderThisChapter := false } == Fund.notCovered
#guard depositFund { collectedUnderThisChapter := false, collectionDate := { year := 2015, month := 1, day := 1 } } == Fund.notCovered

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- June 30 2013 (P02): before July 1, 2013
#guard (decide (depositFund {collectionDate := {year := 2013, month := 6, day := 30}} = Fund.constructionIndustryEnforcementFund))

-- July 1 2013 (P04): on or after July 1, 2013
#guard (decide (depositFund {collectionDate := {year := 2013, month := 7, day := 1}} = Fund.laborEnforcementAndComplianceFund))

-- July 2 2013 (P04): after
#guard (decide (depositFund {collectionDate := {year := 2013, month := 7, day := 2}} = Fund.laborEnforcementAndComplianceFund))

-- June 27 2013 (P02): before
#guard (decide (depositFund {collectionDate := {year := 2013, month := 6, day := 27}} = Fund.constructionIndustryEnforcementFund))

-- Jan 1 2013 default (P02): before
#guard (decide (depositFund {} = Fund.constructionIndustryEnforcementFund))

-- Dec 31 2012 (P02): before
#guard (decide (depositFund {collectionDate := {year := 2012, month := 12, day := 31}} = Fund.constructionIndustryEnforcementFund))

-- Aug 15 2012 (P02): earlier year, later month
#guard (decide (depositFund {collectionDate := {year := 2012, month := 8, day := 15}} = Fund.constructionIndustryEnforcementFund))

-- Jan 1 2014 (P04): later year, earlier month
#guard (decide (depositFund {collectionDate := {year := 2014, month := 1, day := 1}} = Fund.laborEnforcementAndComplianceFund))

-- Dec 31 2013 (P04): after
#guard (decide (depositFund {collectionDate := {year := 2013, month := 12, day := 31}} = Fund.laborEnforcementAndComplianceFund))

-- Aug 1 2013 (P04): after
#guard (decide (depositFund {collectionDate := {year := 2013, month := 8, day := 1}} = Fund.laborEnforcementAndComplianceFund))

-- not under chapter, 2014 (P02 P04): only penalties collected pursuant to this chapter
#guard (decide (depositFund {collectedUnderThisChapter := false, collectionDate := {year := 2014, month := 3, day := 1}} = Fund.notCovered))

-- not under chapter, 2012 (P02 P04): only penalties under this chapter
#guard (decide (depositFund {collectedUnderThisChapter := false, collectionDate := {year := 2012, month := 3, day := 1}} = Fund.notCovered))

-- not under chapter, July 1 2013 (P04): only penalties under this chapter
#guard (decide (depositFund {collectedUnderThisChapter := false, collectionDate := {year := 2013, month := 7, day := 1}} = Fund.notCovered))

end CaliforniaLaw.LAB.S1024
