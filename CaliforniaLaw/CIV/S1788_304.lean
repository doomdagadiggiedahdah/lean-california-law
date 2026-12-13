/-!
# Civil Code § 1788.304

Status: **passed**

## The law

Stats. 2021, Ch. 454, Sec. 1 (AB 1405, 2021-22 session). In force from 2022-01-01.

**P01** This title does not apply to any of the following:

**P02** (a) Any person, or the person’s authorized agent, doing business under license and authority of the Commissioner of Financial Protection and Innovation under Divisions 1.1 (commencing with Section 1000), 2 (commencing with Section 5000), and 5 (commencing with Section 14000) of the Financial Code or under any law of this state or of the United States relating to banks or credit unions.

**P03** (b) Any nonprofit business organization that is certified as tax-exempt by the Internal Revenue Service and that does not receive compensation from the consumer for providing debt settlement services.

**P04** (c) Attorneys and law firms that meet all of the following criteria:

**P05** (1) The attorney or law firm does not charge for services regulated by this title.

**P06** (2) The fees and disbursements are not charges or costs shared, directly or indirectly, with a debt settlement provider.

**P07** (3) Any of the following is true:

**P08** (A) The attorney or law firm is retained by a consumer for the purpose of legal representation in consumer debt litigation.

**P09** (B) The attorney or law firm provides debt settlement services pursuant to representation by retainer for a debt collection matter that does not involve consumer debt.

**P10** (C) The attorney or
law firm is retained by the consumer primarily for purposes other than the settlement of consumer debt.

**P11** (d) A merchant-owned credit or creditors association, or a member-owned, member-controlled, or member-directed association whose principal function is that of servicing the community as a reporting agency.
-/

/-!
## Choices made where the text is open

