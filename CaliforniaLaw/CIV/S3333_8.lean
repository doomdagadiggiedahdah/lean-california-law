/-!
# Civil Code § 3333.8

Status: **passed**

## The law

Stats. 2024, Ch. 666, Sec. 1 (SB 310, 2023-24 session). In force from 2025-01-01.

**P01** (a) The Legislature finds and declares that in order to meet fuel management goals, the state must rely on private entities to engage in prescribed burning for public benefit.

**P02** (b) Notwithstanding Sections 13009 and 13009.1 of the Health and Safety Code, no person shall be liable for any fire suppression or other costs otherwise recoverable pursuant to Section 13009 or 13009.1 of the Health and Safety Code resulting from a prescribed fire or cultural burn if all of the following conditions are met:

**P03** (1) The purpose of the burn is for wildland fire hazard reduction, ecological maintenance and restoration, cultural burning, silviculture, or agriculture.

**P04** (2) A burn boss, as defined in paragraph (1) of subdivision (a) of Section 4500 of the Public Resources Code, has reviewed and approved a written prescription for the burn that includes adequate risk mitigation measures.

**P05** (3) The burn is conducted in compliance with the written prescription.

**P06** (4) The burn is authorized pursuant to Chapter 6 (commencing with Section 4411) or Chapter 7 (commencing with Section 4461) of Part 2 of Division 4 of the Public Resources Code.

**P07** (5) The burner has a landowner’s written permission or the approval of the governing body of a California Native American tribe to burn.

**P08** (6) The burn is conducted in compliance with any air quality permit required pursuant to Article 3 (commencing with Section 41850) of Chapter 3 of Part 4 of Division 26 of the Health and Safety Code.

**P09** (c) Cultural burns conducted by a cultural fire practitioner are exempt from paragraphs (2) and (3) of subdivision (b).

**P10** (d) This section shall not be construed to grant immunity from fire suppression or other costs otherwise recoverable pursuant to Section 13009 or 13009.1 of the Health and Safety Code to any person whose conduct constitutes gross negligence.

**P11** (e) Nothing in this section affects the ability of a private or public entity plaintiff to bring a civil action against any defendant.

**P12** (f) “Cultural burn” or “cultural burning” means the intentional application of fire to land by a California Native American tribe, a tribal organization, or a cultural fire practitioner to achieve cultural goals or objectives, including for sustenance, ceremonial activities, biodiversity, or other benefits.

**P13** (g) “Cultural fire practitioner” means a person recognized by a California Native American tribe or tribal organization with substantial experience in burning to meet cultural goals or objectives, including for sustenance, ceremonial activities, biodiversity, or other
benefits.
-/

/-!
## Choices made where the text is open

- P09: the exemption from (2) and (3) is read as applying only when the burn is a cultural burn and is conducted by a cultural fire practitioner. A cultural burn by a tribe or tribal organization (not a practitioner) is not exempt. Confirm.
- P07: the header combines the landowner's written permission and tribal approval into one yes/no field; the "or" is not split. The exemption in P09 does not remove the permission requirement.
- P08: "any air quality permit required" is read as a condition only when a permit is required.
- P10: gross negligence is a single yes/no fact decided by a court.
- P02: the P04 "adequate risk mitigation measures" is part of the single prescription-approved fact.
- P02: the effect of "notwithstanding Sections 13009 and 13009.1" on costs other than those under these sections is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- the P12 and P13 definitions (who counts as a cultural burner or a practitioner) are folded into isCulturalBurn and conductedByCulturalFirePractitioner. These Bools are not checked for consistency with each other, for example a practitioner-conducted burn flagged as not cultural.
-/

namespace CaliforniaLaw.CIV.S3333_8

