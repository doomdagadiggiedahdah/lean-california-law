/-!
# Civil Code § 1744.7

Status: **passed**

## The law

Stats. 1982, Ch. 1320, Sec. 6. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** Whenever an art dealer furnishes the name of the artist pursuant to Section 1744 for any time period after 1949, and otherwise furnishes information required by any of the subdivisions of Section 1744 for any time period, as to transactions including offers, sales, or consignments made to other than art dealers, and to other art dealers, such information shall be a part of the basis of the bargain and shall create express warranties as to the information provided.

**P02** Such warranties shall not be negated or limited because the art dealer in the written instrument did not use formal words such as “warrant” or “guarantee” or because the art dealer did not
have a specific intention or authorization to make a warranty or because any required statement is, or purports to be, or is capable of being merely the seller’s opinion.

**P03** The existence of a basis in fact for information warranted by virtue of this subdivision shall not be a defense in an action to enforce such warranty.

**P04** However, with respect to photographs and sculptures produced prior to 1950, and other multiples produced prior to 1900, as to information required by paragraphs (3), (4), (5), and (6) of subdivision (a) of Section 1744, the art dealer shall be deemed to have satisfied this section if a reasonable basis in fact existed for the information provided.

**P05** When information is not supplied as to any subdivision or paragraph of Section 1744 because not applicable, this shall constitute the express warranty that the paragraph is not applicable.

**P06** Whenever an art dealer disclaims knowledge as to a particular item about which information is required, such disclaimer
shall be ineffective unless clearly, specifically, and categorically stated as to the particular item and contained in the physical context of other language setting forth the required information as to a specific multiple.
-/

/-!
## Choices made where the text is open

- P01 says the artist's name is warranted "for any time period after 1949". I read the time period as the year the work was produced (the header field productionYear), so 1949 gives no warranty and 1950 does.
- P05: if the dealer omits an item as "not applicable", I give warrantyNotApplicable even when the item is an artist's name for 1949 or earlier. A person should decide whether the pre-1950 rule wins.
- P04 "other multiples produced prior to 1900": I read this as the otherMultiple kind only; photographs and sculptures use the 1950 date. Items of kind other never get the reasonable-basis rule.
- P04 says the dealer "shall be deemed to have satisfied this section" with a reasonable basis. I return expressWarrantyReasonableBasisSuffices for those items and still treat them as express warranties.
- P06: I treat a properly stated disclaimer as removing the warranty (noWarranty), and an improper one as ignored.
- P03 says "this subdivision" in a section with no subdivisions; I read it as this section.
- When no information was furnished and nothing was omitted as not applicable, I return noWarranty.
- Kind "other" (not a multiple) before 1900 with paragraphs 3-6: whether "other multiples" covers it is unclear.
- An improper disclaimer where no information was furnished: whether any warranty arises.
- Artist name for a pre-1950 photograph or sculpture under paragraphs 3-6: which rule governs.
-/

/-!
## Points a checker marked as unclear or missing

- P06 says an improper disclaimer is ineffective but does not say a proper one eliminates the warranty entirely; code treats an effective disclaimer as noWarranty, a fair reading.
- P01 'time period after 1949' for the artist name is equated with production year by the field definition.
-/

namespace CaliforniaLaw.CIV.S1744_7

/-- Kind of work of art. -/
inductive WorkKind where
  /-- A photograph. -/
  | photograph
  /-- A sculpture. -/
  | sculpture
  /-- A multiple other than a photograph or sculpture. -/
  | otherMultiple
  /-- Any other work. -/
  | other
  deriving DecidableEq, Repr

/-- What the statute makes of the dealer's information. -/
inductive WarrantyResult where
  /-- Express warranty arises; a basis in fact is no defense (P01-P03). -/
  | expressWarranty
  /-- Express warranty arises but the dealer satisfies it if a reasonable basis in fact existed (P04). -/
  | expressWarrantyReasonableBasisSuffices
  /-- Omitted as not applicable: express warranty that the paragraph is not applicable (P05). -/
  | warrantyNotApplicable
  /-- No warranty is created by this section. -/
  | noWarranty
  deriving DecidableEq, Repr

