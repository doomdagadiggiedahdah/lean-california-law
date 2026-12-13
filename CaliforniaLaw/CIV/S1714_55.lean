/-!
# Civil Code § 1714.55

Status: **passed**

## The law

Stats. 2011, Ch. 297, Sec. 1 (AB 1074, 2011-12 session). In force from 2011-09-21.

**P01** (a) A retail or wholesale service provider of telecommunications service, or other service, involved in providing 9-1-1 service in accordance with the Warren-911-Emergency Assistance Act (Article 6 (commencing with Section 53100) of Chapter 1 of Part 1 of Division 2 of Title 5 of the Government Code), shall not be liable for any civil claim, damage, or loss caused by an act or omission in the design, development, installation, maintenance, or provision of 9-1-1
service, unless the act or omission that proximately caused the claim, damage, or loss constituted gross negligence, wanton or willful misconduct, or intentional misconduct.

**P02** (b) For purposes of this section:

**P03** (1) “Public safety agency” means a public safety agency as defined in accordance with the Warren-911-Emergency Assistance Act (Article 6 (commencing with Section 53100) of Chapter 1 of Part 1 of Division 2 of Title 5 of the Government Code).

**P04** (2) “9-1-1 service” means a telecommunications service, or other wireline or wireless service, that provides to the user of the public telephone system the ability to reach a public safety agency by utilizing the digits 9-1-1 or otherwise facilitates the provision of emergency services pursuant to the Warren-911-Emergency Assistance Act (Article 6 (commencing with Section
53100) of Chapter 1 of Part 1 of Division 2 of Title 5 of the Government Code). “9-1-1 service” includes a 9-1-1 service that utilizes in whole or in part an Internet Protocol.

**P05** (c) This section shall not apply to services provided under tariff.

**P06** (d) This section shall not be construed to modify the liability of a manufacturer, distributor, or other person arising from a claim, damage, or loss, related to the operation or performance of an end-user device that is not related to the provision of 9-1-1 service.
-/

/-!
## Choices made where the text is open

- The header has three facts (is911Service, involvedIn911Service, causedBy911ServiceActOrOmission) that overlap. I required all three for the shield. Should fewer be enough?
- P05 says the section "shall not apply to services provided under tariff". I read that as removing the shield entirely for such a service.
- P06 gives a claim against a manufacturer, distributor or other person about an end-user device that is unrelated to 9-1-1. I treated that as no shield from this section. Strictly it says only that the section does not change their liability, so the result is the same: no shield.
- The header has no fact for whether the act or omission "proximately caused" the loss apart from the three culpability facts. A plain negligence claim is treated as shielded. That seems right but is worth a check.
- Whether a provider of an "other service" that is not a retail or wholesale provider of that service is covered ("retail or wholesale service provider of telecommunications service, or other service").
- Whether a misconduct that occurred but was not the proximate cause of the loss removes the shield (the flags fold proximate cause in).
- How P06 interacts with a defendant who is both a 9-1-1 provider and a device manufacturer where the device issue is partly related to 9-1-1 service.
-/

/-!
## Points a checker marked as unclear or missing

- P06 is a rule of construction, not a bar. The code treats endUserDeviceClaimUnrelated as removing the shield. A claim that has nothing to do with 9-1-1 service would already fail causedBy911ServiceActOrOmission, so the result does not change.
-/

namespace CaliforniaLaw.CIV.S1714_55

/-- Facts about one civil claim against a 9-1-1 service provider (CIV 1714.55). -/
structure Case where
  /-- Defendant is a retail or wholesale service provider of telecommunications or other service (P01). -/
  isRetailOrWholesaleProvider : Bool := false
  /-- The service is a 9-1-1 service: it lets a user reach a public safety agency by 9-1-1 or otherwise facilitates emergency services under the Warren-911-Emergency Assistance Act, including Internet Protocol based service (P01, P04). -/
  is911Service : Bool := false
  /-- The provider is involved in providing 9-1-1 service in accordance with that Act (P01). -/
  involvedIn911Service : Bool := false
  /-- The claim, damage or loss was caused by an act or omission in design, development, installation, maintenance or provision of 9-1-1 service (P01). -/
  causedBy911ServiceActOrOmission : Bool := false
  /-- The act or omission proximately caused the claim, damage or loss and was gross negligence (P01). -/
  grossNegligence : Bool := false
  /-- The act or omission proximately caused it and was wanton or willful misconduct (P01). -/
  wantonOrWillfulMisconduct : Bool := false
  /-- The act or omission proximately caused it and was intentional misconduct (P01). -/
  intentionalMisconduct : Bool := false
  /-- The service was provided under tariff (P05). -/
  providedUnderTariff : Bool := false
  /-- The claim is against a manufacturer, distributor or other person and relates to an end-user device's operation or performance, unrelated to 9-1-1 service (P06). -/
  endUserDeviceClaimUnrelated : Bool := false
  deriving DecidableEq, Repr

-- Helper: the carve-out in P01.
-- "unless the act or omission that proximately caused the claim, damage, or loss constituted gross
-- negligence, wanton or willful misconduct, or intentional misconduct."  Any one of the three removes the shield.
def culpableConduct (c : Case) : Bool :=
  c.grossNegligence || c.wantonOrWillfulMisconduct || c.intentionalMisconduct

