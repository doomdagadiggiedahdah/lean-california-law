/-!
# Business and Professions Code § 17530.5

Status: **passed**

## The law

Stats. 2000, Ch. 1084, Sec. 1 (SB 1724, 1999-00 session). In force from 2001-01-01.

**P01** (a) It is a misdemeanor for any person, including an individual, firm, corporation, association, partnership, or joint venture, or any employee or agent thereof, to disclose any information obtained in the business of preparing federal or state income tax returns or assisting taxpayers in preparing those returns, including any instance in which this information is obtained through an electronic medium, unless the disclosure is within any of the following:

**P02** (1) Consented to in
writing by the taxpayer in a separate document that states to whom the disclosure will be made and how the information will be used.

**P03** If the taxpayer agrees, this separate consent document may be in the form of an electronic record, executed by an electronic signature as provided by Title 2.5 (commencing with Section 1633.1) of Part 2 of Division 3 of the Civil Code.

**P04** (2) Expressly authorized by state or federal law.

**P05** (3) Necessary to the preparation of the return.

**P06** (4) Pursuant to court order.

**P07** (b) For the purposes of this section, a person is engaged in the business of preparing federal or state income tax returns or assisting taxpayers in preparing those returns if the person does any of the following:

**P08** (1) Advertises, or gives publicity to the effect that the person prepares or assists others in the preparation of state or federal income tax returns.

**P09** (2) Prepares or assists others in the preparation of state or federal income tax returns for compensation.

**P10** (3) Files a state or federal income tax return by electronic transmittal of return data directly to the Franchise Tax Board or to the Internal Revenue Service.

**P11** (c) A disclosure prohibited by this section includes a disclosure made internally within the entity preparing or assisting in preparing the return for any purpose other than tax preparation or made by that entity to any of its subsidiaries or affiliates.

**P12** (d) For purposes of this section, “affiliate” means any entity that, directly
or indirectly, through one or more intermediaries, controls, is controlled by, or is under common control with, another entity.

**P13** (e) Contacting a taxpayer to obtain his or her written consent to disclosure does not constitute a violation of this section.
-/

/-!
## Choices made where the text is open

- P11: I read "for any purpose other than tax preparation" as applying to both internal disclosures and disclosures to subsidiaries or affiliates, so a tax-preparation-purpose disclosure to either is not prohibited. It could also be read as applying only to internal disclosures, so that every disclosure to an affiliate is prohibited. Please confirm.
- P11: I treat an internal or affiliate disclosure for tax preparation as not prohibited at all. It could instead be an ordinary disclosure that is only caught by (a) unless an exception applies.
- P11: the exceptions in (a) (consent, law, necessary, court order) still apply to internal and affiliate disclosures. The text does not say whether (c) overrides them.
- P02/P03: I treat consent as valid only if all four facts hold (written, separate document, names recipient, states use).
- P13: contacting a taxpayer for consent is treated as no violation even if other facts are true. This is applied through the header fact onlyContactedForConsent.
- Internal disclosure (or to an affiliate) made for tax-preparation purposes with no (a) exception: P11 only says non-tax-purpose internal disclosures are included; whether a tax-purpose internal one is a "disclosure" at all is not stated.
- Disclosure to an affiliate for a non-tax purpose that also meets an (a) exception (e.g. full written consent): whether (c) overrides the (a) exceptions is not stated.
- `disclosed = true` together with `onlyContactedForConsent = true`: the facts conflict, so the result is not forced.
-/

/-!
## Points a checker marked as unclear or missing