/-- Facts about one item of information under Civil Code 1744, as regards Civil Code 1744.7. -/
structure Case where
  /-- The information relates to offers, sales or consignments to anyone (dealers or non-dealers) (P01). -/
  transactionCovered : Bool := true
  /-- This item of information is the artist's name (Section 1744), which is warranted only for a time period after 1949 (P01). -/
  isArtistName : Bool := false
  /-- The dealer furnished this item of information in writing (P01). -/
  informationFurnished : Bool := false
  /-- The dealer left this item out, giving no information, on the ground (whether or not true) that the paragraph is not applicable (P05). -/
  omittedAsNotApplicable : Bool := false
  /-- Kind of work (P04). -/
  kind : WorkKind := .other
  /-- Year of the time period the information concerns, i.e. the year the work was produced (P01, P04). -/
  productionYear : Nat := 0
  /-- The information concerns paragraph (3), (4), (5) or (6) of Section 1744(a) (P04). -/
  paragraphIs3To6OfSubdivA : Bool := false
  /-- The dealer disclaimed knowledge about the item (P06). -/
  disclaimedKnowledge : Bool := false
  /-- The disclaimer is clearly, specifically and categorically stated as to the item and is in the physical context of the language giving the required information for a specific multiple (P06). -/
  disclaimerProperlyStated : Bool := false
  deriving DecidableEq, Repr

/- "with respect to photographs and sculptures produced prior to 1950, and other multiples produced prior to 1900, as to information required by paragraphs (3), (4), (5), and (6) of subdivision (a) of Section 1744, the art dealer shall be deemed to have satisfied this section if a reasonable basis in fact existed" -/
def reasonableBasisClass (c : Case) : Bool :=
  c.paragraphIs3To6OfSubdivA
  && (((c.kind == WorkKind.photograph || c.kind == WorkKind.sculpture) && decide (c.productionYear < 1950))
      || (c.kind == WorkKind.otherMultiple && decide (c.productionYear < 1900)))

/-- The warranty result for the item. The artist's name made for a period of 1949 or earlier creates no warranty. The dealer's lack of formal words, intention or opinion language does not matter (P02). An ineffective disclaimer is ignored; an effective one means no warranty. An omission as "not applicable" warrants non-applicability even if the paragraph in fact applies. It does NOT cover the dealer's liability or remedies. -/
/- "such information shall be a part of the basis of the bargain and shall create express warranties as to the information provided." "Such warranties shall not be negated or limited because the art dealer in the written instrument did not use formal words ... or because any required statement is ... merely the seller's opinion." "The existence of a basis in fact ... shall not be a defense" "When information is not supplied as to any subdivision or paragraph of Section 1744 because not applicable, this shall constitute the express warranty that the paragraph is not applicable." "Whenever an art dealer disclaims knowledge ..., such disclaimer shall be ineffective unless clearly, specifically, and categorically stated as to the particular item and contained in the physical context of other language setting forth the required information as to a specific multiple." -/
def warrantyResult (c : Case) : WarrantyResult :=
  if !c.transactionCovered then .noWarranty
  else if c.omittedAsNotApplicable then .warrantyNotApplicable
  else if !c.informationFurnished then .noWarranty
  else if c.isArtistName && decide (c.productionYear ≤ 1949) then .noWarranty
  else if c.disclaimedKnowledge && c.disclaimerProperlyStated then .noWarranty
  else if reasonableBasisClass c then .expressWarrantyReasonableBasisSuffices
  else .expressWarranty

#guard warrantyResult { informationFurnished := true } == .expressWarranty
#guard warrantyResult { informationFurnished := true, transactionCovered := false } == .noWarranty
#guard warrantyResult { informationFurnished := false } == .noWarranty
#guard warrantyResult { omittedAsNotApplicable := true } == .warrantyNotApplicable
#guard warrantyResult { informationFurnished := true, isArtistName := true, productionYear := 1949 } == .noWarranty
#guard warrantyResult { informationFurnished := true, isArtistName := true, productionYear := 1950 } == .expressWarranty
#guard warrantyResult { informationFurnished := true, kind := .photograph, productionYear := 1949, paragraphIs3To6OfSubdivA := true } == .expressWarrantyReasonableBasisSuffices
#guard warrantyResult { informationFurnished := true, kind := .photograph, productionYear := 1950, paragraphIs3To6OfSubdivA := true } == .expressWarranty
#guard warrantyResult { informationFurnished := true, kind := .sculpture, productionYear := 1949, paragraphIs3To6OfSubdivA := true } == .expressWarrantyReasonableBasisSuffices
#guard warrantyResult { informationFurnished := true, kind := .photograph, productionYear := 1949, paragraphIs3To6OfSubdivA := false } == .expressWarranty
#guard warrantyResult { informationFurnished := true, kind := .otherMultiple, productionYear := 1899, paragraphIs3To6OfSubdivA := true } == .expressWarrantyReasonableBasisSuffices
#guard warrantyResult { informationFurnished := true, kind := .otherMultiple, productionYear := 1900, paragraphIs3To6OfSubdivA := true } == .expressWarranty
#guard warrantyResult { informationFurnished := true, kind := .other, productionYear := 1800, paragraphIs3To6OfSubdivA := true } == .expressWarranty
#guard warrantyResult { informationFurnished := true, disclaimedKnowledge := true, disclaimerProperlyStated := true } == .noWarranty
#guard warrantyResult { informationFurnished := true, disclaimedKnowledge := true, disclaimerProperlyStated := false } == .expressWarranty

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary information furnished (P01 P03): furnished information creates express warranty
#guard (warrantyResult {informationFurnished := true, kind := WorkKind.other, productionYear := 1980} == WarrantyResult.expressWarranty)

