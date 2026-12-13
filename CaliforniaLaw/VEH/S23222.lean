/-!
# Vehicle Code § 23222

Status: **passed**

## The law

Stats. 2019, Ch. 610, Sec. 2 (AB 397, 2019-20 session). In force from 2020-01-01.

**P01** (a) A person shall not have in their possession on their person, while driving a motor vehicle upon a highway or on lands, as described in subdivision (c) of Section 23220, a bottle, can, or other receptacle, containing an alcoholic beverage which has been opened, or a seal broken, or the contents of which have been partially removed.

**P02** (b) (1) Except as authorized by law, a person who has in their possession on their person, while driving a motor vehicle upon a highway or on lands, as described in subdivision (c) of Section 23220, a receptacle containing cannabis or cannabis products, as defined by Section 11018.1 of the Health and Safety Code, which has been opened
or has a seal broken, or loose cannabis flower not in a container, is guilty of an infraction punishable by a fine of not more than one hundred dollars ($100).

**P03** (2) Paragraph (1) does not apply to a person who has a receptacle containing cannabis or cannabis products that has been opened, has a seal broken, or the contents of which have been partially removed, or to a person who has a loose cannabis flower not in a container, if the receptacle or loose cannabis flower not in a container is in the trunk of the vehicle.

**P04** (c) Subdivision (b) does not apply to a qualified patient or person with an identification card, as defined in Section 11362.7 of the Health and Safety Code, if both of the following apply:

**P05** (1) The person is
carrying a current identification card or a physician’s recommendation.

**P06** (2) The cannabis or cannabis product is contained in a container or receptacle that is either sealed, resealed, or closed.
-/

/-!
## Choices made where the text is open

- Does the (c) exemption for qualified patients apply to loose cannabis flower? (c)(2) needs a sealed or closed container, so I read it as never covering loose flower, even if the sealed flag is set.
- (b)(1) says "opened or has a seal broken" but not "partially removed", while (b)(2) and (a) do say it. I treated partial removal the same as opening for cannabis, as the header does.
- The alcohol rule in (a) has no trunk exception in the text. I applied none, so alcohol in the trunk is only outside the rule if it is not "on their person".
- (c) lists "qualified patient or person with an identification card" as a single fact. I did not split the two.
- "Except as authorized by law" in (b)(1) is taken as a given fact (authorizedByLaw); it does not apply to the alcohol rule.
- The fine is a maximum of $100 (10000 cents); no minimum or other penalty is stated.
- Loose cannabis flower held by a qualified patient carrying a card: P06 requires a sealed or closed container, which loose flower lacks by definition, yet the flag could be set; left out.
- Open alcohol with the trunk flag set: P03 covers only cannabis, but "on their person" and "in the trunk" conflict; left out.
-/

/-!
## Points a checker marked as unclear or missing

- P02's (b)(1) lists only 'opened or has a seal broken' for cannabis, while P03 also mentions 'contents partially removed'. The code uses one combined input. Partly removing contents without opening the receptacle is not physically realistic, so no real case differs.
- The P04-P06 patient exemption is not applied to loose flower. That is consistent with P06, which requires the cannabis to be in a sealed, resealed, or closed container, and loose flower is by definition not in a container.
-/

namespace CaliforniaLaw.VEH.S23222

/-- What the receptacle holds (P01, P02). -/
inductive Contents where
  /-- An alcoholic beverage (P01). -/
  | alcohol
  /-- Cannabis or cannabis products (P02). -/
  | cannabis
  /-- Loose cannabis flower not in a container (P02). -/
  | looseCannabisFlower
  deriving DecidableEq, Repr

/-- One person driving with a receptacle (P01-P06). -/
structure Case where
  /-- What the item is (P01, P02). -/
  contents : Contents := Contents.alcohol
  /-- True if the person was driving a motor vehicle upon a highway or on lands as described in Section 23220(c) (P01, P02). -/
  drivingOnHighwayOrLands : Bool := false
  /-- True if the item was in the person's possession on their person (P01, P02). -/
  onPerson : Bool := false
  /-- True if the receptacle was opened, its seal broken, or contents partially removed (P01, P02). Not relevant for loose flower. -/
  openedOrSealBrokenOrPartlyRemoved : Bool := false
  /-- True if the item was in the trunk of the vehicle (P03). -/
  inTrunk : Bool := false
  /-- True if the possession is authorized by law (P02). -/
  authorizedByLaw : Bool := false
  /-- True if the person is a qualified patient or has an identification card per Health and Safety Code 11362.7 (P04). -/
  qualifiedPatientOrIdCardHolder : Bool := false
  /-- True if the person carries a current identification card or physician's recommendation (P05). -/
  carryingCardOrRecommendation : Bool := false
  /-- True if the cannabis is in a receptacle that is sealed, resealed, or closed (P06). -/
  receptacleSealedResealedOrClosed : Bool := false
  deriving DecidableEq, Repr

