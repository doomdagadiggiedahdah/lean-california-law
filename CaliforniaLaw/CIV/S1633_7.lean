/-!
# Civil Code § 1633.7

Status: **passed**

## The law

Stats. 1999, Ch. 428, Sec. 1 (SB 820, 1999-00 session). In force from 2000-01-01.

**P01** (a) A record or signature may not be denied legal effect or enforceability solely because it is in electronic form.

**P02** (b) A contract may not be denied legal effect or enforceability solely because an electronic record was used in its formation.

**P03** (c) If a law requires a record to be in writing, an electronic record satisfies the law.

**P04** (d) If a law
requires a signature, an electronic signature satisfies the law.
-/

/-!
## Choices made where the text is open

- Whether an electronic record that has another ground for denial (fraud, say) still satisfies a writing requirement under (c): read as yes, since (c) and (d) have no "solely" qualifier.
- A contract formed with an electronic record is treated as satisfying no writing requirement itself, since (c) speaks only of records; a person may want to decide whether a contract can be a "record".
- The section does not define "electronic record" or "electronic signature"; the isElectronic fact is taken as given.
- A contract that is itself an electronic record offered to meet a writing requirement: P03 says "an electronic record satisfies the law", and whether a contract item counts as a record is not settled by the words.
-/

/-!
## Points a checker marked as unclear or missing

- P03 — a contract that a law requires to be in writing (e.g. one formed by an electronic record) gets satisfiesRequirement = false when modelled as Item.contract; the code treats only Item.record as a 'record'. A contract embodied in an electronic record can be modelled as Item.record, so this is a modelling choice, not a wrong answer.
-/

namespace CaliforniaLaw.CIV.S1633_7

/-- What kind of thing is being tested (P01, P02). -/
inductive Item where
  /-- A record (P01, P03). -/
  | record
  /-- A signature (P01, P04). -/
  | signature
  /-- A contract (P02). -/
  | contract
  deriving DecidableEq, Repr

/-- What another law requires of the item (P03, P04). -/
inductive Requirement where
  /-- No writing or signature requirement is being tested. -/
  | noRequirement
  /-- Another law requires a record to be in writing (P03). -/
  | writing
  /-- Another law requires a signature (P04). -/
  | signature
  deriving DecidableEq, Repr

/-- One electronic-versus-paper question under this section. -/
structure Case where
  /-- What is being tested (P01-P04). -/
  item : Item := Item.record
  /-- True if the record or signature is in electronic form (an electronic record or electronic signature), or, for a contract, an electronic record was used in its formation (P01, P02). False for paper, ink and the like. -/
  isElectronic : Bool := false
  /-- True if there is a ground for denying legal effect or enforceability other than electronic form (for example fraud). The section only bars denial "solely" because of electronic form (P01, P02). -/
  hasOtherGroundToDeny : Bool := false
  /-- Which requirement of another law the item is offered to satisfy (P03, P04). -/
  requirement : Requirement := Requirement.noRequirement
  deriving DecidableEq, Repr

/-- True when this section protects the item from denial of legal effect or enforceability because of electronic form: the item (record, signature, or contract formed using an electronic record) is electronic and has no other ground for denial (P01, P02). False if the item is not electronic (the section says nothing about it) or has another ground to deny. Does NOT cover whether the item meets a writing or signature requirement. -/
/- "(a) A record or signature may not be denied legal effect or enforceability solely because it
   is in electronic form. (b) A contract may not be denied legal effect or enforceability solely
   because an electronic record was used in its formation." -/
def protectedFromElectronicDenial (c : Case) : Bool :=
  c.isElectronic && !c.hasOtherGroundToDeny

/-- True when the section says the item satisfies the requirement of another law named in `requirement`: an electronic record satisfies a writing requirement (P03); an electronic signature satisfies a signature requirement (P04). Only a record can meet a writing requirement and only a signature can meet a signature requirement. False in every other case, including non-electronic items, contracts, and no requirement; false means this section does not make it satisfy the requirement, not that it fails. -/
/- "(c) If a law requires a record to be in writing, an electronic record satisfies the law.
   (d) If a law requires a signature, an electronic signature satisfies the law."
   Other grounds to deny do not matter here: (c) and (d) have no "solely". -/
def satisfiesRequirement (c : Case) : Bool :=
  c.isElectronic &&
    (match c.item, c.requirement with
     | Item.record, Requirement.writing => true
     | Item.signature, Requirement.signature => true
     | _, _ => false)

