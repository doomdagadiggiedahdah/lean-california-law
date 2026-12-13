/-!
# Civil Code § 1954.204

Status: **passed**

## The law

Stats. 2016, Ch. 623, Sec. 2 (SB 7, 2015-16 session). In force from 2018-01-01.

**P01** Before executing a rental agreement, a landlord who intends to charge a tenant separately from rent for water service in a property with submeters shall clearly disclose the following information to the tenant, in writing, in at least l0-point type, which may be incorporated into the rental agreement:

**P02** (a) That the tenant will be billed for water service separately from the rent.

**P03** (b) An estimate of the monthly bill for water service for dwelling units at the property based on either of the following:

**P04** (1) The average or median bill for water service for comparative dwelling units at the property over any three of the past six months.

**P05** (2) The amount of the bill based upon average indoor water use of a family of four of approximately 200 gallons per day, and including all other monthly charges that will be assessed.

**P06** Estimates for other gallons per day may also be included.

**P07** The estimate shall include a statement that the average family of four uses about 200 gallons of water each day.

**P08** (c) The due dates and payment procedures for bills for water service.

**P09** (d) A mailing
address, an email address, and a toll-free telephone number or a local telephone number for the tenant to contact the landlord or billing agent with questions regarding the water service billing and the days and hours for regular telephone service at either number.

**P10** (e) That the monthly bill for water service may only include the following charges:

**P11** (1) Payment due for the amount of usage as measured by the submeter and charged at allowable rates in accordance with subdivision (a) of Section 1954.205.

**P12** (2) Payment of a portion of the fixed fee charged by the water purveyors for water service.

**P13** (3) A fee for the landlord’s or billing agent’s costs in accordance with paragraph (3) of subdivision (a) of Section 1954.205.

**P14** (4) Any late fee, with the amounts and times assessed, in compliance with Section 1954.213.

**P15** (f) A statement that the tenant shall notify the landlord of any leaks, drips, water fixtures that do not shut off properly, including, but not limited to, a toilet, or other problems with the water system, including, but not limited to, problems with water-saving devices, and that the landlord is required to investigate, and, if necessary, repair these problems within 21 days, otherwise, the water bill will be adjusted pursuant to law.

**P16** (g) A mailing address, an email address, and a toll-free telephone number or a local telephone number for the tenant to use to contact the landlord, or an agent of the landlord, to report any leaks, drips, water fixtures that do not shut off properly, including, but not limited to, a toilet, or
other problems with the water system, including, but not limited to, problems with water-saving devices.

**P17** (h) A statement that the landlord shall provide any of the following information if asked by the tenant:

**P18** (1) The location of the submeter.

**P19** (2) The calculations used to determine a monthly bill.

**P20** (3) The date the submeter was last certified for use, and the date it is next scheduled for certification, if known.

**P21** (i) A statement that if the tenant believes that the submeter reading is inaccurate or the submeter is malfunctioning, the tenant shall first notify the landlord in writing and request an investigation.

**P22** A tenant shall be provided with notice that if an alleged submeter malfunction
is not resolved by the landlord, a tenant may contact the local county sealer and request that the submeter be tested.

**P23** Contact information for the county sealer shall be included in the disclosure to the tenant.

**P24** (j) A statement that this disclosure is only a general overview of the laws regarding submeters and that the laws can be found at Chapter 2.5 (commencing with Section 1954.201) of Title 5 of Part 4 of Division 3 of the Civil Code, available online or at most libraries.
-/

/-!
## Choices made where the text is open

- P01 says "l0-point type" (letter l and zero). I read it as 10-point, as the header does.
- P07 says the estimate shall include a statement about a family of four using about 200 gallons a day. I required it for every estimate, including one based on comparable units (P04). It may apply only to the P05 basis.
- P01 requires disclosure "clearly". That is left to a court and not modelled.
- P20 certification dates are required only "if known". The header has one flag for the whole statement, so that qualifier is not modelled.
- The header cannot check the content of the estimate itself, only its basis.
- An estimate based on comparable units (P04) that omits the statement that an average family of four uses about 200 gallons a day: P07 follows paragraph (2) and could apply to every estimate or only to the family-of-four estimate.
-/

/-!
## Points a checker marked as unclear or missing

