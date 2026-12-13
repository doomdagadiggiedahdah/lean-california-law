/-!
# Civil Code § 1947.7

Status: **passed**

## The law

Stats. 1996, Ch. 566, Sec. 1 (SB 1632, 1995-96 session). In force from 1997-01-01.

**P01** (a) The Legislature finds and declares that the operation of local rent stabilization programs can be complex and that disputes often arise with regard to standards of compliance with the regulatory processes of those programs.

**P02** Therefore, it is the intent of the Legislature to limit the imposition of penalties and sanctions against an owner of residential rental units where that person has attempted in good faith to fully comply with the regulatory processes.

**P03** (b) An owner
of a residential rental unit who is in substantial compliance with an ordinance or charter that controls or establishes a system of controls on the price at which residential rental units may be offered for rent or lease and which requires the registration of rents, or any regulation adopted pursuant thereto, shall not be assessed a penalty or any other sanction for noncompliance with the ordinance, charter, or regulation.

**P04** Restitution to the tenant or recovery of the registration or filing fees due to the local agency shall be the exclusive remedies which may be imposed against an owner of a residential rental unit who is in substantial compliance with the ordinance, charter, or regulation.
“Substantial compliance,” as used in this subdivision, means that the owner of a residential rental unit has made a good faith attempt to comply with the ordinance, charter, or regulation sufficient to reasonably carry out the intent and
purpose of the ordinance, charter, or regulation, but is not in full compliance, and has, after receiving notice of a deficiency from the local agency, cured the defect in a timely manner, as reasonably determined by the local agency.
“Local agency,” as used in this subdivision, means the public entity responsible for the implementation of the ordinance, charter, or regulation.

**P05** (c) For any residential unit which has been registered and for which a base rent has been listed or for any residential unit which an owner can show, by a preponderance of the evidence, a good faith attempt to comply with the registration requirements or who was exempt from registration requirements in a previous version of the ordinance or charter and for which the owner of that residential unit has subsequently found not to have been in compliance with the ordinance, charter, or regulation, all annual rent adjustments which
may have been denied during the period of the owner’s noncompliance shall be restored prospectively once the owner is in compliance with the ordinance, charter, or regulation.

**P06** (d) In those jurisdictions where, prior to January 1, 1990, the local ordinance did not allow the restoration of annual rent adjustment, once the owner is in compliance with this section the local agency may phase in any increase in rent caused by the restoration of the annual rent adjustments that is in excess of 20 percent over the rent previously paid by the tenant, in equal installments over three years, if the tenant demonstrates undue financial hardship due to the restoration of the full annual rent adjustments.

**P07** This subdivision shall remain operative only until January 1, 1993, unless a later enacted statute which is chaptered by January 1, 1993, deletes or extends that date.

**P08** (e) For purposes of this
subdivision, an owner shall be deemed in compliance with the ordinance, charter, or regulation if he or she is in substantial compliance with the applicable local rental registration requirements and applicable local and state housing code provisions, has paid all fees and penalties owed to the local agency which have not otherwise been barred by the applicable statute of limitations, and has satisfied all claims for refunds of rental overcharges brought by tenants or by the local rent control board on behalf of tenants of the affected unit.

**P09** (f) Nothing in this section shall be construed to grant to any public entity any power which it does not possess independent of this section to control or establish a system of control on the price at which accommodations may be offered for rent or lease, or to diminish any power to do so which that public entity may possess, except as specifically provided in this section.

**P10** (g) In those jurisdictions where an ordinance or charter controls, or establishes a system of controls on, the price at which residential rental units may be offered for rent or lease and requires the periodic registration of rents, and where, for purposes of compliance with subdivision (e) of Section 1954.53, the local agency requires an owner to provide the name of a present or former tenant, the tenant’s name and any additional information provided concerning the tenant, is confidential and shall be treated as confidential information within the meaning of the Information Practices Act of 1977 (Chapter 1 (commencing with Section 1798) of Title 1.8 of this part).

**P11** A local agency shall, to the extent required by this subdivision, be considered an “agency” as defined in subdivision (b) of Section 1798.3.

