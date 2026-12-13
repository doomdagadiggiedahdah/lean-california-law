/-!
# Business and Professions Code § 17529.4

Status: **passed**

## The law

Stats. 2003, Ch. 487, Sec. 1 (SB 186, 2003-04 session). In force from 2004-01-01.

**P01** (a) It is unlawful for any person or entity to collect electronic mail addresses posted on the Internet if the purpose of the collection is for the electronic mail addresses to be used to do either of the following:

**P02** (1) Initiate or advertise in an unsolicited commercial e-mail advertisement from California, or advertise in an unsolicited commercial e-mail advertisement sent from California.

**P03** (2) Initiate or
advertise in an unsolicited commercial e-mail advertisement to a California electronic mail address, or advertise in an unsolicited commercial e-mail advertisement sent to California electronic mail address.

**P04** (b) It is unlawful for any person or entity to use an electronic mail address obtained by using automated means based on a combination of names, letters, or numbers to do either of the following:

**P05** (1) Initiate or advertise in an unsolicited commercial e-mail advertisement from California, or advertise in an unsolicited commercial e-mail advertisement sent from California.

**P06** (2) Initiate or advertise in an unsolicited commercial e-mail advertisement to a California electronic mail address, or advertise in an unsolicited commercial e-mail advertisement sent to a California electronic mail address.

**P07** (c) It is unlawful for any person to use scripts or other automated means to register for multiple electronic mail accounts from which to do, or to enable another person to do, either of the following:

**P08** (1) Initiate or advertise in an unsolicited commercial e-mail advertisement from California, or advertise in an unsolicited commercial e-mail advertisement sent from California.

**P09** (2) Initiate or advertise in an unsolicited commercial e-mail advertisement to a California electronic mail address, or advertise in an unsolicited commercial e-mail advertisement sent to a California electronic mail address.
-/

/-!
## Choices made where the text is open

- Subdivisions (a) and (b) cover "any person or entity", but (c) covers only "any person". I excluded an entity that is not a person from (c) only. Please confirm that the difference is intended.
- Each subdivision says "either of the following": sent from California, or sent to a California address. I treated one California link as enough. Both clauses are applied to the same advertisement.
- Under (b) the text does not require that the address was collected from the Internet, only that it was obtained by automated combination. I took it that way.
- Under (c), "multiple" accounts is not given a number. I use the header yes/no field.
- Whether (c) ("any person") reaches an entity that is not a natural person; the section does not define "person", so an entity doing (c) conduct is left out.
-/

/-!
## Points a checker marked as unclear or missing

- (c) says 'any person' while (a) and (b) say 'any person or entity'. The code excludes an entity that is not a person from (c). The contrast in wording supports this, and the section gives no definition of 'person' to say otherwise.
- One pair of California-link flags is shared by all three subdivisions. If an actor's (a) conduct has a California link and their (c) conduct has none, the model cannot express that. The link from (a) would wrongly satisfy (c) as well. Separate per-subdivision links would be needed.
- The word 'multiple' in (c) is folded into a single flag, and the 'enable another person' alternative is folded into the purpose flag. Neither can go wrong as long as the flags are set correctly.
-/

namespace CaliforniaLaw.BPC.S17529_4

/-- Conduct of one actor concerning unsolicited commercial e-mail advertisements (BPC 17529.4). -/
structure Case where
  /-- The actor is an entity that is not a person; (c) applies to "any person" while (a) and (b) say "any person or entity" (P01, P04, P07). -/
  actorIsEntityNotPerson : Bool := false
  /-- (a): the actor collected e-mail addresses posted on the Internet (P01). -/
  collectedAddressesPostedOnInternet : Bool := false
  /-- (a): the purpose of the collection was for the addresses to be used to initiate or advertise in an unsolicited commercial e-mail advertisement (P01-P03). -/
  collectionPurposeIsUnsolicitedAdvertising : Bool := false
  /-- (b): the actor used an e-mail address obtained by automated means based on a combination of names, letters or numbers (P04). -/
  usedAddressObtainedByAutomatedCombination : Bool := false
  /-- (b): the use was to initiate or advertise in an unsolicited commercial e-mail advertisement (P04-P06). -/
  useWasToSendUnsolicitedAdvertising : Bool := false
  /-- (c): the actor used scripts or other automated means to register for multiple e-mail accounts (P07). -/
  usedAutomatedMeansToRegisterMultipleAccounts : Bool := false
  /-- (c): the registration was in order to do, or enable another person to do, the sending or advertising in unsolicited commercial e-mail (P07-P09). -/
  registrationPurposeIsUnsolicitedAdvertising : Bool := false
  /-- The unsolicited commercial e-mail advertisement is or would be sent from California (P02, P05, P08). -/
  advertisementFromCalifornia : Bool := false
  /-- The unsolicited commercial e-mail advertisement is or would be sent to a California electronic mail address (P03, P06, P09). -/
  advertisementToCaliforniaAddress : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the California link required by paragraphs (1) and (2) of each subdivision (either one is enough). -/