/-- Facts about a prescribed fire or cultural burn and costs sought under H&S 13009 / 13009.1 (CIV 3333.8). -/
structure Case where
  /-- P02: the fire is a prescribed fire or cultural burn. -/
  isPrescribedOrCulturalBurn : Bool := true
  /-- P03: purpose is wildland fire hazard reduction, ecological maintenance and restoration, cultural burning, silviculture, or agriculture. -/
  purposeQualifies : Bool := false
  /-- P04: a burn boss reviewed and approved a written prescription with adequate risk mitigation. -/
  burnBossApprovedPrescription : Bool := false
  /-- P05: the burn was conducted in compliance with the written prescription. -/
  compliedWithPrescription : Bool := false
  /-- P06: the burn is authorized under Chapter 6 or Chapter 7 of Part 2 of Division 4 of the Public Resources Code. -/
  authorizedUnderPRC : Bool := false
  /-- P07: the burner has the landowner's written permission or approval of the governing body of a California Native American tribe. -/
  hasPermission : Bool := false
  /-- P08: an air quality permit is required under Article 3 of Chapter 3 of Part 4 of Division 26, H&S Code. -/
  airPermitRequired : Bool := false
  /-- P08: the burn complied with any such air quality permit (relevant only if required). -/
  compliedWithAirPermit : Bool := false
  /-- P12, P09: it is a cultural burn (intentional fire by a California Native American tribe, tribal organization, or cultural fire practitioner for cultural goals). -/
  isCulturalBurn : Bool := false
  /-- P09, P13: the burn was conducted by a cultural fire practitioner. -/
  conductedByCulturalFirePractitioner : Bool := false
  /-- P10: the person's conduct constitutes gross negligence (a court question; one yes/no). -/
  grossNegligence : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person is not liable for fire suppression or other costs otherwise recoverable under H&S 13009 or 13009.1 from this burn (P02-P10).
It does NOT cover whether a civil action can be brought (P11) or liability on other grounds. -/
/- P02: "no person shall be liable for any fire suppression or other costs ... resulting from a prescribed fire or cultural burn if all of the following conditions are met" (1) purpose, (2) burn boss approved written prescription, (3) compliance with prescription, (4) authorized under PRC, (5) landowner's written permission or tribal approval, (6) compliance with any air quality permit required.
   P09: "Cultural burns conducted by a cultural fire practitioner are exempt from paragraphs (2) and (3)".
   P10: no immunity "to any person whose conduct constitutes gross negligence".
   Reading: (6) only bites if a permit is required. -/
def notLiableForCosts (c : Case) : Bool :=
  let culturalExempt : Bool := c.isCulturalBurn && c.conductedByCulturalFirePractitioner
  let prescriptionOk : Bool :=
    culturalExempt || (c.burnBossApprovedPrescription && c.compliedWithPrescription)
  let airOk : Bool := !c.airPermitRequired || c.compliedWithAirPermit
  c.isPrescribedOrCulturalBurn && c.purposeQualifies && prescriptionOk
    && c.authorizedUnderPRC && c.hasPermission && airOk && !c.grossNegligence

def baseBurn : Case :=
  { purposeQualifies := true, burnBossApprovedPrescription := true, compliedWithPrescription := true,
    authorizedUnderPRC := true, hasPermission := true }

#guard notLiableForCosts baseBurn == true
#guard notLiableForCosts {} == false
#guard notLiableForCosts { baseBurn with purposeQualifies := false } == false
#guard notLiableForCosts { baseBurn with burnBossApprovedPrescription := false } == false
#guard notLiableForCosts { baseBurn with compliedWithPrescription := false } == false
#guard notLiableForCosts { baseBurn with authorizedUnderPRC := false } == false
#guard notLiableForCosts { baseBurn with hasPermission := false } == false
#guard notLiableForCosts { baseBurn with airPermitRequired := true } == false
#guard notLiableForCosts { baseBurn with airPermitRequired := true, compliedWithAirPermit := true } == true
#guard notLiableForCosts { baseBurn with grossNegligence := true } == false
#guard notLiableForCosts { baseBurn with burnBossApprovedPrescription := false, compliedWithPrescription := false, isCulturalBurn := true, conductedByCulturalFirePractitioner := true } == true
#guard notLiableForCosts { baseBurn with burnBossApprovedPrescription := false, isCulturalBurn := true } == false
#guard notLiableForCosts { baseBurn with isPrescribedOrCulturalBurn := false } == false
#guard notLiableForCosts { baseBurn with isCulturalBurn := true, conductedByCulturalFirePractitioner := true, hasPermission := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met, no air permit needed (P02 P03 P04 P05 P06 P07 P08): all six conditions met
#guard (notLiableForCosts {purposeQualifies := true, burnBossApprovedPrescription := true, compliedWithPrescription := true, authorizedUnderPRC := true, hasPermission := true} == true)

-- air permit required and complied (P08): complied with required permit
#guard (notLiableForCosts {purposeQualifies := true, burnBossApprovedPrescription := true, compliedWithPrescription := true, authorizedUnderPRC := true, hasPermission := true, airPermitRequired := true, compliedWithAirPermit := true} == true)