**P12** For purposes of compliance with subdivision (e) of Section 1954.53, a local agency subject to this subdivision may request, but shall not compel,
an owner to provide any information regarding a tenant other than the tenant’s name.
-/

/-!
## Choices made where the text is open

- P04 defines "substantial compliance" as having made a good faith attempt "but is not in full compliance" and having cured after notice. Read literally, a fully compliant owner is not "in substantial compliance" and the penalty bar does not apply (there is nothing to penalise anyway). I followed the literal reading.
- P04: "as reasonably determined by the local agency" - whether a cure was timely is the agency's call; the header supplies it as a fact.
- P05 is ambiguous about what the final "and for which the owner ... has subsequently found not to have been in compliance" attaches to. I read it as applying to all three alternatives (registered with base rent; shows good faith attempt; exempt under prior version).
- P05: "who was exempt" follows "any residential unit which an owner can show"; I treated exemption as its own alternative that needs no showing.
- P08 says "For purposes of this subdivision", but it is a separate subdivision (e) that follows (d). It is unclear whether "compliance" applies to P05 (c) as well as (d). I applied it to P05 as the header directs.
- P08: "substantial compliance with the applicable local rental registration requirements" might use the P04 definition or a plain meaning; the header gives separate flags and I use them.
- P05: the restoration is "prospective"; the rule does not model the amount or date.
- P10: the header has no separate fact that the ordinance "controls the price"; ordinanceRequiresRegistration is used for it.
- P11: whether the local agency counts as an "agency" under the Information Practices Act is not modelled.
- P03 sanctions: restitution and fees remain as remedies; not modelled.
- Owner in full compliance: "substantial compliance" is defined as "not in full compliance", but a fully compliant owner would not be penalized for noncompliance anyway; whether penaltyBarred is true is unclear.
- Rent adjustment restoration where the owner was never found noncompliant: no denied adjustments exist; the expected value is not fixed by the words.
-/

/-!
## Points a checker marked as unclear or missing

- P03/P04: an owner in full compliance gets penaltyBarred = false. This follows the definition of 'substantial compliance' ('but is not in full compliance'). Such an owner has no noncompliance to be penalized for anyway.
- P04: notice of a deficiency followed by a timely cure is required. An owner who made a good-faith attempt but never received notice is not covered by the bar. This follows the conjunctive definition.
- P05/P08: (e) says 'for purposes of this subdivision', yet the code uses (e)'s definition of 'in compliance' for the restoration in (c). This is a reasonable reading of the cross-reference.
-/

namespace CaliforniaLaw.CIV.S1947_7

/-- Facts about an owner of a rent-controlled residential unit (CIV 1947.7). The phase-in provision of subdivision (d) expired January 1, 1993 and is not modeled. -/
structure Case where
  /-- An ordinance or charter controls rental prices and requires registration of rents. P03 -/
  ordinanceRequiresRegistration : Bool := false
  /-- The owner made a good faith attempt to comply sufficient to reasonably carry out the ordinance's intent. P04 -/
  goodFaithAttempt : Bool := false
  /-- The owner is in full compliance. P04 -/
  fullCompliance : Bool := false
  /-- The owner received notice of a deficiency from the local agency. P04 -/
  receivedDeficiencyNotice : Bool := false
  /-- After notice, the owner cured the defect in a timely manner, as reasonably determined by the local agency. P04 -/
  curedTimelyAsDeterminedByAgency : Bool := false
  /-- The unit has been registered and a base rent listed. P05 -/
  registeredWithBaseRent : Bool := false
  /-- The owner shows, by a preponderance of the evidence, a good faith attempt to comply with registration requirements. P05 -/
  showsGoodFaithRegistrationAttempt : Bool := false
  /-- The owner was exempt from registration under a previous version of the ordinance. P05 -/
  exemptUnderPriorVersion : Bool := false
  /-- The owner has been found not to have been in compliance. P05 -/
  foundNoncompliant : Bool := false
  /-- The owner is in substantial compliance with local rental registration requirements. P08 -/
  substantialComplianceRegistration : Bool := false
  /-- The owner is in substantial compliance with applicable local and state housing code provisions. P08 -/
  complianceHousingCode : Bool := false
  /-- The owner has paid all fees and penalties owed to the local agency not barred by the statute of limitations. P08 -/
  paidAllFeesAndPenalties : Bool := false
  /-- The owner has satisfied all claims for refunds of rental overcharges by tenants or the rent board. P08 -/
  satisfiedOvercharges : Bool := false
  /-- The local agency requires an owner to provide the name of a present or former tenant for compliance with Section 1954.53(e). P10 -/
  agencyRequiresTenantName : Bool := false
  /-- The ordinance requires periodic registration of rents. P10 -/
  requiresPeriodicRegistration : Bool := false
  deriving DecidableEq, Repr

