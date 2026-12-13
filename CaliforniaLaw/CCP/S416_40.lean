/-!
# Code of Civil Procedure § 416.40

Status: **passed**

## The law

Stats. 2004, Ch. 178, Sec. 3 (SB 1746, 2003-04 session). In force from 2005-01-01.

**P01** A summons may be served on an unincorporated association (including a partnership) by delivering a copy of the summons and of the complaint:

**P02** (a) If the association is a general or limited partnership, to the person designated as agent for service of process in a statement filed with the Secretary of State or to a general partner or the general manager of the partnership;

**P03** (b) If the association is not a general or limited
partnership, to the person designated as agent for service of process in a statement filed with the Secretary of State or to the president or other head of the association, a vice president, a secretary or assistant secretary, a treasurer or assistant treasurer, a general manager, or a person authorized by the association to receive service of process;

**P04** (c) When authorized by Section 18220 of the Corporations Code, as provided by that section.
-/

/-!
## Choices made where the text is open

- Does subdivision (c) (Corp. Code 18220) still require delivery of both summons and complaint to a listed person? I treated (c) as standing on its own: if the 18220 flag is true, service is valid whatever the delivery or recipient.
- Does an association that is not a partnership but names a "general partner" count? I read (b) as not including a general partner.
- Whether a person is validly "designated as agent" by a filed statement is taken as the recipient value; the header has no fact for the filing itself.
- Service under Corporations Code 18220 (P04) where the summons and complaint were not both delivered: the method is left to that section.
- Partnership served on a person authorized by it to receive process: P02 does not list such a person.
-/

/-!
## Points a checker marked as unclear or missing

- Under P04, service authorized by Corp. Code 18220 is decided by that flag alone, without the copies of summons and complaint required by the opening words (P01). The flag means 'as provided by that section', which can take in that section's own delivery rules, so this is a fair reading.
-/

namespace CaliforniaLaw.CCP.S416_40

/-- Who in the association the summons and complaint were delivered to. -/
inductive Recipient where
  /-- The person designated as agent for service of process in a statement filed with the Secretary of State (P02, P03). -/
  | designatedAgent
  /-- A general partner (P02). -/
  | generalPartner
  /-- The general manager (P02, P03). -/
  | generalManager
  /-- The president or other head of the association (P03). -/
  | presidentOrHead
  /-- A vice president (P03). -/
  | vicePresident
  /-- A secretary or assistant secretary (P03). -/
  | secretary
  /-- A treasurer or assistant treasurer (P03). -/
  | treasurer
  /-- A person authorized by the association to receive service of process (P03). -/
  | authorizedPerson
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about service of a summons on an unincorporated association. -/
structure Case where
  /-- The association is a general or limited partnership (P02); otherwise P03 applies. -/
  isPartnership : Bool := false
  /-- Who received the delivery. -/
  recipient : Recipient := Recipient.other
  /-- Both a copy of the summons and a copy of the complaint were delivered (P01). -/
  deliveredSummonsAndComplaint : Bool := true
  /-- Service is authorized by Corporations Code section 18220 and made as that section provides (P04); a single yes/no left to that section. -/
  authorizedUnderCorpCode18220 : Bool := false
  deriving DecidableEq, Repr

/- Helper (P02): "to the person designated as agent for service of process in a statement filed
   with the Secretary of State or to a general partner or the general manager of the partnership". -/
def partnershipRecipient (r : Recipient) : Bool :=
  match r with
  | Recipient.designatedAgent => true
  | Recipient.generalPartner => true
  | Recipient.generalManager => true
  | _ => false

/- Helper (P03): "to the person designated as agent ... or to the president or other head of the
   association, a vice president, a secretary or assistant secretary, a treasurer or assistant
   treasurer, a general manager, or a person authorized by the association to receive service". -/
def otherAssociationRecipient (r : Recipient) : Bool :=
  match r with
  | Recipient.designatedAgent => true
  | Recipient.presidentOrHead => true
  | Recipient.vicePresident => true
  | Recipient.secretary => true
  | Recipient.treasurer => true
  | Recipient.generalManager => true
  | Recipient.authorizedPerson => true
  | _ => false

