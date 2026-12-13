/-!
# Business and Professions Code § 17050

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** The prohibitions of this chapter against locality discriminations, sales below cost, and loss leaders do not apply to any sale made:

**P02** (a) In closing out in good faith the owner’s stock or any part thereof for the purpose of discontinuing his trade in any such article or product and in the case of the sale of seasonal goods or to the bona fide sale of perishable goods to prevent loss to the vendor by spoilage or depreciation; provided, notice is given to the public thereof.

**P03** (b) When the goods are damaged or deteriorated in quality, and notice is given to the public thereof.

**P04** (c) By an officer acting under the orders of any court.

**P05** (d) In an endeavor made in good faith to meet the legal prices of a competitor selling the same article or product, in the same locality or trade area and in the ordinary channels of trade.

**P06** (e) In an endeavor made in good faith by a manufacturer, selling an article or product of his own manufacture, in a transaction and sale to a wholesaler or retailer for resale to meet the legal prices of a competitor selling the same or a similar or comparable article or product, in the same locality or trade area and in the ordinary channels of trade.

**P07** The notice required to be given under this section shall not be sufficient unless the subject of such sales is kept separate from other stocks and clearly and legibly marked with the reason for such sales, and any advertisement of such goods must indicate the same facts and the number of items to be sold.
-/

/-!
## Choices made where the text is open

- (a) is long and its "provided, notice is given" could attach only to the last clause (seasonal or perishable goods) or to the whole of (a). I applied the notice requirement to the whole of (a).
- The P07 notice requirements are applied only to (a) and (b), the only places that require notice. The header's description could be read as applying P07 to (c)-(e); I did not.
- (e) is read as requiring the competitor's price to be legal ("legal prices of a competitor"), using the shared field competitorPriceLegal.
- "Seasonal goods" in (a) has no good-faith or bona fide qualifier in the text; "bona fide" attaches to perishable goods only. The header has no separate bona-fide flag for seasonal goods, so none is required.
- If an advertisement exists, P07 requires it to state the reason and number of items; I read "the same facts" as the reason for the sale.
- Whether the "provided, notice is given" proviso in (a) also reaches good-faith close-out sales (it follows the perishable-goods clause after a semicolon); close-out or seasonal sale without notice left out.
- Advertisement absent but adIndicatesReasonAndNumber set false: field meaning conflicts.
- (e) with competitorPriceLegal false but manufacturerMeetingLegalPriceGoodFaith true: which field controls the "legal prices" requirement.
-/

/-!
## Points a checker marked as unclear or missing

- P02 — the proviso 'provided, notice is given to the public thereof' is applied to all three branches of (a) (close-out, seasonal, perishable). It could be read as attaching only to the last clause; the code's reading is the natural one.
- P07 — 'notice required to be given under this section' is applied only to (a) and (b), the only exemptions that require notice; (c)-(e) need no notice. Consistent with the text.
- P06 — exemptE uses a separate good-faith field (manufacturerMeetingLegalPriceGoodFaith) and the shared competitorPriceLegal; competitorSimilarOrComparableArticle is documented to include 'same', so a same-article competitor is covered if the field is set as documented.
-/

namespace CaliforniaLaw.BPC.S17050

