/-!
# Civil Code § 1569

Status: **passed**

## The law

Stats. 2016, Ch. 50, Sec. 11 (SB 1005, 2015-16 session). In force from 2017-01-01.

**P01** Duress consists in any of the following:

**P02** (a) Unlawful confinement of the person of the party, or of the spouse of such party, or of an ancestor, descendant, or adopted child of such party or spouse.

**P03** (b) Unlawful detention of the property of any such person.

**P04** (c) Confinement of such person, lawful in form, but fraudulently obtained, or fraudulently made unjustly harassing or oppressive.
-/

/-!
## Choices made where the text is open

- Whether "such person" in (c) reaches every person listed in (a) (spouse, ancestor, descendant, adopted child) or only the party; tests use party, spouse and descendant only, and a stranger case is omitted.
-/

namespace CaliforniaLaw.CIV.S1569

/-- How a person is related to the party claiming duress (P02). Ancestor, descendant and adopted child are of the party or the party's spouse. -/
inductive Relation where
  | party
  | spouse
  | ancestor
  | descendant
  | adoptedChild
  | other
  deriving DecidableEq, Repr

/-- Facts about alleged duress against a party to a contract (CIV 1569). -/
structure Case where
  /-- The person confined was unlawfully confined (P02). -/
  unlawfulConfinement : Bool := false
  /-- Relation of the unlawfully confined person to the party (P02). -/
  confinedRelation : Relation := Relation.other
  /-- Property of a covered person was unlawfully detained (P03). -/
  unlawfulDetentionOfProperty : Bool := false
  /-- Relation of the owner of the detained property to the party ("any such person") (P03). -/
  propertyOwnerRelation : Relation := Relation.other
  /-- A person was confined in a manner lawful in form (P04). -/
  lawfulFormConfinement : Bool := false
  /-- Relation of the person confined lawfully in form to the party (P04). -/
  lawfulConfinedRelation : Relation := Relation.other
  /-- That confinement was fraudulently obtained (P04). -/
  confinementFraudulentlyObtained : Bool := false
  /-- That confinement was fraudulently made unjustly harassing or oppressive (P04). -/
  confinementFraudulentlyMadeOppressive : Bool := false
  deriving DecidableEq, Repr

/-
"the party, or ... the spouse of such party, or ... an ancestor, descendant, or adopted child of
such party or spouse." Every relation except `other` is a covered person.
-/
def covered (r : Relation) : Bool :=
  match r with
  | Relation.party => true
  | Relation.spouse => true
  | Relation.ancestor => true
  | Relation.descendant => true
  | Relation.adoptedChild => true
  | Relation.other => false

/-- 1 if the facts amount to duress under (a), (b) or (c), else 0. Does NOT cover the effect of duress on a contract. (P01-P04) -/
/-
"Duress consists in any of the following: (a) Unlawful confinement of the person of the party, or of
the spouse of such party, or of an ancestor, descendant, or adopted child of such party or spouse.
(b) Unlawful detention of the property of any such person. (c) Confinement of such person, lawful in
form, but fraudulently obtained, or fraudulently made unjustly harassing or oppressive."
In (c) the "or" joins the two kinds of fraud: either one is enough.
-/
def isDuress (c : Case) : Nat :=
  if (c.unlawfulConfinement && covered c.confinedRelation) ||
     (c.unlawfulDetentionOfProperty && covered c.propertyOwnerRelation) ||
     (c.lawfulFormConfinement && covered c.lawfulConfinedRelation &&
      (c.confinementFraudulentlyObtained || c.confinementFraudulentlyMadeOppressive))
  then 1 else 0

