/-!
# Code of Civil Procedure § 325

Status: **passed**

## The law

Stats. 2010, Ch. 55, Sec. 1 (AB 1684, 2009-10 session). In force from 2011-01-01.

**P01** (a) For the purpose of constituting an adverse possession by a person claiming title, not founded upon a written instrument, judgment, or decree, land is deemed to have been possessed and occupied in the following cases only:

**P02** (1) Where it has been protected by a substantial enclosure.

**P03** (2) Where it has been usually cultivated or improved.

**P04** (b) In no case shall adverse possession be considered established under the provision of any section of this code, unless it shall be shown that the land has been occupied and claimed for the period of five years continuously, and the party or persons, their predecessors and grantors, have timely paid all state, county, or municipal taxes that have been levied and assessed upon the land for the period of five years during which the land has been occupied and claimed.

**P05** Payment of those taxes by the party or persons, their predecessors and grantors shall be established by certified records of the county tax collector.
-/

/-!
## Choices made where the text is open

- Certified county tax records: "shall be established by" is read as the required proof, so uncertified payment fails. A court might accept other proof. Confirm.
- "Five years" is read as at least five years (five or more passes).
- The tax rule is read as covering the same five years as the occupation; the text does not say which five years if occupation is longer.
- The enclosure-or-cultivation test is skipped when the claim is founded on a written instrument, as the header says; the text lists the cases "only" for claims not founded on one.
-/

/-!
## Points a checker marked as unclear or missing

- yearsOccupiedAndClaimed is a whole-year Nat, so continuity and part-years (e.g. 4 years 11 months, or 6 years with a break) must be pre-reduced by the caller; the type cannot itself express a broken period.
-/

namespace CaliforniaLaw.CCP.S325

/-- Facts about an adverse possession claim (CCP 325). -/
structure Case where
  /-- The claim of title is founded on a written instrument, judgment, or decree (P01). If true, subdivision (a)'s enclosure/cultivation test does not apply, but (b) still does. -/
  foundedOnWrittenInstrument : Bool := false
  /-- The land has been protected by a substantial enclosure (P02). -/
  substantiallyEnclosed : Bool := false
  /-- The land has been usually cultivated or improved (P03). -/
  usuallyCultivatedOrImproved : Bool := false
  /-- Years the land was occupied and claimed continuously (P04). -/
  yearsOccupiedAndClaimed : Nat := 0
  /-- All state, county, and municipal taxes levied and assessed on the land for the five years of occupation were timely paid by the claimant, predecessors, or grantors (P04). -/
  allTaxesTimelyPaid : Bool := false
  /-- Tax payment is established by certified records of the county tax collector (P05). -/
  taxPaymentCertified : Bool := false
  deriving DecidableEq, Repr

/-- True when the requirements of this section for adverse possession are met: possession by enclosure or cultivation (unless founded on a written instrument), at least five continuous years claimed, and taxes timely paid and certified. It does NOT cover other elements of adverse possession in other sections. -/
/- (a) "For the purpose of constituting an adverse possession by a person claiming title, not founded
   upon a written instrument, judgment, or decree, land is deemed to have been possessed and occupied
   in the following cases only: (1) Where it has been protected by a substantial enclosure. (2) Where
   it has been usually cultivated or improved."
   (b) "In no case shall adverse possession be considered established ... unless it shall be shown that
   the land has been occupied and claimed for the period of five years continuously, and the party or
   persons, their predecessors and grantors, have timely paid all state, county, or municipal taxes ...
   Payment of those taxes ... shall be established by certified records of the county tax collector."
   Reading: the enclosure-or-cultivation test is the "or" of two items, skipped when the claim rests on
   a written instrument; five years AND taxes paid AND certified are all needed in every case. -/
def meetsSectionRequirements (c : Case) : Bool :=
  (c.foundedOnWrittenInstrument || c.substantiallyEnclosed || c.usuallyCultivatedOrImproved) &&
    decide (c.yearsOccupiedAndClaimed ≥ 5) && c.allTaxesTimelyPaid && c.taxPaymentCertified

