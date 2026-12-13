/-!
# Business and Professions Code § 17507

Status: **passed**

## The law

Stats. 1971, Ch. 682. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** It is unlawful for any person, firm, corporation or association to make an advertising claim or representation pertaining to more than one article of merchandise or type of service, within the same class of merchandise or service, if any price set forth in such claim or representation does not clearly and conspicuously identify the article of merchandise or type of service to which it relates.

**P02** Disclosure of the relationship between the price and particular article of merchandise or type of service by means of an asterisk or other symbol, and corresponding footnote, does not meet the requirement of clear and conspicuous identification when the particular article of merchandise
or type of service is not represented pictorially.
-/

/-!
## Choices made where the text is open

- What counts as "clearly and conspicuously" identifying an item, and what counts as the "same class" of merchandise? Left to the caller's flags.
- Does a symbol and footnote link with a pictorially shown item always pass? Assumed it passes only if the caller also says it identifies clearly (P01 test still applies).
-/

/-!
## Points a checker marked as unclear or missing

- P02 says 'by means of an asterisk or other symbol'. The code applies P02 only when the link is made ONLY by symbol and footnote. A price that also has some other identifying link falls back to the general P01 test. That is a reasonable reading.
-/

namespace CaliforniaLaw.BPC.S17507

/-- One price set forth in an advertising claim (BPC 17507). -/
structure PriceStatement where
  /-- P01: judged as an ordinary reader would, counting any symbol/footnote link, the price clearly and conspicuously identifies the article or service it relates to. The P02 rule is applied separately using the next two fields. -/
  identifiesItemClearly : Bool := false
  /-- P02: the link between this price and its item is made ONLY by an asterisk or other symbol with a footnote. -/
  linkedOnlyBySymbolFootnote : Bool := false
  /-- P02: the article or type of service this price relates to is represented pictorially in the ad. -/
  itemShownPictorially : Bool := false
  deriving DecidableEq, Repr

/-- Facts about an advertising claim. -/
structure Case where
  /-- P01: the claim pertains to more than one article or type of service within the same class. -/
  coversMultipleItemsSameClass : Bool := false
  /-- P01: every price set forth in the claim, one entry per price. -/
  prices : List PriceStatement := []
  deriving DecidableEq, Repr

/-- A price meets the identification requirement (P01), except that a symbol-and-footnote link alone does not suffice when the item is not shown pictorially (P02). -/
/- P02 "Disclosure of the relationship ... by means of an asterisk or other symbol, and corresponding footnote, does not meet the requirement ... when the particular article ... is not represented pictorially." -/
def priceIdentified (p : PriceStatement) : Bool :=
  p.identifiesItemClearly && !(p.linkedOnlyBySymbolFootnote && !p.itemShownPictorially)

/-- True if making the advertising claim is unlawful under the section. Does not cover penalties. -/
/- P01 "It is unlawful ... to make an advertising claim or representation pertaining to more than one article of merchandise or type of service, within the same class ..., if any price set forth in such claim or representation does not clearly and conspicuously identify the article of merchandise or type of service to which it relates." -/
def isUnlawful (c : Case) : Bool :=
  c.coversMultipleItemsSameClass && c.prices.any (fun p => !priceIdentified p)

#guard isUnlawful ({} : Case) == false
#guard isUnlawful ({ coversMultipleItemsSameClass := true } : Case) == false
#guard isUnlawful ({ coversMultipleItemsSameClass := true, prices := [{ identifiesItemClearly := true }] } : Case) == false
#guard isUnlawful ({ coversMultipleItemsSameClass := true, prices := [{ identifiesItemClearly := false }] } : Case) == true
#guard isUnlawful ({ coversMultipleItemsSameClass := false, prices := [{ identifiesItemClearly := false }] } : Case) == false
#guard isUnlawful ({ coversMultipleItemsSameClass := true, prices := [{ identifiesItemClearly := true }, { identifiesItemClearly := false }] } : Case) == true
#guard isUnlawful ({ coversMultipleItemsSameClass := true, prices := [{ identifiesItemClearly := true, linkedOnlyBySymbolFootnote := true }] } : Case) == true
#guard isUnlawful ({ coversMultipleItemsSameClass := true, prices := [{ identifiesItemClearly := true, linkedOnlyBySymbolFootnote := true, itemShownPictorially := true }] } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- single item, unclear price (P01): section only reaches claims about more than one article
#guard (isUnlawful ({coversMultipleItemsSameClass := false, prices := [{identifiesItemClearly := false}]} : Case) == false)

-- single item, symbol-only, no picture (P01 P02): not multiple items
#guard (isUnlawful ({coversMultipleItemsSameClass := false, prices := [{identifiesItemClearly := true, linkedOnlyBySymbolFootnote := true}]} : Case) == false)

-- multiple items, no prices (P01): no price set forth that fails
#guard (isUnlawful ({coversMultipleItemsSameClass := true, prices := []} : Case) == false)

-- multiple, one clear price (P01): price clearly identifies item
#guard (isUnlawful ({coversMultipleItemsSameClass := true, prices := [{identifiesItemClearly := true}]} : Case) == false)

-- multiple, clear price, no symbol, no picture (P01 P02): P02 only concerns symbol/footnote links
#guard (isUnlawful ({coversMultipleItemsSameClass := true, prices := [{identifiesItemClearly := true, linkedOnlyBySymbolFootnote := false, itemShownPictorially := false}]} : Case) == false)

-- multiple, one unclear price (P01): price does not clearly identify item
#guard (isUnlawful ({coversMultipleItemsSameClass := true, prices := [{identifiesItemClearly := false}]} : Case) == true)

-- multiple, symbol-only, no picture (P02): symbol and footnote do not suffice without a picture
#guard (isUnlawful ({coversMultipleItemsSameClass := true, prices := [{identifiesItemClearly := true, linkedOnlyBySymbolFootnote := true, itemShownPictorially := false}]} : Case) == true)

-- multiple, symbol-only, with picture (P02): pictured item; P02 bar does not apply and price is clear
#guard (isUnlawful ({coversMultipleItemsSameClass := true, prices := [{identifiesItemClearly := true, linkedOnlyBySymbolFootnote := true, itemShownPictorially := true}]} : Case) == false)

-- multiple, unclear even with picture (P01 P02): picture does not cure an unclear identification
#guard (isUnlawful ({coversMultipleItemsSameClass := true, prices := [{identifiesItemClearly := false, linkedOnlyBySymbolFootnote := true, itemShownPictorially := true}]} : Case) == true)

-- two prices, second fails (P01): any price failing makes it unlawful
#guard (isUnlawful ({coversMultipleItemsSameClass := true, prices := [{identifiesItemClearly := true}, {identifiesItemClearly := false}]} : Case) == true)

-- two prices, both fine (P01 P02): every price clear
#guard (isUnlawful ({coversMultipleItemsSameClass := true, prices := [{identifiesItemClearly := true}, {identifiesItemClearly := true, linkedOnlyBySymbolFootnote := true, itemShownPictorially := true}]} : Case) == false)

-- three prices, last symbol-only unpictured (P01 P02): one price fails P02
#guard (isUnlawful ({coversMultipleItemsSameClass := true, prices := [{identifiesItemClearly := true}, {identifiesItemClearly := true}, {identifiesItemClearly := true, linkedOnlyBySymbolFootnote := true}]} : Case) == true)

end CaliforniaLaw.BPC.S17507
