/-!
# Civil Code § 1714.22

Status: **passed**

## The law

Stats. 2025, Ch. 569, Sec. 1 (AB 1037, 2025-26 session). In force from 2026-01-01.

**P01** (a) For purposes of this section, the following definitions apply:

**P02** (1) “Opioid antagonist” means naloxone hydrochloride or any other opioid antagonist that is approved by the United States Food and Drug Administration for the treatment of an opioid overdose.

**P03** (2) “Opioid overdose prevention and treatment training program” means any program operated by a local health jurisdiction or that is registered by a local health jurisdiction to train individuals to prevent, recognize, and respond to an opiate overdose, and that provides, at a minimum, training in all of the following:

**P04** (A) The causes of an opiate overdose.

**P05** (B) Basic life support.
(C) How to contact appropriate emergency medical services.

**P06** (D) How to administer an opioid antagonist.

**P07** (b) A licensed health care provider who is authorized by law to prescribe an opioid antagonist may, if acting with reasonable care, prescribe and subsequently dispense or distribute an opioid antagonist to a person at risk of an overdose or to a family member, friend, or other person in a position to assist a person at risk of an overdose.

**P08** (c) (1) A licensed health care provider who is authorized by law to
prescribe an opioid antagonist may issue standing orders for the distribution of an opioid antagonist to a person at risk of an overdose or to a family member, friend, or other person in a position to assist a person at risk of an overdose.

**P09** (2) A licensed health care provider who is authorized by law to prescribe an opioid antagonist may issue standing orders for the administration of an opioid antagonist to a person at risk of an overdose by a family member, friend, or other person in a position to assist a person experiencing or reasonably suspected of experiencing an overdose.

**P10** (3) A person who is at risk of an overdose or any person in a position to assist a person at risk of an overdose may possess an opioid antagonist and subsequently dispense or distribute an opioid
antagonist to a person at risk of an overdose or to any other person in a position to assist a person at risk of an overdose.

**P11** (d) A licensed health care provider who acts with reasonable care shall not be subject to professional review or subject to criminal prosecution for issuing a prescription or order or for possessing, administering, or distributing an opioid antagonist pursuant to subdivision (b) or (c), or for liability in a civil action for any injuries or damages relating to or resulting from the acts or omissions of any person who administers the opioid antagonist in good faith and not for compensation pursuant to this section.

**P12** (e) (1) Notwithstanding any other law, a person who possesses or distributes an opioid antagonist for the purposes
specified in subdivision (b) or (c) shall not be subject to professional review or be subject to criminal prosecution for their possession or distribution.

**P13** (2) Consistent with Section 1799.102 of the Health and Safety Code, any person who administers an opioid antagonist, in good faith and not for compensation, to a person who is experiencing or is suspected of experiencing an overdose is not liable for civil damages resulting from any act or omission relating to such administration, other than an act or omission constituting gross negligence or willful or wanton misconduct.
-/

/-!
## Choices made where the text is open

- (e)(1) covers "a person" who possesses or distributes. I let it cover a provider too, so a provider who lacked reasonable care is still shielded for possessing or distributing. Is that intended?
- (d) covers a provider "administering" under (b) or (c). I gave a provider criminal shielding for administering only under (d), with reasonable care. Non-providers who administer get no criminal shield from this section. Is that right?
- (d) civil shield has no gross negligence exception, but (e)(2) does. I applied the exception only to administrators under (e)(2). Should it also limit (d)?
- (d) civil shield: I required that an administration occurred, and that the administrator acted in good faith and not for compensation. I did not require the recipient to be at overdose risk for (d).
- The "opioid overdose prevention and treatment training program" definition is not used by any operative rule, so it is not modelled.
- The header has no field for whether the provider is "authorized by law to prescribe" apart from isAuthorizedProvider, and none for the (b) recipient type (person at risk, family, friend). I did not model the recipient type.
- Whether a provider who possesses/distributes without reasonable care is still shielded from review/prosecution by P12 ("a person who possesses or distributes ... for the purposes specified in (b) or (c)").
- Whether a non-provider who administers is shielded from criminal prosecution/professional review for their possession under P12.
- Whether a provider's P11 civil shield is lost when the administrator's act amounted to gross negligence, or when the recipient was not experiencing an overdose.
-/