/-- Is the owner barred from being assessed any penalty or sanction for noncompliance (substantial compliance per P04, leaving only restitution and recovery of fees as remedies)? true = penalty barred. -/
-- P03: "An owner ... who is in substantial compliance with an ordinance or charter that
-- controls or establishes a system of controls on the price ... and which requires the
-- registration of rents ... shall not be assessed a penalty or any other sanction"
-- P04: "'Substantial compliance' ... means that the owner ... has made a good faith attempt to
-- comply ... sufficient to reasonably carry out the intent and purpose ..., but is not in full
-- compliance, and has, after receiving notice of a deficiency from the local agency, cured the
-- defect in a timely manner, as reasonably determined by the local agency."
-- All of: good faith attempt, NOT full compliance, notice received, cured timely.
def penaltyBarred (c : Case) : Bool :=
  c.ordinanceRequiresRegistration && c.goodFaithAttempt && !c.fullCompliance
    && c.receivedDeficiencyNotice && c.curedTimelyAsDeterminedByAgency

/-- Helper: the owner is "in compliance" as defined in (e). -/
-- P08: "an owner shall be deemed in compliance ... if he or she is in substantial compliance
-- with the applicable local rental registration requirements and applicable local and state
-- housing code provisions, has paid all fees and penalties owed ..., and has satisfied all
-- claims for refunds of rental overcharges" -- all four are required.
def inCompliance (c : Case) : Bool :=
  c.substantialComplianceRegistration && c.complianceHousingCode
    && c.paidAllFeesAndPenalties && c.satisfiedOvercharges

/-- Must annual rent adjustments denied during the period of noncompliance be restored prospectively (P05), where the owner is in compliance as defined in P08? true = restored. -/
-- P05: "For any residential unit which has been registered and for which a base rent has been
-- listed or for any residential unit which an owner can show, by a preponderance of the
-- evidence, a good faith attempt to comply with the registration requirements or who was
-- exempt from registration requirements in a previous version of the ordinance ... and for
-- which the owner ... has subsequently found not to have been in compliance ..., all annual
-- rent adjustments which may have been denied during the period of the owner's noncompliance
-- shall be restored prospectively once the owner is in compliance"
-- Read as: (registered with base rent OR shows good faith attempt OR exempt earlier) AND
-- found noncompliant, restored once in compliance per P08.
def adjustmentsRestored (c : Case) : Bool :=
  (c.registeredWithBaseRent || c.showsGoodFaithRegistrationAttempt || c.exemptUnderPriorVersion)
    && c.foundNoncompliant && inCompliance c

/-- Is the tenant's name and any additional tenant information provided confidential under the Information Practices Act (P10)? true = confidential. Does not cover whether the agency may compel other information (it may not, P12). -/
-- P10: "In those jurisdictions where an ordinance or charter controls ... the price ... and
-- requires the periodic registration of rents, and where, for purposes of compliance with
-- subdivision (e) of Section 1954.53, the local agency requires an owner to provide the name
-- of a present or former tenant, the tenant's name and any additional information ... is
-- confidential" -- all three conditions are needed.
def tenantInfoConfidential (c : Case) : Bool :=
  c.ordinanceRequiresRegistration && c.requiresPeriodicRegistration && c.agencyRequiresTenantName

