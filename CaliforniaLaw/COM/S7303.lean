/-!
# Commercial Code § 7303

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) Unless the bill of lading otherwise provides, a carrier may deliver the goods to a person or destination other than that stated in the bill or may otherwise dispose of the goods, without liability for misdelivery, on instructions from:

**P02** (1) the holder of a negotiable bill;

**P03** (2) the consignor on a nonnegotiable bill, even if the consignee has given contrary instructions;

**P04** (3) the consignee on a nonnegotiable bill in the absence of contrary instructions from the consignor, if the goods have arrived at the billed destination or if the consignee is in possession of the tangible bill or in control of the electronic bill; or

**P05** (4) the consignee on a nonnegotiable bill, if the consignee is entitled as against the consignor
to dispose of the goods.

**P06** (b) Unless instructions described in subdivision (a) are included in a negotiable bill of lading, a person to which the bill is duly negotiated may hold the bailee according to the original terms.
-/

/-!
## Choices made where the text is open

- P01 "unless the bill of lading otherwise provides": I apply it to all four kinds of instructor in (a), not to (b).
- P04 (a)(3): "if the goods have arrived ... or if the consignee is in possession": I read the "or" as joining the two alternative conditions, both subject to "in the absence of contrary instructions from the consignor". Confirm.
- P05 (a)(4): no condition about contrary consignor instructions is stated, so an entitled consignee is protected even if the consignor gave contrary instructions.
- P03 (a)(2): the consignee's contrary instructions are ignored; the header flag consigneeGaveContraryInstructions has no effect.
- Dates: I return false for any date before 2007-01-01 (in force date), including the default empty Date (year 0). Is that wanted?
- (b) "unless instructions described in subdivision (a) are included": I read it as the header flag instructionsIncludedInNegotiableBill; the bill's own "otherwise provides" term is not applied to (b).
- Situations dated before 2007-01-01 (when the section came into force): the section does not say what result applies then.
- A nonnegotiable bill flagged as "duly negotiated" under (b): the section speaks only of negotiable bills there.
-/

namespace CaliforniaLaw.COM.S7303

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Kind of bill of lading. -/
inductive BillType where
  /-- Negotiable bill. -/
  | negotiable
  /-- Nonnegotiable bill. -/
  | nonnegotiable
  deriving DecidableEq, Repr

/-- Who gave the carrier instructions. -/
inductive Instructor where
  /-- Holder of a negotiable bill. -/
  | holder
  /-- Consignor. -/
  | consignor
  /-- Consignee. -/
  | consignee
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- One carrier delivery or negotiation situation. -/
structure Case where
  /-- Date of delivery/instruction. In force from 2007-01-01. -/
  date : Date := {}
  /-- Type of bill. -/
  billType : BillType := BillType.nonnegotiable
  /-- The bill of lading otherwise provides (P01 "unless"). -/
  billOtherwiseProvides : Bool := false
  /-- Who instructed the carrier to deliver elsewhere or dispose of the goods. -/
  instructor : Instructor := Instructor.other
  /-- P03: (nonnegotiable) consignee gave instructions contrary to the consignor's. -/
  consigneeGaveContraryInstructions : Bool := false
  /-- P04: (nonnegotiable) consignor gave contrary instructions to the consignee's. -/
  consignorGaveContraryInstructions : Bool := false
  /-- P04: goods have arrived at the billed destination. -/
  goodsArrivedAtDestination : Bool := false
  /-- P04: consignee possesses the tangible bill or controls the electronic bill. -/
  consigneeHoldsOrControlsBill : Bool := false
  /-- P05: consignee is entitled against the consignor to dispose of the goods. -/
  consigneeEntitledToDispose : Bool := false
  /-- P06: a person to whom the negotiable bill was duly negotiated is asserting rights. -/
  billDulyNegotiatedToPerson : Bool := false
  /-- P06: instructions of the kind in (a) are included in the negotiable bill. -/
  instructionsIncludedInNegotiableBill : Bool := false
  deriving DecidableEq, Repr

-- In force from 2007-01-01: any date in year 2007 or later.
def inForce (c : Case) : Bool :=
  decide (c.date.year ≥ 2007)

-- P02: "(1) the holder of a negotiable bill;"
def holderInstructs (c : Case) : Bool :=
  c.billType == BillType.negotiable && c.instructor == Instructor.holder

