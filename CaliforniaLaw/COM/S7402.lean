/-!
# Commercial Code § 7402

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** A duplicate or any other document of title purporting to cover goods already represented by an outstanding document of the same issuer does not confer any right in the goods, except as provided in the case of tangible bills of lading in a set of parts, overissue of documents for fungible goods, substitutes for lost, stolen, or destroyed documents, or substitute documents issued pursuant to Section 7105.

**P02** The issuer is liable for damages caused by its overissue or failure to identify a duplicate document by a conspicuous notation.
-/

/-!
## Choices made where the text is open

- "except as provided in ..." : the rights granted under the four exceptions are set elsewhere. I return true (not barred by this section) when any exception applies; whether a right actually exists is left to those provisions.
- Does the "or" in the issuer's liability mean either ground alone suffices (I read yes) and both add up when both caused separate losses (I add them)?
- A document that does not purport to cover goods already represented by an outstanding document: the section says nothing about it, so whether `confersRight` should be true is not forced by the words.
-/

/-!
## Points a checker marked as unclear or missing

- when one of the four P01 exceptions applies, confersRight returns true. That means only 'this section does not bar a right'. The actual rights depend on other sections, as the doc comment says.
- P02 liability for overissue applies even when the overissue is of fungible goods, which falls in the P01 exception. The code keeps these independent, which matches the words.
- coversGoodsAlreadyRepresented folds together three conditions: goods already represented, the earlier document still outstanding, and the same issuer. If the earlier document is not outstanding or came from another issuer, the user must enter false.
- the two P02 grounds are added together. Double counting is avoided only by the input instruction to enter a shared loss once.
-/

namespace CaliforniaLaw.COM.S7402

/-- A document of title (P01, P02). -/
structure Case where
  /-- The document is a duplicate or other document of title purporting to cover goods already
      represented by an outstanding document of the same issuer (P01). -/
  coversGoodsAlreadyRepresented : Bool := false
  /-- It is a tangible bill of lading in a set of parts (P01). -/
  billOfLadingSetOfParts : Bool := false
  /-- It is an overissue of documents for fungible goods (P01). -/
  overissueFungibleGoods : Bool := false
  /-- It is a substitute for a lost, stolen or destroyed document (P01). -/
  substituteForLostDocument : Bool := false
  /-- It is a substitute document issued pursuant to Section 7105 (P01). -/
  substituteUnder7105 : Bool := false
  /-- The issuer overissued: issued more documents than the goods it holds support, e.g. for
      fungible goods. A duplicate properly marked with a conspicuous notation is NOT by itself
      an overissue (P02). -/
  issuerOverissued : Bool := false
  /-- The issuer issued a duplicate and failed to identify it by a conspicuous notation (P02).
      False for a duplicate that was conspicuously marked. -/
  failedConspicuousNotation : Bool := false
  /-- Damages in cents caused by the overissue (P02). -/
  damagesFromOverissueCents : Nat := 0
  /-- Damages in cents caused by the failure to conspicuously mark a duplicate (P02). If both
      grounds caused the same loss, enter it in only one of the two damages fields. -/
  damagesFromMissingNotationCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the document confers any right in the goods (P01). Does not cover rights under the
    listed exceptions beyond saying they are not barred by this section. -/
/- "A duplicate or any other document of title purporting to cover goods already represented by an outstanding document of the same issuer does not confer any right in the goods, except as provided in the case of tangible bills of lading in a set of parts, overissue of documents for fungible goods, substitutes for lost, stolen, or destroyed documents, or substitute documents issued pursuant to Section 7105."
   Reading: false only for such a document with none of the four exceptions; otherwise this section does not bar a right (true). -/
def confersRight (c : Case) : Bool :=
  if c.coversGoodsAlreadyRepresented then
    c.billOfLadingSetOfParts || c.overissueFungibleGoods || c.substituteForLostDocument || c.substituteUnder7105
  else true

/-- Damages in cents for which the issuer is liable for its overissue or failure to note; 0 if
    not liable (P02). -/
/- "The issuer is liable for damages caused by its overissue or failure to identify a duplicate document by a conspicuous notation."
   Reading: each ground gives its own damages; both are added (the header says the same loss is entered once). -/