#guard isDuress {} = 0
#guard isDuress { unlawfulConfinement := true, confinedRelation := Relation.party } = 1
#guard isDuress { unlawfulConfinement := true, confinedRelation := Relation.spouse } = 1
#guard isDuress { unlawfulConfinement := true, confinedRelation := Relation.adoptedChild } = 1
#guard isDuress { unlawfulConfinement := true, confinedRelation := Relation.other } = 0
#guard isDuress { unlawfulConfinement := false, confinedRelation := Relation.party } = 0
#guard isDuress { unlawfulDetentionOfProperty := true, propertyOwnerRelation := Relation.ancestor } = 1
#guard isDuress { unlawfulDetentionOfProperty := true, propertyOwnerRelation := Relation.other } = 0
#guard isDuress { lawfulFormConfinement := true, lawfulConfinedRelation := Relation.descendant, confinementFraudulentlyObtained := true } = 1
#guard isDuress { lawfulFormConfinement := true, lawfulConfinedRelation := Relation.descendant, confinementFraudulentlyMadeOppressive := true } = 1
#guard isDuress { lawfulFormConfinement := true, lawfulConfinedRelation := Relation.descendant } = 0
#guard isDuress { lawfulFormConfinement := true, lawfulConfinedRelation := Relation.other, confinementFraudulentlyObtained := true } = 0
#guard isDuress { lawfulFormConfinement := false, lawfulConfinedRelation := Relation.party, confinementFraudulentlyObtained := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no facts (P01): none of (a)-(c) present
#guard (isDuress {} == 0)

-- unlawful confinement of party (P02): (a) person of the party
#guard (isDuress {unlawfulConfinement := true, confinedRelation := Relation.party} == 1)

-- unlawful confinement of spouse (P02): (a) spouse of party
#guard (isDuress {unlawfulConfinement := true, confinedRelation := Relation.spouse} == 1)

-- unlawful confinement of ancestor (P02): (a) ancestor
#guard (isDuress {unlawfulConfinement := true, confinedRelation := Relation.ancestor} == 1)

-- unlawful confinement of descendant (P02): (a) descendant
#guard (isDuress {unlawfulConfinement := true, confinedRelation := Relation.descendant} == 1)

-- unlawful confinement of adopted child (P02): (a) adopted child
#guard (isDuress {unlawfulConfinement := true, confinedRelation := Relation.adoptedChild} == 1)

-- unlawful confinement of stranger (P02): not a listed person
#guard (isDuress {unlawfulConfinement := true, confinedRelation := Relation.other} == 0)

-- relation set but no confinement (P02): no confinement
#guard (isDuress {unlawfulConfinement := false, confinedRelation := Relation.party} == 0)

-- property of party detained (P03): (b)
#guard (isDuress {unlawfulDetentionOfProperty := true, propertyOwnerRelation := Relation.party} == 1)

-- property of spouse detained (P03): (b) any such person
#guard (isDuress {unlawfulDetentionOfProperty := true, propertyOwnerRelation := Relation.spouse} == 1)

-- property of ancestor detained (P03): (b) any such person
#guard (isDuress {unlawfulDetentionOfProperty := true, propertyOwnerRelation := Relation.ancestor} == 1)

-- property of stranger detained (P03): not such a person
#guard (isDuress {unlawfulDetentionOfProperty := true, propertyOwnerRelation := Relation.other} == 0)

-- lawful-form confinement no fraud (P04): (c) needs fraud
#guard (isDuress {lawfulFormConfinement := true, lawfulConfinedRelation := Relation.party} == 0)

-- lawful-form confinement fraudulently obtained (P04): (c) first branch
#guard (isDuress {lawfulFormConfinement := true, lawfulConfinedRelation := Relation.party, confinementFraudulentlyObtained := true} == 1)

-- lawful-form confinement made oppressive, spouse (P04): (c) second branch
#guard (isDuress {lawfulFormConfinement := true, lawfulConfinedRelation := Relation.spouse, confinementFraudulentlyMadeOppressive := true} == 1)

-- lawful-form confinement both fraud, descendant (P04): (c)
#guard (isDuress {lawfulFormConfinement := true, lawfulConfinedRelation := Relation.descendant, confinementFraudulentlyObtained := true, confinementFraudulentlyMadeOppressive := true} == 1)

-- fraud flags without lawful-form confinement (P04): no confinement
#guard (isDuress {lawfulConfinedRelation := Relation.party, confinementFraudulentlyObtained := true} == 0)

-- stranger confined then property of party detained (P02 P03): (b) alone suffices
#guard (isDuress {unlawfulConfinement := true, confinedRelation := Relation.other, unlawfulDetentionOfProperty := true, propertyOwnerRelation := Relation.party} == 1)

-- two grounds still 1 (P01 P02 P03): result is 1 not count
#guard (isDuress {unlawfulConfinement := true, confinedRelation := Relation.party, unlawfulDetentionOfProperty := true, propertyOwnerRelation := Relation.party} == 1)

end CaliforniaLaw.CIV.S1569
