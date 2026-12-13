/-!
# Commercial Code § 7504

Status: **passed with doubts**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) A transferee of a document of title, whether negotiable or nonnegotiable, to which the document has been delivered but not duly negotiated, acquires the title and rights that its transferor had or had actual authority to convey.

**P02** (b) In the case of a transfer of a nonnegotiable document of title, until but not after the bailee receives notice of the transfer, the rights of the transferee may be defeated:

**P03** (1) by those creditors of the transferor which could treat the transfer as void under Section 2402 or 10308;

**P04** (2) by a buyer from the transferor in ordinary course of business if the bailee has delivered the goods to the buyer or received notification of the buyer’s rights;

**P05** (3) by a lessee from the transferor in
ordinary course of business if the bailee has delivered the goods to the lessee or received notification of the lessee’s rights; or

**P06** (4) as against the bailee, by good-faith dealings of the bailee with the transferor.

**P07** (c) A diversion or other change of shipping instructions by the consignor in a nonnegotiable bill of lading which causes the bailee not to deliver the goods to the consignee defeats the consignee’s title to the goods if the goods have been delivered to a buyer in ordinary course of business or a lessee in ordinary course of business and, in any event, defeats the consignee’s rights against the bailee.

**P08** (d) Delivery of the goods pursuant to a nonnegotiable document of title may be stopped by a seller under Section 2705 or a lessor under Section 10526, subject to the requirements of due notification in those sections.

**P09** A bailee that honors the seller’s or lessor’s instructions is entitled to be indemnified by the
seller or lessor against any resulting loss or expense.
-/

/-!
## Doubts

