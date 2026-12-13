/-!
# Civil Code § 1749.2

Status: **passed**

## The law

Stats. 1975, Ch. 825. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** Any waiver by the buyer of consumer goods of the provisions of this title, except as expressly provided in this title, shall be deemed contrary to public policy and shall be unenforceable and void.
-/

/-!
## Choices made where the text is open

- "except as expressly provided in this title" is read as: a waiver the title expressly permits is not voided. It could instead be read as an exception to the whole "contrary to public policy" rule. Same result in this model.
- A waiver not covered (non-buyer, or not of this title) returns true only in the sense that this section does not void it; other law may still make it unenforceable.
-/

namespace CaliforniaLaw.CIV.S1749_2

/-- Facts about a waiver (CIV 1749.2). -/
structure Case where
  /-- P01: the person who waived is the buyer of consumer goods. -/
  waiverByBuyerOfConsumerGoods : Bool := false
  /-- P01: the waiver is of provisions of this title. -/
  waivesProvisionsOfThisTitle : Bool := false
  /-- P01: this title expressly provides that the waiver is permitted. -/
  waiverExpresslyProvidedByTitle : Bool := false
  deriving DecidableEq, Repr

/-- Whether the waiver is enforceable (true) rather than void as contrary to public policy (P01). Does NOT cover waivers outside this title or by non-buyers. -/
-- "Any waiver by the buyer of consumer goods of the provisions of this title, except as
-- expressly provided in this title, shall be deemed contrary to public policy and shall be
-- unenforceable and void."
-- Void only when: buyer of consumer goods AND waives this title AND title does not expressly allow it.
-- Otherwise this section does not void it (true here means "not voided by this section").
def waiverEnforceable (c : Case) : Bool :=
  !(c.waiverByBuyerOfConsumerGoods && c.waivesProvisionsOfThisTitle && !c.waiverExpresslyProvidedByTitle)

#guard waiverEnforceable ({} : Case) = true
#guard waiverEnforceable ({ waiverByBuyerOfConsumerGoods := true, waivesProvisionsOfThisTitle := true } : Case) = false
#guard waiverEnforceable ({ waiverByBuyerOfConsumerGoods := true, waivesProvisionsOfThisTitle := true, waiverExpresslyProvidedByTitle := true } : Case) = true
#guard waiverEnforceable ({ waiverByBuyerOfConsumerGoods := true } : Case) = true
#guard waiverEnforceable ({ waivesProvisionsOfThisTitle := true } : Case) = true
#guard waiverEnforceable ({ waivesProvisionsOfThisTitle := true, waiverExpresslyProvidedByTitle := true } : Case) = true
#guard waiverEnforceable ({ waiverByBuyerOfConsumerGoods := true, waiverExpresslyProvidedByTitle := true } : Case) = true
#guard waiverEnforceable ({ waiverByBuyerOfConsumerGoods := true, waivesProvisionsOfThisTitle := true, waiverExpresslyProvidedByTitle := false } : Case) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- buyer waives title provisions, not expressly allowed: void (P01): contrary to public policy, unenforceable and void
#guard (waiverEnforceable {waiverByBuyerOfConsumerGoods := true, waivesProvisionsOfThisTitle := true, waiverExpresslyProvidedByTitle := false} == false)

-- buyer waives title provisions, expressly allowed by title: not void (P01): except as expressly provided in this title
#guard (waiverEnforceable {waiverByBuyerOfConsumerGoods := true, waivesProvisionsOfThisTitle := true, waiverExpresslyProvidedByTitle := true} == true)

-- express permission flips the result (P01): exception
#guard ((waiverEnforceable {waiverByBuyerOfConsumerGoods := true, waivesProvisionsOfThisTitle := true, waiverExpresslyProvidedByTitle := true} != waiverEnforceable {waiverByBuyerOfConsumerGoods := true, waivesProvisionsOfThisTitle := true, waiverExpresslyProvidedByTitle := false}) == true)

-- non-buyer waiver of title provisions: not voided by P01 (P01): P01 voids only waivers by the buyer
#guard (waiverEnforceable {waiverByBuyerOfConsumerGoods := false, waivesProvisionsOfThisTitle := true, waiverExpresslyProvidedByTitle := false} == true)

-- buyer waiver of something outside title: not voided by P01 (P01): P01 voids only waivers of provisions of this title
#guard (waiverEnforceable {waiverByBuyerOfConsumerGoods := true, waivesProvisionsOfThisTitle := false, waiverExpresslyProvidedByTitle := false} == true)

-- defaults: not voided (P01): not a buyer waiver of this title
#guard (waiverEnforceable {} == true)

-- non-buyer, outside title, express flag (P01): P01 does not void
#guard (waiverEnforceable {waiverByBuyerOfConsumerGoods := false, waivesProvisionsOfThisTitle := false, waiverExpresslyProvidedByTitle := true} == true)

-- non-buyer, title, express (P01): P01 does not void
#guard (waiverEnforceable {waiverByBuyerOfConsumerGoods := false, waivesProvisionsOfThisTitle := true, waiverExpresslyProvidedByTitle := true} == true)

-- buyer, outside title, express flag (P01): P01 does not void
#guard (waiverEnforceable {waiverByBuyerOfConsumerGoods := true, waivesProvisionsOfThisTitle := false, waiverExpresslyProvidedByTitle := true} == true)

-- only buyer+title without permission is void: buyer flag matters (P01): buyer is required for voidness
#guard ((waiverEnforceable {waiverByBuyerOfConsumerGoods := false, waivesProvisionsOfThisTitle := true} && !waiverEnforceable {waiverByBuyerOfConsumerGoods := true, waivesProvisionsOfThisTitle := true}) == true)

-- title flag matters (P01): provisions of this title required for voidness
#guard ((waiverEnforceable {waiverByBuyerOfConsumerGoods := true, waivesProvisionsOfThisTitle := false} && !waiverEnforceable {waiverByBuyerOfConsumerGoods := true, waivesProvisionsOfThisTitle := true}) == true)

-- buyer+title, defaults for express: void (P01): void
#guard (waiverEnforceable {waiverByBuyerOfConsumerGoods := true, waivesProvisionsOfThisTitle := true} == false)

end CaliforniaLaw.CIV.S1749_2