- 'l0-point' is read as 10-point.
- givesBillingContact, givesLeakContact, statesInfoOnRequest and statesDisputeProcess each bundle several parts. Examples: mailing address AND email AND a toll-free OR local phone, plus service hours; the 'if known' certification dates; the written-notice step plus the county-sealer notice. The user must judge each bundle as a whole. The 'clearly disclose' quality is not modelled.
-/

namespace CaliforniaLaw.CIV.S1954_204

/-- Basis of the monthly water bill estimate (P03-P05). -/
inductive EstimateBasis where
  /-- Average or median bill of comparable units over any three of the past six months (P04). -/
  | comparableUnits
  /-- Family of four at about 200 gallons per day, including all other monthly charges (P05). -/
  | familyOfFour
  /-- No estimate given. -/
  | none
  deriving DecidableEq, Repr

/-- A landlord's pre-agreement water submeter disclosure (CIV 1954.204). -/
structure Case where
  /-- Landlord intends to charge separately from rent for water in a property with submeters (P01). -/
  separateChargeWithSubmeters : Bool := true
  /-- Disclosure was given before the rental agreement was executed (P01). -/
  givenBeforeAgreement : Bool := false
  /-- Disclosure was in writing (P01). -/
  inWriting : Bool := false
  /-- Type size in points (P01 requires at least 10). -/
  typePoints : Nat := 0
  /-- States tenant will be billed separately from rent (P02). -/
  statesSeparateBilling : Bool := false
  /-- Basis of the monthly estimate (P03). -/
  estimateBasis : EstimateBasis := EstimateBasis.none
  /-- Estimate includes statement that an average family of four uses about 200 gallons a day (P07). -/
  statesFamilyOfFourUse : Bool := false
  /-- States due dates and payment procedures (P08). -/
  statesDueDatesAndProcedures : Bool := false
  /-- Gives mailing address, email address, phone number, and days and hours of phone service for billing questions (P09). -/
  givesBillingContact : Bool := false
  /-- States the only allowed charges (usage, fixed fee portion, landlord cost fee, late fee with amounts and times) (P10-P14). -/
  statesAllowedCharges : Bool := false
  /-- States tenant must notify landlord of leaks etc. and landlord must investigate and repair within 21 days or the bill is adjusted (P15). -/
  statesLeakDuty : Bool := false
  /-- Gives mailing address, email address, phone number for reporting leaks (P16). -/
  givesLeakContact : Bool := false
  /-- States landlord will provide submeter location, bill calculations, and certification dates if asked (P17-P20). -/
  statesInfoOnRequest : Bool := false
  /-- States tenant must first notify landlord in writing to dispute reading or malfunction, and may then contact the county sealer for testing (P21-P22). -/
  statesDisputeProcess : Bool := false
  /-- Includes county sealer contact information (P23). -/
  givesCountySealerContact : Bool := false
  /-- States disclosure is only a general overview and cites Chapter 2.5 of Title 5, Part 4, Division 3 of the Civil Code (P24). -/
  statesGeneralOverview : Bool := false
  deriving DecidableEq, Repr

/-- Whether the disclosure satisfies every requirement of the section (true if the section does not apply because the landlord does not intend separate billing with submeters). Does NOT cover the legal effect of non-compliance. -/
-- P01: "Before executing a rental agreement, a landlord who intends to charge a tenant separately from rent
-- for water service in a property with submeters shall clearly disclose the following information to the
-- tenant, in writing, in at least l0-point type" (read as 10-point). Items (a) to (j) are all required (P02-P24).
-- P03: the estimate must be based on either of two bases; any basis other than none satisfies it.
-- P07: "The estimate shall include a statement that the average family of four uses about 200 gallons" is read
-- as applying to every estimate, whichever basis (see the open points above).
def disclosureComplete (c : Case) : Bool :=
  if c.separateChargeWithSubmeters then
    c.givenBeforeAgreement && c.inWriting && c.typePoints ≥ 10
      && c.statesSeparateBilling
      && (c.estimateBasis != EstimateBasis.none) && c.statesFamilyOfFourUse
      && c.statesDueDatesAndProcedures
      && c.givesBillingContact
      && c.statesAllowedCharges
      && c.statesLeakDuty
      && c.givesLeakContact
      && c.statesInfoOnRequest
      && c.statesDisputeProcess
      && c.givesCountySealerContact
      && c.statesGeneralOverview
  else true