#guard penaltyBarred { ordinanceRequiresRegistration := true, goodFaithAttempt := true, receivedDeficiencyNotice := true, curedTimelyAsDeterminedByAgency := true } == true
#guard penaltyBarred { ordinanceRequiresRegistration := true, goodFaithAttempt := true, receivedDeficiencyNotice := true, curedTimelyAsDeterminedByAgency := false } == false
#guard penaltyBarred { ordinanceRequiresRegistration := true, goodFaithAttempt := true, receivedDeficiencyNotice := false, curedTimelyAsDeterminedByAgency := true } == false
#guard penaltyBarred { ordinanceRequiresRegistration := true, goodFaithAttempt := false, receivedDeficiencyNotice := true, curedTimelyAsDeterminedByAgency := true } == false
#guard penaltyBarred { ordinanceRequiresRegistration := true, goodFaithAttempt := true, fullCompliance := true, receivedDeficiencyNotice := true, curedTimelyAsDeterminedByAgency := true } == false
#guard penaltyBarred { goodFaithAttempt := true, receivedDeficiencyNotice := true, curedTimelyAsDeterminedByAgency := true } == false
#guard adjustmentsRestored { registeredWithBaseRent := true, foundNoncompliant := true, substantialComplianceRegistration := true, complianceHousingCode := true, paidAllFeesAndPenalties := true, satisfiedOvercharges := true } == true
#guard adjustmentsRestored { exemptUnderPriorVersion := true, foundNoncompliant := true, substantialComplianceRegistration := true, complianceHousingCode := true, paidAllFeesAndPenalties := true, satisfiedOvercharges := true } == true
#guard adjustmentsRestored { showsGoodFaithRegistrationAttempt := true, foundNoncompliant := true, substantialComplianceRegistration := true, complianceHousingCode := true, paidAllFeesAndPenalties := true, satisfiedOvercharges := true } == true
#guard adjustmentsRestored { registeredWithBaseRent := true, foundNoncompliant := true, substantialComplianceRegistration := true, complianceHousingCode := true, paidAllFeesAndPenalties := true, satisfiedOvercharges := false } == false
#guard adjustmentsRestored { registeredWithBaseRent := true, foundNoncompliant := true, substantialComplianceRegistration := true, complianceHousingCode := false, paidAllFeesAndPenalties := true, satisfiedOvercharges := true } == false
#guard adjustmentsRestored { foundNoncompliant := true, substantialComplianceRegistration := true, complianceHousingCode := true, paidAllFeesAndPenalties := true, satisfiedOvercharges := true } == false
#guard adjustmentsRestored { registeredWithBaseRent := true, substantialComplianceRegistration := true, complianceHousingCode := true, paidAllFeesAndPenalties := true, satisfiedOvercharges := true } == false
#guard tenantInfoConfidential { ordinanceRequiresRegistration := true, requiresPeriodicRegistration := true, agencyRequiresTenantName := true } == true
#guard tenantInfoConfidential { ordinanceRequiresRegistration := true, requiresPeriodicRegistration := false, agencyRequiresTenantName := true } == false
#guard tenantInfoConfidential { ordinanceRequiresRegistration := true, requiresPeriodicRegistration := true, agencyRequiresTenantName := false } == false
#guard tenantInfoConfidential { ordinanceRequiresRegistration := false, requiresPeriodicRegistration := true, agencyRequiresTenantName := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- substantial compliance: penalty barred (P03 P04): good faith, not full, cured timely after notice
#guard (penaltyBarred {ordinanceRequiresRegistration := true, goodFaithAttempt := true, fullCompliance := false, receivedDeficiencyNotice := true, curedTimelyAsDeterminedByAgency := true} == true)

-- no good faith (P04): substantial compliance requires a good faith attempt
#guard (penaltyBarred {ordinanceRequiresRegistration := true, goodFaithAttempt := false, receivedDeficiencyNotice := true, curedTimelyAsDeterminedByAgency := true} == false)

-- not cured timely (P04): must cure in a timely manner after notice
#guard (penaltyBarred {ordinanceRequiresRegistration := true, goodFaithAttempt := true, receivedDeficiencyNotice := true, curedTimelyAsDeterminedByAgency := false} == false)

-- no registration ordinance (P03): (b) covers only rent control ordinances requiring registration
#guard (penaltyBarred {ordinanceRequiresRegistration := false, goodFaithAttempt := true, receivedDeficiencyNotice := true, curedTimelyAsDeterminedByAgency := true} == false)

