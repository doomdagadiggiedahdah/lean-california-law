/-!
# Civil Code § 1714.23

Status: **passed**

## The law

Stats. 2016, Ch. 374, Sec. 2 (AB 1386, 2015-16 session). In force from 2017-01-01.

**P01** (a) For purposes of this section, the following definitions shall apply:

**P02** (1) “Anaphylaxis” means a potentially life-threatening hypersensitivity or allergic reaction to a substance.

**P03** (A) Symptoms of anaphylaxis may include shortness of breath, wheezing, difficulty breathing,
difficulty talking or swallowing, hives, itching, swelling, shock, or asthma.

**P04** (B) Causes of anaphylaxis may include, but are not limited to, insect stings or bites, foods, drugs, and other allergens, as well as idiopathic or exercise-induced anaphylaxis.

**P05** (2) “Epinephrine auto-injector” means a disposable delivery device designed for the automatic injection of a premeasured dose of epinephrine into the human body to prevent or treat a life-threatening allergic reaction.

**P06** (b) (1) Any person described in subdivision (b) of Section 1797.197a of the Health and Safety Code who administers an epinephrine auto-injector, in good faith and not for compensation, to another person who appears to be experiencing anaphylaxis at the scene of an emergency situation is not liable for any civil damages resulting
from his or her acts or omissions in administering the epinephrine auto-injector, if that person has complied with the requirements and standards of Section 1797.197a of the Health and Safety Code.

**P07** (2) (A) An authorized entity shall not be liable for any civil damages resulting from any act or omission other than an act or omission constituting gross negligence or willful or wanton misconduct connected to the administration of an epinephrine auto-injector by any one of its employees, volunteers, or agents who is a lay rescuer, as defined by paragraph (4) of subdivision (a) of Section 1797.197a of the Health and Safety Code, if the entity has complied with all applicable requirements of Section 1797.197a of the Health and Safety Code.

**P08** (B) The failure of an authorized entity to possess or administer an epinephrine auto-injector shall not result in civil
liability.

**P09** (3) This subdivision does not affect any other immunity or defense that is available under law.

**P10** (c) The protection specified in paragraph (1) of subdivision (b) shall not apply in a case of personal injury or wrongful death that results from the gross negligence or willful or wanton misconduct of the person who renders emergency care treatment by the use of an epinephrine auto-injector.

**P11** (d) Nothing in this section relieves a manufacturer, designer, developer, distributor, or supplier of an epinephrine auto-injector of liability under any other applicable law.

**P12** (e) An authorizing physician and surgeon is not subject to professional review, liable in a civil action, or subject to criminal prosecution for the issuance of a prescription or order
in accordance with Section 1797.197a of the Health and Safety Code unless the physician and surgeon’s issuance of the prescription or order constitutes gross negligence or willful or malicious conduct.
-/

/-!
## Choices made where the text is open

- P12 says "willful or malicious conduct" while P07 and P10 say "willful or wanton misconduct". The header has one combined field; I treated them as the same exception. Do they differ?
- P08 (entity failure to possess or administer): I made it immune whatever the entity's compliance or conduct. Should compliance with 1797.197a also be required?
- P10 removes the rescuer's protection only for gross negligence or willful or wanton misconduct "of the person who renders emergency care"; I applied it only to the rescuer's P06 protection, as written.
- P07 limits the entity's gross negligence exception to acts "connected to the administration" by a lay rescuer. If the administrator was not a lay rescuer I returned no protection from this section (other law may still apply under P09).
- The header has no fact on whether the rescuer is "a person described in" Health and Safety Code 1797.197a(b); I assumed the rescuer party means that.
- Whether an authorized entity's failure-to-possess-or-administer immunity (P08) survives gross negligence or willful misconduct.
- Whether P10's gross-negligence carve-out for rescuers reaches harms other than personal injury or wrongful death.
-/

/-!
## Points a checker marked as unclear or missing

- one flag covers both 'willful or wanton' (P07, P10) and 'willful or malicious' (P12). The doc comment tells the caller to apply the right test for each party.
- P10 removes the rescuer's protection only 'in a case of personal injury or wrongful death' caused by gross negligence or willful/wanton misconduct. There is no fact for the type of harm, and the code removes immunity for any grossly negligent act. If gross negligence caused only other damage (for example, property damage), the text would keep the P06 immunity, but the code would not.
- P09 (other immunities kept) and P11 (manufacturer liability) are not modelled. They do not change the immunity computed by this section.
-/

namespace CaliforniaLaw.CIV.S1714_23