- (b) applies only 'until but not after' the bailee receives notice of the transfer, so what matters is whether the defeating event (delivery to or notification of an ordinary-course buyer or lessee, or the bailee's good-faith dealings) came before that notice. baileeReceivedNotice is a single undated Boolean, so the facts cannot express that order and readers will disagree about which moment it refers to. For example: On day 3 the bailee is notified of an ordinary-course buyer's rights. On day 5 the bailee receives notice of the transfer. The transferee's rights were defeated on day 3. But baileeReceivedNotice=true (as of now) gives 0. Reverse the dates (transfer notice on day 3, buyer notification on day 5) and the rights are not defeated, yet the same Booleans read 'as of the buyer event' would give 1.
-/

/-!
## Choices made where the text is open

- Header models one defeater per Case; if several could apply at once, the caller must evaluate each separately. Is that intended?
- Header has no field for whether the buyer/lessee is actually "in ordinary course"; the defeater choice is assumed to imply it.
- Header has no field for whether the bailee's notice came before or after the defeating event; only a single notified flag is used.
-/

/-!
## Points a checker marked as unclear or missing

- Each case has a single defeater. The 'or' list is treated as alternatives, one checked per case. That is a fair reading.
- Only subdivision (b) is modelled. The transferee's acquired title under (a) (P01), diversion by the consignor under (c) (P07), stoppage of delivery under (d) (P08) and the bailee's indemnity (P09) have no facts or functions, so no answer can be given for them.
- The buyer and lessee defeaters have no fact saying the buyer or lessee is 'in ordinary course of business'. The enum names (ordinaryCourseBuyer/Lessee) assume it, so a buyer who is not in ordinary course cannot be described.
-/

namespace CaliforniaLaw.COM.S7504

/-- Who might defeat the transferee's rights under subdivision (b) (P03-P06). -/
inductive Defeater where
  /-- Creditors of the transferor who could treat the transfer as void under Section 2402 or 10308 (P03). -/
  | voidingCreditor
  /-- Buyer from the transferor in ordinary course of business (P04). -/
  | ordinaryCourseBuyer
  /-- Lessee from the transferor in ordinary course of business (P05). -/
  | ordinaryCourseLessee
  /-- The bailee, by good-faith dealings with the transferor (P06). -/
  | bailee
  deriving DecidableEq, Repr

/-- Facts about a transfer of a document of title that was delivered but not duly negotiated. -/
structure Case where
  /-- Whether the document is nonnegotiable (P02). -/
  nonnegotiable : Bool := true
  /-- Whether the bailee has received notice of the transfer to the transferee (P02). -/
  baileeNotified : Bool := false
  /-- The party claiming to defeat the transferee (P03-P06). -/
  defeater : Defeater := Defeater.voidingCreditor
  /-- For voidingCreditor: whether the creditor could treat the transfer as void under Section 2402 or 10308 (P03). -/
  creditorCouldVoid : Bool := false
  /-- For buyer/lessee: whether the bailee has delivered the goods to that buyer/lessee or received notification of their rights (P04, P05). -/
  deliveredOrNotifiedOfDefeater : Bool := false
  /-- For bailee: whether the bailee dealt with the transferor in good faith (P06). -/
  baileeGoodFaith : Bool := false
  deriving DecidableEq, Repr

/-- Whether the transferee's rights may be defeated by the stated defeater under subdivision (b): only for a nonnegotiable document and only before the bailee receives notice, and the defeater's own condition holds. Does NOT cover diversion (c) or stoppage (d), or the transferee's title in (a). -/
-- (b) "In the case of a transfer of a nonnegotiable document of title, until but not after
-- the bailee receives notice of the transfer, the rights of the transferee may be defeated:
-- (1) by those creditors of the transferor which could treat the transfer as void ...;
-- (2) by a buyer ... in ordinary course of business if the bailee has delivered the goods
-- to the buyer or received notification of the buyer's rights; (3) [same for lessee];
-- or (4) as against the bailee, by good-faith dealings of the bailee with the transferor."
-- Reading: the four items are alternatives; the case's single defeater picks which applies.
def rightsMayBeDefeated (c : Case) : Bool :=
  if c.nonnegotiable && !c.baileeNotified then
    match c.defeater with
    | Defeater.voidingCreditor => c.creditorCouldVoid
    | Defeater.ordinaryCourseBuyer => c.deliveredOrNotifiedOfDefeater
    | Defeater.ordinaryCourseLessee => c.deliveredOrNotifiedOfDefeater
    | Defeater.bailee => c.baileeGoodFaith
  else false

#guard rightsMayBeDefeated { creditorCouldVoid := true } = true
#guard rightsMayBeDefeated { creditorCouldVoid := false } = false
#guard rightsMayBeDefeated { creditorCouldVoid := true, baileeNotified := true } = false
#guard rightsMayBeDefeated { creditorCouldVoid := true, nonnegotiable := false } = false
#guard rightsMayBeDefeated { defeater := Defeater.ordinaryCourseBuyer, deliveredOrNotifiedOfDefeater := true } = true
#guard rightsMayBeDefeated { defeater := Defeater.ordinaryCourseBuyer } = false
#guard rightsMayBeDefeated { defeater := Defeater.ordinaryCourseLessee, deliveredOrNotifiedOfDefeater := true } = true
#guard rightsMayBeDefeated { defeater := Defeater.ordinaryCourseLessee, deliveredOrNotifiedOfDefeater := true, baileeNotified := true } = false
#guard rightsMayBeDefeated { defeater := Defeater.bailee, baileeGoodFaith := true } = true
#guard rightsMayBeDefeated { defeater := Defeater.bailee, baileeGoodFaith := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- voiding creditor, before notice (P02 P03): creditor could treat transfer void
#guard (rightsMayBeDefeated {defeater := Defeater.voidingCreditor, creditorCouldVoid := true} == true)

-- creditor who could not void (P03): only creditors who could void
#guard (rightsMayBeDefeated {defeater := Defeater.voidingCreditor, creditorCouldVoid := false} == false)

-- voiding creditor after bailee notified (P02): not after bailee receives notice
#guard (rightsMayBeDefeated {baileeNotified := true, defeater := Defeater.voidingCreditor, creditorCouldVoid := true} == false)

-- negotiable document, voiding creditor (P02): (b) applies to nonnegotiable documents
#guard (rightsMayBeDefeated {nonnegotiable := false, defeater := Defeater.voidingCreditor, creditorCouldVoid := true} == false)

-- buyer, goods delivered (P04): bailee delivered to buyer
#guard (rightsMayBeDefeated {defeater := Defeater.ordinaryCourseBuyer, deliveredOrNotifiedOfDefeater := true} == true)

-- buyer, no delivery or notification (P04): condition not met
#guard (rightsMayBeDefeated {defeater := Defeater.ordinaryCourseBuyer, deliveredOrNotifiedOfDefeater := false} == false)

-- buyer, delivered, but bailee notified of transfer (P02 P04): not after notice
#guard (rightsMayBeDefeated {baileeNotified := true, defeater := Defeater.ordinaryCourseBuyer, deliveredOrNotifiedOfDefeater := true} == false)

-- lessee, delivered (P05): bailee delivered to lessee
#guard (rightsMayBeDefeated {defeater := Defeater.ordinaryCourseLessee, deliveredOrNotifiedOfDefeater := true} == true)

-- lessee, not delivered (P05): condition not met
#guard (rightsMayBeDefeated {defeater := Defeater.ordinaryCourseLessee, deliveredOrNotifiedOfDefeater := false} == false)

-- lessee, negotiable document (P02 P05): only nonnegotiable
#guard (rightsMayBeDefeated {nonnegotiable := false, defeater := Defeater.ordinaryCourseLessee, deliveredOrNotifiedOfDefeater := true} == false)

-- bailee good faith (P06): good-faith dealings of bailee
#guard (rightsMayBeDefeated {defeater := Defeater.bailee, baileeGoodFaith := true} == true)

-- bailee not in good faith (P06): good faith required
#guard (rightsMayBeDefeated {defeater := Defeater.bailee, baileeGoodFaith := false} == false)

-- bailee good faith after notice (P02 P06): not after notice
#guard (rightsMayBeDefeated {baileeNotified := true, defeater := Defeater.bailee, baileeGoodFaith := true} == false)

end CaliforniaLaw.COM.S7504
