/-!
# Business and Professions Code § 17577.1

Status: **passed**

## The law

Stats. 1989, Ch. 1360, Sec. 9 (AB 1910, 1989-90 session). In force from 1990-01-01.

**P01** For the purposes of this article, the following terms have the following meanings:

**P02** (a) “Contaminant” or “contamination” means any health-related physical, chemical, biological, or radiological substance or matter in water.

**P03** (b) “Water treatment device” means any product that (1) is designed to alter the chemical or physical properties or characteristics of water or plumbing or the seller, lessor, or renter claims can alter the chemical or physical properties or characteristics of water or plumbing and (2) is used or sold,
leased, or rented for use on residential real property primarily for personal, family, or household purposes. “Water treatment device” does not include any device that is regulated pursuant to Chapter 7.5 (commencing with Section 4040) of Part 1 of Division 5 of the Health and Safety Code.

**P04** (c) “Person” means any individual, partnership, firm, corporation, or association, or any employee or agent thereof.
-/

/-!
## Choices made where the text is open

- "health-related" is read as modifying all four kinds of substance (physical, chemical, biological, radiological), not only "physical". Please confirm.
- In (b)(1), "designed to alter ... water or plumbing or the seller ... claims can alter" is read as: either designed to alter, or claimed to alter, is enough. The "and (2)" then joins the whole of (1) to the residential-use requirement.
- The exclusion for devices regulated under Health and Safety Code Chapter 7.5 is read as applying to the whole definition, whichever route (design or claim) was used.
- Whether "primarily for personal, family, or household purposes" also qualifies "sold, leased, or rented for use", not only "used", is not clear; the header uses one flag for both.
- P04 ("Person") is not modelled because the header has no facts for it.
-/

/-!
## Points a checker marked as unclear or missing

- P04 - the definition of 'person' (individual, partnership, firm, corporation, association, or an employee or agent of one) is not modelled. This is harmless because no function here depends on it.
-/

namespace CaliforniaLaw.BPC.S17577_1

/-- A product and a substance, to be classified under the definitions. -/
structure Case where
  /-- The product is designed to alter chemical or physical properties or characteristics of water or plumbing (P03(b)(1)). -/
  designedToAlter : Bool := false
  /-- The seller, lessor or renter claims the product can so alter them (P03(b)(1)). -/
  sellerClaimsCanAlter : Bool := false
  /-- The product is used, or sold, leased or rented for use, on residential real property (P03(b)(2)). -/
  forResidentialRealProperty : Bool := false
  /-- That use is primarily for personal, family or household purposes (P03(b)(2)). -/
  primarilyPersonalFamilyHousehold : Bool := false
  /-- The device is regulated under Health and Safety Code Chapter 7.5 (Section 4040 ff.) (P03). -/
  regulatedUnderHSCChapter7_5 : Bool := false
  /-- The substance or matter is physical, chemical, biological or radiological (P02). -/
  substanceIsPhysChemBioRadio : Bool := false
  /-- The substance is health-related (P02). -/
  substanceIsHealthRelated : Bool := false
  /-- The substance is in water (P02). -/
  substanceIsInWater : Bool := false
  deriving DecidableEq, Repr

/- (b) "'Water treatment device' means any product that (1) is designed to alter the chemical or
   physical properties or characteristics of water or plumbing or the seller, lessor, or renter
   claims can alter the chemical or physical properties or characteristics of water or plumbing
   and (2) is used or sold, leased, or rented for use on residential real property primarily for
   personal, family, or household purposes. 'Water treatment device' does not include any device
   that is regulated pursuant to Chapter 7.5 (commencing with Section 4040) of Part 1 of
   Division 5 of the Health and Safety Code." -/
/-- Whether the product is a "water treatment device" (1 yes, 0 no) (P03). -/
def isWaterTreatmentDevice (c : Case) : Nat :=
  if (c.designedToAlter || c.sellerClaimsCanAlter) && c.forResidentialRealProperty
      && c.primarilyPersonalFamilyHousehold && !c.regulatedUnderHSCChapter7_5
  then 1 else 0