/-!
## Points a checker marked as unclear or missing

- protectedFromCivilLiability for a provider requires forPurposeOfBorC. The phrase 'pursuant to subdivision (b) or (c)' in P11 may attach only to the professional-review/criminal limb. Requiring it for the civil limb is a fair reading.
- when a provider is the administrator (act = administer), the code applies only the P13 test (overdose recipient, no gross negligence). It does not also apply P11's civil limb, which has no gross-negligence exception. P11 is aimed at the acts of 'any person who administers', which could include the provider. A provider acting with reasonable care will rarely be grossly negligent, so this choice is defensible.
- P12 shields anyone who possesses or distributes for (b)/(c) purposes, with no reasonable-care condition, and the code applies that to providers too. This is a fair reading of 'a person'.
- P11 protects 'a licensed health care provider who acts with reasonable care'. Its civil-liability limb (no liability for injuries caused by a good-faith, uncompensated administrator) does not say the provider must be authorized to prescribe. The only field is isAuthorizedProvider, which combines 'licensed' with 'authorized to prescribe', so a licensed provider who is not authorized to prescribe cannot be described.
-/

namespace CaliforniaLaw.CIV.S1714_22

/-- What the person being asked about did regarding an opioid antagonist. -/
inductive Act where
  /-- Issued a prescription or order, incl. standing orders (P07-P09, P11). -/
  | prescribeOrOrder
  /-- Dispensed, distributed or possessed it (P07, P10, P11, P12). -/
  | possessOrDistribute
  /-- This person administered it (then the administration fields below describe this person) (P09, P13). -/
  | administer
  deriving DecidableEq, Repr

/-- One person's act involving an opioid antagonist. The "person asked about" does `act`. If that act is not `administer`, any administration was done by someone else, described by the administration fields. -/
structure Case where
  /-- The person asked about is a licensed health care provider authorized by law to prescribe an opioid antagonist (P07). -/
  isAuthorizedProvider : Bool := false
  /-- What the person asked about did. -/
  act : Act := .possessOrDistribute
  /-- The act was for the purposes specified in subdivision (b) or (c) (P11, P12). -/
  forPurposeOfBorC : Bool := true
  /-- The provider acted with reasonable care (P07, P11). -/
  reasonableCare : Bool := true
  /-- The drug is naloxone or another FDA-approved opioid antagonist for opioid overdose treatment (P02). -/
  isApprovedAntagonist : Bool := true
  /-- An administration of the antagonist occurred (by the person asked about if act is administer, otherwise by someone else) (P11, P13). -/
  administrationOccurred : Bool := false
  /-- The person who administered did so to a person experiencing or suspected of experiencing an overdose (P13). -/
  recipientExperiencingOrSuspectedOverdose : Bool := true
  /-- The administrator acted in good faith (P11, P13). -/
  administratorGoodFaith : Bool := true
  /-- The administrator acted for compensation (P11, P13). -/
  administratorCompensated : Bool := false
  /-- The administrator's act or omission amounted to gross negligence or willful or wanton misconduct (P13). -/
  grossNegligenceOrWillful : Bool := false
  deriving DecidableEq, Repr

-- Helper for (d): a provider authorized to prescribe, acting with reasonable care, pursuant to (b) or (c).
-- "A licensed health care provider who acts with reasonable care shall not be subject to ..."
def providerWithCare (c : Case) : Bool :=
  c.isAuthorizedProvider && c.reasonableCare && c.forPurposeOfBorC && c.isApprovedAntagonist

