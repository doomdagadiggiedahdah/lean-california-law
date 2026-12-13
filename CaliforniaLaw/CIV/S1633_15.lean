/-!
# Civil Code § 1633.15

Status: **passed**

## The law

Stats. 1999, Ch. 428, Sec. 1 (SB 820, 1999-00 session). In force from 2000-01-01.

**P01** (a) Unless the sender and the recipient agree to a different method of sending that is reasonable under the circumstances, an electronic record is sent when the information is addressed properly or otherwise directed properly to the recipient and either (1) enters an information processing system outside the control of the sender or of a person that sent the electronic record on behalf of the sender, or (2) enters a region of an information processing system that is under the control of the recipient.

**P02** (b) Unless the sender and the recipient agree to a different method of receiving that is reasonable under the circumstances, an electronic record is received when the electronic record enters an information processing system that the recipient has designated or uses for the purpose of receiving electronic records or information of the type sent, in a form capable of being processed by that system, and from which the recipient is able to retrieve the electronic record.

**P03** (c) Subdivision (b) applies even if the place the information processing system is located is different from the place the electronic record is deemed to be received under subdivision (d).

**P04** (d) Unless otherwise expressly provided in the electronic record or agreed between the sender and the recipient, an electronic record is deemed to be sent from the
sender’s place of business and to be received at the recipient’s place of business or, if the recipient is an individual acting on his or her own behalf, at the recipient’s place of residence.

**P05** For purposes of this subdivision, the following rules apply:

**P06** (1) If the sender or recipient has more than one place of business, the place of business of that person is the place having the closest relationship to the underlying transaction.

**P07** (2) If the sender or the recipient does not have a place of business, the place of business is the sender’s or recipient’s residence, as the case may be.

**P08** (e) An electronic record is received under subdivision (b) even if no individual is aware of its receipt.

**P09** (f) Receipt of an electronic acknowledgment from an information
processing system described in subdivision (b) establishes that a record was received but, by itself, does not establish that the content sent corresponds to the content received.

**P10** (g) If a person is aware that an electronic record purportedly sent under subdivision (a), or purportedly received under subdivision (b), was not actually sent or received, the legal effect of the sending or receipt is determined by other applicable law.

**P11** Except to the extent permitted by the other law, this subdivision may not be varied by agreement.
-/

/-!
## Choices made where the text is open

- P11 says "this subdivision may not be varied by agreement", but it follows (g) only; unclear whether it means (g) alone or the whole section (which conflicts with the "unless ... agree" language in (a), (b), (d)). Not modelled.
- P06: which place has the "closest relationship to the underlying transaction" is left to a court; the header supplies no fact for it.
- (d) "or ... if the recipient is an individual acting on his or her own behalf": I read it as residence even when the individual has a place of business.
- (f) acknowledgment: I treat it as making isReceived true even if the (b) conditions are not otherwise shown, following the header comment. The text says "establishes" which could be read as only evidence.
- (a)/(b) "agree to a different method ... reasonable under the circumstances": the header has no fact for reasonableness; I treat the agreed flags as already meaning reasonable.
- (g) "a person is aware": I treat awareness by any person as sending the effect to other law (none).
- Header gap: there is no fact for whether the sender or recipient's agreement or express provision covers a place for only one side; placeExpresslyProvidedOrAgreed is used for both.
- Header gap: no fact for the "more than one place of business" case (P06).
-/

/-!
## Points a checker marked as unclear or missing

- P09 is modeled as an acknowledgment that by itself makes isReceived true. P09 says the acknowledgment 'establishes that a record was received', so this is a fair reading.
- One field, placeExpresslyProvidedOrAgreed, covers both the place of sending and the place of receipt. The code cannot represent an agreement that fixes only one of them.
- The rule for a person with several places of business (P06, closest relationship to the transaction) is folded into Place.Business. The code does not pick which place it is.
-/

namespace CaliforniaLaw.CIV.S1633_15

/-- Where an electronic record is deemed sent from or received. -/
inductive Place where
  /-- Place expressly provided in the record or agreed (P04). -/
  | ExpressOrAgreed
  /-- The person's place of business; if several, the one with the closest relationship to the transaction (P04, P06). -/
  | Business
  /-- The person's residence (recipient is an individual acting on own behalf, or the person has no place of business) (P04, P07). -/
  | Residence
  deriving DecidableEq, Repr

