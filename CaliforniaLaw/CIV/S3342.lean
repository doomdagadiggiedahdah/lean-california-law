/-!
# Civil Code § 3342

Status: **passed**

## The law

Stats. 1988, Ch. 298, Sec. 1. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** (a) The owner of any dog is liable for the damages suffered by any person who is bitten by the dog while in a public place or lawfully in a private place, including the property of the owner of the dog, regardless of the former viciousness of the dog or the owner’s knowledge of such viciousness.

**P02** A person is lawfully upon the private property of such owner within the meaning of this section when he is on such property in the performance of any duty imposed upon him by the laws of this state or by the laws or postal regulations of the United States, or when he is on such property upon the invitation, express or implied, of the
owner.

**P03** (b) Nothing in this section shall authorize the bringing of an action pursuant to subdivision (a) against any governmental agency using a dog in military or police work if the bite or bites occurred while the dog was defending itself from an annoying, harassing, or provoking act, or assisting an employee of the agency in any of the following:

**P04** (1) In the apprehension or holding of a suspect where the employee has a reasonable suspicion of the suspect’s involvement in criminal activity.

**P05** (2) In the investigation of a crime or possible crime.

**P06** (3) In the execution of a warrant.

**P07** (4) In the defense of a peace officer or another person.

**P08** (c) Subdivision (b) shall not apply in any case where the victim of the bite or bites was not a party to, nor a participant in, nor suspected to be a party to or a participant in, the act or acts that prompted the use of the dog in the military or police work.

**P09** (d) Subdivision (b) shall apply only where a governmental agency using a dog in military or police work has adopted a written policy on the necessary and appropriate use of a dog for the police or military work enumerated in subdivision (b).
-/

/-!
## Choices made where the text is open

- (b) lists self-defense "or" assisting in (1)-(4); read as any one of these suffices.
- (c) read as: the (b) exception applies only if the victim was a party/participant/suspected; this uses the single header flag victimWasPartyOrSuspected.
- A bite on a non-owner's private property: "lawfully" is taken from the header flag; the text gives no definition for that case.
- (b) says no action against the agency; the header's ownerLiable treats the agency as defendant/owner. Confirm that is intended.
- When the dog was "defending itself from an annoying, harassing, or provoking act", which "act or acts that prompted the use of the dog" subdivision (c) refers to.
-/

/-!
## Points a checker marked as unclear or missing

- P08 refers to 'the act or acts that prompted the use of the dog'. When the dog bit while defending itself (P03), it is unclear what act 'prompted the use'. The code requires victimWasPartyOrSuspected for every route under (b), including self-defense. That matches the text, which applies (c) to (b) as a whole.
- P01 says 'in a public place or lawfully in a private place'. The code does not require lawfulness in a public place. That is the natural reading, because 'lawfully' modifies only 'in a private place'.
- P02's specific test for lawful presence on the owner's property (a duty under state law, a duty under federal law or postal regulations, or an express or implied invitation from the owner) is folded into a single Bool, lawfullyOnPrivateProperty. The code cannot check that a caller applied the P02 test and not general lawfulness on the owner's property. The comment states the P02 meaning, so the logic is right if callers follow it.
-/

namespace CaliforniaLaw.CIV.S3342

/-- Where the bite happened (P01, P02). -/
inductive Place where
  /-- A public place (P01). -/
  | publicPlace
  /-- Private property of the dog's owner (P01, P02). -/
  | ownersPrivateProperty
  /-- Private property of someone other than the dog's owner (P01). -/
  | otherPrivateProperty
  deriving DecidableEq, Repr