/-- Whether the person asked about is shielded from professional review and criminal prosecution for the act (P11, P12). Does not cover civil liability. -/
-- (d): "A licensed health care provider who acts with reasonable care shall not be subject to professional review or subject to criminal prosecution for issuing a prescription or order or for possessing, administering, or distributing an opioid antagonist pursuant to subdivision (b) or (c)"
-- (e)(1): "Notwithstanding any other law, a person who possesses or distributes an opioid antagonist for the purposes specified in subdivision (b) or (c) shall not be subject to professional review or be subject to criminal prosecution"
-- Reading chosen: (e)(1) says "a person", so it covers a provider too, and needs no reasonable care.
-- Administering by a non-provider has no criminal shield in this section.
def protectedFromCriminalAndProfessionalReview (c : Case) : Bool :=
  match c.act with
  | Act.prescribeOrOrder => providerWithCare c
  | Act.possessOrDistribute => c.forPurposeOfBorC && c.isApprovedAntagonist
  | Act.administer => providerWithCare c

/-- Whether the person asked about is not liable for civil damages from the administration (P11, P13): for an administrator, P13; for a provider, for the administrator's acts. Does not cover criminal or professional review. -/
-- (e)(2): "any person who administers an opioid antagonist, in good faith and not for compensation, to a person who is experiencing or is suspected of experiencing an overdose is not liable for civil damages ..., other than an act or omission constituting gross negligence or willful or wanton misconduct."
-- (d): a provider acting with reasonable care shall not be "liable in a civil action for any injuries or damages relating to or resulting from the acts or omissions of any person who administers the opioid antagonist in good faith and not for compensation"
-- Reading chosen: (d) has no gross negligence exception, so none is applied for the provider.
def protectedFromCivilLiability (c : Case) : Bool :=
  match c.act with
  | Act.administer =>
      c.isApprovedAntagonist && c.administrationOccurred &&
      c.recipientExperiencingOrSuspectedOverdose && c.administratorGoodFaith &&
      !c.administratorCompensated && !c.grossNegligenceOrWillful
  | _ =>
      providerWithCare c && c.administrationOccurred &&
      c.administratorGoodFaith && !c.administratorCompensated

#guard protectedFromCriminalAndProfessionalReview { isAuthorizedProvider := true, act := .prescribeOrOrder } = true
#guard protectedFromCriminalAndProfessionalReview { isAuthorizedProvider := true, act := .prescribeOrOrder, reasonableCare := false } = false
#guard protectedFromCriminalAndProfessionalReview { isAuthorizedProvider := false, act := .prescribeOrOrder } = false
#guard protectedFromCriminalAndProfessionalReview { act := .possessOrDistribute } = true
#guard protectedFromCriminalAndProfessionalReview { act := .possessOrDistribute, forPurposeOfBorC := false } = false
#guard protectedFromCriminalAndProfessionalReview { act := .administer } = false
#guard protectedFromCriminalAndProfessionalReview { isAuthorizedProvider := true, act := .administer } = true
#guard protectedFromCivilLiability { act := .administer, administrationOccurred := true } = true
#guard protectedFromCivilLiability { act := .administer, administrationOccurred := true, administratorCompensated := true } = false
#guard protectedFromCivilLiability { act := .administer, administrationOccurred := true, grossNegligenceOrWillful := true } = false
#guard protectedFromCivilLiability { act := .administer, administrationOccurred := true, administratorGoodFaith := false } = false
#guard protectedFromCivilLiability { isAuthorizedProvider := true, act := .prescribeOrOrder, administrationOccurred := true } = true
#guard protectedFromCivilLiability { isAuthorizedProvider := true, act := .prescribeOrOrder, administrationOccurred := true, reasonableCare := false } = false
#guard protectedFromCivilLiability { act := .possessOrDistribute, administrationOccurred := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- provider prescribes with care (P07 P11): provider with reasonable care not subject to review or prosecution
#guard (protectedFromCriminalAndProfessionalReview {isAuthorizedProvider := true, act := Act.prescribeOrOrder} == true)

-- provider prescribes without care (P11): P11 requires reasonable care; P12 covers only possession/distribution
#guard (protectedFromCriminalAndProfessionalReview {isAuthorizedProvider := true, act := Act.prescribeOrOrder, reasonableCare := false} == false)