/-- Who is being asked about (P06-P12). -/
inductive Party where
  /-- A person described in Health and Safety Code 1797.197a(b) who administers the injector (P06). -/
  | rescuer
  /-- An authorized entity (P07, P08). -/
  | authorizedEntity
  /-- An authorizing physician and surgeon (P12). -/
  | authorizingPhysician
  deriving DecidableEq, Repr

/-- Facts about an epinephrine auto-injector situation (P06-P12). -/
structure Case where
  /-- The party asked about. -/
  party : Party := .rescuer
  /-- Rescuer: administered in good faith (P06). -/
  inGoodFaith : Bool := true
  /-- Rescuer: acted for compensation (P06). -/
  forCompensation : Bool := false
  /-- Rescuer: the person appeared to be experiencing anaphylaxis at the scene of an emergency (P06). -/
  anaphylaxisAtEmergencyScene : Bool := true
  /-- Rescuer or entity: complied with the requirements and standards of Health and Safety Code 1797.197a (P06, P07). -/
  compliedWith1797_197a : Bool := true
  /-- Entity: the administering employee, volunteer, or agent was a lay rescuer (P07). -/
  administeredByLayRescuer : Bool := true
  /-- Entity: the claim is only that it failed to possess or administer an auto-injector (P08). -/
  claimIsFailureToPossessOrAdminister : Bool := false
  /-- The act or omission was gross negligence or willful or wanton misconduct (for physician: or willful or malicious conduct) (P07, P10, P12). -/
  grossNegligenceOrWillfulMisconduct : Bool := false
  /-- Physician: the claim is over issuing a prescription or order in accordance with Section 1797.197a (P12). -/
  prescriptionIssuedUnder1797_197a : Bool := true
  deriving DecidableEq, Repr

/-- True if the party is protected from civil damages by this section for the described conduct (P06-P08, P10, P12). Does NOT cover other immunities (P09) or manufacturers' liability (P11). -/
-- Rescuer (P06): "is not liable for any civil damages ... if that person has complied
-- with the requirements and standards of Section 1797.197a", given good faith, no
-- compensation, and an apparent anaphylaxis at an emergency scene.
-- P10: "The protection ... shall not apply ... [to] gross negligence or willful or wanton misconduct".
-- Entity (P07): "shall not be liable for any civil damages resulting from any act or
-- omission other than an act or omission constituting gross negligence or willful or
-- wanton misconduct ... by ... a lay rescuer ... if the entity has complied with all
-- applicable requirements".
-- Entity (P08): "The failure of an authorized entity to possess or administer an
-- epinephrine auto-injector shall not result in civil liability." Read as unconditional.
-- Physician (P12): "is not ... liable in a civil action ... unless ... gross negligence
-- or willful or malicious conduct."
def immuneFromCivilDamages (c : Case) : Bool :=
  match c.party with
  | .rescuer =>
      c.inGoodFaith && !c.forCompensation && c.anaphylaxisAtEmergencyScene
        && c.compliedWith1797_197a && !c.grossNegligenceOrWillfulMisconduct
  | .authorizedEntity =>
      c.claimIsFailureToPossessOrAdminister
        || (c.administeredByLayRescuer && c.compliedWith1797_197a
            && !c.grossNegligenceOrWillfulMisconduct)
  | .authorizingPhysician =>
      c.prescriptionIssuedUnder1797_197a && !c.grossNegligenceOrWillfulMisconduct

/-- True if the authorizing physician is also free from professional review and criminal prosecution for the prescription or order (P12); false for other parties. -/
-- P12: "is not subject to professional review, ... or subject to criminal prosecution
-- for the issuance of a prescription or order in accordance with Section 1797.197a
-- unless ... gross negligence or willful or malicious conduct."
def immuneFromReviewAndProsecution (c : Case) : Bool :=
  match c.party with
  | .authorizingPhysician =>
      c.prescriptionIssuedUnder1797_197a && !c.grossNegligenceOrWillfulMisconduct
  | _ => false