def issuerLiabilityCents (c : Case) : Nat :=
  (if c.issuerOverissued then c.damagesFromOverissueCents else 0) +
  (if c.failedConspicuousNotation then c.damagesFromMissingNotationCents else 0)

#guard !confersRight { coversGoodsAlreadyRepresented := true }
#guard confersRight { coversGoodsAlreadyRepresented := true, billOfLadingSetOfParts := true }
#guard confersRight { coversGoodsAlreadyRepresented := true, overissueFungibleGoods := true }
#guard confersRight { coversGoodsAlreadyRepresented := true, substituteForLostDocument := true }
#guard confersRight { coversGoodsAlreadyRepresented := true, substituteUnder7105 := true }
#guard confersRight {}
#guard confersRight { billOfLadingSetOfParts := true }
#guard issuerLiabilityCents {} = 0
#guard issuerLiabilityCents { issuerOverissued := true, damagesFromOverissueCents := 500 } = 500
#guard issuerLiabilityCents { failedConspicuousNotation := true, damagesFromMissingNotationCents := 300 } = 300
#guard issuerLiabilityCents { issuerOverissued := true, failedConspicuousNotation := true, damagesFromOverissueCents := 500, damagesFromMissingNotationCents := 300 } = 800
#guard issuerLiabilityCents { issuerOverissued := false, damagesFromOverissueCents := 500 } = 0
#guard issuerLiabilityCents { failedConspicuousNotation := false, damagesFromMissingNotationCents := 300 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- duplicate, no exception (P01): does not confer any right
#guard (confersRight {coversGoodsAlreadyRepresented := true} == false)

-- bill of lading in set of parts (P01): exception not barred
#guard (confersRight {coversGoodsAlreadyRepresented := true, billOfLadingSetOfParts := true} == true)

-- overissue fungible goods (P01): exception not barred
#guard (confersRight {coversGoodsAlreadyRepresented := true, overissueFungibleGoods := true} == true)

-- substitute for lost document (P01): exception not barred
#guard (confersRight {coversGoodsAlreadyRepresented := true, substituteForLostDocument := true} == true)

-- substitute under 7105 (P01): exception not barred
#guard (confersRight {coversGoodsAlreadyRepresented := true, substituteUnder7105 := true} == true)

-- duplicate with liability facts, no exception (P01 P02): liability does not create rights in goods
#guard (confersRight {coversGoodsAlreadyRepresented := true, failedConspicuousNotation := true, damagesFromMissingNotationCents := 5000} == false)

-- no liability grounds (P02): no overissue, no failure
#guard (issuerLiabilityCents {} == 0)

-- overissue damages (P02): liable for damages caused by overissue
#guard (issuerLiabilityCents {issuerOverissued := true, damagesFromOverissueCents := 123456} == 123456)

-- missing notation damages (P02): liable for failure to identify duplicate
#guard (issuerLiabilityCents {coversGoodsAlreadyRepresented := true, failedConspicuousNotation := true, damagesFromMissingNotationCents := 7500} == 7500)

-- both grounds (P02): 10000 + 2500
#guard (issuerLiabilityCents {issuerOverissued := true, damagesFromOverissueCents := 10000, failedConspicuousNotation := true, damagesFromMissingNotationCents := 2500} == 12500)

-- overissue damages but no overissue (P02): no overissue, no liability
#guard (issuerLiabilityCents {issuerOverissued := false, damagesFromOverissueCents := 10000} == 0)

-- duplicate marked conspicuously (P02): duplicate identified by notation
#guard (issuerLiabilityCents {coversGoodsAlreadyRepresented := true, failedConspicuousNotation := false, damagesFromMissingNotationCents := 4000} == 0)

-- only one ground true with both damages (P02): only overissue damages count
#guard (issuerLiabilityCents {issuerOverissued := true, damagesFromOverissueCents := 3000, failedConspicuousNotation := false, damagesFromMissingNotationCents := 9000} == 3000)

-- liability with exception present (P01 P02): issuer liable for overissue damages
#guard (issuerLiabilityCents {coversGoodsAlreadyRepresented := true, overissueFungibleGoods := true, issuerOverissued := true, damagesFromOverissueCents := 50000} == 50000)

end CaliforniaLaw.COM.S7402
