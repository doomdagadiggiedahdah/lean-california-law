/-!
# Commercial Code § 2724

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** Whenever the prevailing price or value of any goods regularly bought and sold in any established commodity market is in issue, reports in official publications or trade journals or in newspapers or periodicals of general circulation published as the reports of such market shall be admissible in evidence.

**P02** The circumstances of the preparation of such a report may be shown to affect its weight but not its admissibility.
-/

/-!
## Choices made where the text is open

- "Shall be admissible" is read as admissible whenever the listed conditions hold, with no other exclusion in this section (other evidence rules are not covered).
-/

namespace CaliforniaLaw.COM.S2724

/-- Facts about a market report offered as evidence (P01-P02). -/
structure Case where
  /-- Whether the prevailing price or value of goods is in issue (P01). -/
  priceOrValueInIssue : Bool := true
  /-- Whether the goods are regularly bought and sold in an established commodity market (P01). -/
  goodsInEstablishedCommodityMarket : Bool := true
  /-- Whether the report appears in an official publication, trade journal, or newspaper or periodical of general circulation (P01). -/
  inQualifyingPublication : Bool := true
  /-- Whether it is published as the report of that market (P01). -/
  publishedAsMarketReport : Bool := true
  /-- Whether there are doubts about the circumstances of the report's preparation (P02; affects weight only, not admissibility). -/
  preparationCircumstancesQuestionable : Bool := false
  deriving DecidableEq, Repr

/-- Whether the report is admissible in evidence under this section. Does not cover how much weight it gets or other evidence rules. -/
-- "Whenever the prevailing price or value of any goods regularly bought and sold in any established
-- commodity market is in issue, reports in official publications or trade journals or in newspapers
-- or periodicals of general circulation published as the reports of such market shall be
-- admissible in evidence." P02: "The circumstances of the preparation of such a report may be shown
-- to affect its weight but not its admissibility." So preparationCircumstancesQuestionable is ignored.
def reportAdmissible (c : Case) : Bool :=
  c.priceOrValueInIssue && c.goodsInEstablishedCommodityMarket &&
    c.inQualifyingPublication && c.publishedAsMarketReport

#guard reportAdmissible { } = true
#guard reportAdmissible { preparationCircumstancesQuestionable := true } = true
#guard reportAdmissible { priceOrValueInIssue := false } = false
#guard reportAdmissible { goodsInEstablishedCommodityMarket := false } = false
#guard reportAdmissible { inQualifyingPublication := false } = false
#guard reportAdmissible { publishedAsMarketReport := false } = false
#guard reportAdmissible { publishedAsMarketReport := false, preparationCircumstancesQuestionable := true } = false
#guard reportAdmissible { priceOrValueInIssue := true, goodsInEstablishedCommodityMarket := true, inQualifyingPublication := true, publishedAsMarketReport := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions (P01): qualifying market report
#guard (reportAdmissible {} == true)

-- questionable preparation (P02): affects weight not admissibility
#guard (reportAdmissible {preparationCircumstancesQuestionable := true} == true)

-- price not in issue (P01): only whenever price or value in issue
#guard (reportAdmissible {priceOrValueInIssue := false} == false)

-- no established commodity market (P01): goods must be regularly traded in such market
#guard (reportAdmissible {goodsInEstablishedCommodityMarket := false} == false)

-- not in qualifying publication (P01): must be official publication, trade journal, newspaper or periodical
#guard (reportAdmissible {inQualifyingPublication := false} == false)

-- not published as market report (P01): must be published as reports of the market
#guard (reportAdmissible {publishedAsMarketReport := false} == false)

-- questionable and not qualifying publication (P01 P02): publication requirement fails
#guard (reportAdmissible {preparationCircumstancesQuestionable := true, inQualifyingPublication := false} == false)

-- questionable and price not in issue (P01 P02): price not in issue
#guard (reportAdmissible {preparationCircumstancesQuestionable := true, priceOrValueInIssue := false} == false)

-- questionable and no commodity market (P01 P02): market requirement fails
#guard (reportAdmissible {preparationCircumstancesQuestionable := true, goodsInEstablishedCommodityMarket := false} == false)

-- questionable and not market report (P01 P02): must be market report
#guard (reportAdmissible {preparationCircumstancesQuestionable := true, publishedAsMarketReport := false} == false)

-- two conditions fail (P01): conditions fail
#guard (reportAdmissible {inQualifyingPublication := false, publishedAsMarketReport := false} == false)

-- all conditions fail (P01): none met
#guard (reportAdmissible {priceOrValueInIssue := false, goodsInEstablishedCommodityMarket := false, inQualifyingPublication := false, publishedAsMarketReport := false} == false)

end CaliforniaLaw.COM.S2724
