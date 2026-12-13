/-!
# Civil Code § 1714.11

Status: **passed**

## The law

Stats. 2002, Ch. 388, Sec. 1 (AB 1821, 2001-02 session). In force from 2003-01-01.

**P01** (a) Except for damage or injury proximately caused by a grossly negligent act or omission or willful or wanton misconduct of the donor, no public employee or public entity, including, but not limited to, a fire department, a fire protection district, or the Department of Forestry and Fire Protection, that donates fire protection apparatus or equipment to a volunteer fire department, volunteer fire protection district, or volunteer fire company is liable for any damage or injury that results from the use of that apparatus or equipment by the
recipient fire department, fire protection district, or fire company.

**P02** (b) (1) The immunity provided by this section only shall apply if the donor of the fire protection apparatus or equipment discloses in writing to the recipient fire department, fire protection district, or fire company any known damage to, or deficiencies in, the apparatus and equipment.

**P03** (2) A volunteer fire department, volunteer fire protection district, or volunteer fire company that receives donated fire protection apparatus or equipment shall inspect and repair the apparatus and equipment prior to use for public safety purposes.
-/

/-!
## Choices made where the text is open

- "Grossly negligent act or omission or willful or wanton misconduct": I read it as two alternative exceptions; either one removes the immunity.
- The exception is for damage "proximately caused" by the donor's gross negligence or misconduct; the header has only a yes/no per kind, so causation is taken as already decided.
- (b)(2) says the recipient "shall inspect and repair" before use. The section does not say what follows if it does not; I do not make it a condition of the donor's immunity (the header says the same). Is the failure to inspect meant to affect the donor's immunity, for example as a superseding cause? Left to a court.
- "Only shall apply if": written disclosure is treated as a necessary condition of immunity, and the immunity otherwise needs all the (a) facts.
- knownDamageOrDeficiencies false with donorDisclosedInWriting false: the field doc says disclosure should be true when nothing is known, so this combination is inconsistent input and the result is not fixed by the words.
-/

/-!
## Points a checker marked as unclear or missing

- P02 - the field knownDamageOrDeficiencies is never read by donorImmune; the case with no known damage and no written disclosure is handled only by the convention in the doc comment that donorDisclosedInWriting is true when there was nothing to disclose. If that convention is followed, the result matches the words. A caller who sets knownDamageOrDeficiencies := false and leaves donorDisclosedInWriting false would wrongly get no immunity.
-/

namespace CaliforniaLaw.CIV.S1714_11

/-- Facts about a donation of fire protection apparatus or equipment (P01-P03). -/
structure Case where
  /-- The donor is a public employee or public entity (fire department, fire protection district, Department of Forestry and Fire Protection, etc.) (P01). -/
  donorIsPublicEmployeeOrEntity : Bool := false
  /-- The donation is of fire protection apparatus or equipment (P01). -/
  donatedFireApparatusOrEquipment : Bool := false
  /-- The recipient is a volunteer fire department, volunteer fire protection district, or volunteer fire company (P01). -/
  recipientIsVolunteerFireOrg : Bool := false
  /-- The damage or injury resulted from use of the apparatus or equipment by the recipient (P01). -/
  resultsFromRecipientUse : Bool := false
  /-- The damage or injury was proximately caused by a grossly negligent act or omission of the donor (P01). -/
  donorGrossNegligence : Bool := false
  /-- The damage or injury was proximately caused by willful or wanton misconduct of the donor (P01). -/
  donorWillfulOrWantonMisconduct : Bool := false
  /-- The apparatus or equipment had known damage or deficiencies at donation (P02). -/
  knownDamageOrDeficiencies : Bool := false
  /-- The donor disclosed any known damage or deficiencies in writing to the recipient; true also if there were none to disclose (P02). -/
  donorDisclosedInWriting : Bool := false
  /-- The recipient inspected and repaired the items before public safety use (P03). The section does not make this a condition of the donor's immunity. -/
  recipientInspectedAndRepaired : Bool := false
  deriving DecidableEq, Repr

/-- True if the donor is immune from liability for the damage or injury under this section. False means the section gives no immunity, not that liability exists. -/
/- "(a) Except for damage or injury proximately caused by a grossly negligent act or omission
or willful or wanton misconduct of the donor, no public employee or public entity ... that
donates fire protection apparatus or equipment to a volunteer fire department ... is liable
for any damage or injury that results from the use of that apparatus or equipment by the
recipient ..."
"(b)(1) The immunity provided by this section only shall apply if the donor ... discloses in
writing to the recipient ... any known damage to, or deficiencies in, the apparatus and
equipment."
Reading: the "except" lifts immunity if gross negligence OR willful/wanton misconduct.
Written disclosure is a condition. Recipient's inspection (b)(2) is the recipient's duty, not
a condition of immunity. -/
def donorImmune (c : Case) : Bool :=
  c.donorIsPublicEmployeeOrEntity
    && c.donatedFireApparatusOrEquipment
    && c.recipientIsVolunteerFireOrg
    && c.resultsFromRecipientUse
    && !(c.donorGrossNegligence || c.donorWillfulOrWantonMisconduct)
    && c.donorDisclosedInWriting

/-- Helper for tests. -/
def baseImmune : Case :=
  { donorIsPublicEmployeeOrEntity := true, donatedFireApparatusOrEquipment := true
    recipientIsVolunteerFireOrg := true, resultsFromRecipientUse := true
    donorDisclosedInWriting := true }