/-- Facts about a sale and whether the chapter's prohibitions on locality discrimination, sales below cost and loss leaders apply (BPC 17050). -/
structure Case where
  /-- P02(a): sale is in closing out in good faith the owner's stock or part of it to discontinue trade in that article or product. -/
  goodFaithCloseOut : Bool := false
  /-- P02(a): sale is of seasonal goods. -/
  seasonalGoods : Bool := false
  /-- P02(a): sale is a bona fide sale of perishable goods to prevent loss by spoilage or depreciation. -/
  perishableGoodsSale : Bool := false
  /-- P03(b): the goods are damaged or deteriorated in quality. -/
  goodsDamagedOrDeteriorated : Bool := false
  /-- P02, P03: notice has been given to the public. -/
  noticeGiven : Bool := false
  /-- P07: the goods of the sale are kept separate from other stocks. -/
  keptSeparate : Bool := false
  /-- P07: the goods are clearly and legibly marked with the reason for the sale. -/
  markedWithReason : Bool := false
  /-- P07: the sale is advertised. -/
  isAdvertised : Bool := false
  /-- P07: any advertisement indicates the reason and the number of items to be sold (true if no advertisement). -/
  adIndicatesReasonAndNumber : Bool := true
  /-- P04(c): sale is by an officer acting under the orders of a court. -/
  officerUnderCourtOrder : Bool := false
  /-- P05(d): sale is made in good faith to meet a competitor's price. -/
  meetingCompetitorGoodFaith : Bool := false
  /-- P05(d): the competitor's price is legal. -/
  competitorPriceLegal : Bool := false
  /-- P05(d): the competitor sells the same article or product. -/
  competitorSameArticle : Bool := false
  /-- P05(d), P06(e): competitor is in the same locality or trade area. -/
  competitorSameLocalityOrTradeArea : Bool := false
  /-- P05(d), P06(e): competitor sells in the ordinary channels of trade. -/
  competitorOrdinaryChannels : Bool := false
  /-- P06(e): seller is a manufacturer selling its own product in a sale to a wholesaler or retailer for resale. -/
  manufacturerSellingToReseller : Bool := false
  /-- P06(e): competitor sells a same, similar or comparable article or product. -/
  competitorSimilarOrComparableArticle : Bool := false
  /-- P06(e): the manufacturer's sale is made in good faith to meet the competitor's legal price. -/
  manufacturerMeetingLegalPriceGoodFaith : Bool := false
  deriving DecidableEq, Repr

-- "The notice required to be given under this section shall not be sufficient unless the subject of
-- such sales is kept separate from other stocks and clearly and legibly marked with the reason for
-- such sales, and any advertisement of such goods must indicate the same facts and the number of items to be sold."
def noticeSufficient (c : Case) : Bool :=
  c.noticeGiven && c.keptSeparate && c.markedWithReason &&
    (!c.isAdvertised || c.adIndicatesReasonAndNumber)

-- "(a) In closing out in good faith the owner's stock ... and in the case of the sale of seasonal goods
-- or to the bona fide sale of perishable goods ...; provided, notice is given to the public thereof."
def exemptA (c : Case) : Bool :=
  (c.goodFaithCloseOut || c.seasonalGoods || c.perishableGoodsSale) && noticeSufficient c

-- "(b) When the goods are damaged or deteriorated in quality, and notice is given to the public thereof."
def exemptB (c : Case) : Bool :=
  c.goodsDamagedOrDeteriorated && noticeSufficient c

-- "(c) By an officer acting under the orders of any court."
def exemptC (c : Case) : Bool := c.officerUnderCourtOrder

-- "(d) In an endeavor made in good faith to meet the legal prices of a competitor selling the same
-- article or product, in the same locality or trade area and in the ordinary channels of trade."
def exemptD (c : Case) : Bool :=
  c.meetingCompetitorGoodFaith && c.competitorPriceLegal && c.competitorSameArticle &&
    c.competitorSameLocalityOrTradeArea && c.competitorOrdinaryChannels

-- "(e) In an endeavor made in good faith by a manufacturer, selling an article or product of his own
-- manufacture, in a transaction and sale to a wholesaler or retailer for resale to meet the legal prices
-- of a competitor selling the same or a similar or comparable article or product, in the same locality
-- or trade area and in the ordinary channels of trade."
def exemptE (c : Case) : Bool :=
  c.manufacturerSellingToReseller && c.manufacturerMeetingLegalPriceGoodFaith &&
    c.competitorPriceLegal && c.competitorSimilarOrComparableArticle &&
    c.competitorSameLocalityOrTradeArea && c.competitorOrdinaryChannels

/-- True if the sale is exempt, so the chapter's prohibitions against locality discrimination, sales below cost and loss leaders do not apply to it, under any of (a) through (e) including the P07 notice requirements. Does not cover whether the sale would otherwise be a violation. -/
-- "The prohibitions of this chapter against locality discriminations, sales below cost, and loss
-- leaders do not apply to any sale made: (a) ... (b) ... (c) ... (d) ... (e) ..."
def prohibitionsDoNotApply (c : Case) : Bool :=
  exemptA c || exemptB c || exemptC c || exemptD c || exemptE c