def fullDisclosure : Case :=
  { separateChargeWithSubmeters := true, givenBeforeAgreement := true, inWriting := true,
    typePoints := 10, statesSeparateBilling := true, estimateBasis := EstimateBasis.comparableUnits,
    statesFamilyOfFourUse := true, statesDueDatesAndProcedures := true, givesBillingContact := true,
    statesAllowedCharges := true, statesLeakDuty := true, givesLeakContact := true,
    statesInfoOnRequest := true, statesDisputeProcess := true, givesCountySealerContact := true,
    statesGeneralOverview := true }

#guard disclosureComplete fullDisclosure = true
#guard disclosureComplete { fullDisclosure with typePoints := 9 } = false
#guard disclosureComplete { fullDisclosure with typePoints := 11 } = true
#guard disclosureComplete {} = false
#guard disclosureComplete { separateChargeWithSubmeters := false } = true
#guard disclosureComplete { fullDisclosure with estimateBasis := EstimateBasis.none } = false
#guard disclosureComplete { fullDisclosure with estimateBasis := EstimateBasis.familyOfFour } = true
#guard disclosureComplete { fullDisclosure with givenBeforeAgreement := false } = false
#guard disclosureComplete { fullDisclosure with inWriting := false } = false
#guard disclosureComplete { fullDisclosure with statesFamilyOfFourUse := false } = false
#guard disclosureComplete { fullDisclosure with givesCountySealerContact := false } = false
#guard disclosureComplete { fullDisclosure with statesGeneralOverview := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- complete, 10-point, family-of-four estimate (P01-P24): every requirement met, type exactly 10 points
#guard (disclosureComplete {separateChargeWithSubmeters := true, givenBeforeAgreement := true, inWriting := true, typePoints := 10, statesSeparateBilling := true, estimateBasis := EstimateBasis.familyOfFour, statesFamilyOfFourUse := true, statesDueDatesAndProcedures := true, givesBillingContact := true, statesAllowedCharges := true, statesLeakDuty := true, givesLeakContact := true, statesInfoOnRequest := true, statesDisputeProcess := true, givesCountySealerContact := true, statesGeneralOverview := true} == true)

-- 9-point type (P01): at least 10-point type
#guard (disclosureComplete {separateChargeWithSubmeters := true, givenBeforeAgreement := true, inWriting := true, typePoints := 9, statesSeparateBilling := true, estimateBasis := EstimateBasis.familyOfFour, statesFamilyOfFourUse := true, statesDueDatesAndProcedures := true, givesBillingContact := true, statesAllowedCharges := true, statesLeakDuty := true, givesLeakContact := true, statesInfoOnRequest := true, statesDisputeProcess := true, givesCountySealerContact := true, statesGeneralOverview := true} == false)

-- 11-point type (P01): over 10 points
#guard (disclosureComplete {separateChargeWithSubmeters := true, givenBeforeAgreement := true, inWriting := true, typePoints := 11, statesSeparateBilling := true, estimateBasis := EstimateBasis.familyOfFour, statesFamilyOfFourUse := true, statesDueDatesAndProcedures := true, givesBillingContact := true, statesAllowedCharges := true, statesLeakDuty := true, givesLeakContact := true, statesInfoOnRequest := true, statesDisputeProcess := true, givesCountySealerContact := true, statesGeneralOverview := true} == true)

-- comparable-units estimate with 200-gallon statement (P03 P04 P07): either basis allowed
#guard (disclosureComplete {separateChargeWithSubmeters := true, givenBeforeAgreement := true, inWriting := true, typePoints := 12, statesSeparateBilling := true, estimateBasis := EstimateBasis.comparableUnits, statesFamilyOfFourUse := true, statesDueDatesAndProcedures := true, givesBillingContact := true, statesAllowedCharges := true, statesLeakDuty := true, givesLeakContact := true, statesInfoOnRequest := true, statesDisputeProcess := true, givesCountySealerContact := true, statesGeneralOverview := true} == true)

