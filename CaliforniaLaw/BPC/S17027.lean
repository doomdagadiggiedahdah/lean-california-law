/-!
# Business and Professions Code § 17027

Status: **passed**

## The law

Stats. 2009, Ch. 500, Sec. 2 (AB 1059, 2009-10 session). In force from 2010-01-01.

**P01** In establishing the cost of a given article or product to the distributor and vendor, the invoice cost of the article or product purchased at a forced, bankruptcy, closeout sale, or other sale outside of the ordinary channels of trade may not be used as a basis for justifying a price lower than one based upon the replacement cost as of the date of the sale of the article or product replaced through the ordinary channels of trade,
unless the article or product is kept separate from goods purchased in the ordinary channels of trade and unless the article or product is advertised and sold as merchandise purchased at a forced, bankruptcy, closeout sale, or by means other than through the ordinary channels of trade.

**P02** Such advertising shall state the conditions under which the goods were purchased, and the quantity of the merchandise to be sold or offered for sale.
-/

/-!
## Choices made where the text is open

- P02 says "such advertising shall state" conditions and quantity. Is that a condition of the exception in P01, or a separate duty with its own penalty? I treated it as part of the exception (invoice cost allowed only if the ad states both).
- Must both "unless" conditions be met, or either one? I read "and unless" as both.
- For articles not bought outside ordinary channels, I return true (this section does not bar invoice cost); other cost rules are not covered.
- Articles bought through ordinary channels: the section restricts only outside-channel purchases and does not say whether the function should give true or something else.
- Kept separate and advertised as such, but the ad omits the purchase conditions or quantity: P02 may be a condition of the exception or only a separate duty on the advertising.
-/

/-!
## Points a checker marked as unclear or missing

- P02 (the advertising must state the conditions and the quantity) is treated as part of the exception, so an ad missing either fails it. That is a fair reading; on the other reading P02 is a separate duty.
- the code does not compare the price with the replacement-cost price. A price at or above that level is never restricted, but the code's Bool cannot express this.
-/

namespace CaliforniaLaw.BPC.S17027

/-- Facts about an article bought outside ordinary trade channels. -/
structure Case where
  /-- Article was purchased at a forced, bankruptcy, closeout sale or other sale outside ordinary channels of trade (P01). -/
  purchasedOutsideOrdinaryChannels : Bool := false
  /-- Article is kept separate from goods purchased in ordinary channels (P01). -/
  keptSeparate : Bool := false
  /-- Article is advertised and sold as merchandise purchased at such a sale or by other than ordinary channels (P01). -/
  advertisedAndSoldAsSuch : Bool := false
  /-- The advertising states the conditions under which the goods were purchased (P02). -/
  adStatesConditions : Bool := false
  /-- The advertising states the quantity of merchandise to be sold or offered (P02). -/
  adStatesQuantity : Bool := false
  deriving DecidableEq, Repr

/-- Whether the invoice cost may be used as the basis for justifying a price lower than one based on replacement cost through ordinary channels at the date of sale. Does NOT cover other cost rules. -/
/- "the invoice cost of the article or product purchased at a forced, bankruptcy, closeout sale, or other sale outside of the ordinary channels of trade may not be used as a basis for justifying a price lower than one based upon the replacement cost ..., unless the article or product is kept separate ... and unless the article or product is advertised and sold as merchandise purchased at a forced, bankruptcy, closeout sale ..."
   "Such advertising shall state the conditions under which the goods were purchased, and the quantity of the merchandise to be sold or offered for sale."
   Reading: both "unless" conditions must be met together; the advertising must also state conditions and quantity (P02 read as part of the exception; see the open points above).
   Articles not bought outside ordinary channels are not restricted by this section. -/
def mayUseInvoiceCost (c : Case) : Bool :=
  !c.purchasedOutsideOrdinaryChannels
    || (c.keptSeparate && c.advertisedAndSoldAsSuch && c.adStatesConditions && c.adStatesQuantity)

def out1 : Case :=
  { purchasedOutsideOrdinaryChannels := true, keptSeparate := true, advertisedAndSoldAsSuch := true,
    adStatesConditions := true, adStatesQuantity := true }

#guard mayUseInvoiceCost out1 == true
#guard mayUseInvoiceCost {} == true
#guard mayUseInvoiceCost { out1 with keptSeparate := false } == false
#guard mayUseInvoiceCost { out1 with advertisedAndSoldAsSuch := false } == false
#guard mayUseInvoiceCost { out1 with adStatesConditions := false } == false
#guard mayUseInvoiceCost { out1 with adStatesQuantity := false } == false
#guard mayUseInvoiceCost { purchasedOutsideOrdinaryChannels := true } == false
#guard mayUseInvoiceCost { keptSeparate := false, adStatesQuantity := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01 P02): kept separate, advertised and sold as such
#guard (mayUseInvoiceCost {purchasedOutsideOrdinaryChannels := true, keptSeparate := true, advertisedAndSoldAsSuch := true, adStatesConditions := true, adStatesQuantity := true} == true)

-- not kept separate (P01): must be kept separate
#guard (mayUseInvoiceCost {purchasedOutsideOrdinaryChannels := true, keptSeparate := false, advertisedAndSoldAsSuch := true, adStatesConditions := true, adStatesQuantity := true} == false)

-- not advertised as such (P01): must be advertised and sold as such
#guard (mayUseInvoiceCost {purchasedOutsideOrdinaryChannels := true, keptSeparate := true, advertisedAndSoldAsSuch := false, adStatesConditions := true, adStatesQuantity := true} == false)

-- neither kept nor advertised (P01): both conditions fail
#guard (mayUseInvoiceCost {purchasedOutsideOrdinaryChannels := true} == false)

-- kept only (P01): not advertised and sold as such
#guard (mayUseInvoiceCost {purchasedOutsideOrdinaryChannels := true, keptSeparate := true} == false)

-- advertised only (P01): not kept separate
#guard (mayUseInvoiceCost {purchasedOutsideOrdinaryChannels := true, advertisedAndSoldAsSuch := true} == false)

-- kept with ad statements but not advertised as such (P01): not advertised and sold as such
#guard (mayUseInvoiceCost {purchasedOutsideOrdinaryChannels := true, keptSeparate := true, adStatesConditions := true, adStatesQuantity := true} == false)

-- advertised with statements, not kept (P01): not kept separate
#guard (mayUseInvoiceCost {purchasedOutsideOrdinaryChannels := true, advertisedAndSoldAsSuch := true, adStatesConditions := true, adStatesQuantity := true} == false)

-- conditions only (P01): neither kept nor advertised as such
#guard (mayUseInvoiceCost {purchasedOutsideOrdinaryChannels := true, adStatesConditions := true} == false)

-- quantity only (P01): neither kept nor advertised as such
#guard (mayUseInvoiceCost {purchasedOutsideOrdinaryChannels := true, adStatesQuantity := true} == false)

-- kept and conditions (P01): not advertised as such
#guard (mayUseInvoiceCost {purchasedOutsideOrdinaryChannels := true, keptSeparate := true, adStatesConditions := true} == false)

-- advertised and quantity, not kept (P01): not kept separate
#guard (mayUseInvoiceCost {purchasedOutsideOrdinaryChannels := true, advertisedAndSoldAsSuch := true, adStatesQuantity := true} == false)

end CaliforniaLaw.BPC.S17027