-- artist name 1950 (P01): period after 1949
#guard (warrantyResult {informationFurnished := true, isArtistName := true, productionYear := 1950} == WarrantyResult.expressWarranty)

-- artist name 1949 (P01): not after 1949
#guard (warrantyResult {informationFurnished := true, isArtistName := true, productionYear := 1949} == WarrantyResult.noWarranty)

-- photograph 1949, paragraph 3-6 (P04): photograph before 1950
#guard (warrantyResult {informationFurnished := true, kind := WorkKind.photograph, productionYear := 1949, paragraphIs3To6OfSubdivA := true} == WarrantyResult.expressWarrantyReasonableBasisSuffices)

-- photograph 1950, paragraph 3-6 (P04): not before 1950
#guard (warrantyResult {informationFurnished := true, kind := WorkKind.photograph, productionYear := 1950, paragraphIs3To6OfSubdivA := true} == WarrantyResult.expressWarranty)

-- sculpture 1949, paragraph 3-6 (P04): sculpture before 1950
#guard (warrantyResult {informationFurnished := true, kind := WorkKind.sculpture, productionYear := 1949, paragraphIs3To6OfSubdivA := true} == WarrantyResult.expressWarrantyReasonableBasisSuffices)

-- sculpture 1940, other paragraph (P01 P04): relief only for paragraphs 3-6
#guard (warrantyResult {informationFurnished := true, kind := WorkKind.sculpture, productionYear := 1940, paragraphIs3To6OfSubdivA := false} == WarrantyResult.expressWarranty)

-- other multiple 1899 (P04): other multiple before 1900
#guard (warrantyResult {informationFurnished := true, kind := WorkKind.otherMultiple, productionYear := 1899, paragraphIs3To6OfSubdivA := true} == WarrantyResult.expressWarrantyReasonableBasisSuffices)

-- other multiple 1900 (P04): not before 1900
#guard (warrantyResult {informationFurnished := true, kind := WorkKind.otherMultiple, productionYear := 1900, paragraphIs3To6OfSubdivA := true} == WarrantyResult.expressWarranty)

-- other multiple 1949 (P04): 1950 cutoff only for photos and sculptures
#guard (warrantyResult {informationFurnished := true, kind := WorkKind.otherMultiple, productionYear := 1949, paragraphIs3To6OfSubdivA := true} == WarrantyResult.expressWarranty)

-- omitted as not applicable (P05): omission warrants non-applicability
#guard (warrantyResult {omittedAsNotApplicable := true, kind := WorkKind.other, productionYear := 1980} == WarrantyResult.warrantyNotApplicable)

-- proper disclaimer (P06): effective disclaimer
#guard (warrantyResult {informationFurnished := false, disclaimedKnowledge := true, disclaimerProperlyStated := true, productionYear := 1980} == WarrantyResult.noWarranty)

-- improper disclaimer with information (P06): ineffective disclaimer ignored
#guard (warrantyResult {informationFurnished := true, disclaimedKnowledge := true, disclaimerProperlyStated := false, productionYear := 1980} == WarrantyResult.expressWarranty)

-- nothing furnished (P01): no information given
#guard (warrantyResult {informationFurnished := false, productionYear := 1980} == WarrantyResult.noWarranty)

end CaliforniaLaw.CIV.S1744_7