-- no estimate (P03): estimate required
#guard (disclosureComplete {separateChargeWithSubmeters := true, givenBeforeAgreement := true, inWriting := true, typePoints := 12, statesSeparateBilling := true, estimateBasis := EstimateBasis.none, statesFamilyOfFourUse := true, statesDueDatesAndProcedures := true, givesBillingContact := true, statesAllowedCharges := true, statesLeakDuty := true, givesLeakContact := true, statesInfoOnRequest := true, statesDisputeProcess := true, givesCountySealerContact := true, statesGeneralOverview := true} == false)

-- family-of-four estimate without 200-gallon statement (P05 P07): the estimate shall include the statement
#guard (disclosureComplete {separateChargeWithSubmeters := true, givenBeforeAgreement := true, inWriting := true, typePoints := 12, statesSeparateBilling := true, estimateBasis := EstimateBasis.familyOfFour, statesFamilyOfFourUse := false, statesDueDatesAndProcedures := true, givesBillingContact := true, statesAllowedCharges := true, statesLeakDuty := true, givesLeakContact := true, statesInfoOnRequest := true, statesDisputeProcess := true, givesCountySealerContact := true, statesGeneralOverview := true} == false)

-- given after agreement (P01): must be before executing agreement
#guard (disclosureComplete {separateChargeWithSubmeters := true, givenBeforeAgreement := false, inWriting := true, typePoints := 12, statesSeparateBilling := true, estimateBasis := EstimateBasis.familyOfFour, statesFamilyOfFourUse := true, statesDueDatesAndProcedures := true, givesBillingContact := true, statesAllowedCharges := true, statesLeakDuty := true, givesLeakContact := true, statesInfoOnRequest := true, statesDisputeProcess := true, givesCountySealerContact := true, statesGeneralOverview := true} == false)

-- not in writing (P01): must be in writing
#guard (disclosureComplete {separateChargeWithSubmeters := true, givenBeforeAgreement := true, inWriting := false, typePoints := 12, statesSeparateBilling := true, estimateBasis := EstimateBasis.familyOfFour, statesFamilyOfFourUse := true, statesDueDatesAndProcedures := true, givesBillingContact := true, statesAllowedCharges := true, statesLeakDuty := true, givesLeakContact := true, statesInfoOnRequest := true, statesDisputeProcess := true, givesCountySealerContact := true, statesGeneralOverview := true} == false)

-- missing separate-billing statement (P02): (a) required
#guard (disclosureComplete {separateChargeWithSubmeters := true, givenBeforeAgreement := true, inWriting := true, typePoints := 12, statesSeparateBilling := false, estimateBasis := EstimateBasis.familyOfFour, statesFamilyOfFourUse := true, statesDueDatesAndProcedures := true, givesBillingContact := true, statesAllowedCharges := true, statesLeakDuty := true, givesLeakContact := true, statesInfoOnRequest := true, statesDisputeProcess := true, givesCountySealerContact := true, statesGeneralOverview := true} == false)

-- missing due dates (P08): (c) required
#guard (disclosureComplete {separateChargeWithSubmeters := true, givenBeforeAgreement := true, inWriting := true, typePoints := 12, statesSeparateBilling := true, estimateBasis := EstimateBasis.familyOfFour, statesFamilyOfFourUse := true, statesDueDatesAndProcedures := false, givesBillingContact := true, statesAllowedCharges := true, statesLeakDuty := true, givesLeakContact := true, statesInfoOnRequest := true, statesDisputeProcess := true, givesCountySealerContact := true, statesGeneralOverview := true} == false)

-- missing billing contact (P09): (d) required
#guard (disclosureComplete {separateChargeWithSubmeters := true, givenBeforeAgreement := true, inWriting := true, typePoints := 12, statesSeparateBilling := true, estimateBasis := EstimateBasis.familyOfFour, statesFamilyOfFourUse := true, statesDueDatesAndProcedures := true, givesBillingContact := false, statesAllowedCharges := true, statesLeakDuty := true, givesLeakContact := true, statesInfoOnRequest := true, statesDisputeProcess := true, givesCountySealerContact := true, statesGeneralOverview := true} == false)

