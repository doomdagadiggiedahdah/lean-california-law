/-!
# Civil Code § 1748.9

Status: **passed**

## The law

Stats. 1999, Ch. 171, Sec. 1 (SB 545, 1999-00 session). In force from 2000-07-01.

**P01** (a) A credit card issuer that extends credit to a cardholder through the use of a preprinted check or draft shall disclose on the front of an attachment that is affixed by perforation or other means to the preprinted check or draft, in clear and conspicuous language, all of the following information:

**P02** (1) That “use of the attached check or draft will constitute a charge against your credit account.”

**P03** (2) The annual percentage rate and the calculation of finance charges, as required by Section 226.16 of Regulation Z of the Code of Federal Regulations, associated with the use of the attached check or draft.

**P04** (3) Whether the finance charges are triggered immediately upon the use of the check or draft.
-/

/-!
## Choices made where the text is open

- Whether the finance-charge calculation is "as required by Section 226.16 of Regulation Z" is not in this section's text; I take the header's yes/no field as already decided.
- Whether the wording used actually matches the quoted sentence in P02, and whether language is "clear and conspicuous", are left to the yes/no fields; a court may decide them.
- The text does not say if the section still applies when no attachment exists at all. I read it as a violation (no attachment means the disclosure cannot be made on its front).
-/

/-!
## Points a checker marked as unclear or missing

- 'clear and conspicuous' applies to the language as a whole. A single flag is a fair model of it.
-/

namespace CaliforniaLaw.CIV.S1748_9

/-- One credit card issuer and one preprinted check or draft. -/
structure Case where
  /-- The issuer extends credit to a cardholder through use of a preprinted check or draft (P01). -/
  extendsCreditViaPreprintedCheckOrDraft : Bool := true
  /-- An attachment is affixed (by perforation or other means) to the check or draft (P01). -/
  attachmentAffixed : Bool := false
  /-- The disclosures appear on the front of that attachment (P01). -/
  disclosuresOnFrontOfAttachment : Bool := false
  /-- The disclosures are in clear and conspicuous language (P01). -/
  clearAndConspicuous : Bool := false
  /-- Discloses that "use of the attached check or draft will constitute a charge against your
      credit account." (P02). -/
  statesUseIsChargeAgainstAccount : Bool := false
  /-- Discloses the annual percentage rate (P03). -/
  statesAnnualPercentageRate : Bool := false
  /-- Discloses the calculation of finance charges as required by Regulation Z Section 226.16 (P03). -/
  statesFinanceChargeCalculation : Bool := false
  /-- Discloses whether finance charges are triggered immediately upon use (P04). -/
  statesWhetherFinanceChargesImmediate : Bool := false
  deriving DecidableEq, Repr

/-- True if the section requires the issuer to make the disclosures for this check or draft (P01). -/
-- "A credit card issuer that extends credit to a cardholder through the use of a preprinted check
-- or draft shall disclose ..."
def disclosureRequired (c : Case) : Bool :=
  c.extendsCreditViaPreprintedCheckOrDraft

/-- True if the issuer meets the section: either no disclosure is required, or all required
    disclosures are made on the front of the attachment, clearly and conspicuously (P01-P04). It
    does NOT cover penalties or other consequences. -/
-- "shall disclose on the front of an attachment that is affixed by perforation or other means to
-- the preprinted check or draft, in clear and conspicuous language, all of the following information:
-- (1) That 'use of the attached check or draft will constitute a charge against your credit account.'
-- (2) The annual percentage rate and the calculation of finance charges ...
-- (3) Whether the finance charges are triggered immediately upon the use of the check or draft."
-- "all of the following": every item is needed (APR and calculation both).
def issuerComplies (c : Case) : Bool :=
  !disclosureRequired c
    || (c.attachmentAffixed && c.disclosuresOnFrontOfAttachment && c.clearAndConspicuous
        && c.statesUseIsChargeAgainstAccount && c.statesAnnualPercentageRate
        && c.statesFinanceChargeCalculation && c.statesWhetherFinanceChargesImmediate)

