/-!
# Business and Professions Code § 16721.5

Status: **passed**

## The law

Stats. 2008, Ch. 179, Sec. 22 (SB 1498, 2007-08 session). In force from 2009-01-01.

**P01** (a) It is an unlawful trust and an unlawful restraint of trade for a person to do the following:

**P02** (1) Grant or accept a letter of credit, or other document that evidences the transfer of funds or credit, or enter into a contract for the exchange of goods or services, if the letter of credit, contract, or other document contains a provision that requires a person to discriminate against, or to certify that he, she, or it has not dealt with, another person on the basis of any
characteristic listed or defined in subdivision (b) or (e) of Section 51 of the Civil Code, or on the basis of a person’s lawful business associations.

**P03** (2) To refuse to grant or accept a letter of credit, or other document that evidences the transfer of funds or credit, or to refuse to enter into a contract for the exchange of goods or services, on the ground that the letter, contract, or document does not contain a discriminatory provision or certification.

**P04** (b) This section shall not apply to a letter of credit, contract, or other document that contains a provision pertaining to a labor dispute or an unfair labor practice if the other provisions of that letter of credit, contract, or other document otherwise do not violate this section.

**P05** (c) For purposes of this section, the prohibition against discrimination on the
basis of a person’s business associations does not include the requiring of association with particular employment or a particular group as a prerequisite to obtaining group rates or discounts on insurance, recreational activities, or other similar benefits.

**P06** (d) For purposes of this section, “person” shall include, but not be limited to, individuals, firms, partnerships, associations, corporations, and governmental agencies.
-/

/-!
## Choices made where the text is open

- For the (a)(2) refusal offence, I required the discriminatory basis (Civil Code 51 characteristic or non-group-rate business association) to be present, reading "a discriminatory provision or certification" as the kind described in (a)(1). The text does not say this outright.
- (b) labor exception for an (a)(2) refusal: I followed the header and exempted every case where the document has a labor-dispute provision.
- (c) is worded as limiting only the "business associations" basis; I did not let it affect the Civil Code 51 basis.
- An (a)(2) refusal concerning a document that contains a labor-dispute provision: whether the (b) exception covers a refusal is not stated by the words (the header adopts one reading).
- A grant with a discriminatory requirement where no labor-dispute provision exists but requirementInProvisionOtherThanLaborProvision is false: the field's meaning when there is no labor provision is not settled.
-/

/-!
## Points a checker marked as unclear or missing

- for (a)(2), the code treats any labor-dispute provision as exempting the refusal. The refused document lacks a discriminatory provision by hypothesis, so its 'other provisions' do not violate, which supports the literal reading of (b).
- the group-rate clarification (c) is a single flag. A requirement that mixes a group-rate association with other business-association discrimination can only be shown by leaving groupRateAssociationOnly false.
-/

namespace CaliforniaLaw.BPC.S16721_5

/-- One letter of credit, document evidencing transfer of funds or credit, or contract for exchange of goods or services, and what the person did with it (P02, P03). -/
structure Case where
  /-- P06: the actor is a "person" (individual, firm, partnership, association, corporation, governmental agency, etc.). -/
  actorIsPerson : Bool := true
  /-- P02(a)(1): the person granted or accepted the document, or entered the contract. -/
  grantedOrAccepted : Bool := false
  /-- P02(a)(1): some provision of the document requires a person to discriminate against, or to certify not having dealt with, another person. -/
  requiresDiscriminationOrCertification : Bool := false
  /-- P02(a)(1): that requirement is in a provision other than the labor-dispute / unfair-labor-practice provision (if any). False if it appears only in the labor-dispute provision. -/
  requirementInProvisionOtherThanLaborProvision : Bool := false
  /-- P02: the discrimination or certification is on the basis of a characteristic listed or defined in Civil Code section 51(b) or (e). -/
  basisIsCivilCode51Characteristic : Bool := false
  /-- P02: the discrimination or certification is on the basis of a person's lawful business associations. -/
  basisIsLawfulBusinessAssociation : Bool := false
  /-- P05(c): the only "business association" requirement is association with particular employment or a particular group as a prerequisite to group rates or discounts on insurance, recreational activities, or similar benefits. -/
  groupRateAssociationOnly : Bool := false
  /-- P03(a)(2): the person refused to grant or accept such a document, or refused to contract. -/
  refusedToGrantOrContract : Bool := false
  /-- P03(a)(2): the refusal was on the ground that the document or contract does not contain a discriminatory provision or certification (of the kind in P02). -/
  refusalBecauseNoDiscriminatoryProvision : Bool := false
  /-- P04(b): the document or contract contains a provision pertaining to a labor dispute or an unfair labor practice. -/
  hasLaborDisputeProvision : Bool := false
  deriving DecidableEq, Repr