/-- Facts about sending and receipt of an electronic record (P01-P11). -/
structure Case where
  /-- Sender and recipient agreed to a different, reasonable method of sending (P01). -/
  agreedDifferentSendMethod : Bool := false
  /-- Sender and recipient agreed to a different, reasonable method of receiving (P02). -/
  agreedDifferentReceiveMethod : Bool := false
  /-- The record is addressed or otherwise directed properly to the recipient (P01). -/
  addressedProperly : Bool := false
  /-- The record enters an information processing system outside the control of the sender or the person sending on the sender's behalf (P01(1)). -/
  entersSystemOutsideSenderControl : Bool := false
  /-- The record enters a region of a system under the recipient's control (P01(2)). -/
  entersRecipientControlledRegion : Bool := false
  /-- The record enters a system the recipient designated or uses for receiving records of this type (P02). -/
  entersDesignatedSystem : Bool := false
  /-- The record is in a form capable of being processed by that system (P02). -/
  processableForm : Bool := false
  /-- The recipient is able to retrieve the record from that system (P02). -/
  recipientCanRetrieve : Bool := false
  /-- An electronic acknowledgment came back from the recipient's system described in P02 (P09). It establishes receipt only, not that content matches. -/
  acknowledgmentFromRecipientSystem : Bool := false
  /-- A person is aware that the record purportedly sent was not actually sent (P10). -/
  awareNotActuallySent : Bool := false
  /-- A person is aware that the record purportedly received was not actually received (P10). -/
  awareNotActuallyReceived : Bool := false
  /-- The record expressly provides, or the parties agreed, a place of sending/receipt (P04). -/
  placeExpresslyProvidedOrAgreed : Bool := false
  /-- The sender has a place of business (P07). -/
  senderHasBusiness : Bool := true
  /-- The recipient is an individual acting on their own behalf (P04). -/
  recipientIndividualOwnBehalf : Bool := false
  /-- The recipient has a place of business (P07). -/
  recipientHasBusiness : Bool := true
  deriving DecidableEq, Repr

/-- Whether the record is sent under (a). `none` if the parties agreed a different method (section does not decide) or if awareNotActuallySent sends the legal effect to other law (P10); otherwise `some true/false`. Whether anyone is aware of anything else is irrelevant. -/
-- "Unless the sender and the recipient agree to a different method of sending that is reasonable ...,
-- an electronic record is sent when the information is addressed properly or otherwise directed
-- properly to the recipient and either (1) enters an information processing system outside the
-- control of the sender ... or (2) enters a region of an information processing system that is under
-- the control of the recipient."  Addressed AND (1 OR 2).
-- "(g) If a person is aware that an electronic record purportedly sent ... was not actually sent ...,
-- the legal effect ... is determined by other applicable law."
def isSent (c : Case) : Option Bool :=
  if c.agreedDifferentSendMethod || c.awareNotActuallySent then none
  else some (c.addressedProperly &&
    (c.entersSystemOutsideSenderControl || c.entersRecipientControlledRegion))

/-- Whether the record is received (P02, P08, P09). `none` if the parties agreed a different method or awareNotActuallyReceived sends the effect to other law (P10); otherwise `some true/false`. An acknowledgment from the recipient's designated system establishes receipt (P09). System location and individual awareness are irrelevant (P03, P08). -/
-- "(b) ... received when the electronic record enters an information processing system that the
-- recipient has designated or uses ..., in a form capable of being processed by that system, and from
-- which the recipient is able to retrieve the electronic record."  All three conditions.
-- "(f) Receipt of an electronic acknowledgment from [such a system] establishes that a record was received".
-- "(e) ... even if no individual is aware of its receipt."
def isReceived (c : Case) : Option Bool :=
  if c.agreedDifferentReceiveMethod || c.awareNotActuallyReceived then none
  else some ((c.entersDesignatedSystem && c.processableForm && c.recipientCanRetrieve)
    || c.acknowledgmentFromRecipientSystem)

/-- Where the record is deemed sent from (P04-P07): the sender's place of business, or residence if none; the expressly provided/agreed place overrides. -/
-- "Unless otherwise expressly provided in the electronic record or agreed ..., an electronic record is
-- deemed to be sent from the sender's place of business"; "(2) If the sender ... does not have a place
-- of business, the place of business is the sender's ... residence".
def deemedSendPlace (c : Case) : Place :=
  if c.placeExpresslyProvidedOrAgreed then Place.ExpressOrAgreed
  else if c.senderHasBusiness then Place.Business
  else Place.Residence

/-- Where the record is deemed received (P04-P07): the recipient's place of business, or residence if an individual acting on their own behalf or if no place of business; the expressly provided/agreed place overrides. -/
-- "... received at the recipient's place of business or, if the recipient is an individual acting on
-- his or her own behalf, at the recipient's place of residence." The individual exception attaches to
-- the recipient even if they have a business.
def deemedReceiptPlace (c : Case) : Place :=
  if c.placeExpresslyProvidedOrAgreed then Place.ExpressOrAgreed
  else if c.recipientIndividualOwnBehalf then Place.Residence
  else if c.recipientHasBusiness then Place.Business
  else Place.Residence