#guard disclosureRequired {}
#guard !(disclosureRequired { extendsCreditViaPreprintedCheckOrDraft := false })
#guard issuerComplies { extendsCreditViaPreprintedCheckOrDraft := false }
#guard !(issuerComplies {})
#guard issuerComplies { attachmentAffixed := true, disclosuresOnFrontOfAttachment := true, clearAndConspicuous := true, statesUseIsChargeAgainstAccount := true, statesAnnualPercentageRate := true, statesFinanceChargeCalculation := true, statesWhetherFinanceChargesImmediate := true }
#guard !(issuerComplies { attachmentAffixed := false, disclosuresOnFrontOfAttachment := true, clearAndConspicuous := true, statesUseIsChargeAgainstAccount := true, statesAnnualPercentageRate := true, statesFinanceChargeCalculation := true, statesWhetherFinanceChargesImmediate := true })
#guard !(issuerComplies { attachmentAffixed := true, disclosuresOnFrontOfAttachment := false, clearAndConspicuous := true, statesUseIsChargeAgainstAccount := true, statesAnnualPercentageRate := true, statesFinanceChargeCalculation := true, statesWhetherFinanceChargesImmediate := true })
#guard !(issuerComplies { attachmentAffixed := true, disclosuresOnFrontOfAttachment := true, clearAndConspicuous := false, statesUseIsChargeAgainstAccount := true, statesAnnualPercentageRate := true, statesFinanceChargeCalculation := true, statesWhetherFinanceChargesImmediate := true })
#guard !(issuerComplies { attachmentAffixed := true, disclosuresOnFrontOfAttachment := true, clearAndConspicuous := true, statesUseIsChargeAgainstAccount := false, statesAnnualPercentageRate := true, statesFinanceChargeCalculation := true, statesWhetherFinanceChargesImmediate := true })
#guard !(issuerComplies { attachmentAffixed := true, disclosuresOnFrontOfAttachment := true, clearAndConspicuous := true, statesUseIsChargeAgainstAccount := true, statesAnnualPercentageRate := false, statesFinanceChargeCalculation := true, statesWhetherFinanceChargesImmediate := true })
#guard !(issuerComplies { attachmentAffixed := true, disclosuresOnFrontOfAttachment := true, clearAndConspicuous := true, statesUseIsChargeAgainstAccount := true, statesAnnualPercentageRate := true, statesFinanceChargeCalculation := false, statesWhetherFinanceChargesImmediate := true })
#guard !(issuerComplies { attachmentAffixed := true, disclosuresOnFrontOfAttachment := true, clearAndConspicuous := true, statesUseIsChargeAgainstAccount := true, statesAnnualPercentageRate := true, statesFinanceChargeCalculation := true, statesWhetherFinanceChargesImmediate := false })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- required when credit via check (P01): issuer extends credit via preprinted check
#guard (disclosureRequired {} == true)

-- not required otherwise (P01): no preprinted check credit
#guard (disclosureRequired { extendsCreditViaPreprintedCheckOrDraft := false } == false)

-- not required complies (P01): nothing required
#guard (issuerComplies { extendsCreditViaPreprintedCheckOrDraft := false } == true)

-- all disclosures (P01 P02 P03 P04): everything disclosed properly
#guard (issuerComplies { attachmentAffixed := true, disclosuresOnFrontOfAttachment := true, clearAndConspicuous := true, statesUseIsChargeAgainstAccount := true, statesAnnualPercentageRate := true, statesFinanceChargeCalculation := true, statesWhetherFinanceChargesImmediate := true } == true)

-- nothing disclosed (P01): required disclosures missing
#guard (issuerComplies {} == false)

-- no attachment (P01): must be on attached attachment
#guard (issuerComplies { attachmentAffixed := false, disclosuresOnFrontOfAttachment := true, clearAndConspicuous := true, statesUseIsChargeAgainstAccount := true, statesAnnualPercentageRate := true, statesFinanceChargeCalculation := true, statesWhetherFinanceChargesImmediate := true } == false)

-- not on front (P01): must be on front
#guard (issuerComplies { attachmentAffixed := true, disclosuresOnFrontOfAttachment := false, clearAndConspicuous := true, statesUseIsChargeAgainstAccount := true, statesAnnualPercentageRate := true, statesFinanceChargeCalculation := true, statesWhetherFinanceChargesImmediate := true } == false)

-- not clear (P01): clear and conspicuous
#guard (issuerComplies { attachmentAffixed := true, disclosuresOnFrontOfAttachment := true, clearAndConspicuous := false, statesUseIsChargeAgainstAccount := true, statesAnnualPercentageRate := true, statesFinanceChargeCalculation := true, statesWhetherFinanceChargesImmediate := true } == false)

-- missing charge statement (P02): P02 missing
#guard (issuerComplies { attachmentAffixed := true, disclosuresOnFrontOfAttachment := true, clearAndConspicuous := true, statesUseIsChargeAgainstAccount := false, statesAnnualPercentageRate := true, statesFinanceChargeCalculation := true, statesWhetherFinanceChargesImmediate := true } == false)

-- missing APR (P03): APR missing
#guard (issuerComplies { attachmentAffixed := true, disclosuresOnFrontOfAttachment := true, clearAndConspicuous := true, statesUseIsChargeAgainstAccount := true, statesAnnualPercentageRate := false, statesFinanceChargeCalculation := true, statesWhetherFinanceChargesImmediate := true } == false)

-- missing finance calc (P03): calculation missing
#guard (issuerComplies { attachmentAffixed := true, disclosuresOnFrontOfAttachment := true, clearAndConspicuous := true, statesUseIsChargeAgainstAccount := true, statesAnnualPercentageRate := true, statesFinanceChargeCalculation := false, statesWhetherFinanceChargesImmediate := true } == false)

-- missing immediacy (P04): P04 missing
#guard (issuerComplies { attachmentAffixed := true, disclosuresOnFrontOfAttachment := true, clearAndConspicuous := true, statesUseIsChargeAgainstAccount := true, statesAnnualPercentageRate := true, statesFinanceChargeCalculation := true, statesWhetherFinanceChargesImmediate := false } == false)

end CaliforniaLaw.CIV.S1748_9
