/-!
# Commercial Code § 2319

Status: **passed with doubts**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Unless otherwise agreed the term F.O.B. (which means “free on board”) at a named place, even though used only in connection with the stated price, is a delivery term under which

**P02** (a) When the term is F.O.B. the place of shipment, the seller must at that place ship the goods in the manner provided in this division (Section 2504) and bear the expense and risk of putting them into the possession of the carrier; or

**P03** (b) When the term is F.O.B. the place of destination, the seller must at his own expense and risk transport the goods to that place and there tender delivery of them in the manner provided in this division (Section 2503);

**P04** (c) When under either (a) or (b) the term is also F.O.B. vessel, car or other vehicle, the seller must in addition at his own expense and risk load the goods on board.

**P05** If the term is F.O.B. vessel the buyer must name the vessel and in an appropriate case
the seller must comply with the provisions of this division on the form of bill of lading (Section 2323).

**P06** (2) Unless otherwise agreed the term F.A.S. vessel (which means “free alongside”) at a named port, even though used only in connection with the stated price, is a delivery term under which the seller must

**P07** (a) At his own expense and risk deliver the goods alongside the vessel in the manner usual in that port or on a dock designated and provided by the buyer; and

**P08** (b) Obtain and tender a receipt for the goods in exchange for which the carrier is under a duty to issue a bill of lading.

**P09** (3) Unless otherwise agreed in any case falling within subdivision (1)(a) or (c) or subdivision (2) the buyer must seasonably give any needed instructions for making delivery, including when the term is F.A.S. or F.O.B. the loading berth of the vessel and in an appropriate case its name and sailing date.

**P10** The
seller may treat the failure of needed instructions as a failure of co-operation under this division (Section 2311).

**P11** He may also at his option move the goods in any reasonable manner preparatory to delivery or shipment.

**P12** (4) Under the term F.O.B. vessel or F.A.S. unless otherwise agreed the buyer must make payment against tender of the required documents and the seller may not tender nor the buyer demand delivery of the goods in substitution for the documents.
-/

/-!
## Doubts

- P09 imposes the buyer's instruction duty in any case under subdivision (1)(c). P04 defines (1)(c) as a term that is also F.O.B. vessel, car or other vehicle 'under either (a) or (b)', which includes F.O.B. destination. The doc comment on buyerMustGiveInstructions limits (c) to the shipment case. Under it, term=FobDestination with a conveyance gives no instruction duty. For example: The contract says 'F.O.B. car, buyer's city' (F.O.B. destination plus car), and nothing is agreed about instructions. Under P09 via (1)(c), the buyer must seasonably give needed delivery instructions. Following the doc comment, the answer comes out false.
-/

/-!
## Choices made where the text is open

- P09: "(1)(a) or (c)" — I read (c) as including F.O.B. destination also F.O.B. vehicle, so the buyer must give instructions there too. Confirm.
- P09: "F.O.B. the loading berth of the vessel" is not a separate TermKind; header has no such term. Header may be missing it.
- P12: "F.O.B. vessel" read as shipment or destination term with alsoOnBoardVehicle and vehicleIsVessel both true. Confirm.
- P01/P04: "agreedOtherwise" is a single flag, so partial agreements (changing only some duties) cannot be expressed; header may be missing finer facts.
- P10: "failure of needed instructions" read as buyer not seasonably giving instructions that were needed.
- vehicleIsVessel true while alsoOnBoardVehicle false, or alsoOnBoardVehicle true with term F.A.S. or other: inconsistent facts, section does not say.
-/

/-!
## Points a checker marked as unclear or missing