-- "(1) Initiate or advertise in an unsolicited commercial e-mail advertisement from California ... (2) ... to a California
-- electronic mail address ..." -- each subdivision says "either of the following", so one link suffices.
def californiaLink (c : Case) : Bool := c.advertisementFromCalifornia || c.advertisementToCaliforniaAddress

/-- Helper: subdivision (a) is violated. -/
-- "(a) It is unlawful for any person or entity to collect electronic mail addresses posted on the Internet if the purpose
-- of the collection is for the electronic mail addresses to be used to do either of the following: ..."
def violatesA (c : Case) : Bool :=
  c.collectedAddressesPostedOnInternet && c.collectionPurposeIsUnsolicitedAdvertising && californiaLink c

/-- Helper: subdivision (b) is violated. -/
-- "(b) It is unlawful for any person or entity to use an electronic mail address obtained by using automated means based
-- on a combination of names, letters, or numbers to do either of the following: ..."
def violatesB (c : Case) : Bool :=
  c.usedAddressObtainedByAutomatedCombination && c.useWasToSendUnsolicitedAdvertising && californiaLink c

/-- Helper: subdivision (c) is violated. Only a "person", so an entity that is not a person is excluded. -/
-- "(c) It is unlawful for any person to use scripts or other automated means to register for multiple electronic mail
-- accounts from which to do, or to enable another person to do, either of the following: ..."
def violatesC (c : Case) : Bool :=
  !c.actorIsEntityNotPerson && c.usedAutomatedMeansToRegisterMultipleAccounts
    && c.registrationPurposeIsUnsolicitedAdvertising && californiaLink c

/-- Whether the conduct is unlawful under any of (a), (b) or (c) (true = unlawful). Does NOT cover penalties or remedies. -/
def isUnlawful (c : Case) : Bool := violatesA c || violatesB c || violatesC c

/-- How many of the three subdivisions (a), (b), (c) the conduct violates: 0 to 3. -/
def violatedSubdivisionCount (c : Case) : Nat :=
  (if violatesA c then 1 else 0) + (if violatesB c then 1 else 0) + (if violatesC c then 1 else 0)

#guard isUnlawful {} == false
#guard violatedSubdivisionCount {} == 0
#guard isUnlawful { collectedAddressesPostedOnInternet := true, collectionPurposeIsUnsolicitedAdvertising := true, advertisementFromCalifornia := true } == true
#guard isUnlawful { collectedAddressesPostedOnInternet := true, collectionPurposeIsUnsolicitedAdvertising := true, advertisementToCaliforniaAddress := true } == true
#guard isUnlawful { collectedAddressesPostedOnInternet := true, collectionPurposeIsUnsolicitedAdvertising := true } == false
#guard isUnlawful { collectedAddressesPostedOnInternet := true, advertisementFromCalifornia := true } == false
#guard isUnlawful { collectionPurposeIsUnsolicitedAdvertising := true, advertisementFromCalifornia := true } == false
#guard isUnlawful { usedAddressObtainedByAutomatedCombination := true, useWasToSendUnsolicitedAdvertising := true, advertisementToCaliforniaAddress := true } == true
#guard isUnlawful { usedAddressObtainedByAutomatedCombination := true, advertisementToCaliforniaAddress := true } == false
#guard isUnlawful { usedAutomatedMeansToRegisterMultipleAccounts := true, registrationPurposeIsUnsolicitedAdvertising := true, advertisementFromCalifornia := true } == true
#guard isUnlawful { usedAutomatedMeansToRegisterMultipleAccounts := true, registrationPurposeIsUnsolicitedAdvertising := true, advertisementFromCalifornia := true, actorIsEntityNotPerson := true } == false
#guard isUnlawful { usedAutomatedMeansToRegisterMultipleAccounts := true, advertisementFromCalifornia := true } == false
#guard violatedSubdivisionCount { collectedAddressesPostedOnInternet := true, collectionPurposeIsUnsolicitedAdvertising := true, usedAutomatedMeansToRegisterMultipleAccounts := true, registrationPurposeIsUnsolicitedAdvertising := true, advertisementFromCalifornia := true } == 2
#guard violatedSubdivisionCount { collectedAddressesPostedOnInternet := true, collectionPurposeIsUnsolicitedAdvertising := true, usedAddressObtainedByAutomatedCombination := true, useWasToSendUnsolicitedAdvertising := true, usedAutomatedMeansToRegisterMultipleAccounts := true, registrationPurposeIsUnsolicitedAdvertising := true, advertisementToCaliforniaAddress := true } == 3
#guard violatedSubdivisionCount { collectedAddressesPostedOnInternet := true, collectionPurposeIsUnsolicitedAdvertising := true, usedAddressObtainedByAutomatedCombination := true, useWasToSendUnsolicitedAdvertising := true, usedAutomatedMeansToRegisterMultipleAccounts := true, registrationPurposeIsUnsolicitedAdvertising := true, advertisementToCaliforniaAddress := true, actorIsEntityNotPerson := true } == 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- (a) harvesting, sent from CA (P01 P02): (a)(1)
#guard (isUnlawful {collectedAddressesPostedOnInternet := true, collectionPurposeIsUnsolicitedAdvertising := true, advertisementFromCalifornia := true} == true)