#guard protectedFromElectronicDenial { isElectronic := true } = true
#guard protectedFromElectronicDenial { isElectronic := false } = false
#guard protectedFromElectronicDenial { isElectronic := true, hasOtherGroundToDeny := true } = false
#guard protectedFromElectronicDenial { item := Item.contract, isElectronic := true } = true
#guard protectedFromElectronicDenial { item := Item.signature, isElectronic := true } = true
#guard protectedFromElectronicDenial { item := Item.contract, isElectronic := true, hasOtherGroundToDeny := true } = false
#guard satisfiesRequirement { item := Item.record, isElectronic := true, requirement := Requirement.writing } = true
#guard satisfiesRequirement { item := Item.record, isElectronic := false, requirement := Requirement.writing } = false
#guard satisfiesRequirement { item := Item.signature, isElectronic := true, requirement := Requirement.signature } = true
#guard satisfiesRequirement { item := Item.signature, isElectronic := true, requirement := Requirement.writing } = false
#guard satisfiesRequirement { item := Item.record, isElectronic := true, requirement := Requirement.signature } = false
#guard satisfiesRequirement { item := Item.contract, isElectronic := true, requirement := Requirement.writing } = false
#guard satisfiesRequirement { item := Item.record, isElectronic := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- electronic record protected (P01): record not denied effect solely because electronic
#guard (protectedFromElectronicDenial {item := Item.record, isElectronic := true} == true)

-- electronic signature protected (P01): signature not denied effect solely because electronic
#guard (protectedFromElectronicDenial {item := Item.signature, isElectronic := true} == true)

-- contract formed with electronic record protected (P02): contract not denied effect solely because electronic record used in formation
#guard (protectedFromElectronicDenial {item := Item.contract, isElectronic := true} == true)

-- paper record not covered (P01): section only speaks of electronic form
#guard (protectedFromElectronicDenial {item := Item.record, isElectronic := false} == false)

-- paper contract not covered (P02): no electronic record used in formation
#guard (protectedFromElectronicDenial {item := Item.contract, isElectronic := false} == false)

-- electronic record with other ground to deny (P01): bar applies only to denial solely because of electronic form
#guard (protectedFromElectronicDenial {item := Item.record, isElectronic := true, hasOtherGroundToDeny := true} == false)

-- electronic contract with other ground to deny (P02): solely
#guard (protectedFromElectronicDenial {item := Item.contract, isElectronic := true, hasOtherGroundToDeny := true} == false)

-- electronic signature with other ground (P01): solely
#guard (protectedFromElectronicDenial {item := Item.signature, isElectronic := true, hasOtherGroundToDeny := true} == false)

-- electronic record meets writing requirement (P03): electronic record satisfies writing law
#guard (satisfiesRequirement {item := Item.record, isElectronic := true, requirement := Requirement.writing} == true)

-- electronic signature meets signature requirement (P04): electronic signature satisfies signature law
#guard (satisfiesRequirement {item := Item.signature, isElectronic := true, requirement := Requirement.signature} == true)

-- paper record not made to satisfy by section (P03): P03 speaks only of electronic records
#guard (satisfiesRequirement {item := Item.record, isElectronic := false, requirement := Requirement.writing} == false)

-- ink signature not made to satisfy by section (P04): P04 speaks only of electronic signatures
#guard (satisfiesRequirement {item := Item.signature, isElectronic := false, requirement := Requirement.signature} == false)

-- electronic record vs signature requirement (P03 P04): only an electronic signature satisfies a signature requirement
#guard (satisfiesRequirement {item := Item.record, isElectronic := true, requirement := Requirement.signature} == false)

-- electronic signature vs writing requirement (P03 P04): only an electronic record satisfies a writing requirement
#guard (satisfiesRequirement {item := Item.signature, isElectronic := true, requirement := Requirement.writing} == false)

-- no requirement (P03): nothing to satisfy
#guard (satisfiesRequirement {item := Item.record, isElectronic := true, requirement := Requirement.noRequirement} == false)

-- electronic record with other ground still meets writing requirement (P03): P03 has no 'solely' condition
#guard (satisfiesRequirement {item := Item.record, isElectronic := true, hasOtherGroundToDeny := true, requirement := Requirement.writing} == true)

end CaliforniaLaw.CIV.S1633_7