/-- True if the defendant is shielded by this section from the civil claim (not liable). False means this section gives no shield; it does not say whether liability otherwise exists (P01, P05, P06). -/
-- P01: "A retail or wholesale service provider of telecommunications service, or other service,
-- involved in providing 9-1-1 service ... shall not be liable for any civil claim, damage, or loss
-- caused by an act or omission in the design, development, installation, maintenance, or provision
-- of 9-1-1 service, unless ... gross negligence, wanton or willful misconduct, or intentional misconduct."
-- P05: "This section shall not apply to services provided under tariff."
-- P06: "This section shall not be construed to modify the liability of a manufacturer, distributor,
-- or other person arising from a claim ... related to the operation or performance of an end-user
-- device that is not related to the provision of 9-1-1 service."
-- Reading: the provider must be a retail/wholesale provider AND involved in 9-1-1 service AND the
-- service is 9-1-1 service AND the act/omission is in that service.
def shieldedFromLiability (c : Case) : Bool :=
  c.isRetailOrWholesaleProvider
  && c.involvedIn911Service
  && c.is911Service
  && c.causedBy911ServiceActOrOmission
  && !culpableConduct c
  && !c.providedUnderTariff
  && !c.endUserDeviceClaimUnrelated

/-- Test base: a shielded case. -/
def shieldBase : Case :=
  { isRetailOrWholesaleProvider := true, is911Service := true,
    involvedIn911Service := true, causedBy911ServiceActOrOmission := true }

#guard shieldedFromLiability shieldBase == true
#guard shieldedFromLiability {} == false
#guard shieldedFromLiability { shieldBase with grossNegligence := true } == false
#guard shieldedFromLiability { shieldBase with wantonOrWillfulMisconduct := true } == false
#guard shieldedFromLiability { shieldBase with intentionalMisconduct := true } == false
#guard shieldedFromLiability { shieldBase with providedUnderTariff := true } == false
#guard shieldedFromLiability { shieldBase with endUserDeviceClaimUnrelated := true } == false
#guard shieldedFromLiability { shieldBase with isRetailOrWholesaleProvider := false } == false
#guard shieldedFromLiability { shieldBase with is911Service := false } == false
#guard shieldedFromLiability { shieldBase with involvedIn911Service := false } == false
#guard shieldedFromLiability { shieldBase with causedBy911ServiceActOrOmission := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary negligence by 9-1-1 provider (P01): not liable unless gross negligence or willful/intentional misconduct
#guard (shieldedFromLiability {isRetailOrWholesaleProvider := true, is911Service := true, involvedIn911Service := true, causedBy911ServiceActOrOmission := true} == true)

-- not a retail or wholesale provider (P01): shield only for retail or wholesale service providers
#guard (shieldedFromLiability {is911Service := true, involvedIn911Service := true, causedBy911ServiceActOrOmission := true} == false)

-- service is not 9-1-1 service (P01 P04): shield concerns provision of 9-1-1 service
#guard (shieldedFromLiability {isRetailOrWholesaleProvider := true, involvedIn911Service := true, causedBy911ServiceActOrOmission := true} == false)

-- provider not involved in 9-1-1 service (P01): must be involved in providing 9-1-1 service
#guard (shieldedFromLiability {isRetailOrWholesaleProvider := true, is911Service := true, causedBy911ServiceActOrOmission := true} == false)

-- loss not from 9-1-1 act or omission (P01): shield covers only acts or omissions in design, installation, etc. of 9-1-1 service
#guard (shieldedFromLiability {isRetailOrWholesaleProvider := true, is911Service := true, involvedIn911Service := true} == false)

-- gross negligence (P01): gross negligence exception
#guard (shieldedFromLiability {isRetailOrWholesaleProvider := true, is911Service := true, involvedIn911Service := true, causedBy911ServiceActOrOmission := true, grossNegligence := true} == false)

-- wanton or willful misconduct (P01): wanton or willful misconduct exception
#guard (shieldedFromLiability {isRetailOrWholesaleProvider := true, is911Service := true, involvedIn911Service := true, causedBy911ServiceActOrOmission := true, wantonOrWillfulMisconduct := true} == false)

-- intentional misconduct (P01): intentional misconduct exception
#guard (shieldedFromLiability {isRetailOrWholesaleProvider := true, is911Service := true, involvedIn911Service := true, causedBy911ServiceActOrOmission := true, intentionalMisconduct := true} == false)

-- service provided under tariff (P05): section does not apply to services under tariff
#guard (shieldedFromLiability {isRetailOrWholesaleProvider := true, is911Service := true, involvedIn911Service := true, causedBy911ServiceActOrOmission := true, providedUnderTariff := true} == false)

-- unrelated end-user device claim (P06): section does not modify that liability
#guard (shieldedFromLiability {isRetailOrWholesaleProvider := true, is911Service := true, involvedIn911Service := true, causedBy911ServiceActOrOmission := true, endUserDeviceClaimUnrelated := true} == false)

-- gross negligence and tariff (P01 P05): either alone removes the shield
#guard (shieldedFromLiability {isRetailOrWholesaleProvider := true, is911Service := true, involvedIn911Service := true, causedBy911ServiceActOrOmission := true, grossNegligence := true, providedUnderTariff := true} == false)

-- wanton and intentional together (P01): misconduct exception
#guard (shieldedFromLiability {isRetailOrWholesaleProvider := true, is911Service := true, involvedIn911Service := true, causedBy911ServiceActOrOmission := true, wantonOrWillfulMisconduct := true, intentionalMisconduct := true} == false)

-- nothing true (P01): no qualifying provider or 9-1-1 act
#guard (shieldedFromLiability {} == false)

end CaliforniaLaw.CIV.S1714_55