-- provider prescribes outside (b)/(c) (P11): must be pursuant to (b) or (c)
#guard (protectedFromCriminalAndProfessionalReview {isAuthorizedProvider := true, act := Act.prescribeOrOrder, forPurposeOfBorC := false} == false)

-- layperson possesses for (b)/(c) (P12): any person possessing for (b)/(c) purposes
#guard (protectedFromCriminalAndProfessionalReview {act := Act.possessOrDistribute} == true)

-- layperson possesses for other purpose (P12): protection limited to (b)/(c) purposes
#guard (protectedFromCriminalAndProfessionalReview {act := Act.possessOrDistribute, forPurposeOfBorC := false} == false)

-- provider administers with care (P11): P11 covers administering by provider with reasonable care
#guard (protectedFromCriminalAndProfessionalReview {isAuthorizedProvider := true, act := Act.administer, administrationOccurred := true} == true)

-- layperson issues order (P11 P12): only authorized providers protected for orders
#guard (protectedFromCriminalAndProfessionalReview {act := Act.prescribeOrOrder} == false)

-- layperson possesses unapproved drug (P02 P12): not an opioid antagonist as defined
#guard (protectedFromCriminalAndProfessionalReview {act := Act.possessOrDistribute, isApprovedAntagonist := false} == false)

-- provider prescribes unapproved drug (P02 P11): not an opioid antagonist as defined
#guard (protectedFromCriminalAndProfessionalReview {isAuthorizedProvider := true, act := Act.prescribeOrOrder, isApprovedAntagonist := false} == false)

-- good-faith unpaid administrator (P13): good faith, not for compensation, to overdose victim
#guard (protectedFromCivilLiability {act := Act.administer, administrationOccurred := true} == true)

-- paid administrator (P13): must be not for compensation
#guard (protectedFromCivilLiability {act := Act.administer, administrationOccurred := true, administratorCompensated := true} == false)

-- bad-faith administrator (P13): must be good faith
#guard (protectedFromCivilLiability {act := Act.administer, administrationOccurred := true, administratorGoodFaith := false} == false)

-- grossly negligent administrator (P13): gross negligence excepted
#guard (protectedFromCivilLiability {act := Act.administer, administrationOccurred := true, grossNegligenceOrWillful := true} == false)

-- recipient not in overdose (P13): must be given to person experiencing or suspected of overdose
#guard (protectedFromCivilLiability {act := Act.administer, administrationOccurred := true, recipientExperiencingOrSuspectedOverdose := false} == false)

-- administrator, unapproved drug (P02 P13): not an opioid antagonist as defined
#guard (protectedFromCivilLiability {act := Act.administer, administrationOccurred := true, isApprovedAntagonist := false} == false)

-- provider, other person administers in good faith (P11): provider with care not liable for good-faith unpaid administrator's acts
#guard (protectedFromCivilLiability {isAuthorizedProvider := true, act := Act.prescribeOrOrder, administrationOccurred := true} == true)

-- provider, administrator paid (P11): P11 shield only for unpaid administration
#guard (protectedFromCivilLiability {isAuthorizedProvider := true, act := Act.prescribeOrOrder, administrationOccurred := true, administratorCompensated := true} == false)

-- provider without care (P11): P11 requires reasonable care
#guard (protectedFromCivilLiability {isAuthorizedProvider := true, act := Act.prescribeOrOrder, administrationOccurred := true, reasonableCare := false} == false)

-- lay distributor, someone else administers (P11 P13): civil shield for others' acts only for providers
#guard (protectedFromCivilLiability {act := Act.possessOrDistribute, administrationOccurred := true} == false)

-- provider administers in good faith (P13): P13 covers any person administering
#guard (protectedFromCivilLiability {isAuthorizedProvider := true, act := Act.administer, administrationOccurred := true} == true)

end CaliforniaLaw.CIV.S1714_22