#guard prohibitionsDoNotApply {} = false
#guard prohibitionsDoNotApply { goodFaithCloseOut := true, noticeGiven := true, keptSeparate := true, markedWithReason := true } = true
#guard prohibitionsDoNotApply { goodFaithCloseOut := true, noticeGiven := false, keptSeparate := true, markedWithReason := true } = false
#guard prohibitionsDoNotApply { goodFaithCloseOut := true, noticeGiven := true, keptSeparate := false, markedWithReason := true } = false
#guard prohibitionsDoNotApply { goodFaithCloseOut := true, noticeGiven := true, keptSeparate := true, markedWithReason := false } = false
#guard prohibitionsDoNotApply { goodFaithCloseOut := true, noticeGiven := true, keptSeparate := true, markedWithReason := true, isAdvertised := true, adIndicatesReasonAndNumber := false } = false
#guard prohibitionsDoNotApply { goodFaithCloseOut := true, noticeGiven := true, keptSeparate := true, markedWithReason := true, isAdvertised := true, adIndicatesReasonAndNumber := true } = true
#guard prohibitionsDoNotApply { goodsDamagedOrDeteriorated := true, noticeGiven := true, keptSeparate := true, markedWithReason := true } = true
#guard prohibitionsDoNotApply { goodsDamagedOrDeteriorated := true } = false
#guard prohibitionsDoNotApply { seasonalGoods := true, noticeGiven := true, keptSeparate := true, markedWithReason := true } = true
#guard prohibitionsDoNotApply { officerUnderCourtOrder := true } = true
#guard prohibitionsDoNotApply { meetingCompetitorGoodFaith := true, competitorPriceLegal := true, competitorSameArticle := true, competitorSameLocalityOrTradeArea := true, competitorOrdinaryChannels := true } = true
#guard prohibitionsDoNotApply { meetingCompetitorGoodFaith := true, competitorPriceLegal := false, competitorSameArticle := true, competitorSameLocalityOrTradeArea := true, competitorOrdinaryChannels := true } = false
#guard prohibitionsDoNotApply { manufacturerSellingToReseller := true, manufacturerMeetingLegalPriceGoodFaith := true, competitorPriceLegal := true, competitorSimilarOrComparableArticle := true, competitorSameLocalityOrTradeArea := true, competitorOrdinaryChannels := true } = true
#guard prohibitionsDoNotApply { manufacturerSellingToReseller := false, manufacturerMeetingLegalPriceGoodFaith := true, competitorPriceLegal := true, competitorSimilarOrComparableArticle := true, competitorSameLocalityOrTradeArea := true, competitorOrdinaryChannels := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary sale (P01): no exemption
#guard (prohibitionsDoNotApply {} == false)

-- court officer (P04): (c), no notice needed
#guard (prohibitionsDoNotApply {officerUnderCourtOrder := true} == true)

-- damaged, full notice, no ad (P03 P07): (b) with sufficient notice
#guard (prohibitionsDoNotApply {goodsDamagedOrDeteriorated := true, noticeGiven := true, keptSeparate := true, markedWithReason := true} == true)

-- damaged, full notice, proper ad (P03 P07): ad shows reason and number
#guard (prohibitionsDoNotApply {goodsDamagedOrDeteriorated := true, noticeGiven := true, keptSeparate := true, markedWithReason := true, isAdvertised := true, adIndicatesReasonAndNumber := true} == true)

-- damaged, ad missing facts (P03 P07): advertisement must indicate facts and number
#guard (prohibitionsDoNotApply {goodsDamagedOrDeteriorated := true, noticeGiven := true, keptSeparate := true, markedWithReason := true, isAdvertised := true, adIndicatesReasonAndNumber := false} == false)

-- damaged, not separate (P03 P07): notice insufficient unless kept separate
#guard (prohibitionsDoNotApply {goodsDamagedOrDeteriorated := true, noticeGiven := true, keptSeparate := false, markedWithReason := true} == false)

-- damaged, not marked (P03 P07): notice insufficient unless marked
#guard (prohibitionsDoNotApply {goodsDamagedOrDeteriorated := true, noticeGiven := true, keptSeparate := true, markedWithReason := false} == false)