/- Helper: the (c) exemption for qualified patients: "Subdivision (b) does not apply to a
   qualified patient or person with an identification card ... if both of the following apply:
   (1) The person is carrying a current identification card or a physician's recommendation.
   (2) The cannabis or cannabis product is contained in a container or receptacle that is either
   sealed, resealed, or closed." -/
def patientExemption (c : Case) : Bool :=
  c.qualifiedPatientOrIdCardHolder && c.carryingCardOrRecommendation && c.receptacleSealedResealedOrClosed

/- (a) "A person shall not have in their possession on their person, while driving a motor vehicle
   upon a highway or on lands ..., a bottle, can, or other receptacle, containing an alcoholic
   beverage which has been opened, or a seal broken, or the contents of which have been
   partially removed."
   (b)(1) "Except as authorized by law, a person who has in their possession on their person, while driving ..., a receptacle containing cannabis or cannabis products ... which has been
   opened or has a seal broken, or loose cannabis flower not in a container, is guilty of an
   infraction"
   (b)(2) not applicable "if the receptacle or loose cannabis flower not in a container is in the
   trunk of the vehicle."
   Reading (unclear): the (c) exemption covers only cannabis in a receptacle, since loose flower
   is by definition not in a container. The alcohol rule has no trunk or other exception. -/
/-- True if the person violates this section (alcohol under P01, or cannabis under P02-P06). -/
def isViolation (c : Case) : Bool :=
  c.drivingOnHighwayOrLands && c.onPerson &&
    (match c.contents with
     | Contents.alcohol => c.openedOrSealBrokenOrPartlyRemoved
     | Contents.cannabis =>
         c.openedOrSealBrokenOrPartlyRemoved && !c.authorizedByLaw && !c.inTrunk && !patientExemption c
     | Contents.looseCannabisFlower =>
         !c.authorizedByLaw && !c.inTrunk)

/- (b)(1) "an infraction punishable by a fine of not more than one hundred dollars ($100)" -/
/-- Maximum fine in cents for the violation stated in this section (cannabis, P02: $100 = 10000). Returns 0 if no violation or if the section states no fine (alcohol). -/
def maxFineCents (c : Case) : Nat :=
  if isViolation c then
    (match c.contents with
     | Contents.alcohol => 0
     | _ => 10000)
  else 0

-- Tests
#guard isViolation {} = false
#guard isViolation { drivingOnHighwayOrLands := true, onPerson := true, openedOrSealBrokenOrPartlyRemoved := true } = true
#guard isViolation { drivingOnHighwayOrLands := true, onPerson := true } = false
#guard isViolation { drivingOnHighwayOrLands := true, openedOrSealBrokenOrPartlyRemoved := true } = false
#guard isViolation { onPerson := true, openedOrSealBrokenOrPartlyRemoved := true } = false
#guard maxFineCents { drivingOnHighwayOrLands := true, onPerson := true, openedOrSealBrokenOrPartlyRemoved := true } = 0
#guard isViolation { contents := Contents.cannabis, drivingOnHighwayOrLands := true, onPerson := true,openedOrSealBrokenOrPartlyRemoved := true } = true
#guard maxFineCents { contents := Contents.cannabis, drivingOnHighwayOrLands := true, onPerson := true,openedOrSealBrokenOrPartlyRemoved := true } = 10000
#guard isViolation { contents := Contents.cannabis, drivingOnHighwayOrLands := true, onPerson := true,openedOrSealBrokenOrPartlyRemoved := true, inTrunk := true } = false
#guard isViolation { contents := Contents.cannabis, drivingOnHighwayOrLands := true, onPerson := true,openedOrSealBrokenOrPartlyRemoved := true, authorizedByLaw := true } = false
#guard isViolation { contents := Contents.cannabis, drivingOnHighwayOrLands := true, onPerson := true,openedOrSealBrokenOrPartlyRemoved := true, qualifiedPatientOrIdCardHolder := true,carryingCardOrRecommendation := true, receptacleSealedResealedOrClosed := true } = false
#guard isViolation { contents := Contents.cannabis, drivingOnHighwayOrLands := true, onPerson := true,openedOrSealBrokenOrPartlyRemoved := true, qualifiedPatientOrIdCardHolder := true,carryingCardOrRecommendation := false, receptacleSealedResealedOrClosed := true } = true
#guard isViolation { contents := Contents.looseCannabisFlower, drivingOnHighwayOrLands := true, onPerson := true } = true
#guard maxFineCents { contents := Contents.looseCannabisFlower, drivingOnHighwayOrLands := true, onPerson := true } = 10000
#guard isViolation { contents := Contents.looseCannabisFlower, drivingOnHighwayOrLands := true, onPerson := true,inTrunk := true } = false
#guard maxFineCents { contents := Contents.cannabis } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- open alcohol on driver (P01): P01 prohibits it
#guard (isViolation {contents := Contents.alcohol, drivingOnHighwayOrLands := true, onPerson := true, openedOrSealBrokenOrPartlyRemoved := true} == true)