- an internal disclosure for tax-preparation purposes. P11's 'other than tax preparation' wording may imply that such disclosures are outside the prohibition, so the code's 0 is a fair reading for the internal case. It is not a fair reading for the affiliate case.
- In P11, 'for any purpose other than tax preparation' is read as qualifying only internal disclosures, so a disclosure to a subsidiary or affiliate counts whatever its purpose. The grammar allows this reading. The (a) exceptions such as P05 still apply to it.
- `disclosed` and `internalDisclosure` overlap. When both are true and the internal disclosure is for tax preparation, the code treats the case as no disclosure. That only works if `disclosed` is understood to describe the same internal act.
- P01 makes 'any employee or agent' of a firm or corporation liable for disclosing information obtained in the business. `engaged` tests only whether the disclosing person themselves advertises, prepares for compensation, or e-files (P08-P10). There is no field saying that the person's employer or principal is the one engaged in the business. So an agent who does none of these acts personally, but discloses information their principal's tax business obtained, gets 0 when the words would make it a misdemeanor.
- P03's condition that the taxpayer must agree to the electronic form is folded into `writtenConsent` and is not a separate fact. An electronic consent the taxpayer never agreed to in that form cannot be represented apart from a valid one.
-/

namespace CaliforniaLaw.BPC.S17530_5

/-- Facts about a disclosure of tax-return information (BPC 17530.5). -/
structure Case where
  /-- P08: the person advertises or publicizes that they prepare or assist with income tax returns. -/
  advertises : Bool := false
  /-- P09: the person prepares or assists with returns for compensation. -/
  preparesForCompensation : Bool := false
  /-- P10: the person e-files returns directly to the FTB or IRS. -/
  efilesDirectly : Bool := false
  /-- P01: the information was obtained in that business (including electronically). -/
  infoObtainedInBusiness : Bool := false
  /-- P01: a disclosure of the information was made. -/
  disclosed : Bool := false
  /-- P11: the disclosure was internal within the entity. -/
  internalDisclosure : Bool := false
  /-- P11: the disclosure was by the entity to its subsidiary or affiliate (P12 meaning of affiliate). -/
  toSubsidiaryOrAffiliate : Bool := false
  /-- P11: the disclosure (internal or to affiliate) was for tax preparation purposes. -/
  forTaxPreparation : Bool := false
  /-- P02: the taxpayer consented in writing (electronic record/signature counts if taxpayer agreed, P03). -/
  writtenConsent : Bool := false
  /-- P02: that consent was in a separate document. -/
  consentSeparateDocument : Bool := false
  /-- P02: the consent document states to whom the disclosure will be made. -/
  consentStatesRecipient : Bool := false
  /-- P02: the consent document states how the information will be used. -/
  consentStatesUse : Bool := false
  /-- P04: disclosure expressly authorized by state or federal law. -/
  authorizedByLaw : Bool := false
  /-- P05: disclosure necessary to prepare the return. -/
  necessaryToPrepare : Bool := false
  /-- P06: disclosure made pursuant to court order. -/
  courtOrder : Bool := false
  /-- P13: the only act was contacting the taxpayer to obtain written consent. -/
  onlyContactedForConsent : Bool := false
  deriving DecidableEq, Repr

-- (b): "a person is engaged in the business of preparing federal or state income tax returns or
-- assisting taxpayers in preparing those returns if the person does any of the following:
-- (1) Advertises ... (2) Prepares or assists others ... for compensation. (3) Files a state or
-- federal income tax return by electronic transmittal of return data directly to the Franchise
-- Tax Board or to the Internal Revenue Service."  Any one suffices.
def engaged (c : Case) : Bool :=
  c.advertises || c.preparesForCompensation || c.efilesDirectly

-- (a)(1): "Consented to in writing by the taxpayer in a separate document that states to whom the
-- disclosure will be made and how the information will be used." All four elements are needed.
def consentValid (c : Case) : Bool :=
  c.writtenConsent && c.consentSeparateDocument && c.consentStatesRecipient && c.consentStatesUse

-- (a)(1)-(4): "unless the disclosure is within any of the following: ... (2) Expressly authorized
-- by state or federal law. (3) Necessary to the preparation of the return. (4) Pursuant to court
-- order."  Any one exception suffices.
def excepted (c : Case) : Bool :=
  consentValid c || c.authorizedByLaw || c.necessaryToPrepare || c.courtOrder