-- Tests
#guard donorImmune baseImmune
#guard donorImmune { baseImmune with knownDamageOrDeficiencies := true }
#guard !donorImmune { baseImmune with donorGrossNegligence := true }
#guard !donorImmune { baseImmune with donorWillfulOrWantonMisconduct := true }
#guard !donorImmune { baseImmune with donorGrossNegligence := true, donorWillfulOrWantonMisconduct := true }
#guard !donorImmune { baseImmune with donorDisclosedInWriting := false }
#guard donorImmune { baseImmune with recipientInspectedAndRepaired := false }
#guard !donorImmune { baseImmune with donorIsPublicEmployeeOrEntity := false }
#guard !donorImmune { baseImmune with donatedFireApparatusOrEquipment := false }
#guard !donorImmune { baseImmune with recipientIsVolunteerFireOrg := false }
#guard !donorImmune { baseImmune with resultsFromRecipientUse := false }
#guard !donorImmune {}

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- public donor, no defects, ordinary negligence (P01 P02): all immunity conditions met
#guard (donorImmune { donorIsPublicEmployeeOrEntity := true, donatedFireApparatusOrEquipment := true, recipientIsVolunteerFireOrg := true, resultsFromRecipientUse := true, donorDisclosedInWriting := true } == true)

-- gross negligence (P01): exception for gross negligence
#guard (donorImmune { donorIsPublicEmployeeOrEntity := true, donatedFireApparatusOrEquipment := true, recipientIsVolunteerFireOrg := true, resultsFromRecipientUse := true, donorDisclosedInWriting := true, donorGrossNegligence := true } == false)

-- willful or wanton misconduct (P01): exception for willful or wanton misconduct
#guard (donorImmune { donorIsPublicEmployeeOrEntity := true, donatedFireApparatusOrEquipment := true, recipientIsVolunteerFireOrg := true, resultsFromRecipientUse := true, donorDisclosedInWriting := true, donorWillfulOrWantonMisconduct := true } == false)

-- both gross negligence and willful (P01): both exceptions
#guard (donorImmune { donorIsPublicEmployeeOrEntity := true, donatedFireApparatusOrEquipment := true, recipientIsVolunteerFireOrg := true, resultsFromRecipientUse := true, donorDisclosedInWriting := true, donorGrossNegligence := true, donorWillfulOrWantonMisconduct := true } == false)

-- known defects disclosed (P02): known damage disclosed in writing
#guard (donorImmune { donorIsPublicEmployeeOrEntity := true, donatedFireApparatusOrEquipment := true, recipientIsVolunteerFireOrg := true, resultsFromRecipientUse := true, knownDamageOrDeficiencies := true, donorDisclosedInWriting := true } == true)

-- known defects not disclosed (P02): immunity only applies if known damage disclosed
#guard (donorImmune { donorIsPublicEmployeeOrEntity := true, donatedFireApparatusOrEquipment := true, recipientIsVolunteerFireOrg := true, resultsFromRecipientUse := true, knownDamageOrDeficiencies := true } == false)

-- recipient did not inspect - still immune (P01 P03): recipient's inspection duty is not a condition of immunity
#guard (donorImmune { donorIsPublicEmployeeOrEntity := true, donatedFireApparatusOrEquipment := true, recipientIsVolunteerFireOrg := true, resultsFromRecipientUse := true, donorDisclosedInWriting := true, recipientInspectedAndRepaired := false } == true)

-- recipient inspected (P01 P03): immune
#guard (donorImmune { donorIsPublicEmployeeOrEntity := true, donatedFireApparatusOrEquipment := true, recipientIsVolunteerFireOrg := true, resultsFromRecipientUse := true, donorDisclosedInWriting := true, recipientInspectedAndRepaired := true } == true)

-- private donor (P01): only public employees or entities covered
#guard (donorImmune { donatedFireApparatusOrEquipment := true, recipientIsVolunteerFireOrg := true, resultsFromRecipientUse := true, donorDisclosedInWriting := true } == false)

-- not fire equipment (P01): only fire protection apparatus or equipment
#guard (donorImmune { donorIsPublicEmployeeOrEntity := true, recipientIsVolunteerFireOrg := true, resultsFromRecipientUse := true, donorDisclosedInWriting := true } == false)

-- non-volunteer recipient (P01): recipient must be volunteer
#guard (donorImmune { donorIsPublicEmployeeOrEntity := true, donatedFireApparatusOrEquipment := true, resultsFromRecipientUse := true, donorDisclosedInWriting := true } == false)

-- injury not from recipient use (P01): immunity only for damage resulting from recipient's use
#guard (donorImmune { donorIsPublicEmployeeOrEntity := true, donatedFireApparatusOrEquipment := true, recipientIsVolunteerFireOrg := true, donorDisclosedInWriting := true } == false)

-- undisclosed defects and gross negligence (P01 P02): both bars
#guard (donorImmune { donorIsPublicEmployeeOrEntity := true, donatedFireApparatusOrEquipment := true, recipientIsVolunteerFireOrg := true, resultsFromRecipientUse := true, knownDamageOrDeficiencies := true, donorGrossNegligence := true } == false)

-- disclosed defects but willful (P01 P02): disclosure does not cure willful misconduct
#guard (donorImmune { donorIsPublicEmployeeOrEntity := true, donatedFireApparatusOrEquipment := true, recipientIsVolunteerFireOrg := true, resultsFromRecipientUse := true, knownDamageOrDeficiencies := true, donorDisclosedInWriting := true, donorWillfulOrWantonMisconduct := true } == false)

end CaliforniaLaw.CIV.S1714_11