- P11 (d): does "whose principal function is that of servicing the community as a reporting agency" qualify only the member-owned association, or also the merchant-owned credit or creditors association? I read it as qualifying only the member-owned kind (the header's two flags).
- P03 (b): "does not receive compensation from the consumer" is read as attaching to the nonprofit exemption only.
- P07 (c)(3)(B): the text does not say whether the "retainer" matter must be non-consumer debt only; I used the header flag as given.
-/

/-!
## Points a checker marked as unclear or missing

- in P11 the code reads 'merchant-owned credit or creditors association' as exempt without the 'principal function ... reporting agency' qualifier, which it attaches only to member associations. That is a fair grammatical reading.
- P02 lists Divisions 1.1, 2, 'and' 5. The code treats a license under any one of them as enough, which is the natural reading.
-/

namespace CaliforniaLaw.CIV.S1788_304

/-- Why an attorney or law firm is retained (P07-P10). -/
structure AttorneyFacts where
  /-- The attorney or law firm charges for services regulated by this title (P05). -/
  chargesForRegulatedServices : Bool := false
  /-- Fees and disbursements are charges or costs shared, directly or indirectly, with a debt settlement provider (P06). -/
  sharesFeesWithProvider : Bool := false
  /-- Retained by a consumer for legal representation in consumer debt litigation (P08). -/
  retainedForConsumerDebtLitigation : Bool := false
  /-- Provides debt settlement services under a retainer for a debt collection matter that does not involve consumer debt (P09). -/
  retainerForNonConsumerDebtCollection : Bool := false
  /-- Retained by the consumer primarily for purposes other than settlement of consumer debt (P10). -/
  retainedPrimarilyForOtherPurposes : Bool := false
  deriving DecidableEq, Repr

/-- The facts about a person or entity offering debt settlement services. -/
structure Case where
  /-- Does business (directly or as authorized agent) under license and authority of the Commissioner of Financial Protection and Innovation under Financial Code Divisions 1.1, 2 or 5, or under a state or federal law relating to banks or credit unions (P02). -/
  licensedFinancialOrBank : Bool := false
  /-- Is a nonprofit business organization certified tax-exempt by the IRS (P03). -/
  nonprofitTaxExemptCertified : Bool := false
  /-- Receives compensation from the consumer for providing debt settlement services (P03). -/
  receivesCompensationFromConsumer : Bool := false
  /-- Is an attorney or law firm (P04). -/
  isAttorneyOrLawFirm : Bool := false
  /-- Attorney details; used only if isAttorneyOrLawFirm (P04-P10). -/
  attorney : AttorneyFacts := {}
  /-- Is a merchant-owned credit or creditors association (P11). -/
  merchantOwnedCreditAssociation : Bool := false
  /-- Is a member-owned, member-controlled, or member-directed association whose principal function is servicing the community as a reporting agency (P11). -/
  memberAssociationReportingAgency : Bool := false
  deriving DecidableEq, Repr

-- P04: "Attorneys and law firms that meet all of the following criteria:" (1) does not charge,
-- (2) fees not shared with a debt settlement provider, (3) any of (A), (B), (C) is true.
/-- Attorney criteria (c)(1), (2) and (3): all three must hold; (3) needs only one of A, B, C. -/
def attorneyMeetsCriteria (a : AttorneyFacts) : Bool :=
  !a.chargesForRegulatedServices && !a.sharesFeesWithProvider &&
    (a.retainedForConsumerDebtLitigation || a.retainerForNonConsumerDebtCollection ||
      a.retainedPrimarilyForOtherPurposes)

/-- Whether the exemption in this section applies, i.e. the title does NOT apply to this person: 1 if exempt, 0 if not exempt. Does NOT cover whether the title would otherwise cover the person. -/
-- P01: "This title does not apply to any of the following:" -- any one of (a)-(d) suffices.
-- P02 (a): licensed under the Financial Code divisions or a law relating to banks or credit unions.
-- P03 (b): nonprofit certified tax-exempt "and that does not receive compensation from the consumer".
-- P04-P10 (c): attorneys and law firms meeting all criteria.
-- P11 (d): merchant-owned credit or creditors association, or a member-owned, -controlled or -directed
--   association whose principal function is a reporting agency (read as two separate kinds, as the header does).
def isExempt (c : Case) : Nat :=
  if c.licensedFinancialOrBank
      || (c.nonprofitTaxExemptCertified && !c.receivesCompensationFromConsumer)
      || (c.isAttorneyOrLawFirm && attorneyMeetsCriteria c.attorney)
      || c.merchantOwnedCreditAssociation
      || c.memberAssociationReportingAgency then 1 else 0

#guard isExempt {} = 0
#guard isExempt { licensedFinancialOrBank := true } = 1
#guard isExempt { nonprofitTaxExemptCertified := true } = 1
#guard isExempt { nonprofitTaxExemptCertified := true, receivesCompensationFromConsumer := true } = 0
#guard isExempt { receivesCompensationFromConsumer := true } = 0
#guard isExempt { isAttorneyOrLawFirm := true, attorney := { retainedForConsumerDebtLitigation := true } } = 1
#guard isExempt { isAttorneyOrLawFirm := true, attorney := { retainerForNonConsumerDebtCollection := true } } = 1
#guard isExempt { isAttorneyOrLawFirm := true, attorney := { retainedPrimarilyForOtherPurposes := true } } = 1
#guard isExempt { isAttorneyOrLawFirm := true, attorney := { retainedForConsumerDebtLitigation := true, chargesForRegulatedServices := true } } = 0
#guard isExempt { isAttorneyOrLawFirm := true, attorney := { retainedForConsumerDebtLitigation := true, sharesFeesWithProvider := true } } = 0
#guard isExempt { isAttorneyOrLawFirm := true } = 0
#guard isExempt { attorney := { retainedForConsumerDebtLitigation := true } } = 0
#guard isExempt { merchantOwnedCreditAssociation := true } = 1
#guard isExempt { memberAssociationReportingAgency := true } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no exemption facts (P01): no exemption applies
#guard (isExempt {} == 0)

-- licensed financial or bank (P02): licensee exempt
#guard (isExempt {licensedFinancialOrBank := true} == 1)

-- licensee even if compensated (P02 P03): P02 has no compensation condition
#guard (isExempt {licensedFinancialOrBank := true, receivesCompensationFromConsumer := true} == 1)

-- nonprofit no compensation (P03): tax-exempt nonprofit not paid by consumer
#guard (isExempt {nonprofitTaxExemptCertified := true, receivesCompensationFromConsumer := false} == 1)

-- nonprofit with compensation (P03): receives compensation from consumer
#guard (isExempt {nonprofitTaxExemptCertified := true, receivesCompensationFromConsumer := true} == 0)

-- for-profit no compensation (P03): must be certified tax-exempt nonprofit
#guard (isExempt {nonprofitTaxExemptCertified := false, receivesCompensationFromConsumer := false} == 0)

-- attorney litigation (P04 P05 P06 P08): no charge, no sharing, consumer debt litigation
#guard (isExempt {isAttorneyOrLawFirm := true, attorney := {retainedForConsumerDebtLitigation := true}} == 1)

-- attorney non-consumer debt collection (P04 P09): P09 criterion
#guard (isExempt {isAttorneyOrLawFirm := true, attorney := {retainerForNonConsumerDebtCollection := true}} == 1)

-- attorney other purposes (P04 P10): P10 criterion
#guard (isExempt {isAttorneyOrLawFirm := true, attorney := {retainedPrimarilyForOtherPurposes := true}} == 1)

-- attorney charges (P05): charges for regulated services
#guard (isExempt {isAttorneyOrLawFirm := true, attorney := {chargesForRegulatedServices := true, retainedForConsumerDebtLitigation := true}} == 0)

-- attorney shares fees (P06): shares fees with provider
#guard (isExempt {isAttorneyOrLawFirm := true, attorney := {sharesFeesWithProvider := true, retainedPrimarilyForOtherPurposes := true}} == 0)

-- attorney none of P08-P10 (P07): one of P08-P10 required
#guard (isExempt {isAttorneyOrLawFirm := true, attorney := {}} == 0)

-- attorney all three purposes (P07): any of is satisfied
#guard (isExempt {isAttorneyOrLawFirm := true, attorney := {retainedForConsumerDebtLitigation := true, retainerForNonConsumerDebtCollection := true, retainedPrimarilyForOtherPurposes := true}} == 1)

-- attorney facts but not attorney (P04): must be an attorney or law firm
#guard (isExempt {isAttorneyOrLawFirm := false, attorney := {retainedForConsumerDebtLitigation := true}} == 0)

-- merchant credit association (P11): listed in (d)
#guard (isExempt {merchantOwnedCreditAssociation := true} == 1)

-- member reporting agency association (P11): listed in (d)
#guard (isExempt {memberAssociationReportingAgency := true} == 1)

-- paid nonprofit that is also licensee (P02 P03): P02 independently exempts
#guard (isExempt {licensedFinancialOrBank := true, nonprofitTaxExemptCertified := true, receivesCompensationFromConsumer := true} == 1)

-- charging attorney that is merchant association (P05 P11): P11 independently exempts
#guard (isExempt {isAttorneyOrLawFirm := true, attorney := {chargesForRegulatedServices := true}, merchantOwnedCreditAssociation := true} == 1)

end CaliforniaLaw.CIV.S1788_304