-- air permit required not complied (P08): (b)(6) fails
#guard (notLiableForCosts {purposeQualifies := true, burnBossApprovedPrescription := true, compliedWithPrescription := true, authorizedUnderPRC := true, hasPermission := true, airPermitRequired := true, compliedWithAirPermit := false} == false)

-- purpose not qualifying (P03): (b)(1) fails
#guard (notLiableForCosts {purposeQualifies := false, burnBossApprovedPrescription := true, compliedWithPrescription := true, authorizedUnderPRC := true, hasPermission := true} == false)

-- no burn boss approval (P04): (b)(2) fails
#guard (notLiableForCosts {purposeQualifies := true, burnBossApprovedPrescription := false, compliedWithPrescription := true, authorizedUnderPRC := true, hasPermission := true} == false)

-- not complied with prescription (P05): (b)(3) fails
#guard (notLiableForCosts {purposeQualifies := true, burnBossApprovedPrescription := true, compliedWithPrescription := false, authorizedUnderPRC := true, hasPermission := true} == false)

-- not authorized under PRC (P06): (b)(4) fails
#guard (notLiableForCosts {purposeQualifies := true, burnBossApprovedPrescription := true, compliedWithPrescription := true, authorizedUnderPRC := false, hasPermission := true} == false)

-- no permission (P07): (b)(5) fails
#guard (notLiableForCosts {purposeQualifies := true, burnBossApprovedPrescription := true, compliedWithPrescription := true, authorizedUnderPRC := true, hasPermission := false} == false)

-- gross negligence (P10): (d) no immunity for gross negligence
#guard (notLiableForCosts {purposeQualifies := true, burnBossApprovedPrescription := true, compliedWithPrescription := true, authorizedUnderPRC := true, hasPermission := true, grossNegligence := true} == false)

-- not a prescribed or cultural burn (P02): section covers only prescribed fires or cultural burns
#guard (notLiableForCosts {isPrescribedOrCulturalBurn := false, purposeQualifies := true, burnBossApprovedPrescription := true, compliedWithPrescription := true, authorizedUnderPRC := true, hasPermission := true} == false)

-- cultural burn by practitioner, no burn boss (P09 P12 P13): (c) exempts from (b)(2) and (b)(3)
#guard (notLiableForCosts {purposeQualifies := true, authorizedUnderPRC := true, hasPermission := true, isCulturalBurn := true, conductedByCulturalFirePractitioner := true} == true)

-- cultural burn by tribe, no burn boss (P04 P09): exemption only for cultural fire practitioner
#guard (notLiableForCosts {purposeQualifies := true, authorizedUnderPRC := true, hasPermission := true, isCulturalBurn := true, conductedByCulturalFirePractitioner := false} == false)

-- practitioner but not cultural burn (P09): exemption only for cultural burns
#guard (notLiableForCosts {purposeQualifies := true, authorizedUnderPRC := true, hasPermission := true, isCulturalBurn := false, conductedByCulturalFirePractitioner := true} == false)

-- practitioner cultural burn not authorized (P06 P09): exemption does not cover (b)(4)
#guard (notLiableForCosts {purposeQualifies := true, authorizedUnderPRC := false, hasPermission := true, isCulturalBurn := true, conductedByCulturalFirePractitioner := true} == false)

-- practitioner cultural burn, air permit violated (P08 P09): exemption does not cover (b)(6)
#guard (notLiableForCosts {purposeQualifies := true, authorizedUnderPRC := true, hasPermission := true, isCulturalBurn := true, conductedByCulturalFirePractitioner := true, airPermitRequired := true, compliedWithAirPermit := false} == false)

-- practitioner cultural burn, gross negligence (P09 P10): (d) still applies
#guard (notLiableForCosts {purposeQualifies := true, authorizedUnderPRC := true, hasPermission := true, isCulturalBurn := true, conductedByCulturalFirePractitioner := true, grossNegligence := true} == false)

-- practitioner cultural burn, no permission (P07 P09): exemption does not cover (b)(5)
#guard (notLiableForCosts {purposeQualifies := true, authorizedUnderPRC := true, hasPermission := false, isCulturalBurn := true, conductedByCulturalFirePractitioner := true} == false)

end CaliforniaLaw.CIV.S3333_8
