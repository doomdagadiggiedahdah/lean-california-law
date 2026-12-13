/-!
# Civil Code § 1633.8

Status: **passed**

## The law

Stats. 1999, Ch. 428, Sec. 1 (SB 820, 1999-00 session). In force from 2000-01-01.

**P01** (a) If parties have agreed to conduct a transaction by electronic means and a law requires a person to provide, send, or deliver information in writing to another person, that requirement is satisfied if the information is provided, sent, or delivered, as the case may be, in an electronic record capable of retention by the recipient at the time of receipt.

**P02** An electronic record is not capable of retention by the recipient if the sender or its information processing system inhibits the ability of the recipient to print or store the electronic
record.

**P03** (b) If a law other than this title requires a record to be posted or displayed in a certain manner, to be sent, communicated, or transmitted by a specified method, or to contain information that is formatted in a certain manner, all of the following rules apply:

**P04** (1) The record shall be posted or displayed in the manner specified in the other law.

**P05** (2) Except as otherwise provided in paragraph (2) of subdivision (d), the record shall be sent, communicated, or transmitted by the method specified in the other law.

**P06** (3) The record shall contain the information formatted in the manner specified in the other law.

**P07** (c) If a sender inhibits the ability of a recipient to store or print an
electronic record, the electronic record is not enforceable against the recipient.

**P08** (d) The requirements of this section may not be varied by agreement, except as follows:

**P09** (1) To the extent a law other than this title requires information to be provided, sent, or delivered in writing but permits that requirement to be varied by agreement, the requirement under subdivision (a) that the information be in the form of an electronic record capable of retention may also be varied by agreement.

**P10** (2) A requirement under a law other than this title to send, communicate, or transmit a record by first-class mail may be varied by agreement to the extent permitted by the other law.
-/

/-!
## Choices made where the text is open

- If the parties validly vary the retention requirement (P09) and the sender still inhibits printing or storing, is the record enforceable under P07? Modelled: no, (c) is not varied.
- Does a valid variation of the retention requirement still need the parties to have agreed to electronic means? Modelled: yes.
- When no law requires a writing, is the "requirement satisfied"? Modelled as true (nothing to satisfy).
- Subdivision (b) rules on posting, display, method and format, and the first-class mail variation in (d)(2), are not modelled because the header has no fields for them.
- Information not delivered electronically (deliveredElectronically false): the section says nothing about non-electronic delivery.
- Retention validly varied by agreement but no agreement to conduct the transaction electronically.
- No law requiring writing delivery (lawRequiresWritingDelivery false): nothing to satisfy.
-/

/-!
## Points a checker marked as unclear or missing

- senderInhibitsPrintOrStore merges inhibition by the sender (P07) with inhibition by the sender's information processing system (P02). The code makes a system-only inhibition also unenforceable under P07. Treating the sender's own system as the sender is a fair reading.
- P09 allows variation 'to the extent' the other law permits. The code treats this as all-or-nothing (a Bool), which is a fair simplification.
- subdivision (b) (P03-P06: posting, display, method and format requirements of other laws) and the first-class-mail variation (P10) are not modeled. Whether a record meets another law's method or format rule cannot be expressed.
- P01 asks whether the record is capable of retention 'at the time of receipt'. There is no field for when an inhibition began, so a record that becomes inhibited only after receipt cannot be expressed.
-/

namespace CaliforniaLaw.CIV.S1633_8

/-- A requirement under another law to provide, send or deliver information in writing, tested against an electronic record. -/
structure Case where
  /-- True if the parties agreed to conduct the transaction by electronic means (P01). -/
  agreedElectronic : Bool := false
  /-- True if a law requires a person to provide, send or deliver information in writing to another (P01). -/
  lawRequiresWritingDelivery : Bool := true
  /-- True if the information was provided, sent or delivered as an electronic record (P01). -/
  deliveredElectronically : Bool := true
  /-- True if the sender or its information processing system inhibits the recipient's ability to print or store the record (P02, P07). -/
  senderInhibitsPrintOrStore : Bool := false
  /-- True if the other law permits its writing requirement to be varied by agreement (P09). -/
  otherLawPermitsVariation : Bool := false
  /-- True if the parties agreed to vary the requirement that the record be capable of retention (P09). -/
  partiesVariedRetention : Bool := false
  deriving DecidableEq, Repr