/-- One dog bite claim (Civ. Code 3342). -/
structure Case where
  /-- The plaintiff was bitten by the dog (P01). -/
  bittenByDog : Bool := true
  /-- The defendant is the dog's owner (P01). -/
  defendantIsOwner : Bool := true
  /-- Where the bite happened (P01). -/
  place : Place := Place.publicPlace
  /-- For a bite on private property: the victim was lawfully there. On the owner's property this means performing a duty imposed by California or federal law or postal regulations, or being there on the owner's express or implied invitation (P02). On another person's private property it means lawfully present under ordinary law (for example invited by that property's occupant). Ignored for public places (P01, P02). -/
  lawfullyOnPrivateProperty : Bool := false
  /-- The defendant is a governmental agency using a dog in military or police work (P03). -/
  defendantIsAgencyUsingMilitaryOrPoliceDog : Bool := false
  /-- The dog was defending itself from an annoying, harassing, or provoking act when it bit (P03). -/
  dogDefendingItself : Bool := false
  /-- The dog was assisting an employee in apprehending or holding a suspect where the employee had a reasonable suspicion of the suspect's involvement in criminal activity (P04). -/
  assistingApprehendingSuspect : Bool := false
  /-- The dog was assisting in the investigation of a crime or possible crime (P05). -/
  assistingCrimeInvestigation : Bool := false
  /-- The dog was assisting in executing a warrant (P06). -/
  assistingWarrantExecution : Bool := false
  /-- The dog was assisting in the defense of a peace officer or another person (P07). -/
  assistingDefenseOfPerson : Bool := false
  /-- The victim was a party to, participant in, or suspected party or participant in the acts that prompted use of the dog (P08). -/
  victimWasPartyOrSuspected : Bool := false
  /-- The agency has adopted a written policy on the necessary and appropriate use of a dog for the work listed in subdivision (b) (P09). -/
  agencyHasWrittenPolicy : Bool := false
  deriving DecidableEq, Repr

-- (b) "Nothing in this section shall authorize the bringing of an action ... against any
-- governmental agency using a dog in military or police work if the bite or bites occurred
-- while the dog was defending itself from an annoying, harassing, or provoking act, or
-- assisting an employee of the agency in any of the following: (1)..(4)"
-- (c) "Subdivision (b) shall not apply in any case where the victim ... was not a party to,
-- nor a participant in, nor suspected to be ..." so (b) needs the victim to be party/suspected.
-- (d) "Subdivision (b) shall apply only where a governmental agency ... has adopted a written policy"
def agencyExceptionApplies (c : Case) : Bool :=
  c.defendantIsAgencyUsingMilitaryOrPoliceDog
    && (c.dogDefendingItself || c.assistingApprehendingSuspect || c.assistingCrimeInvestigation
        || c.assistingWarrantExecution || c.assistingDefenseOfPerson)
    && c.victimWasPartyOrSuspected
    && c.agencyHasWrittenPolicy

/-- True if the dog's owner is liable under this section for the bitten person's damages: bitten in a public place or lawfully on private property, regardless of the dog's former viciousness or owner's knowledge, and the governmental military/police dog exception (subdivisions (b)-(d)) does not apply. Does not give the amount of damages or cover other defenses. -/
-- (a) "The owner of any dog is liable for the damages suffered by any person who is bitten by
-- the dog while in a public place or lawfully in a private place, including the property of the
-- owner of the dog, regardless of the former viciousness of the dog or the owner's knowledge"
def ownerLiable (c : Case) : Bool :=
  c.bittenByDog && c.defendantIsOwner
    && (match c.place with
        | Place.publicPlace => true
        | _ => c.lawfullyOnPrivateProperty)
    && !agencyExceptionApplies c

#guard ownerLiable {}
#guard !ownerLiable { bittenByDog := false }
#guard !ownerLiable { defendantIsOwner := false }
#guard !ownerLiable { place := Place.ownersPrivateProperty }
#guard ownerLiable { place := Place.ownersPrivateProperty, lawfullyOnPrivateProperty := true }
#guard !ownerLiable { place := Place.otherPrivateProperty }
#guard ownerLiable { place := Place.otherPrivateProperty, lawfullyOnPrivateProperty := true }
#guard !ownerLiable { defendantIsAgencyUsingMilitaryOrPoliceDog := true, assistingWarrantExecution := true, victimWasPartyOrSuspected := true, agencyHasWrittenPolicy := true }
#guard ownerLiable { defendantIsAgencyUsingMilitaryOrPoliceDog := true, assistingWarrantExecution := true, victimWasPartyOrSuspected := true, agencyHasWrittenPolicy := false }
#guard ownerLiable { defendantIsAgencyUsingMilitaryOrPoliceDog := true, assistingWarrantExecution := true, victimWasPartyOrSuspected := false, agencyHasWrittenPolicy := true }
#guard ownerLiable { defendantIsAgencyUsingMilitaryOrPoliceDog := true, victimWasPartyOrSuspected := true, agencyHasWrittenPolicy := true }
#guard !ownerLiable { defendantIsAgencyUsingMilitaryOrPoliceDog := true, dogDefendingItself := true, victimWasPartyOrSuspected := true, agencyHasWrittenPolicy := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- public bite (P01): public place
#guard (ownerLiable {} == true)