-- open alcohol fine (P01): section states no fine for alcohol
#guard (maxFineCents {contents := Contents.alcohol, drivingOnHighwayOrLands := true, onPerson := true, openedOrSealBrokenOrPartlyRemoved := true} == 0)

-- sealed alcohol (P01): not opened
#guard (isViolation {contents := Contents.alcohol, drivingOnHighwayOrLands := true, onPerson := true} == false)

-- open alcohol, not driving (P01): must be driving
#guard (isViolation {contents := Contents.alcohol, onPerson := true, openedOrSealBrokenOrPartlyRemoved := true} == false)

-- open alcohol, not on person (P01): must be on person
#guard (isViolation {contents := Contents.alcohol, drivingOnHighwayOrLands := true, openedOrSealBrokenOrPartlyRemoved := true} == false)

-- open alcohol, authorized flag set (P01): 'except as authorized by law' is only in (b)
#guard (isViolation {contents := Contents.alcohol, drivingOnHighwayOrLands := true, onPerson := true, openedOrSealBrokenOrPartlyRemoved := true, authorizedByLaw := true} == true)

-- open cannabis on driver (P02): infraction under (b)(1)
#guard (isViolation {contents := Contents.cannabis, drivingOnHighwayOrLands := true, onPerson := true, openedOrSealBrokenOrPartlyRemoved := true} == true)

-- open cannabis fine (P02): not more than $100
#guard (maxFineCents {contents := Contents.cannabis, drivingOnHighwayOrLands := true, onPerson := true, openedOrSealBrokenOrPartlyRemoved := true} == 10000)

-- sealed cannabis (P02): not opened
#guard (isViolation {contents := Contents.cannabis, drivingOnHighwayOrLands := true, onPerson := true} == false)

-- sealed cannabis fine (P02): no violation
#guard (maxFineCents {contents := Contents.cannabis, drivingOnHighwayOrLands := true, onPerson := true} == 0)

-- open cannabis in trunk (P03): trunk exception
#guard (isViolation {contents := Contents.cannabis, drivingOnHighwayOrLands := true, onPerson := true, openedOrSealBrokenOrPartlyRemoved := true, inTrunk := true} == false)

-- open cannabis authorized by law (P02): except as authorized by law
#guard (isViolation {contents := Contents.cannabis, drivingOnHighwayOrLands := true, onPerson := true, openedOrSealBrokenOrPartlyRemoved := true, authorizedByLaw := true} == false)

-- patient with card, resealed (P04 P05 P06): both (c) conditions met
#guard (isViolation {contents := Contents.cannabis, drivingOnHighwayOrLands := true, onPerson := true, openedOrSealBrokenOrPartlyRemoved := true, qualifiedPatientOrIdCardHolder := true, carryingCardOrRecommendation := true, receptacleSealedResealedOrClosed := true} == false)

-- patient with card, not closed (P04 P05 P06): (c)(2) not met
#guard (isViolation {contents := Contents.cannabis, drivingOnHighwayOrLands := true, onPerson := true, openedOrSealBrokenOrPartlyRemoved := true, qualifiedPatientOrIdCardHolder := true, carryingCardOrRecommendation := true} == true)

-- patient not carrying card, resealed (P04 P05 P06): (c)(1) not met
#guard (isViolation {contents := Contents.cannabis, drivingOnHighwayOrLands := true, onPerson := true, openedOrSealBrokenOrPartlyRemoved := true, qualifiedPatientOrIdCardHolder := true, receptacleSealedResealedOrClosed := true} == true)

-- patient not carrying card fine (P02 P05): violation, $100 cap
#guard (maxFineCents {contents := Contents.cannabis, drivingOnHighwayOrLands := true, onPerson := true, openedOrSealBrokenOrPartlyRemoved := true, qualifiedPatientOrIdCardHolder := true, receptacleSealedResealedOrClosed := true} == 10000)

-- loose flower on driver (P02): loose flower not in container
#guard (isViolation {contents := Contents.looseCannabisFlower, drivingOnHighwayOrLands := true, onPerson := true} == true)

-- loose flower fine (P02): $100
#guard (maxFineCents {contents := Contents.looseCannabisFlower, drivingOnHighwayOrLands := true, onPerson := true} == 10000)

-- loose flower in trunk (P03): trunk exception covers loose flower
#guard (isViolation {contents := Contents.looseCannabisFlower, drivingOnHighwayOrLands := true, onPerson := true, inTrunk := true} == false)

-- loose flower, not driving (P02): must be driving
#guard (isViolation {contents := Contents.looseCannabisFlower, onPerson := true} == false)

end CaliforniaLaw.VEH.S23222