-- damaged, no notice (P03): (b) requires notice
#guard (prohibitionsDoNotApply {goodsDamagedOrDeteriorated := true, noticeGiven := false, keptSeparate := true, markedWithReason := true} == false)

-- perishable with full notice (P02 P07): (a)
#guard (prohibitionsDoNotApply {perishableGoodsSale := true, noticeGiven := true, keptSeparate := true, markedWithReason := true} == true)

-- perishable without notice (P02): proviso: notice given
#guard (prohibitionsDoNotApply {perishableGoodsSale := true, noticeGiven := false, keptSeparate := true, markedWithReason := true} == false)

-- seasonal with full notice (P02 P07): (a)
#guard (prohibitionsDoNotApply {seasonalGoods := true, noticeGiven := true, keptSeparate := true, markedWithReason := true} == true)

-- close-out with full notice (P02 P07): (a)
#guard (prohibitionsDoNotApply {goodFaithCloseOut := true, noticeGiven := true, keptSeparate := true, markedWithReason := true} == true)

-- meet competitor, all conditions (P05): (d)
#guard (prohibitionsDoNotApply {meetingCompetitorGoodFaith := true, competitorPriceLegal := true, competitorSameArticle := true, competitorSameLocalityOrTradeArea := true, competitorOrdinaryChannels := true} == true)

-- meet competitor, illegal price (P05): must be legal prices
#guard (prohibitionsDoNotApply {meetingCompetitorGoodFaith := true, competitorPriceLegal := false, competitorSameArticle := true, competitorSameLocalityOrTradeArea := true, competitorOrdinaryChannels := true} == false)

-- meet competitor, other locality (P05): same locality required
#guard (prohibitionsDoNotApply {meetingCompetitorGoodFaith := true, competitorPriceLegal := true, competitorSameArticle := true, competitorSameLocalityOrTradeArea := false, competitorOrdinaryChannels := true} == false)

-- meet competitor, not ordinary channels (P05): ordinary channels required
#guard (prohibitionsDoNotApply {meetingCompetitorGoodFaith := true, competitorPriceLegal := true, competitorSameArticle := true, competitorSameLocalityOrTradeArea := true, competitorOrdinaryChannels := false} == false)

-- meet competitor, not good faith (P05): good faith required
#guard (prohibitionsDoNotApply {meetingCompetitorGoodFaith := false, competitorPriceLegal := true, competitorSameArticle := true, competitorSameLocalityOrTradeArea := true, competitorOrdinaryChannels := true} == false)

-- non-manufacturer meeting similar article (P05 P06): (d) needs same article; similar only for manufacturers under (e)
#guard (prohibitionsDoNotApply {meetingCompetitorGoodFaith := true, competitorPriceLegal := true, competitorSameArticle := false, competitorSimilarOrComparableArticle := true, competitorSameLocalityOrTradeArea := true, competitorOrdinaryChannels := true} == false)

-- manufacturer to reseller, similar article (P06): (e)
#guard (prohibitionsDoNotApply {manufacturerSellingToReseller := true, manufacturerMeetingLegalPriceGoodFaith := true, competitorPriceLegal := true, competitorSimilarOrComparableArticle := true, competitorSameLocalityOrTradeArea := true, competitorOrdinaryChannels := true} == true)

-- manufacturer, not ordinary channels (P06): (e) needs ordinary channels
#guard (prohibitionsDoNotApply {manufacturerSellingToReseller := true, manufacturerMeetingLegalPriceGoodFaith := true, competitorPriceLegal := true, competitorSimilarOrComparableArticle := true, competitorSameLocalityOrTradeArea := true, competitorOrdinaryChannels := false} == false)

-- not manufacturer-to-reseller sale (P06): (e) limited to manufacturer selling own product to reseller
#guard (prohibitionsDoNotApply {manufacturerSellingToReseller := false, manufacturerMeetingLegalPriceGoodFaith := true, competitorPriceLegal := true, competitorSimilarOrComparableArticle := true, competitorSameLocalityOrTradeArea := true, competitorOrdinaryChannels := true} == false)

-- court officer with damaged goods and no notice (P03 P04): (c) applies independently
#guard (prohibitionsDoNotApply {officerUnderCourtOrder := true, goodsDamagedOrDeteriorated := true} == true)

end CaliforniaLaw.BPC.S17050