-- (a) harvesting, sent to CA address (P01 P03): (a)(2)
#guard (isUnlawful {collectedAddressesPostedOnInternet := true, collectionPurposeIsUnsolicitedAdvertising := true, advertisementToCaliforniaAddress := true} == true)

-- (a) no California link (P01): neither from CA nor to CA address
#guard (isUnlawful {collectedAddressesPostedOnInternet := true, collectionPurposeIsUnsolicitedAdvertising := true} == false)

-- (a) collection without spam purpose (P01): purpose element missing
#guard (isUnlawful {collectedAddressesPostedOnInternet := true, advertisementFromCalifornia := true, advertisementToCaliforniaAddress := true} == false)

-- (a) by entity (P01): (a) covers person or entity
#guard (isUnlawful {actorIsEntityNotPerson := true, collectedAddressesPostedOnInternet := true, collectionPurposeIsUnsolicitedAdvertising := true, advertisementFromCalifornia := true} == true)

-- (b) dictionary addresses to CA (P04 P06): (b)(2)
#guard (isUnlawful {usedAddressObtainedByAutomatedCombination := true, useWasToSendUnsolicitedAdvertising := true, advertisementToCaliforniaAddress := true} == true)

-- (b) by entity from CA (P04 P05): (b) covers person or entity
#guard (violatedSubdivisionCount {actorIsEntityNotPerson := true, usedAddressObtainedByAutomatedCombination := true, useWasToSendUnsolicitedAdvertising := true, advertisementFromCalifornia := true} == 1)

-- (b) without spam use (P04): use element missing
#guard (isUnlawful {usedAddressObtainedByAutomatedCombination := true, advertisementFromCalifornia := true} == false)

-- (c) person scripts accounts from CA (P07 P08): (c)(1)
#guard (isUnlawful {usedAutomatedMeansToRegisterMultipleAccounts := true, registrationPurposeIsUnsolicitedAdvertising := true, advertisementFromCalifornia := true} == true)

-- (c) no California link (P07): neither paragraph met
#guard (isUnlawful {usedAutomatedMeansToRegisterMultipleAccounts := true, registrationPurposeIsUnsolicitedAdvertising := true} == false)

-- (c) no spam purpose (P07): purpose element missing
#guard (isUnlawful {usedAutomatedMeansToRegisterMultipleAccounts := true, advertisementToCaliforniaAddress := true} == false)

-- nothing done (P01 P04 P07): no prohibited conduct
#guard (violatedSubdivisionCount {advertisementFromCalifornia := true, advertisementToCaliforniaAddress := true} == 0)

-- all three by person (P01 P04 P07): each subdivision met
#guard (violatedSubdivisionCount {collectedAddressesPostedOnInternet := true, collectionPurposeIsUnsolicitedAdvertising := true, usedAddressObtainedByAutomatedCombination := true, useWasToSendUnsolicitedAdvertising := true, usedAutomatedMeansToRegisterMultipleAccounts := true, registrationPurposeIsUnsolicitedAdvertising := true, advertisementFromCalifornia := true} == 3)

-- (a) and (b) only (P01 P04): two subdivisions
#guard (violatedSubdivisionCount {collectedAddressesPostedOnInternet := true, collectionPurposeIsUnsolicitedAdvertising := true, usedAddressObtainedByAutomatedCombination := true, useWasToSendUnsolicitedAdvertising := true, advertisementToCaliforniaAddress := true} == 2)

-- (a) count one (P01 P02): both CA links still one subdivision
#guard (violatedSubdivisionCount {collectedAddressesPostedOnInternet := true, collectionPurposeIsUnsolicitedAdvertising := true, advertisementFromCalifornia := true, advertisementToCaliforniaAddress := true} == 1)

-- all elements but no CA link (P01 P04 P07): every subdivision needs from-CA or to-CA
#guard (violatedSubdivisionCount {collectedAddressesPostedOnInternet := true, collectionPurposeIsUnsolicitedAdvertising := true, usedAddressObtainedByAutomatedCombination := true, useWasToSendUnsolicitedAdvertising := true, usedAutomatedMeansToRegisterMultipleAccounts := true, registrationPurposeIsUnsolicitedAdvertising := true} == 0)

end CaliforniaLaw.BPC.S17529_4