#guard isSent { addressedProperly := true, entersSystemOutsideSenderControl := true } = some true
#guard isSent { addressedProperly := true, entersRecipientControlledRegion := true } = some true
#guard isSent { addressedProperly := true } = some false
#guard isSent { entersSystemOutsideSenderControl := true } = some false
#guard isSent { agreedDifferentSendMethod := true, addressedProperly := true, entersSystemOutsideSenderControl := true } = none
#guard isSent { awareNotActuallySent := true, addressedProperly := true, entersSystemOutsideSenderControl := true } = none
#guard isReceived { entersDesignatedSystem := true, processableForm := true, recipientCanRetrieve := true } = some true
#guard isReceived { entersDesignatedSystem := true, processableForm := true } = some false
#guard isReceived { entersDesignatedSystem := true, recipientCanRetrieve := true } = some false
#guard isReceived { acknowledgmentFromRecipientSystem := true } = some true
#guard isReceived { agreedDifferentReceiveMethod := true } = none
#guard isReceived { awareNotActuallyReceived := true } = none
#guard deemedSendPlace {} = Place.Business
#guard deemedSendPlace { senderHasBusiness := false } = Place.Residence
#guard deemedSendPlace { placeExpresslyProvidedOrAgreed := true } = Place.ExpressOrAgreed
#guard deemedReceiptPlace {} = Place.Business
#guard deemedReceiptPlace { recipientIndividualOwnBehalf := true } = Place.Residence
#guard deemedReceiptPlace { recipientHasBusiness := false } = Place.Residence
#guard deemedReceiptPlace { placeExpresslyProvidedOrAgreed := true, recipientIndividualOwnBehalf := true } = Place.ExpressOrAgreed

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- sent: addressed, outside sender control (P01): (a)(1)
#guard (isSent {addressedProperly := true, entersSystemOutsideSenderControl := true} == some true)

-- sent: addressed, recipient region (P01): (a)(2)
#guard (isSent {addressedProperly := true, entersRecipientControlledRegion := true} == some true)

-- addressed but entered no system (P01): neither (1) nor (2)
#guard (isSent {addressedProperly := true} == some false)

-- not addressed properly (P01): must be addressed or directed properly
#guard (isSent {entersSystemOutsideSenderControl := true, entersRecipientControlledRegion := true} == some false)

-- agreed send method (P01): agreed method governs
#guard (isSent {agreedDifferentSendMethod := true, addressedProperly := true, entersSystemOutsideSenderControl := true} == (none : Option Bool))

-- aware not sent (P10): other law determines effect
#guard (isSent {awareNotActuallySent := true, addressedProperly := true, entersSystemOutsideSenderControl := true} == (none : Option Bool))

-- aware not received does not affect sending (P01 P10): P10 for receipt only; sending still under (a)
#guard (isSent {awareNotActuallyReceived := true, addressedProperly := true, entersSystemOutsideSenderControl := true} == some true)

-- received: designated, processable, retrievable (P02): all (b) elements
#guard (isReceived {entersDesignatedSystem := true, processableForm := true, recipientCanRetrieve := true} == some true)

-- not retrievable (P02): recipient must be able to retrieve
#guard (isReceived {entersDesignatedSystem := true, processableForm := true, recipientCanRetrieve := false} == some false)

-- not processable (P02): must be processable
#guard (isReceived {entersDesignatedSystem := true, processableForm := false, recipientCanRetrieve := true} == some false)

-- not designated system (P02): must enter designated/used system
#guard (isReceived {entersDesignatedSystem := false, processableForm := true, recipientCanRetrieve := true} == some false)

-- acknowledgment establishes receipt (P09): acknowledgment establishes record was received
#guard (isReceived {acknowledgmentFromRecipientSystem := true} == some true)

-- agreed receive method (P02): agreed method governs
#guard (isReceived {agreedDifferentReceiveMethod := true, entersDesignatedSystem := true, processableForm := true, recipientCanRetrieve := true} == (none : Option Bool))

-- aware not received (P10): other law determines effect
#guard (isReceived {awareNotActuallyReceived := true, entersDesignatedSystem := true, processableForm := true, recipientCanRetrieve := true} == (none : Option Bool))

-- agreed send method does not affect receipt (P02): receipt agreement is separate
#guard (isReceived {agreedDifferentSendMethod := true, entersDesignatedSystem := true, processableForm := true, recipientCanRetrieve := true} == some true)

-- send place default business (P04): sent from sender's place of business
#guard (deemedSendPlace {} == Place.Business)

-- sender no business (P07): residence if no place of business
#guard (deemedSendPlace {senderHasBusiness := false} == Place.Residence)

-- send place agreed (P04): unless otherwise expressly provided or agreed
#guard (deemedSendPlace {placeExpresslyProvidedOrAgreed := true, senderHasBusiness := false} == Place.ExpressOrAgreed)

-- receipt default business (P04): received at recipient's place of business
#guard (deemedReceiptPlace {} == Place.Business)

-- individual on own behalf (P04): individual acting on own behalf: residence
#guard (deemedReceiptPlace {recipientIndividualOwnBehalf := true, recipientHasBusiness := true} == Place.Residence)

-- recipient no business (P07): residence if no place of business
#guard (deemedReceiptPlace {recipientHasBusiness := false} == Place.Residence)

-- receipt place agreed overrides individual (P04): express provision governs
#guard (deemedReceiptPlace {placeExpresslyProvidedOrAgreed := true, recipientIndividualOwnBehalf := true} == Place.ExpressOrAgreed)

end CaliforniaLaw.CIV.S1633_15