#guard meetsSectionRequirements { substantiallyEnclosed := true, yearsOccupiedAndClaimed := 5, allTaxesTimelyPaid := true, taxPaymentCertified := true } = true
#guard meetsSectionRequirements { substantiallyEnclosed := true, yearsOccupiedAndClaimed := 4, allTaxesTimelyPaid := true, taxPaymentCertified := true } = false
#guard meetsSectionRequirements { substantiallyEnclosed := true, yearsOccupiedAndClaimed := 6, allTaxesTimelyPaid := true, taxPaymentCertified := true } = true
#guard meetsSectionRequirements { usuallyCultivatedOrImproved := true, yearsOccupiedAndClaimed := 5, allTaxesTimelyPaid := true, taxPaymentCertified := true } = true
#guard meetsSectionRequirements { yearsOccupiedAndClaimed := 5, allTaxesTimelyPaid := true, taxPaymentCertified := true } = false
#guard meetsSectionRequirements { foundedOnWrittenInstrument := true, yearsOccupiedAndClaimed := 5, allTaxesTimelyPaid := true, taxPaymentCertified := true } = true
#guard meetsSectionRequirements { foundedOnWrittenInstrument := true, yearsOccupiedAndClaimed := 4, allTaxesTimelyPaid := true, taxPaymentCertified := true } = false
#guard meetsSectionRequirements { substantiallyEnclosed := true, yearsOccupiedAndClaimed := 5, allTaxesTimelyPaid := false, taxPaymentCertified := true } = false
#guard meetsSectionRequirements { substantiallyEnclosed := true, yearsOccupiedAndClaimed := 5, allTaxesTimelyPaid := true, taxPaymentCertified := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- enclosed, exactly 5 years, taxes paid and certified (P01 P02 P04 P05): all requirements met at the five-year limit
#guard (meetsSectionRequirements {substantiallyEnclosed := true, yearsOccupiedAndClaimed := 5, allTaxesTimelyPaid := true, taxPaymentCertified := true} == true)

-- enclosed, 4 years (P04): less than five years continuously
#guard (meetsSectionRequirements {substantiallyEnclosed := true, yearsOccupiedAndClaimed := 4, allTaxesTimelyPaid := true, taxPaymentCertified := true} == false)

-- enclosed, 6 years (P04): more than five years includes the five-year period
#guard (meetsSectionRequirements {substantiallyEnclosed := true, yearsOccupiedAndClaimed := 6, allTaxesTimelyPaid := true, taxPaymentCertified := true} == true)

-- 0 years (P04): no period of occupation
#guard (meetsSectionRequirements {substantiallyEnclosed := true, yearsOccupiedAndClaimed := 0, allTaxesTimelyPaid := true, taxPaymentCertified := true} == false)

-- cultivated only, 5 years (P03 P04 P05): cultivation or improvement is the second case of possession
#guard (meetsSectionRequirements {usuallyCultivatedOrImproved := true, yearsOccupiedAndClaimed := 5, allTaxesTimelyPaid := true, taxPaymentCertified := true} == true)

-- enclosed and cultivated (P02 P03 P04): both cases present
#guard (meetsSectionRequirements {substantiallyEnclosed := true, usuallyCultivatedOrImproved := true, yearsOccupiedAndClaimed := 5, allTaxesTimelyPaid := true, taxPaymentCertified := true} == true)

-- neither enclosed nor cultivated, no written instrument (P01): land deemed possessed in the listed cases only
#guard (meetsSectionRequirements {yearsOccupiedAndClaimed := 10, allTaxesTimelyPaid := true, taxPaymentCertified := true} == false)

-- written instrument, no enclosure or cultivation (P01 P04 P05): subdivision (a) applies only to claims not founded on a written instrument; (b) is met
#guard (meetsSectionRequirements {foundedOnWrittenInstrument := true, yearsOccupiedAndClaimed := 5, allTaxesTimelyPaid := true, taxPaymentCertified := true} == true)

-- written instrument, 4 years (P04): (b) applies in every case
#guard (meetsSectionRequirements {foundedOnWrittenInstrument := true, yearsOccupiedAndClaimed := 4, allTaxesTimelyPaid := true, taxPaymentCertified := true} == false)

-- written instrument, taxes not paid (P04): taxes required in every case
#guard (meetsSectionRequirements {foundedOnWrittenInstrument := true, yearsOccupiedAndClaimed := 5, allTaxesTimelyPaid := false, taxPaymentCertified := true} == false)

-- written instrument, payment not certified (P05): payment shall be established by certified county records
#guard (meetsSectionRequirements {foundedOnWrittenInstrument := true, yearsOccupiedAndClaimed := 5, allTaxesTimelyPaid := true, taxPaymentCertified := false} == false)

-- taxes not timely paid (P04): taxes must be timely paid
#guard (meetsSectionRequirements {substantiallyEnclosed := true, yearsOccupiedAndClaimed := 5, allTaxesTimelyPaid := false, taxPaymentCertified := true} == false)

-- taxes paid but not certified (P05): payment must be established by certified records
#guard (meetsSectionRequirements {substantiallyEnclosed := true, yearsOccupiedAndClaimed := 5, allTaxesTimelyPaid := true, taxPaymentCertified := false} == false)

-- nothing (P01 P04): no element met
#guard (meetsSectionRequirements {} == false)

end CaliforniaLaw.CCP.S325
