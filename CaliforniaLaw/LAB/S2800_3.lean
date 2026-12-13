/-!
# Labor Code § 2800.3

Status: **passed with doubts**

## The law

Stats. 1981, Ch. 1096, Sec. 4. In force from 1983-01-01.

**P01** Any employer, other than a self-insurer, employee association or other entity otherwise providing hospital, surgical or major medical benefits to its employees or members shall also make available conversion coverage which complies with the provisions of Part 6.1 (commencing with Section 12670) of Division 2 of the Insurance Code and Section 1373.6 of the Health and Safety Code.
-/

/-!
## Doubts

- The duty is to 'also' make conversion coverage available, so it only applies to an entity that provides hospital, surgical or major medical benefits to its employees or members. Under either reading of the exception list, an entity with no such benefits has nothing to convert. No field records whether the employer provides these benefits at all. Under the doc comment, an ordinary employer that is none of the three excluded kinds is 'not excluded, whatever' providesBenefitsOtherwise says. So every ordinary employer comes out obligated. For example: A small business offers its employees no health benefits of any kind. Under the section it has no duty to offer conversion coverage. Under these facts it is not a self-insurer, an association or an 'other entity', so mustOfferConversionCoverage comes out true.
-/

/-!
## Choices made where the text is open

- In "other than a self-insurer, employee association or other entity otherwise providing hospital, surgical or major medical benefits", does "otherwise providing benefits" qualify all three (so a self-insurer or association that does not provide benefits is still covered) or only the last? I modelled three separate exclusions: any self-insurer, any employee association, or any entity otherwise providing benefits is excluded.
- The phrase "Any employer, other than a self-insurer, employee association or other entity otherwise providing ... benefits ... shall also make available" is read literally here as excluding self-insurers, employee associations and other such entities. Someone could read it as a list of the entities that must offer (employer, self-insurer, association, other entity), which would flip every answer. The words "other than" support the excluding reading, so the answers follow it.
-/

/-!
## Points a checker marked as unclear or missing

- The comma list could be read as having 'other than' cover only 'a self-insurer' (as I read it) or all three items (as the code reads it). The code's reading leaves the duty only on employers with no benefit plan, which contradicts 'also' and the conversion-coverage purpose. So I treat it as wrong, not as a fair choice.
- Whether a self-insured employee association is excluded. I read 'other than a self-insurer' as excluding any self-insurer.
- audit 1 case 0: Reading 1: 'other than' governs only 'a self-insurer', and employee associations and other benefit-providing entities are added as duty-holders, which fits 'members' and 'also'; on that reading this entity must offer coverage. Reading 2: 'other than' introduces a list of three exceptions (self-insurer, employee association, other entity otherwise providing benefits), which would exempt this entity. Both parses are grammatically fair.
- audit 1 case 1: If employee associations are duty-holders, with only self-insurers excepted, an association providing benefits must offer conversion coverage. If 'other than' governs the whole list, employee associations are exempt. The words support both readings.
- audit 1 case 2: On the exceptions-list reading, a plain employer that is none of the listed entities falls under 'Any employer' and must offer coverage, so the claim is false. On the duty-holder reading, the duty is tied to providing medical benefits ('otherwise providing', 'also'), and an employer not shown to provide them would have no duty, so the claim is true.
- Whether the coverage complies with Ins. Code Part 6.1 and H&S 1373.6 is not modeled.
-/

namespace CaliforniaLaw.LAB.S2800_3

/-- Facts about one employer (P01). -/
structure Case where
  /-- The employer is a self-insurer (P01). -/
  isSelfInsurer : Bool := false
  /-- The employer is an employee association (P01). -/
  isEmployeeAssociation : Bool := false
  /-- The employer is another entity otherwise providing hospital, surgical or major medical benefits to its employees or members (P01). -/
  otherwiseProvidesMedicalBenefits : Bool := false
  deriving DecidableEq, Repr