/- (a) "'Contaminant' or 'contamination' means any health-related physical, chemical, biological,
   or radiological substance or matter in water." -/
/-- Whether the substance is a "contaminant" (1 yes, 0 no) (P02). -/
def isContaminant (c : Case) : Nat :=
  if c.substanceIsPhysChemBioRadio && c.substanceIsHealthRelated && c.substanceIsInWater
  then 1 else 0

#guard isWaterTreatmentDevice {} == 0
#guard isWaterTreatmentDevice { designedToAlter := true, forResidentialRealProperty := true, primarilyPersonalFamilyHousehold := true } == 1
#guard isWaterTreatmentDevice { sellerClaimsCanAlter := true, forResidentialRealProperty := true, primarilyPersonalFamilyHousehold := true } == 1
#guard isWaterTreatmentDevice { forResidentialRealProperty := true, primarilyPersonalFamilyHousehold := true } == 0
#guard isWaterTreatmentDevice { designedToAlter := true, primarilyPersonalFamilyHousehold := true } == 0
#guard isWaterTreatmentDevice { designedToAlter := true, forResidentialRealProperty := true } == 0
#guard isWaterTreatmentDevice { designedToAlter := true, forResidentialRealProperty := true, primarilyPersonalFamilyHousehold := true, regulatedUnderHSCChapter7_5 := true } == 0
#guard isContaminant {} == 0
#guard isContaminant { substanceIsPhysChemBioRadio := true, substanceIsHealthRelated := true, substanceIsInWater := true } == 1
#guard isContaminant { substanceIsHealthRelated := true, substanceIsInWater := true } == 0
#guard isContaminant { substanceIsPhysChemBioRadio := true, substanceIsInWater := true } == 0
#guard isContaminant { substanceIsPhysChemBioRadio := true, substanceIsHealthRelated := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default product (P03): no element met
#guard (isWaterTreatmentDevice {} == 0)

-- designed, residential, household (P03): (1) and (2) met
#guard (isWaterTreatmentDevice {designedToAlter := true, forResidentialRealProperty := true, primarilyPersonalFamilyHousehold := true} == 1)

-- seller claims, residential, household (P03): claim alternative of (1)
#guard (isWaterTreatmentDevice {sellerClaimsCanAlter := true, forResidentialRealProperty := true, primarilyPersonalFamilyHousehold := true} == 1)

-- both designed and claimed (P03): (1) and (2) met
#guard (isWaterTreatmentDevice {designedToAlter := true, sellerClaimsCanAlter := true, forResidentialRealProperty := true, primarilyPersonalFamilyHousehold := true} == 1)

-- neither designed nor claimed (P03): (1) not met
#guard (isWaterTreatmentDevice {forResidentialRealProperty := true, primarilyPersonalFamilyHousehold := true} == 0)

-- not residential (P03): (2) not met
#guard (isWaterTreatmentDevice {designedToAlter := true, primarilyPersonalFamilyHousehold := true} == 0)

-- not primarily household (P03): (2) not met
#guard (isWaterTreatmentDevice {designedToAlter := true, forResidentialRealProperty := true} == 0)

-- regulated under HSC 7.5 (P03): excluded
#guard (isWaterTreatmentDevice {designedToAlter := true, forResidentialRealProperty := true, primarilyPersonalFamilyHousehold := true, regulatedUnderHSCChapter7_5 := true} == 0)

-- contaminant all elements (P02): all met
#guard (isContaminant {substanceIsPhysChemBioRadio := true, substanceIsHealthRelated := true, substanceIsInWater := true} == 1)

-- not health related (P02): must be health-related
#guard (isContaminant {substanceIsPhysChemBioRadio := true, substanceIsInWater := true} == 0)

-- not in water (P02): must be in water
#guard (isContaminant {substanceIsPhysChemBioRadio := true, substanceIsHealthRelated := true} == 0)

-- not phys/chem/bio/radio (P02): must be such substance
#guard (isContaminant {substanceIsHealthRelated := true, substanceIsInWater := true} == 0)

-- default substance (P02): nothing met
#guard (isContaminant {} == 0)

end CaliforniaLaw.BPC.S17577_1
