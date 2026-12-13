/-!
# Civil Code § 1744.9

Status: **passed**

## The law

Stats. 1982, Ch. 1320, Sec. 7. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** (a) An artist or art dealer who consigns a multiple to an art dealer for the purpose of effecting a sale of the multiple, shall have no liability to a purchaser under this article if the consignor, as to the consignee, has complied with the provisions of this title.

**P02** (b) When an art dealer has agreed to sell a multiple on behalf of a consignor, who is not an art dealer, or an artist has not consigned a multiple to an art dealer but the art dealer has agreed to act as the agent for an artist for the purpose of supplying the information required by this title, the art
dealer shall incur the liabilities of other art dealers prescribed by this title, as to a purchaser.
-/

/-!
## Choices made where the text is open

- P02 first situation: "a consignor, who is not an art dealer". I read this to include artists who consigned as well as other persons. Please confirm.
- Does the first P02 situation also require an actual consignment to the dealer? I did not require it.
- P01 has "no liability" only for artists and art dealers who consigned and complied; for other consignors I return false (the section is silent).
- Header consignorComplied is a single fact; "complied with the provisions of this title" is taken as given.
- consignorHasNoLiability when the consignor is "other" (neither artist nor art dealer): P01 does not cover them, but the section does not say whether they are liable under this article.
- dealerAgreedToSellForNonDealer true while consignor is an art dealer: the facts contradict each other.
- dealerActsAsArtistAgentForInfo true while a consignment did occur, or the consignor is not an artist: P02's second prong requires no consignment by an artist.
-/

/-!
## Points a checker marked as unclear or missing

- P01 only removes liability under the article when the consignor complied. Elsewhere the code answers only 'no liability: true/false', so it makes no claim that a non-compliant consignor is liable.
- dealerIncursDealerLiabilities depends only on two combined flags. It does not check them against `consignor` or `consignedToDealer`. Contradictory inputs, such as consignor = artDealer with dealerAgreedToSellForNonDealer = true, therefore give true. These inputs contradict the field definitions, so they are not counted as counterexamples.
- by P02, a consignee dealer selling for an artist (who is not an art dealer) incurs dealer liabilities. P01 can still shield the artist at the same time. The code handles both outputs independently, which is consistent with the text.
-/

namespace CaliforniaLaw.CIV.S1744_9

/-- Who the consignor is (P01, P02). -/
inductive ConsignorKind where
  /-- An artist (P01). -/
  | artist
  /-- An art dealer (P01). -/
  | artDealer
  /-- Anyone else who is neither artist nor art dealer (P02). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one multiple and one purchaser (P01, P02). -/
structure Case where
  /-- Kind of consignor (P01, P02). -/
  consignor : ConsignorKind := .artist
  /-- The consignor consigned the multiple to an art dealer to effect a sale (P01). -/
  consignedToDealer : Bool := true
  /-- The consignor complied with this title as to the consignee (P01). -/
  consignorComplied : Bool := true
  /-- The art dealer agreed to sell the multiple on behalf of a consignor who is not an art dealer (P02). -/
  dealerAgreedToSellForNonDealer : Bool := false
  /-- No consignment occurred but the dealer agreed to act as the artist's agent for supplying information required by this title (P02). -/
  dealerActsAsArtistAgentForInfo : Bool := false
  deriving DecidableEq, Repr

/-- Whether the consignor has no liability to the purchaser under this article (P01). Does NOT cover liability under other law. -/
/- Law (P01): "An artist or art dealer who consigns a multiple to an art dealer for the purpose of effecting a sale of the multiple, shall have no liability to a purchaser under this article if the consignor, as to the consignee, has complied with the provisions of this title."
   The consignor must be an artist or an art dealer ("other" is not covered), must have consigned, and must have complied. -/
def consignorHasNoLiability (c : Case) : Bool :=
  (c.consignor == ConsignorKind.artist || c.consignor == ConsignorKind.artDealer) &&
  c.consignedToDealer && c.consignorComplied

/-- Whether the art dealer incurs the liabilities of other art dealers under this title as to the purchaser because of P02's agency situations. Does NOT cover the dealer's liability otherwise. -/
/- Law (P02): "When an art dealer has agreed to sell a multiple on behalf of a consignor, who is not an art dealer, or an artist has not consigned a multiple to an art dealer but the art dealer has agreed to act as the agent for an artist for the purpose of supplying the information required by this title, the art dealer shall incur the liabilities of other art dealers".
   Two alternative situations joined by "or"; the header facts already carry the "not an art dealer" and "no consignment" conditions, so the rule uses the facts directly. -/