-- (c): "A disclosure prohibited by this section includes a disclosure made internally within the
-- entity preparing or assisting in preparing the return for any purpose other than tax
-- preparation or made by that entity to any of its subsidiaries or affiliates."
-- Reading chosen (unclear, see the open points above): "for any purpose other than tax preparation"
-- qualifies only the internal disclosure; a disclosure to a subsidiary or affiliate is always a
-- disclosure. An internal-only disclosure for tax preparation is not a disclosure.
def disclosureMade (c : Case) : Bool :=
  let internalOnlyForTaxPrep := c.internalDisclosure && c.forTaxPreparation && !c.toSubsidiaryOrAffiliate
  (c.disclosed || (c.internalDisclosure && !c.forTaxPreparation) || c.toSubsidiaryOrAffiliate)
    && !internalOnlyForTaxPrep

/-- Answer: 1 if the disclosure is a misdemeanor under this section, 0 otherwise. Does NOT cover penalties or other laws. -/
-- (a): "It is a misdemeanor for any person ... to disclose any information obtained in the
-- business of preparing federal or state income tax returns or assisting taxpayers in preparing
-- those returns ... unless the disclosure is within any of the following".
-- (e): "Contacting a taxpayer to obtain his or her written consent to disclosure does not
-- constitute a violation of this section."
def isMisdemeanor (c : Case) : Nat :=
  if engaged c && c.infoObtainedInBusiness && disclosureMade c && !excepted c
      && !c.onlyContactedForConsent then 1 else 0

#guard isMisdemeanor {} == 0
#guard isMisdemeanor { advertises := true, infoObtainedInBusiness := true, disclosed := true } == 1
#guard isMisdemeanor { preparesForCompensation := true, infoObtainedInBusiness := true, disclosed := true } == 1
#guard isMisdemeanor { efilesDirectly := true, infoObtainedInBusiness := true, disclosed := true } == 1
#guard isMisdemeanor { infoObtainedInBusiness := true, disclosed := true } == 0
#guard isMisdemeanor { advertises := true, infoObtainedInBusiness := true } == 0
-- consent missing one element is not an exception
#guard isMisdemeanor { advertises := true, infoObtainedInBusiness := true, disclosed := true, writtenConsent := true, consentSeparateDocument := true, consentStatesRecipient := true } == 1
#guard isMisdemeanor { advertises := true, infoObtainedInBusiness := true, disclosed := true, writtenConsent := true, consentSeparateDocument := true, consentStatesRecipient := true, consentStatesUse := true } == 0
#guard isMisdemeanor { advertises := true, infoObtainedInBusiness := true, disclosed := true, courtOrder := true } == 0
#guard isMisdemeanor { advertises := true, infoObtainedInBusiness := true, disclosed := true, authorizedByLaw := true } == 0
#guard isMisdemeanor { advertises := true, infoObtainedInBusiness := true, disclosed := true, necessaryToPrepare := true } == 0
-- internal disclosure
#guard isMisdemeanor { advertises := true, infoObtainedInBusiness := true, internalDisclosure := true } == 1
#guard isMisdemeanor { advertises := true, infoObtainedInBusiness := true, disclosed := true, internalDisclosure := true, forTaxPreparation := true } == 0
#guard isMisdemeanor { advertises := true, infoObtainedInBusiness := true, toSubsidiaryOrAffiliate := true, forTaxPreparation := true } == 1
#guard isMisdemeanor { advertises := true, infoObtainedInBusiness := true, disclosed := true, onlyContactedForConsent := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- advertiser discloses, no exception (P01 P08): in the business via advertising, disclosure without exception
#guard (isMisdemeanor {advertises := true, infoObtainedInBusiness := true, disclosed := true} == 1)

-- paid preparer discloses (P01 P09): in business via compensation
#guard (isMisdemeanor {preparesForCompensation := true, infoObtainedInBusiness := true, disclosed := true} == 1)

-- e-filer discloses (P01 P10): in business via direct e-filing
#guard (isMisdemeanor {efilesDirectly := true, infoObtainedInBusiness := true, disclosed := true} == 1)