/-- Is the other law's requirement to provide information in writing satisfied by the electronic delivery? True if parties agreed to electronic means and the record is capable of retention (not inhibited), or the retention requirement was validly varied by agreement (P01, P02, P09). Does NOT cover posting, display, format or method rules of subdivision (b), or other requirements of the other law. -/
-- P01: "If parties have agreed to conduct a transaction by electronic means and a law requires a person to provide, send, or deliver information in writing to another person, that requirement is satisfied if the information is provided, sent, or delivered ... in an electronic record capable of retention by the recipient at the time of receipt."
-- P02: "An electronic record is not capable of retention by the recipient if the sender or its information processing system inhibits the ability of the recipient to print or store the electronic record."
-- P09: "To the extent a law other than this title requires information to be provided, sent, or delivered in writing but permits that requirement to be varied by agreement, the requirement under subdivision (a) that the information be in the form of an electronic record capable of retention may also be varied by agreement."
-- Reading: variation removes only the retention condition; electronic agreement and electronic delivery are still needed.
-- Reading: if no law requires a writing there is nothing to satisfy, so true.
def writingRequirementSatisfied (c : Case) : Bool :=
  if c.lawRequiresWritingDelivery then
    c.agreedElectronic && c.deliveredElectronically &&
      (!c.senderInhibitsPrintOrStore || (c.otherLawPermitsVariation && c.partiesVariedRetention))
  else true

/-- Is the electronic record enforceable against the recipient? False if the sender inhibited the recipient's ability to store or print it (P07); true otherwise as far as this section goes. Does NOT cover other defenses. -/
-- P07: "If a sender inhibits the ability of a recipient to store or print an electronic record, the electronic record is not enforceable against the recipient."
-- Reading: variation by agreement under (d) does not lift this rule.
def enforceableAgainstRecipient (c : Case) : Bool :=
  !c.senderInhibitsPrintOrStore

#guard writingRequirementSatisfied {} == false
#guard writingRequirementSatisfied { agreedElectronic := true } == true
#guard writingRequirementSatisfied { agreedElectronic := true, senderInhibitsPrintOrStore := true } == false
#guard writingRequirementSatisfied { agreedElectronic := true, senderInhibitsPrintOrStore := true, otherLawPermitsVariation := true, partiesVariedRetention := true } == true
#guard writingRequirementSatisfied { agreedElectronic := true, senderInhibitsPrintOrStore := true, partiesVariedRetention := true } == false
#guard writingRequirementSatisfied { agreedElectronic := true, senderInhibitsPrintOrStore := true, otherLawPermitsVariation := true } == false
#guard writingRequirementSatisfied { agreedElectronic := true, deliveredElectronically := false } == false
#guard writingRequirementSatisfied { lawRequiresWritingDelivery := false } == true
#guard enforceableAgainstRecipient {} == true
#guard enforceableAgainstRecipient { senderInhibitsPrintOrStore := true } == false
#guard enforceableAgainstRecipient { senderInhibitsPrintOrStore := true, otherLawPermitsVariation := true, partiesVariedRetention := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- agreed electronic, retainable record (P01): electronic record capable of retention satisfies writing requirement
#guard (writingRequirementSatisfied { agreedElectronic := true } == true)

-- no agreement to electronic means (P01): rule applies only if parties agreed to transact electronically
#guard (writingRequirementSatisfied {} == false)

-- agreed, sender inhibits print/store (P01 P02): record not capable of retention
#guard (writingRequirementSatisfied { agreedElectronic := true, senderInhibitsPrintOrStore := true } == false)

-- inhibited, other law permits variation, parties varied (P02 P09): retention requirement validly varied by agreement
#guard (writingRequirementSatisfied { agreedElectronic := true, senderInhibitsPrintOrStore := true, otherLawPermitsVariation := true, partiesVariedRetention := true } == true)

-- inhibited, other law permits variation, no variation agreed (P02 P09): no agreement varying retention
#guard (writingRequirementSatisfied { agreedElectronic := true, senderInhibitsPrintOrStore := true, otherLawPermitsVariation := true } == false)

-- inhibited, parties varied but other law forbids variation (P08 P09): may not be varied unless the other law permits
#guard (writingRequirementSatisfied { agreedElectronic := true, senderInhibitsPrintOrStore := true, partiesVariedRetention := true } == false)

-- not inhibited, variation flags irrelevant (P01 P09): retainable record satisfies anyway
#guard (writingRequirementSatisfied { agreedElectronic := true, otherLawPermitsVariation := true, partiesVariedRetention := true } == true)

-- enforceable when not inhibited (P07): nothing in section bars enforcement
#guard (enforceableAgainstRecipient {} == true)

-- not enforceable when sender inhibits (P07): sender inhibited storing or printing
#guard (enforceableAgainstRecipient { senderInhibitsPrintOrStore := true } == false)

-- inhibited, even with valid retention variation (P07 P08 P09): P09 only varies subdivision (a); (c) cannot be varied
#guard (enforceableAgainstRecipient { agreedElectronic := true, senderInhibitsPrintOrStore := true, otherLawPermitsVariation := true, partiesVariedRetention := true } == false)

-- enforceable, not inhibited, agreed (P07): no inhibition
#guard (enforceableAgainstRecipient { agreedElectronic := true } == true)

-- inhibited, agreed electronic (P07): sender inhibited storing or printing
#guard (enforceableAgainstRecipient { agreedElectronic := true, senderInhibitsPrintOrStore := true } == false)

end CaliforniaLaw.CIV.S1633_8