def dealerIncursDealerLiabilities (c : Case) : Bool :=
  c.dealerAgreedToSellForNonDealer || c.dealerActsAsArtistAgentForInfo

#guard consignorHasNoLiability {}
#guard consignorHasNoLiability { consignor := .artDealer }
#guard !(consignorHasNoLiability { consignor := .other })
#guard !(consignorHasNoLiability { consignorComplied := false })
#guard !(consignorHasNoLiability { consignedToDealer := false })
#guard !(consignorHasNoLiability { consignor := .artDealer, consignorComplied := false })
#guard !(dealerIncursDealerLiabilities {})
#guard dealerIncursDealerLiabilities { dealerAgreedToSellForNonDealer := true, consignor := .other }
#guard dealerIncursDealerLiabilities { dealerAgreedToSellForNonDealer := true, consignor := .artist }
#guard dealerIncursDealerLiabilities { dealerActsAsArtistAgentForInfo := true, consignedToDealer := false }
#guard !(dealerIncursDealerLiabilities { consignor := .artDealer })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- artist consigns and complies (P01): artist consignor who complied has no liability
#guard (consignorHasNoLiability {consignor := .artist, consignedToDealer := true, consignorComplied := true} == true)

-- dealer consigns and complies (P01): art dealer consignor who complied has no liability
#guard (consignorHasNoLiability {consignor := .artDealer, consignedToDealer := true, consignorComplied := true} == true)

-- artist consigns, did not comply (P01): exemption requires compliance as to consignee
#guard (consignorHasNoLiability {consignor := .artist, consignedToDealer := true, consignorComplied := false} == false)

-- dealer consigns, did not comply (P01): exemption requires compliance
#guard (consignorHasNoLiability {consignor := .artDealer, consignedToDealer := true, consignorComplied := false} == false)

-- artist did not consign (P01): exemption applies only to consignment to an art dealer
#guard (consignorHasNoLiability {consignor := .artist, consignedToDealer := false, consignorComplied := true} == false)

-- dealer sells for artist consignor (P02): artist is a consignor who is not an art dealer
#guard (dealerIncursDealerLiabilities {consignor := .artist, consignedToDealer := true, dealerAgreedToSellForNonDealer := true} == true)

-- dealer sells for other consignor (P02): consignor not an art dealer
#guard (dealerIncursDealerLiabilities {consignor := .other, consignedToDealer := true, dealerAgreedToSellForNonDealer := true} == true)

-- dealer agent for artist info, no consignment (P02): second prong of (b)
#guard (dealerIncursDealerLiabilities {consignor := .artist, consignedToDealer := false, dealerActsAsArtistAgentForInfo := true} == true)

-- neither prong, artist (P02): no agreement under (b)
#guard (dealerIncursDealerLiabilities {consignor := .artist, consignedToDealer := true} == false)

-- neither prong, dealer consignor (P02): dealer-to-dealer consignment is not a (b) situation
#guard (dealerIncursDealerLiabilities {consignor := .artDealer, consignedToDealer := true} == false)

-- neither prong, no consignment (P02): no agency agreement
#guard (dealerIncursDealerLiabilities {consignor := .artist, consignedToDealer := false} == false)

-- both prongs flags but artist no consignment and sale-agreement false (P02): compliance is irrelevant to (b); agent prong met
#guard (dealerIncursDealerLiabilities {consignor := .artist, consignedToDealer := false, dealerAgreedToSellForNonDealer := false, dealerActsAsArtistAgentForInfo := true, consignorComplied := false} == true)

-- audit 1 case 0 (whole section): The second branch of (b) applies when there is no consignment and the dealer has agreed to act as an artist's agent for supplying information. Both facts are present. Nothing in that branch depends on what kind of consignor the case lists.
#guard (dealerIncursDealerLiabilities { consignor := ConsignorKind.other, consignedToDealer := false, dealerActsAsArtistAgentForInfo := true } == true)

-- audit 1 case 1 (whole section): There is no consignment, and the dealer has agreed to act as the artist's agent for information, so the second branch applies. The 'not an art dealer' limit belongs only to the first, consignment branch.
#guard (dealerIncursDealerLiabilities { consignor := ConsignorKind.artDealer, consignedToDealer := false, dealerActsAsArtistAgentForInfo := true } == true)

end CaliforniaLaw.CIV.S1744_9