-- not bitten (P01): bite required
#guard (ownerLiable {bittenByDog := false} == false)

-- defendant not owner (P01): owner liability
#guard (ownerLiable {defendantIsOwner := false} == false)

-- owner's property lawful (P01 P02): invited or duty
#guard (ownerLiable {place := Place.ownersPrivateProperty, lawfullyOnPrivateProperty := true} == true)

-- owner's property trespasser (P01 P02): not lawfully there
#guard (ownerLiable {place := Place.ownersPrivateProperty, lawfullyOnPrivateProperty := false} == false)

-- other private lawful (P01): lawfully in private place
#guard (ownerLiable {place := Place.otherPrivateProperty, lawfullyOnPrivateProperty := true} == true)

-- other private unlawful (P01): not lawful
#guard (ownerLiable {place := Place.otherPrivateProperty, lawfullyOnPrivateProperty := false} == false)

-- public, lawful flag false ignored (P01): public place
#guard (ownerLiable {place := Place.publicPlace, lawfullyOnPrivateProperty := false} == true)

-- police dog defending, suspect, policy (P03 P08 P09): exception applies
#guard (ownerLiable {defendantIsAgencyUsingMilitaryOrPoliceDog := true, dogDefendingItself := true, victimWasPartyOrSuspected := true, agencyHasWrittenPolicy := true} == false)

-- no written policy (P09): (d)
#guard (ownerLiable {defendantIsAgencyUsingMilitaryOrPoliceDog := true, dogDefendingItself := true, victimWasPartyOrSuspected := true, agencyHasWrittenPolicy := false} == true)

-- bystander victim (P08): (c)
#guard (ownerLiable {defendantIsAgencyUsingMilitaryOrPoliceDog := true, dogDefendingItself := true, victimWasPartyOrSuspected := false, agencyHasWrittenPolicy := true} == true)

-- agency, no listed activity (P03): no listed circumstance
#guard (ownerLiable {defendantIsAgencyUsingMilitaryOrPoliceDog := true, victimWasPartyOrSuspected := true, agencyHasWrittenPolicy := true} == true)

-- apprehending suspect (P04): (b)(1)
#guard (ownerLiable {defendantIsAgencyUsingMilitaryOrPoliceDog := true, assistingApprehendingSuspect := true, victimWasPartyOrSuspected := true, agencyHasWrittenPolicy := true} == false)

-- crime investigation (P05): (b)(2)
#guard (ownerLiable {defendantIsAgencyUsingMilitaryOrPoliceDog := true, assistingCrimeInvestigation := true, victimWasPartyOrSuspected := true, agencyHasWrittenPolicy := true} == false)

-- warrant (P06): (b)(3)
#guard (ownerLiable {defendantIsAgencyUsingMilitaryOrPoliceDog := true, assistingWarrantExecution := true, victimWasPartyOrSuspected := true, agencyHasWrittenPolicy := true} == false)

-- defense of person (P07): (b)(4)
#guard (ownerLiable {defendantIsAgencyUsingMilitaryOrPoliceDog := true, assistingDefenseOfPerson := true, victimWasPartyOrSuspected := true, agencyHasWrittenPolicy := true} == false)

-- warrant, bystander (P06 P08): (c) defeats (b)
#guard (ownerLiable {defendantIsAgencyUsingMilitaryOrPoliceDog := true, assistingWarrantExecution := true, victimWasPartyOrSuspected := false, agencyHasWrittenPolicy := true} == true)

-- private owner, police-like facts (P03): (b) only for agency
#guard (ownerLiable {defendantIsAgencyUsingMilitaryOrPoliceDog := false, dogDefendingItself := true, victimWasPartyOrSuspected := true, agencyHasWrittenPolicy := true} == true)

-- exception facts but trespasser on owner land (P02 P03): no base liability
#guard (ownerLiable {place := Place.ownersPrivateProperty, lawfullyOnPrivateProperty := false, defendantIsAgencyUsingMilitaryOrPoliceDog := true, assistingWarrantExecution := true, victimWasPartyOrSuspected := false, agencyHasWrittenPolicy := true} == false)

end CaliforniaLaw.CIV.S3342