-- The discrimination/certification basis is covered if it is a Civil Code 51(b)/(e)
-- characteristic, or a lawful business association that is not merely the group-rate kind.
-- (c) "the prohibition against discrimination on the basis of a person's business associations
-- does not include the requiring of association with particular employment or a particular
-- group as a prerequisite to obtaining group rates or discounts on insurance, recreational
-- activities, or other similar benefits."
def basisCovered (c : Case) : Bool :=
  c.basisIsCivilCode51Characteristic
    || (c.basisIsLawfulBusinessAssociation && !c.groupRateAssociationOnly)

/-- True if the conduct is an unlawful trust and unlawful restraint of trade under (a)(1) or (a)(2), after the group-rate clarification (P05) and the labor-dispute exception (P04). The exception applies when hasLaborDisputeProvision is true and no discriminatory requirement lies in another provision; for an (a)(2) refusal, the exception is read to apply whenever hasLaborDisputeProvision is true, since the document then contains no other violating provision. Does NOT cover remedies or other law. -/
-- (a) "It is an unlawful trust and an unlawful restraint of trade for a person to do the following:
-- (1) Grant or accept a letter of credit ... or enter into a contract ..., if the letter of credit,
-- contract, or other document contains a provision that requires a person to discriminate against,
-- or to certify that he, she, or it has not dealt with, another person on the basis of any
-- characteristic listed or defined in subdivision (b) or (e) of Section 51 of the Civil Code, or
-- on the basis of a person's lawful business associations.
-- (2) To refuse to grant or accept a letter of credit ... or to refuse to enter into a contract ...,
-- on the ground that the letter, contract, or document does not contain a discriminatory provision
-- or certification."
-- (b) "This section shall not apply to a letter of credit, contract, or other document that
-- contains a provision pertaining to a labor dispute or an unfair labor practice if the other
-- provisions ... otherwise do not violate this section."
-- Reading: (a)(1) and (a)(2) are separate wrongs joined by "or". (a)(2) needs only a refusal on
-- the ground that the document lacks a discriminatory provision; the basis and group-rate flags
-- belong to (a)(1) and do not limit (a)(2). The labor exception removes (a)(2) when present.
def isUnlawful (c : Case) : Bool :=
  c.actorIsPerson &&
    ((c.grantedOrAccepted && c.requiresDiscriminationOrCertification && basisCovered c
        && (!c.hasLaborDisputeProvision || c.requirementInProvisionOtherThanLaborProvision))
     || (c.refusedToGrantOrContract && c.refusalBecauseNoDiscriminatoryProvision
        && !c.hasLaborDisputeProvision))

def baseA1 : Case :=
  { grantedOrAccepted := true, requiresDiscriminationOrCertification := true,
    basisIsCivilCode51Characteristic := true }

def baseA2 : Case :=
  { refusedToGrantOrContract := true, refusalBecauseNoDiscriminatoryProvision := true }

#guard isUnlawful { refusedToGrantOrContract := true, refusalBecauseNoDiscriminatoryProvision := true } == true
def bothCase : Case := { grantedOrAccepted := true, requiresDiscriminationOrCertification := true, requirementInProvisionOtherThanLaborProvision := true, basisIsLawfulBusinessAssociation := true, groupRateAssociationOnly := true, refusedToGrantOrContract := true, refusalBecauseNoDiscriminatoryProvision := true }
def groupOnlyCase : Case := { grantedOrAccepted := true, requiresDiscriminationOrCertification := true, basisIsLawfulBusinessAssociation := true, groupRateAssociationOnly := true }
#guard isUnlawful bothCase == true
#guard isUnlawful groupOnlyCase == false

#guard isUnlawful baseA1 == true
#guard isUnlawful {} == false
#guard isUnlawful { baseA1 with actorIsPerson := false } == false
#guard isUnlawful { baseA1 with grantedOrAccepted := false } == false
#guard isUnlawful { baseA1 with requiresDiscriminationOrCertification := false } == false
#guard isUnlawful { baseA1 with basisIsCivilCode51Characteristic := false } == false
#guard isUnlawful { baseA1 with basisIsCivilCode51Characteristic := false, basisIsLawfulBusinessAssociation := true } == true
#guard isUnlawful { baseA1 with basisIsCivilCode51Characteristic := false, basisIsLawfulBusinessAssociation := true, groupRateAssociationOnly := true } == false
#guard isUnlawful { baseA1 with basisIsLawfulBusinessAssociation := true, groupRateAssociationOnly := true } == true
#guard isUnlawful { baseA1 with hasLaborDisputeProvision := true } == false
#guard isUnlawful { baseA1 with hasLaborDisputeProvision := true, requirementInProvisionOtherThanLaborProvision := true } == true
#guard isUnlawful baseA2 == true
#guard isUnlawful { baseA2 with refusalBecauseNoDiscriminatoryProvision := false } == false
#guard isUnlawful { baseA2 with refusedToGrantOrContract := false } == false
#guard isUnlawful { baseA2 with hasLaborDisputeProvision := true } == false
#guard isUnlawful { baseA2 with hasLaborDisputeProvision := true, requirementInProvisionOtherThanLaborProvision := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- grant with Civil Code 51 discrimination (P01 P02): (a)(1)
#guard (isUnlawful {grantedOrAccepted := true, requiresDiscriminationOrCertification := true, requirementInProvisionOtherThanLaborProvision := true, basisIsCivilCode51Characteristic := true} == true)