/-- Whether the employer must also make available conversion coverage complying with Insurance Code Part 6.1 and Health and Safety Code 1373.6 (P01). Does NOT cover whether the coverage itself so complies. -/
/- P01: "Any employer, other than a self-insurer, employee association or other entity otherwise
   providing hospital, surgical or major medical benefits to its employees or members shall also
   make available conversion coverage".
   Plainest reading: three separate exclusions (self-insurer; employee association; other entity
   otherwise providing benefits). Alternative: "otherwise providing" qualifies all three. In the open points above. -/
def mustOfferConversionCoverage (c : Case) : Bool :=
  !c.isSelfInsurer && !c.isEmployeeAssociation && !c.otherwiseProvidesMedicalBenefits

#guard mustOfferConversionCoverage {} = true
#guard mustOfferConversionCoverage { isSelfInsurer := true } = false
#guard mustOfferConversionCoverage { isEmployeeAssociation := true } = false
#guard mustOfferConversionCoverage { otherwiseProvidesMedicalBenefits := true } = false
#guard mustOfferConversionCoverage { isSelfInsurer := true, isEmployeeAssociation := true, otherwiseProvidesMedicalBenefits := true } = false
#guard mustOfferConversionCoverage { isSelfInsurer := false, isEmployeeAssociation := false, otherwiseProvidesMedicalBenefits := false } = true
#guard mustOfferConversionCoverage { isSelfInsurer := true, otherwiseProvidesMedicalBenefits := true } = false
#guard mustOfferConversionCoverage { isEmployeeAssociation := true, otherwiseProvidesMedicalBenefits := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain employer, none of the excluded kinds (P01): any employer other than the listed kinds must make conversion coverage available
#guard (mustOfferConversionCoverage {} == true)

-- plain employer, all flags explicit false (P01): not excluded, so must offer
#guard (mustOfferConversionCoverage {isSelfInsurer := false, isEmployeeAssociation := false, otherwiseProvidesMedicalBenefits := false} == true)

-- self-insurer (P01): other than a self-insurer
#guard (mustOfferConversionCoverage {isSelfInsurer := true} == false)

-- employee association (P01): other than an employee association
#guard (mustOfferConversionCoverage {isEmployeeAssociation := true} == false)

-- other entity otherwise providing benefits (P01): other than other entity otherwise providing hospital, surgical or major medical benefits
#guard (mustOfferConversionCoverage {otherwiseProvidesMedicalBenefits := true} == false)

-- self-insurer and association (P01): excluded on two grounds
#guard (mustOfferConversionCoverage {isSelfInsurer := true, isEmployeeAssociation := true} == false)

-- self-insurer and other entity (P01): excluded
#guard (mustOfferConversionCoverage {isSelfInsurer := true, otherwiseProvidesMedicalBenefits := true} == false)

-- association and other entity (P01): excluded
#guard (mustOfferConversionCoverage {isEmployeeAssociation := true, otherwiseProvidesMedicalBenefits := true} == false)

-- all three excluded kinds (P01): excluded
#guard (mustOfferConversionCoverage {isSelfInsurer := true, isEmployeeAssociation := true, otherwiseProvidesMedicalBenefits := true} == false)

-- self-insurer only, others explicit false (P01): one exclusion is enough
#guard (mustOfferConversionCoverage {isSelfInsurer := true, isEmployeeAssociation := false, otherwiseProvidesMedicalBenefits := false} == false)

-- association only, others explicit false (P01): one exclusion is enough
#guard (mustOfferConversionCoverage {isSelfInsurer := false, isEmployeeAssociation := true, otherwiseProvidesMedicalBenefits := false} == false)

-- other entity only, others explicit false (P01): one exclusion is enough
#guard (mustOfferConversionCoverage {isSelfInsurer := false, isEmployeeAssociation := false, otherwiseProvidesMedicalBenefits := true} == false)

end CaliforniaLaw.LAB.S2800_3