-- P03: "(2) the consignor on a nonnegotiable bill, even if the consignee has given contrary
-- instructions;"
def consignorInstructs (c : Case) : Bool :=
  c.billType == BillType.nonnegotiable && c.instructor == Instructor.consignor

-- P04: "(3) the consignee on a nonnegotiable bill in the absence of contrary instructions from
-- the consignor, if the goods have arrived at the billed destination or if the consignee is in
-- possession of the tangible bill or in control of the electronic bill; or"
def consigneeInstructsAfterArrival (c : Case) : Bool :=
  c.billType == BillType.nonnegotiable && c.instructor == Instructor.consignee
    && !c.consignorGaveContraryInstructions
    && (c.goodsArrivedAtDestination || c.consigneeHoldsOrControlsBill)

-- P05: "(4) the consignee on a nonnegotiable bill, if the consignee is entitled as against the
-- consignor to dispose of the goods."
def consigneeInstructsEntitled (c : Case) : Bool :=
  c.billType == BillType.nonnegotiable && c.instructor == Instructor.consignee
    && c.consigneeEntitledToDispose

-- P01: "Unless the bill of lading otherwise provides, a carrier may deliver the goods ... without
-- liability for misdelivery, on instructions from: ..."
/-- True if the carrier acting on this instructor's instructions is free of liability for misdelivery under (a). Does NOT cover other liability. -/
def carrierNotLiableForMisdelivery (c : Case) : Bool :=
  inForce c && !c.billOtherwiseProvides
    && (holderInstructs c || consignorInstructs c || consigneeInstructsAfterArrival c
        || consigneeInstructsEntitled c)

-- P06: "Unless instructions described in subdivision (a) are included in a negotiable bill of
-- lading, a person to which the bill is duly negotiated may hold the bailee according to the
-- original terms."
/-- True if the person to whom the negotiable bill was duly negotiated may hold the bailee to the bill's original terms under (b). -/
def mayHoldBaileeToOriginalTerms (c : Case) : Bool :=
  inForce c && c.billType == BillType.negotiable && c.billDulyNegotiatedToPerson
    && !c.instructionsIncludedInNegotiableBill

def base : Case := { date := { year := 2007, month := 1, day := 1 } }

#guard carrierNotLiableForMisdelivery { base with billType := BillType.negotiable, instructor := Instructor.holder } = true
#guard carrierNotLiableForMisdelivery { base with instructor := Instructor.holder } = false
#guard carrierNotLiableForMisdelivery { base with billType := BillType.negotiable, instructor := Instructor.consignor } = false
#guard carrierNotLiableForMisdelivery { base with instructor := Instructor.consignor, consigneeGaveContraryInstructions := true } = true
#guard carrierNotLiableForMisdelivery { base with instructor := Instructor.consignor, billOtherwiseProvides := true } = false
#guard carrierNotLiableForMisdelivery { base with instructor := Instructor.consignee, goodsArrivedAtDestination := true } = true
#guard carrierNotLiableForMisdelivery { base with instructor := Instructor.consignee, consigneeHoldsOrControlsBill := true } = true
#guard carrierNotLiableForMisdelivery { base with instructor := Instructor.consignee, goodsArrivedAtDestination := true, consignorGaveContraryInstructions := true } = false
#guard carrierNotLiableForMisdelivery { base with instructor := Instructor.consignee } = false
#guard carrierNotLiableForMisdelivery { base with instructor := Instructor.consignee, consigneeEntitledToDispose := true, consignorGaveContraryInstructions := true } = true
#guard carrierNotLiableForMisdelivery { base with instructor := Instructor.other, consigneeEntitledToDispose := true } = false
#guard carrierNotLiableForMisdelivery { base with date := { year := 2006, month := 12, day := 31 }, instructor := Instructor.consignor } = false
#guard mayHoldBaileeToOriginalTerms { base with billType := BillType.negotiable, billDulyNegotiatedToPerson := true } = true
#guard mayHoldBaileeToOriginalTerms { base with billType := BillType.negotiable, billDulyNegotiatedToPerson := true, instructionsIncludedInNegotiableBill := true } = false
#guard mayHoldBaileeToOriginalTerms { base with billDulyNegotiatedToPerson := true } = false
#guard mayHoldBaileeToOriginalTerms { base with billType := BillType.negotiable } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- holder of negotiable bill (P01 P02): (a)(1)
#guard (carrierNotLiableForMisdelivery {date := {year := 2024, month := 1, day := 1}, billType := BillType.negotiable, instructor := Instructor.holder} == true)