-- no deficiency notice (P04): definition requires curing after receiving notice
#guard (penaltyBarred {ordinanceRequiresRegistration := true, goodFaithAttempt := true, receivedDeficiencyNotice := false, curedTimelyAsDeterminedByAgency := false} == false)

-- registered unit, owner in compliance: restored (P05 P08): all P08 conditions met
#guard (adjustmentsRestored {ordinanceRequiresRegistration := true, registeredWithBaseRent := true, foundNoncompliant := true, substantialComplianceRegistration := true, complianceHousingCode := true, paidAllFeesAndPenalties := true, satisfiedOvercharges := true} == true)

-- good faith registration attempt: restored (P05 P08): alternative gateway in (c)
#guard (adjustmentsRestored {ordinanceRequiresRegistration := true, showsGoodFaithRegistrationAttempt := true, foundNoncompliant := true, substantialComplianceRegistration := true, complianceHousingCode := true, paidAllFeesAndPenalties := true, satisfiedOvercharges := true} == true)

-- exempt under prior version: restored (P05 P08): alternative gateway in (c)
#guard (adjustmentsRestored {ordinanceRequiresRegistration := true, exemptUnderPriorVersion := true, foundNoncompliant := true, substantialComplianceRegistration := true, complianceHousingCode := true, paidAllFeesAndPenalties := true, satisfiedOvercharges := true} == true)

-- no gateway (P05): unit not registered, no good faith shown, not exempt
#guard (adjustmentsRestored {ordinanceRequiresRegistration := true, foundNoncompliant := true, substantialComplianceRegistration := true, complianceHousingCode := true, paidAllFeesAndPenalties := true, satisfiedOvercharges := true} == false)

-- fees unpaid (P08): must have paid all fees and penalties
#guard (adjustmentsRestored {ordinanceRequiresRegistration := true, registeredWithBaseRent := true, foundNoncompliant := true, substantialComplianceRegistration := true, complianceHousingCode := true, paidAllFeesAndPenalties := false, satisfiedOvercharges := true} == false)

-- overcharges unsatisfied (P08): must have satisfied refund claims
#guard (adjustmentsRestored {ordinanceRequiresRegistration := true, registeredWithBaseRent := true, foundNoncompliant := true, substantialComplianceRegistration := true, complianceHousingCode := true, paidAllFeesAndPenalties := true, satisfiedOvercharges := false} == false)

-- housing code not complied (P08): must comply with housing code provisions
#guard (adjustmentsRestored {ordinanceRequiresRegistration := true, registeredWithBaseRent := true, foundNoncompliant := true, substantialComplianceRegistration := true, complianceHousingCode := false, paidAllFeesAndPenalties := true, satisfiedOvercharges := true} == false)

-- registration requirements not substantially complied (P08): must be in substantial compliance with registration requirements
#guard (adjustmentsRestored {ordinanceRequiresRegistration := true, registeredWithBaseRent := true, foundNoncompliant := true, substantialComplianceRegistration := false, complianceHousingCode := true, paidAllFeesAndPenalties := true, satisfiedOvercharges := true} == false)

-- tenant info confidential (P10): all conditions of (g)
#guard (tenantInfoConfidential {ordinanceRequiresRegistration := true, requiresPeriodicRegistration := true, agencyRequiresTenantName := true} == true)

-- agency does not require name (P10): (g) applies where agency requires tenant name
#guard (tenantInfoConfidential {ordinanceRequiresRegistration := true, requiresPeriodicRegistration := true, agencyRequiresTenantName := false} == false)

-- no periodic registration (P10): (g) needs periodic registration of rents
#guard (tenantInfoConfidential {ordinanceRequiresRegistration := true, requiresPeriodicRegistration := false, agencyRequiresTenantName := true} == false)

-- no rent control ordinance (P10): (g) applies only where such an ordinance exists
#guard (tenantInfoConfidential {ordinanceRequiresRegistration := false, requiresPeriodicRegistration := false, agencyRequiresTenantName := true} == false)

end CaliforniaLaw.CIV.S1947_7