#guard immuneFromCivilDamages {} == true
#guard immuneFromCivilDamages { forCompensation := true } == false
#guard immuneFromCivilDamages { inGoodFaith := false } == false
#guard immuneFromCivilDamages { anaphylaxisAtEmergencyScene := false } == false
#guard immuneFromCivilDamages { compliedWith1797_197a := false } == false
#guard immuneFromCivilDamages { grossNegligenceOrWillfulMisconduct := true } == false
#guard immuneFromCivilDamages { party := .authorizedEntity } == true
#guard immuneFromCivilDamages { party := .authorizedEntity, grossNegligenceOrWillfulMisconduct := true } == false
#guard immuneFromCivilDamages { party := .authorizedEntity, administeredByLayRescuer := false } == false
#guard immuneFromCivilDamages { party := .authorizedEntity, compliedWith1797_197a := false } == false
#guard immuneFromCivilDamages { party := .authorizedEntity, claimIsFailureToPossessOrAdminister := true, compliedWith1797_197a := false, grossNegligenceOrWillfulMisconduct := true } == true
#guard immuneFromCivilDamages { party := .authorizingPhysician } == true
#guard immuneFromCivilDamages { party := .authorizingPhysician, grossNegligenceOrWillfulMisconduct := true } == false
#guard immuneFromCivilDamages { party := .authorizingPhysician, prescriptionIssuedUnder1797_197a := false } == false
#guard immuneFromReviewAndProsecution { party := .authorizingPhysician } == true
#guard immuneFromReviewAndProsecution { party := .authorizingPhysician, grossNegligenceOrWillfulMisconduct := true } == false
#guard immuneFromReviewAndProsecution {} == false
#guard immuneFromReviewAndProsecution { party := .authorizedEntity } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- rescuer, all conditions met (P06): good faith, no compensation, emergency, complied
#guard (immuneFromCivilDamages {party := Party.rescuer} == true)

-- rescuer not in good faith (P06): good faith required
#guard (immuneFromCivilDamages {party := Party.rescuer, inGoodFaith := false} == false)

-- rescuer for compensation (P06): not for compensation
#guard (immuneFromCivilDamages {party := Party.rescuer, forCompensation := true} == false)

-- rescuer, no apparent anaphylaxis at emergency (P06): required
#guard (immuneFromCivilDamages {party := Party.rescuer, anaphylaxisAtEmergencyScene := false} == false)

-- rescuer did not comply (P06): compliance required
#guard (immuneFromCivilDamages {party := Party.rescuer, compliedWith1797_197a := false} == false)

-- rescuer gross negligence (P06 P10): protection does not apply to gross negligence
#guard (immuneFromCivilDamages {party := Party.rescuer, grossNegligenceOrWillfulMisconduct := true} == false)

-- entity, compliant, lay rescuer (P07): entity not liable
#guard (immuneFromCivilDamages {party := Party.authorizedEntity} == true)

-- entity, gross negligence (P07): other than gross negligence
#guard (immuneFromCivilDamages {party := Party.authorizedEntity, grossNegligenceOrWillfulMisconduct := true} == false)

-- entity not compliant (P07): compliance required
#guard (immuneFromCivilDamages {party := Party.authorizedEntity, compliedWith1797_197a := false} == false)

-- entity, not lay rescuer (P07): lay rescuer administration required
#guard (immuneFromCivilDamages {party := Party.authorizedEntity, administeredByLayRescuer := false} == false)

-- entity failure to possess, noncompliant (P08): failure to possess or administer shall not result in liability
#guard (immuneFromCivilDamages {party := Party.authorizedEntity, claimIsFailureToPossessOrAdminister := true, compliedWith1797_197a := false, administeredByLayRescuer := false} == true)

-- entity failure to possess, compliant (P08): no liability
#guard (immuneFromCivilDamages {party := Party.authorizedEntity, claimIsFailureToPossessOrAdminister := true} == true)

-- physician, prescription under 1797.197a (P12): not liable in civil action
#guard (immuneFromCivilDamages {party := Party.authorizingPhysician} == true)

-- physician gross negligence (P12): unless gross negligence
#guard (immuneFromCivilDamages {party := Party.authorizingPhysician, grossNegligenceOrWillfulMisconduct := true} == false)

-- physician prescription not per 1797.197a (P12): only prescriptions in accordance
#guard (immuneFromCivilDamages {party := Party.authorizingPhysician, prescriptionIssuedUnder1797_197a := false} == false)

-- physician review/prosecution immunity (P12): not subject to review or prosecution
#guard (immuneFromReviewAndProsecution {party := Party.authorizingPhysician} == true)

-- physician review immunity lost on gross negligence (P12): unless gross negligence
#guard (immuneFromReviewAndProsecution {party := Party.authorizingPhysician, grossNegligenceOrWillfulMisconduct := true} == false)

-- physician review immunity, not per 1797.197a (P12): only prescriptions in accordance
#guard (immuneFromReviewAndProsecution {party := Party.authorizingPhysician, prescriptionIssuedUnder1797_197a := false} == false)

-- rescuer has no review/prosecution immunity (P12): physicians only
#guard (immuneFromReviewAndProsecution {party := Party.rescuer} == false)

-- entity has no review/prosecution immunity (P12): physicians only
#guard (immuneFromReviewAndProsecution {party := Party.authorizedEntity} == false)

end CaliforniaLaw.CIV.S1714_23