-- not in the business (P01 P07): none of (b)(1)-(3)
#guard (isMisdemeanor {infoObtainedInBusiness := true, disclosed := true} == 0)

-- info not from the business (P01): only information obtained in the business
#guard (isMisdemeanor {advertises := true, infoObtainedInBusiness := false, disclosed := true} == 0)

-- no disclosure (P01): nothing disclosed
#guard (isMisdemeanor {advertises := true, infoObtainedInBusiness := true, disclosed := false} == 0)

-- full written consent (P01 P02): consent exception fully met
#guard (isMisdemeanor {advertises := true, infoObtainedInBusiness := true, disclosed := true, writtenConsent := true, consentSeparateDocument := true, consentStatesRecipient := true, consentStatesUse := true} == 0)

-- consent not separate document (P01 P02): must be a separate document
#guard (isMisdemeanor {advertises := true, infoObtainedInBusiness := true, disclosed := true, writtenConsent := true, consentSeparateDocument := false, consentStatesRecipient := true, consentStatesUse := true} == 1)

-- consent omits recipient (P01 P02): must state to whom
#guard (isMisdemeanor {advertises := true, infoObtainedInBusiness := true, disclosed := true, writtenConsent := true, consentSeparateDocument := true, consentStatesRecipient := false, consentStatesUse := true} == 1)

-- consent omits use (P01 P02): must state how used
#guard (isMisdemeanor {advertises := true, infoObtainedInBusiness := true, disclosed := true, writtenConsent := true, consentSeparateDocument := true, consentStatesRecipient := true, consentStatesUse := false} == 1)

-- consent not written (P01 P02): consent must be in writing
#guard (isMisdemeanor {advertises := true, infoObtainedInBusiness := true, disclosed := true, writtenConsent := false, consentSeparateDocument := true, consentStatesRecipient := true, consentStatesUse := true} == 1)

-- authorized by law (P01 P04): exception (a)(2)
#guard (isMisdemeanor {advertises := true, infoObtainedInBusiness := true, disclosed := true, authorizedByLaw := true} == 0)

-- necessary to prepare (P01 P05): exception (a)(3)
#guard (isMisdemeanor {advertises := true, infoObtainedInBusiness := true, disclosed := true, necessaryToPrepare := true} == 0)

-- court order (P01 P06): exception (a)(4)
#guard (isMisdemeanor {preparesForCompensation := true, infoObtainedInBusiness := true, disclosed := true, courtOrder := true} == 0)

-- internal, non-tax purpose (P01 P11): internal disclosure for other purposes is prohibited
#guard (isMisdemeanor {preparesForCompensation := true, infoObtainedInBusiness := true, disclosed := true, internalDisclosure := true, forTaxPreparation := false} == 1)

-- to affiliate, non-tax purpose (P01 P11 P12): disclosure to affiliate is prohibited
#guard (isMisdemeanor {preparesForCompensation := true, infoObtainedInBusiness := true, disclosed := true, toSubsidiaryOrAffiliate := true, forTaxPreparation := false} == 1)

-- only contacted for consent (P13): contacting to obtain consent is not a violation
#guard (isMisdemeanor {advertises := true, infoObtainedInBusiness := true, onlyContactedForConsent := true} == 0)

-- all business tests, no exception (P01 P08 P09 P10): in business, no exception
#guard (isMisdemeanor {advertises := true, preparesForCompensation := true, efilesDirectly := true, infoObtainedInBusiness := true, disclosed := true} == 1)

-- audit 1 case 0 (whole section): The tax-preparation limit sits in the internal-disclosure clause, so a disclosure to an affiliate is prohibited whatever its purpose. Even if that limit were read to cover affiliates too, the disclosure still falls under the general ban in (a), and none of the listed exceptions (consent, authorized by law, necessary to the preparation of the return, court order) is present. Either way it is a misdemeanor.
#guard (isMisdemeanor { preparesForCompensation := true, infoObtainedInBusiness := true, disclosed := true, toSubsidiaryOrAffiliate := true, forTaxPreparation := true } == 1)

end CaliforniaLaw.BPC.S17530_5