/-- Whether service is valid under this section. Does not cover other methods of service. -/
/- "A summons may be served on an unincorporated association (including a partnership) by
   delivering a copy of the summons and of the complaint: (a) ... (b) ... (c) When authorized by
   Section 18220 of the Corporations Code, as provided by that section."
   Subdivisions (a)/(b) require delivery of both documents to the right recipient. Subdivision (c)
   is decided wholly by the 18220 flag, independent of delivery and recipient (see the open points above). -/
def serviceValid (c : Case) : Bool :=
  (c.deliveredSummonsAndComplaint &&
    (if c.isPartnership then partnershipRecipient c.recipient else otherAssociationRecipient c.recipient))
  || c.authorizedUnderCorpCode18220

-- Tests
#guard serviceValid { isPartnership := true, recipient := Recipient.generalPartner } == true
#guard serviceValid { isPartnership := true, recipient := Recipient.designatedAgent } == true
#guard serviceValid { isPartnership := true, recipient := Recipient.generalManager } == true
#guard serviceValid { isPartnership := true, recipient := Recipient.presidentOrHead } == false
#guard serviceValid { isPartnership := true, recipient := Recipient.authorizedPerson } == false
#guard serviceValid { isPartnership := false, recipient := Recipient.generalPartner } == false
#guard serviceValid { isPartnership := false, recipient := Recipient.presidentOrHead } == true
#guard serviceValid { isPartnership := false, recipient := Recipient.vicePresident } == true
#guard serviceValid { isPartnership := false, recipient := Recipient.secretary } == true
#guard serviceValid { isPartnership := false, recipient := Recipient.treasurer } == true
#guard serviceValid { isPartnership := false, recipient := Recipient.authorizedPerson } == true
#guard serviceValid { isPartnership := false, recipient := Recipient.other } == false
#guard serviceValid { recipient := Recipient.generalManager, deliveredSummonsAndComplaint := false } == false
#guard serviceValid { recipient := Recipient.other, authorizedUnderCorpCode18220 := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- partnership general partner (P01 P02): general partner listed
#guard (serviceValid {isPartnership := true, recipient := Recipient.generalPartner} == true)

-- partnership designated agent (P02): designated agent
#guard (serviceValid {isPartnership := true, recipient := Recipient.designatedAgent} == true)

-- partnership general manager (P02): general manager
#guard (serviceValid {isPartnership := true, recipient := Recipient.generalManager} == true)

-- partnership vice president (P02): not listed for partnerships
#guard (serviceValid {isPartnership := true, recipient := Recipient.vicePresident} == false)

-- partnership treasurer (P02): not listed for partnerships
#guard (serviceValid {isPartnership := true, recipient := Recipient.treasurer} == false)

-- association general partner (P03): not listed in (b)
#guard (serviceValid {isPartnership := false, recipient := Recipient.generalPartner} == false)

-- association president (P03): president or head
#guard (serviceValid {recipient := Recipient.presidentOrHead} == true)

-- association vice president (P03): vice president
#guard (serviceValid {recipient := Recipient.vicePresident} == true)

-- association secretary (P03): secretary or assistant
#guard (serviceValid {recipient := Recipient.secretary} == true)

-- association treasurer (P03): treasurer or assistant
#guard (serviceValid {recipient := Recipient.treasurer} == true)

-- association authorized person (P03): authorized person
#guard (serviceValid {recipient := Recipient.authorizedPerson} == true)

-- association designated agent (P03): designated agent
#guard (serviceValid {recipient := Recipient.designatedAgent} == true)

-- association general manager (P03): general manager
#guard (serviceValid {recipient := Recipient.generalManager} == true)

-- association other (P03): not listed
#guard (serviceValid {recipient := Recipient.other} == false)

-- partnership other (P02): not listed
#guard (serviceValid {isPartnership := true, recipient := Recipient.other} == false)

-- summons only to president (P01): summons and complaint must both be delivered
#guard (serviceValid {recipient := Recipient.presidentOrHead, deliveredSummonsAndComplaint := false} == false)

-- summons only to general partner (P01): both copies needed
#guard (serviceValid {isPartnership := true, recipient := Recipient.generalPartner, deliveredSummonsAndComplaint := false} == false)

-- corp code 18220 other recipient (P04): (c) per Section 18220
#guard (serviceValid {recipient := Recipient.other, authorizedUnderCorpCode18220 := true} == true)

end CaliforniaLaw.CCP.S416_40