-- holder, bill otherwise provides (P01): unless the bill otherwise provides
#guard (carrierNotLiableForMisdelivery {date := {year := 2024, month := 1, day := 1}, billType := BillType.negotiable, instructor := Instructor.holder, billOtherwiseProvides := true} == false)

-- consignor nonnegotiable despite consignee contrary (P03): (a)(2) even if consignee contrary
#guard (carrierNotLiableForMisdelivery {date := {year := 2024, month := 1, day := 1}, billType := BillType.nonnegotiable, instructor := Instructor.consignor, consigneeGaveContraryInstructions := true} == true)

-- consignor on negotiable bill (P02 P03): consignor only listed for nonnegotiable bill
#guard (carrierNotLiableForMisdelivery {date := {year := 2024, month := 1, day := 1}, billType := BillType.negotiable, instructor := Instructor.consignor} == false)

-- consignee, goods arrived (P04): (a)(3) arrived, no contrary
#guard (carrierNotLiableForMisdelivery {date := {year := 2024, month := 1, day := 1}, billType := BillType.nonnegotiable, instructor := Instructor.consignee, goodsArrivedAtDestination := true} == true)

-- consignee holds bill (P04): (a)(3) possession of bill
#guard (carrierNotLiableForMisdelivery {date := {year := 2024, month := 1, day := 1}, billType := BillType.nonnegotiable, instructor := Instructor.consignee, consigneeHoldsOrControlsBill := true} == true)

-- consignee arrived but consignor contrary (P04 P05): (a)(3) needs absence of contrary instructions; (4) not met
#guard (carrierNotLiableForMisdelivery {date := {year := 2024, month := 1, day := 1}, billType := BillType.nonnegotiable, instructor := Instructor.consignee, goodsArrivedAtDestination := true, consignorGaveContraryInstructions := true} == false)

-- consignee, not arrived, no bill (P04 P05): no condition of (3) or (4)
#guard (carrierNotLiableForMisdelivery {date := {year := 2024, month := 1, day := 1}, billType := BillType.nonnegotiable, instructor := Instructor.consignee} == false)

-- consignee entitled to dispose despite contrary (P05): (a)(4)
#guard (carrierNotLiableForMisdelivery {date := {year := 2024, month := 1, day := 1}, billType := BillType.nonnegotiable, instructor := Instructor.consignee, consignorGaveContraryInstructions := true, consigneeEntitledToDispose := true} == true)

-- consignee on negotiable bill entitled (P04 P05): (3),(4) only for nonnegotiable bills
#guard (carrierNotLiableForMisdelivery {date := {year := 2024, month := 1, day := 1}, billType := BillType.negotiable, instructor := Instructor.consignee, consigneeEntitledToDispose := true, goodsArrivedAtDestination := true} == false)

-- other instructor (P01): not in list
#guard (carrierNotLiableForMisdelivery {date := {year := 2024, month := 1, day := 1}, billType := BillType.negotiable, instructor := Instructor.other} == false)

-- consignor, bill otherwise provides (P01 P03): unless bill otherwise provides
#guard (carrierNotLiableForMisdelivery {date := {year := 2024, month := 1, day := 1}, billType := BillType.nonnegotiable, instructor := Instructor.consignor, billOtherwiseProvides := true} == false)

-- holder of nonnegotiable bill (P02): (1) is for negotiable bill
#guard (carrierNotLiableForMisdelivery {date := {year := 2024, month := 1, day := 1}, billType := BillType.nonnegotiable, instructor := Instructor.holder} == false)

-- duly negotiated, no instructions in bill (P06): (b)
#guard (mayHoldBaileeToOriginalTerms {date := {year := 2024, month := 1, day := 1}, billType := BillType.negotiable, billDulyNegotiatedToPerson := true} == true)

-- duly negotiated, instructions in bill (P06): unless instructions included
#guard (mayHoldBaileeToOriginalTerms {date := {year := 2024, month := 1, day := 1}, billType := BillType.negotiable, billDulyNegotiatedToPerson := true, instructionsIncludedInNegotiableBill := true} == false)

-- not duly negotiated (P06): only person to whom duly negotiated
#guard (mayHoldBaileeToOriginalTerms {date := {year := 2024, month := 1, day := 1}, billType := BillType.negotiable, billDulyNegotiatedToPerson := false} == false)

end CaliforniaLaw.COM.S7303
