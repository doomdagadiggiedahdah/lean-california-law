/-!
# Civil Code § 1689.9

Status: **passed**

## The law

Stats. 1971, Ch. 375. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** Where the goods sold under any home solicitation contract are so affixed to real property as to become a part thereof, whether or not severable therefrom, the buyer shall not have the right to cancel as provided in Section 1689.6 or Section 1689.7 if, subsequent to his signing such contract, he has sold or encumbered such real property to a bona fide purchaser or encumbrancer who was not a party to such sale of goods or to any loan agreement in connection therewith.
-/

/-!
## Choices made where the text is open

- "Sold or encumbered ... to a bona fide purchaser or encumbrancer" is read as: either a sale or an encumbrance suffices, and the transferee must be bona fide and not a party to the sale of goods or any related loan. Please confirm.
- The header has one bona fide flag and one party flag for the transferee. If the buyer both sold and encumbered to different people, the flags can't say which transferee they describe. Is a per-transferee fact missing from the header?
- "Not a party to such sale of goods or to any loan agreement" is read as not a party to either (neither disqualifies). Please confirm.
-/

/-!
## Points a checker marked as unclear or missing

- the effective date (between 1971 and 1973, exact day not known) is not modeled. There is no date field.
-/

namespace CaliforniaLaw.CIV.S1689_9

/-- Facts about one home solicitation contract (CIV 1689.9). -/
structure Case where
  /-- True if the goods sold under the home solicitation contract are so affixed to real property as to become part of it, whether or not severable (P01). -/
  goodsAffixedBecomingPartOfRealty : Bool := false
  /-- True if, after the buyer signed the contract, the buyer sold the real property (P01). -/
  buyerSoldRealtyAfterSigning : Bool := false
  /-- True if, after the buyer signed the contract, the buyer encumbered the real property (P01). -/
  buyerEncumberedRealtyAfterSigning : Bool := false
  /-- True if the purchaser or encumbrancer is a bona fide purchaser or encumbrancer (P01). -/
  transfereeBonaFide : Bool := false
  /-- True if the purchaser or encumbrancer was a party to the sale of goods or to any loan agreement in connection with it (P01). -/
  transfereePartyToSaleOrLoan : Bool := false
  deriving DecidableEq, Repr

/-- True if the buyer's right to cancel under Section 1689.6 or 1689.7 is cut off by this section (P01). False means this section does not bar cancellation; it does not say whether cancellation is otherwise available. -/
-- "Where the goods ... are so affixed to real property as to become a part thereof ...
-- the buyer shall not have the right to cancel ... if, subsequent to his signing such
-- contract, he has sold or encumbered such real property to a bona fide purchaser or
-- encumbrancer who was not a party to such sale of goods or to any loan agreement in
-- connection therewith."
-- Plainest reading: affixed AND (sold OR encumbered) AND bona fide AND NOT a party.
def cancelRightBarred (c : Case) : Bool :=
  c.goodsAffixedBecomingPartOfRealty
    && (c.buyerSoldRealtyAfterSigning || c.buyerEncumberedRealtyAfterSigning)
    && c.transfereeBonaFide
    && !c.transfereePartyToSaleOrLoan

#guard cancelRightBarred { goodsAffixedBecomingPartOfRealty := true, buyerSoldRealtyAfterSigning := true, transfereeBonaFide := true } = true
#guard cancelRightBarred { goodsAffixedBecomingPartOfRealty := true, buyerEncumberedRealtyAfterSigning := true, transfereeBonaFide := true } = true
#guard cancelRightBarred { goodsAffixedBecomingPartOfRealty := true, buyerSoldRealtyAfterSigning := true, buyerEncumberedRealtyAfterSigning := true, transfereeBonaFide := true } = true
#guard cancelRightBarred { goodsAffixedBecomingPartOfRealty := false, buyerSoldRealtyAfterSigning := true, transfereeBonaFide := true } = false
#guard cancelRightBarred { goodsAffixedBecomingPartOfRealty := true, transfereeBonaFide := true } = false
#guard cancelRightBarred { goodsAffixedBecomingPartOfRealty := true, buyerSoldRealtyAfterSigning := true, transfereeBonaFide := false } = false
#guard cancelRightBarred { goodsAffixedBecomingPartOfRealty := true, buyerSoldRealtyAfterSigning := true, transfereeBonaFide := true, transfereePartyToSaleOrLoan := true } = false
#guard cancelRightBarred {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- affixed, sold to bona fide stranger (P01): all conditions met
#guard (cancelRightBarred {goodsAffixedBecomingPartOfRealty := true, buyerSoldRealtyAfterSigning := true, transfereeBonaFide := true} == true)

-- affixed, encumbered to bona fide stranger (P01): encumbrance also bars
#guard (cancelRightBarred {goodsAffixedBecomingPartOfRealty := true, buyerEncumberedRealtyAfterSigning := true, transfereeBonaFide := true} == true)

-- not affixed (P01): goods must be affixed to realty
#guard (cancelRightBarred {goodsAffixedBecomingPartOfRealty := false, buyerSoldRealtyAfterSigning := true, transfereeBonaFide := true} == false)

-- affixed, no sale or encumbrance (P01): requires sale or encumbrance after signing
#guard (cancelRightBarred {goodsAffixedBecomingPartOfRealty := true, transfereeBonaFide := true} == false)

-- transferee not bona fide (P01): must be bona fide purchaser
#guard (cancelRightBarred {goodsAffixedBecomingPartOfRealty := true, buyerSoldRealtyAfterSigning := true, transfereeBonaFide := false} == false)

-- transferee party to sale or loan (P01): must not be party to sale of goods or loan
#guard (cancelRightBarred {goodsAffixedBecomingPartOfRealty := true, buyerSoldRealtyAfterSigning := true, transfereeBonaFide := true, transfereePartyToSaleOrLoan := true} == false)

-- encumbrancer party to loan (P01): lender on the goods loan excluded
#guard (cancelRightBarred {goodsAffixedBecomingPartOfRealty := true, buyerEncumberedRealtyAfterSigning := true, transfereeBonaFide := true, transfereePartyToSaleOrLoan := true} == false)

-- both sold and encumbered (P01): either suffices
#guard (cancelRightBarred {goodsAffixedBecomingPartOfRealty := true, buyerSoldRealtyAfterSigning := true, buyerEncumberedRealtyAfterSigning := true, transfereeBonaFide := true} == true)

-- all defaults (P01): nothing met
#guard (cancelRightBarred {} == false)

-- encumbered, not bona fide (P01): must be bona fide encumbrancer
#guard (cancelRightBarred {goodsAffixedBecomingPartOfRealty := true, buyerEncumberedRealtyAfterSigning := true, transfereeBonaFide := false} == false)

-- not affixed, encumbered to bona fide (P01): goods must be affixed
#guard (cancelRightBarred {buyerEncumberedRealtyAfterSigning := true, transfereeBonaFide := true} == false)

-- not affixed, not bona fide, party (P01): no condition met
#guard (cancelRightBarred {buyerSoldRealtyAfterSigning := true, transfereePartyToSaleOrLoan := true} == false)

end CaliforniaLaw.CIV.S1689_9
