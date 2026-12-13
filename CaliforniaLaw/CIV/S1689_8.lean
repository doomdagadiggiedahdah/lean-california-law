/-!
# Civil Code § 1689.8

Status: **passed**

## The law

Stats. 1979, Ch. 1012. In force from between 1979-01-01 and 1981-01-01 (exact day not in files).

**P01** (a) Every home solicitation contract or offer for home improvement goods or services which provides for a lien on real property is subject to the provisions of Chapter 1 (commencing with Section 1801) of Title 2 of Part 4 of Division 3.

**P02** (b) For purposes of this section, “home improvement goods or services” means goods and services, as defined in Section 1689.5, which are bought in connection with the improvement of real property.

**P03** Such home improvement goods and services include, but are not limited to, burglar alarms, carpeting, texture coating, fencing, air conditioning or heating
equipment, and termite extermination.

**P04** Home improvement goods include goods which, at the time of sale or subsequently, are to be so affixed to real property as to become a part of real property whether or not severable therefrom.
-/

/-!
## Choices made where the text is open

- The exact in-force date is not given (between 1979-01-01 and 1981-01-01), so no date check is made.
-/

/-!
## Points a checker marked as unclear or missing

- P03's illustrative list and P04's affixed goods are folded into the boughtForRealPropertyImprovement flag rather than modelled separately. This is consistent with P02–P04 because P03 and P04 only illustrate and extend P02.
-/

namespace CaliforniaLaw.CIV.S1689_8

/-- Facts about a contract or offer. -/
structure Case where
  /-- P01: it is a home solicitation contract or offer. -/
  isHomeSolicitationContractOrOffer : Bool := false
  /-- P01: it provides for a lien on real property. -/
  providesLienOnRealProperty : Bool := false
  /-- P02: the subject is goods or services as defined in Section 1689.5 (one yes/no, determined under that section). -/
  isGoodsOrServicesPer1689_5 : Bool := false
  /-- P02: the goods or services are bought in connection with improvement of real property (includes goods to be affixed so as to become part of real property, P04). -/
  boughtForRealPropertyImprovement : Bool := false
  deriving DecidableEq, Repr

/-- Whether the contract or offer is subject to Chapter 1 (commencing with Section 1801) of Title 2 of Part 4 of Division 3 under P01. Does NOT cover what that chapter requires. -/
-- (a) "Every home solicitation contract or offer for home improvement goods or services which provides for a lien on real property is subject to the provisions of Chapter 1 (commencing with Section 1801)..."
-- (b) "'home improvement goods or services' means goods and services, as defined in Section 1689.5, which are bought in connection with the improvement of real property."
def subjectToChapter1801 (c : Case) : Bool :=
  c.isHomeSolicitationContractOrOffer
    && c.providesLienOnRealProperty
    && c.isGoodsOrServicesPer1689_5
    && c.boughtForRealPropertyImprovement

#guard subjectToChapter1801 { isHomeSolicitationContractOrOffer := true, providesLienOnRealProperty := true, isGoodsOrServicesPer1689_5 := true, boughtForRealPropertyImprovement := true }
#guard !subjectToChapter1801 { isHomeSolicitationContractOrOffer := false, providesLienOnRealProperty := true, isGoodsOrServicesPer1689_5 := true, boughtForRealPropertyImprovement := true }
#guard !subjectToChapter1801 { isHomeSolicitationContractOrOffer := true, providesLienOnRealProperty := false, isGoodsOrServicesPer1689_5 := true, boughtForRealPropertyImprovement := true }
#guard !subjectToChapter1801 { isHomeSolicitationContractOrOffer := true, providesLienOnRealProperty := true, isGoodsOrServicesPer1689_5 := false, boughtForRealPropertyImprovement := true }
#guard !subjectToChapter1801 { isHomeSolicitationContractOrOffer := true, providesLienOnRealProperty := true, isGoodsOrServicesPer1689_5 := true, boughtForRealPropertyImprovement := false }
#guard !subjectToChapter1801 {}
#guard !subjectToChapter1801 { isGoodsOrServicesPer1689_5 := true, boughtForRealPropertyImprovement := true }
#guard !subjectToChapter1801 { isHomeSolicitationContractOrOffer := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements (P01 P02): home solicitation, home improvement, lien
#guard (subjectToChapter1801 {isHomeSolicitationContractOrOffer := true, providesLienOnRealProperty := true, isGoodsOrServicesPer1689_5 := true, boughtForRealPropertyImprovement := true} == true)

-- not home solicitation (P01): must be home solicitation contract or offer
#guard (subjectToChapter1801 {providesLienOnRealProperty := true, isGoodsOrServicesPer1689_5 := true, boughtForRealPropertyImprovement := true} == false)

-- no lien (P01): must provide for lien on real property
#guard (subjectToChapter1801 {isHomeSolicitationContractOrOffer := true, isGoodsOrServicesPer1689_5 := true, boughtForRealPropertyImprovement := true} == false)

-- not 1689.5 goods or services (P02): must be goods or services as defined in 1689.5
#guard (subjectToChapter1801 {isHomeSolicitationContractOrOffer := true, providesLienOnRealProperty := true, boughtForRealPropertyImprovement := true} == false)

-- not for improvement (P02): must be bought in connection with improvement of real property
#guard (subjectToChapter1801 {isHomeSolicitationContractOrOffer := true, providesLienOnRealProperty := true, isGoodsOrServicesPer1689_5 := true} == false)

-- nothing (P01): no element
#guard (subjectToChapter1801 {} == false)

-- only solicitation and lien (P01 P02): not home improvement goods or services
#guard (subjectToChapter1801 {isHomeSolicitationContractOrOffer := true, providesLienOnRealProperty := true} == false)

-- only home improvement goods (P01 P02): no solicitation, no lien
#guard (subjectToChapter1801 {isGoodsOrServicesPer1689_5 := true, boughtForRealPropertyImprovement := true} == false)

-- only solicitation (P01): missing other elements
#guard (subjectToChapter1801 {isHomeSolicitationContractOrOffer := true} == false)

-- only lien (P01): missing other elements
#guard (subjectToChapter1801 {providesLienOnRealProperty := true} == false)

-- solicitation, goods, improvement, no lien (P01): no lien and not 1689.5 goods
#guard (subjectToChapter1801 {isHomeSolicitationContractOrOffer := true, isGoodsOrServicesPer1689_5 := false, providesLienOnRealProperty := false, boughtForRealPropertyImprovement := true} == false)

-- lien and improvement only (P01 P02): not solicitation, not 1689.5 goods
#guard (subjectToChapter1801 {providesLienOnRealProperty := true, boughtForRealPropertyImprovement := true} == false)

end CaliforniaLaw.CIV.S1689_8