-- business association basis (P02): lawful business associations
#guard (isUnlawful {grantedOrAccepted := true, requiresDiscriminationOrCertification := true, requirementInProvisionOtherThanLaborProvision := true, basisIsLawfulBusinessAssociation := true} == true)

-- group rate only (P02 P05): (c) excludes group-rate requirements
#guard (isUnlawful {grantedOrAccepted := true, requiresDiscriminationOrCertification := true, requirementInProvisionOtherThanLaborProvision := true, basisIsLawfulBusinessAssociation := true, groupRateAssociationOnly := true} == false)

-- group rate but Civil Code 51 too (P02 P05): (c) limits only business-association basis
#guard (isUnlawful {grantedOrAccepted := true, requiresDiscriminationOrCertification := true, requirementInProvisionOtherThanLaborProvision := true, basisIsCivilCode51Characteristic := true, basisIsLawfulBusinessAssociation := true, groupRateAssociationOnly := true} == true)

-- no listed basis (P02): basis not covered
#guard (isUnlawful {grantedOrAccepted := true, requiresDiscriminationOrCertification := true, requirementInProvisionOtherThanLaborProvision := true} == false)

-- not granted (P02): no grant, accept or contract
#guard (isUnlawful {grantedOrAccepted := false, requiresDiscriminationOrCertification := true, requirementInProvisionOtherThanLaborProvision := true, basisIsCivilCode51Characteristic := true} == false)

-- no discriminatory requirement (P02): no provision requiring discrimination
#guard (isUnlawful {grantedOrAccepted := true, requiresDiscriminationOrCertification := false, basisIsCivilCode51Characteristic := true} == false)

-- labor provision only (P04): (b) exception
#guard (isUnlawful {grantedOrAccepted := true, requiresDiscriminationOrCertification := true, requirementInProvisionOtherThanLaborProvision := false, basisIsCivilCode51Characteristic := true, hasLaborDisputeProvision := true} == false)

-- labor provision plus other violating provision (P02 P04): other provisions violate
#guard (isUnlawful {grantedOrAccepted := true, requiresDiscriminationOrCertification := true, requirementInProvisionOtherThanLaborProvision := true, basisIsCivilCode51Characteristic := true, hasLaborDisputeProvision := true} == true)

-- actor not person (P01 P06): applies to a person
#guard (isUnlawful {actorIsPerson := false, grantedOrAccepted := true, requiresDiscriminationOrCertification := true, requirementInProvisionOtherThanLaborProvision := true, basisIsCivilCode51Characteristic := true} == false)

-- refusal for lack of discriminatory provision (P03): A refusal made because the document lacks a discriminatory provision is unlawful under (a)(2). No labor-dispute provision is present, so the (b) exception does not apply.
#guard (isUnlawful {refusedToGrantOrContract := true, refusalBecauseNoDiscriminatoryProvision := true} == true)

-- refusal for other reason (P03): ground not discriminatory
#guard (isUnlawful {refusedToGrantOrContract := true, refusalBecauseNoDiscriminatoryProvision := false} == false)

-- refusal by non-person (P03 P06): not a person
#guard (isUnlawful {actorIsPerson := false, refusedToGrantOrContract := true, refusalBecauseNoDiscriminatoryProvision := true} == false)

-- nothing done (P01): no conduct
#guard (isUnlawful {} == false)

-- both grant and refusal (P02 P03): Subdivision (c) may save the grant under (a)(1), because the only business-association requirement is a group-rate one. But the separate refusal for lack of a discriminatory provision is unlawful on its own under (a)(2), and no labor provision is present.
#guard (isUnlawful {grantedOrAccepted := true, requiresDiscriminationOrCertification := true, requirementInProvisionOtherThanLaborProvision := true, basisIsLawfulBusinessAssociation := true, groupRateAssociationOnly := true, refusedToGrantOrContract := true, refusalBecauseNoDiscriminatoryProvision := true} == true)

end CaliforniaLaw.BPC.S16721_5