-- missing allowed charges (P10): (e) required
#guard (disclosureComplete {separateChargeWithSubmeters := true, givenBeforeAgreement := true, inWriting := true, typePoints := 12, statesSeparateBilling := true, estimateBasis := EstimateBasis.familyOfFour, statesFamilyOfFourUse := true, statesDueDatesAndProcedures := true, givesBillingContact := true, statesAllowedCharges := false, statesLeakDuty := true, givesLeakContact := true, statesInfoOnRequest := true, statesDisputeProcess := true, givesCountySealerContact := true, statesGeneralOverview := true} == false)

-- missing leak duty (P15): (f) required
#guard (disclosureComplete {separateChargeWithSubmeters := true, givenBeforeAgreement := true, inWriting := true, typePoints := 12, statesSeparateBilling := true, estimateBasis := EstimateBasis.familyOfFour, statesFamilyOfFourUse := true, statesDueDatesAndProcedures := true, givesBillingContact := true, statesAllowedCharges := true, statesLeakDuty := false, givesLeakContact := true, statesInfoOnRequest := true, statesDisputeProcess := true, givesCountySealerContact := true, statesGeneralOverview := true} == false)

-- missing leak contact (P16): (g) required
#guard (disclosureComplete {separateChargeWithSubmeters := true, givenBeforeAgreement := true, inWriting := true, typePoints := 12, statesSeparateBilling := true, estimateBasis := EstimateBasis.familyOfFour, statesFamilyOfFourUse := true, statesDueDatesAndProcedures := true, givesBillingContact := true, statesAllowedCharges := true, statesLeakDuty := true, givesLeakContact := false, statesInfoOnRequest := true, statesDisputeProcess := true, givesCountySealerContact := true, statesGeneralOverview := true} == false)

-- missing info on request (P17): (h) required
#guard (disclosureComplete {separateChargeWithSubmeters := true, givenBeforeAgreement := true, inWriting := true, typePoints := 12, statesSeparateBilling := true, estimateBasis := EstimateBasis.familyOfFour, statesFamilyOfFourUse := true, statesDueDatesAndProcedures := true, givesBillingContact := true, statesAllowedCharges := true, statesLeakDuty := true, givesLeakContact := true, statesInfoOnRequest := false, statesDisputeProcess := true, givesCountySealerContact := true, statesGeneralOverview := true} == false)

-- missing dispute process (P21 P22): (i) required
#guard (disclosureComplete {separateChargeWithSubmeters := true, givenBeforeAgreement := true, inWriting := true, typePoints := 12, statesSeparateBilling := true, estimateBasis := EstimateBasis.familyOfFour, statesFamilyOfFourUse := true, statesDueDatesAndProcedures := true, givesBillingContact := true, statesAllowedCharges := true, statesLeakDuty := true, givesLeakContact := true, statesInfoOnRequest := true, statesDisputeProcess := false, givesCountySealerContact := true, statesGeneralOverview := true} == false)

-- missing county sealer contact (P23): contact info shall be included
#guard (disclosureComplete {separateChargeWithSubmeters := true, givenBeforeAgreement := true, inWriting := true, typePoints := 12, statesSeparateBilling := true, estimateBasis := EstimateBasis.familyOfFour, statesFamilyOfFourUse := true, statesDueDatesAndProcedures := true, givesBillingContact := true, statesAllowedCharges := true, statesLeakDuty := true, givesLeakContact := true, statesInfoOnRequest := true, statesDisputeProcess := true, givesCountySealerContact := false, statesGeneralOverview := true} == false)

-- missing general overview (P24): (j) required
#guard (disclosureComplete {separateChargeWithSubmeters := true, givenBeforeAgreement := true, inWriting := true, typePoints := 12, statesSeparateBilling := true, estimateBasis := EstimateBasis.familyOfFour, statesFamilyOfFourUse := true, statesDueDatesAndProcedures := true, givesBillingContact := true, statesAllowedCharges := true, statesLeakDuty := true, givesLeakContact := true, statesInfoOnRequest := true, statesDisputeProcess := true, givesCountySealerContact := true, statesGeneralOverview := false} == false)

-- section does not apply (P01): no separate submeter billing intended
#guard (disclosureComplete {separateChargeWithSubmeters := false} == true)

-- submeter billing, nothing disclosed (P01): nothing disclosed
#guard (disclosureComplete {separateChargeWithSubmeters := true} == false)

end CaliforniaLaw.CIV.S1954_204