- P12 applies 'under the term F.O.B. vessel' without requiring (1)(a) or (1)(b). The code needs term = fobShipment or fobDestination before payment against documents applies. So {term := .other, alsoOnBoardVehicle := true, vehicleIsVessel := true} returns false. The model treats F.O.B. vessel as a modifier of (a)/(b), which matches P04's wording 'under either (a) or (b)'. A bare F.O.B. vessel term is in substance a shipment term, so this is a fair modelling choice, not an error.
- vehicleIsVessel = true with alsoOnBoardVehicle = false is a contradictory input. The code treats it as not F.O.B. vessel. That is a reasonable way to handle it.
- P05 (buyer must name the vessel; seller's bill-of-lading duties), P07/P08 (F.A.S. delivery alongside and receipt), P02 (shipment duties) and P11 (seller may move the goods) have no outputs. Nothing in the code contradicts them; they are simply not modelled.
- P09 limits the duty to 'needed' instructions, and its content depends on the term (loading berth; vessel name and sailing date in an appropriate case). The single neededInstructionsNotGiven flag folds all of this into one fact supplied by the caller.
-/

namespace CaliforniaLaw.COM.S2319

/-- The basic delivery term used in the price (COM 2319). -/
inductive TermKind where
  /-- F.O.B. the place of shipment (P02). -/
  | fobShipment
  /-- F.O.B. the place of destination (P03). -/
  | fobDestination
  /-- F.A.S. vessel at a named port (P06). -/
  | fasVessel
  /-- Any other term. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a delivery term in a sale of goods (COM 2319). -/
structure Case where
  /-- P01, P06: the basic term. -/
  term : TermKind := TermKind.other
  /-- P04: the term is also F.O.B. vessel, car or other vehicle (applies with F.O.B. shipment or destination). -/
  alsoOnBoardVehicle : Bool := false
  /-- P05, P12: that vehicle is a vessel (the term is F.O.B. vessel). -/
  vehicleIsVessel : Bool := false
  /-- P01, P06, P09, P12: the parties agreed otherwise than this section provides. If true the section's default rules do not apply. -/
  agreedOtherwise : Bool := false
  /-- P09: needed instructions for making delivery were not seasonably given by the buyer. -/
  neededInstructionsNotGiven : Bool := false
  deriving DecidableEq, Repr

/-- True if the seller must at its own expense and risk transport the goods to the destination and tender delivery there (P03): F.O.B. destination, absent agreement otherwise. -/
/- P03: "(b) When the term is F.O.B. the place of destination, the seller must at his own expense and risk transport the goods to that place and there tender delivery" -/
def sellerBearsTransportToDestination (c : Case) : Bool :=
  !c.agreedOtherwise && c.term == TermKind.fobDestination

/-- True if the seller must at its own expense and risk load the goods on board the vessel, car or other vehicle (P04): F.O.B. shipment or destination also F.O.B. vehicle, absent agreement otherwise. Does NOT cover F.A.S. delivery alongside. -/
/- P04: "(c) When under either (a) or (b) the term is also F.O.B. vessel, car or other vehicle, the seller must in addition at his own expense and risk load the goods on board." -/
def sellerMustLoadOnBoard (c : Case) : Bool :=
  !c.agreedOtherwise && c.alsoOnBoardVehicle &&
    (c.term == TermKind.fobShipment || c.term == TermKind.fobDestination)

/-- True if the seller may treat the buyer's failure to give needed instructions as a failure of co-operation (Section 2311) (P09-P10): the buyer must give instructions under F.O.B. shipment, F.O.B. vehicle or F.A.S., absent agreement otherwise, and did not. -/
/- P09: "Unless otherwise agreed in any case falling within subdivision (1)(a) or (c) or subdivision (2) the buyer must seasonably give any needed instructions"
   P10: "The seller may treat the failure of needed instructions as a failure of co-operation"
   Reading: (1)(a) = fobShipment; (1)(c) = shipment or destination with vehicle; (2) = fasVessel. -/
def sellerMayTreatAsNoncooperation (c : Case) : Bool :=
  !c.agreedOtherwise && c.neededInstructionsNotGiven &&
    (c.term == TermKind.fobShipment || c.term == TermKind.fasVessel ||
      (c.term == TermKind.fobDestination && c.alsoOnBoardVehicle))

/-- True if the buyer must pay against tender of the required documents, and neither tender nor demand of the goods in substitution is allowed (P12): F.O.B. vessel or F.A.S., absent agreement otherwise. -/
/- P12: "Under the term F.O.B. vessel or F.A.S. unless otherwise agreed the buyer must make payment against tender of the required documents ..."
   Reading: F.O.B. vessel = shipment or destination, also on board, and the vehicle is a vessel. -/
def buyerPaysAgainstDocuments (c : Case) : Bool :=
  !c.agreedOtherwise &&
    (c.term == TermKind.fasVessel ||
      ((c.term == TermKind.fobShipment || c.term == TermKind.fobDestination) &&
        c.alsoOnBoardVehicle && c.vehicleIsVessel))

#guard sellerBearsTransportToDestination { term := .fobDestination } == true
#guard sellerBearsTransportToDestination { term := .fobShipment } == false
#guard sellerBearsTransportToDestination { term := .fobDestination, agreedOtherwise := true } == false
#guard sellerMustLoadOnBoard { term := .fobShipment, alsoOnBoardVehicle := true } == true
#guard sellerMustLoadOnBoard { term := .fobShipment } == false
#guard sellerMustLoadOnBoard { term := .fasVessel, alsoOnBoardVehicle := true } == false
#guard sellerMayTreatAsNoncooperation { term := .fobShipment, neededInstructionsNotGiven := true } == true
#guard sellerMayTreatAsNoncooperation { term := .fobShipment } == false
#guard sellerMayTreatAsNoncooperation { term := .fobDestination, neededInstructionsNotGiven := true } == false
#guard sellerMayTreatAsNoncooperation { term := .fobDestination, alsoOnBoardVehicle := true, neededInstructionsNotGiven := true } == true
#guard sellerMayTreatAsNoncooperation { term := .fasVessel, neededInstructionsNotGiven := true } == true
#guard buyerPaysAgainstDocuments { term := .fasVessel } == true
#guard buyerPaysAgainstDocuments { term := .fobShipment, alsoOnBoardVehicle := true, vehicleIsVessel := true } == true
#guard buyerPaysAgainstDocuments { term := .fobShipment, alsoOnBoardVehicle := true } == false
#guard buyerPaysAgainstDocuments { term := .fasVessel, agreedOtherwise := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- FOB destination transport (P03): seller transports at own expense and risk
#guard (sellerBearsTransportToDestination {term := TermKind.fobDestination} == true)

-- FOB destination agreed otherwise (P01): unless otherwise agreed
#guard (sellerBearsTransportToDestination {term := TermKind.fobDestination, agreedOtherwise := true} == false)

-- FOB shipment no transport duty (P02): seller only ships at place of shipment
#guard (sellerBearsTransportToDestination {term := TermKind.fobShipment} == false)

-- FAS no transport duty (P07): delivers alongside only
#guard (sellerBearsTransportToDestination {term := TermKind.fasVessel} == false)

-- FOB shipment vehicle load (P04): seller must load on board
#guard (sellerMustLoadOnBoard {term := TermKind.fobShipment, alsoOnBoardVehicle := true} == true)

-- FOB destination vehicle load (P04): either (a) or (b)
#guard (sellerMustLoadOnBoard {term := TermKind.fobDestination, alsoOnBoardVehicle := true} == true)

-- FOB shipment no vehicle (P02 P04): not also FOB vehicle
#guard (sellerMustLoadOnBoard {term := TermKind.fobShipment} == false)

-- FOB vehicle agreed otherwise (P01): unless otherwise agreed
#guard (sellerMustLoadOnBoard {term := TermKind.fobShipment, alsoOnBoardVehicle := true, agreedOtherwise := true} == false)

-- FOB shipment no instructions (P09 P10): (1)(a) case, buyer must give instructions
#guard (sellerMayTreatAsNoncooperation {term := TermKind.fobShipment, neededInstructionsNotGiven := true} == true)

-- FOB shipment instructions given (P09 P10): no failure
#guard (sellerMayTreatAsNoncooperation {term := TermKind.fobShipment, neededInstructionsNotGiven := false} == false)

-- FOB destination plain no instructions (P09): (1)(b) alone not listed in (3)
#guard (sellerMayTreatAsNoncooperation {term := TermKind.fobDestination, neededInstructionsNotGiven := true} == false)

-- FOB destination vehicle no instructions (P04 P09): (1)(c) listed in (3)
#guard (sellerMayTreatAsNoncooperation {term := TermKind.fobDestination, alsoOnBoardVehicle := true, neededInstructionsNotGiven := true} == true)

-- FAS no instructions (P09): subdivision (2) listed in (3)
#guard (sellerMayTreatAsNoncooperation {term := TermKind.fasVessel, neededInstructionsNotGiven := true} == true)

-- FAS no instructions agreed otherwise (P09): unless otherwise agreed
#guard (sellerMayTreatAsNoncooperation {term := TermKind.fasVessel, neededInstructionsNotGiven := true, agreedOtherwise := true} == false)

-- FAS pays against documents (P12): F.A.S. term
#guard (buyerPaysAgainstDocuments {term := TermKind.fasVessel} == true)

-- FOB vessel pays against documents (P12): F.O.B. vessel term
#guard (buyerPaysAgainstDocuments {term := TermKind.fobShipment, alsoOnBoardVehicle := true, vehicleIsVessel := true} == true)

-- FOB car not vessel (P12): only F.O.B. vessel or F.A.S.
#guard (buyerPaysAgainstDocuments {term := TermKind.fobShipment, alsoOnBoardVehicle := true, vehicleIsVessel := false} == false)

-- FOB destination plain (P12): not vessel or F.A.S.
#guard (buyerPaysAgainstDocuments {term := TermKind.fobDestination} == false)

-- FAS agreed otherwise (P12): unless otherwise agreed
#guard (buyerPaysAgainstDocuments {term := TermKind.fasVessel, agreedOtherwise := true} == false)

end CaliforniaLaw.COM.S2319
