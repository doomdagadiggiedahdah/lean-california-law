/-!
# Commercial Code § 2513

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Unless otherwise agreed and subject to subdivision (3), where goods are tendered or delivered or identified to the contract for sale, the buyer has a right before payment or acceptance to inspect them at any reasonable place and time and in any reasonable manner.

**P02** When the seller is required or authorized to send the goods to the buyer, the inspection may be after their arrival.

**P03** (2) Expenses of inspection must be borne by the buyer but may be recovered from the seller if the goods do not conform and are rejected.

**P04** (3) Unless
otherwise agreed and subject to the provisions of this division on C.I.F. contracts (subdivision (3) of Section 2321), the buyer is not entitled to inspect the goods before payment of the price when the contract provides

**P05** (a) For delivery “C.O.D.” or on other like terms; or

**P06** (b) For payment against documents of title, except where such payment is due only after the goods are to become available for inspection.

**P07** (4) A place or method of inspection fixed by the parties is presumed to be exclusive but unless otherwise expressly agreed it does not postpone identification or shift the place for delivery or for passing the risk of loss.

**P08** If compliance becomes impossible, inspection shall be as provided in this section unless the place or method fixed was clearly intended as an indispensable condition failure of which avoids
the contract.
-/

/-!
## Choices made where the text is open

- P04 says (3) is "subject to" the C.I.F. provisions of Section 2321(3), which are not in this text. I ignore cifContract. How should a C.I.F. contract change the result?
- The "except where payment is due only after the goods are to become available for inspection" attaches to (b) payment against documents only, not to C.O.D. terms. Is that right?
- If the parties agreed no inspection (P01) and also agreed inspection despite C.O.D. or documents terms (P04), I let the no-inspection agreement win.
- P08 applies only when the parties fixed a place or method. I treat "fixed" as required for the fallback.
- P02 (inspection after arrival where the seller sends the goods) is about place and time and is not modelled.
- A "reasonable place, time and manner" for inspection is left to judgment.
- C.I.F. contracts: P04 is "subject to" Section 2321(3), whose content is not in the section, so any case with cifContract = true.
- Both agreedNoInspectionBeforePayment and agreedInspectionDespiteCodOrDocuments true: conflicting agreements.
- fallsBackToGeneralInspection when no place or method was fixed.
-/

/-!
## Points a checker marked as unclear or missing

- In P07, 'unless otherwise expressly agreed' grammatically qualifies the postpone-or-shift clause. The code instead uses an express agreement to rebut the presumption of exclusivity. Because an exclusivity presumption is rebuttable by agreement, this is a fair reading.
- The C.I.F. proviso (Section 2321(3)) is not in this text. cifContract is ignored, so a C.I.F. contract could get a different answer under that section.
- The code does not model P02 (inspection after arrival when the seller sends the goods) or the rule in P07 that a fixed place does not postpone identification or shift delivery or risk of loss.
-/

namespace CaliforniaLaw.COM.S2513

/-- Facts about a buyer's right to inspect goods (P01-P08). -/
structure Case where
  /-- Goods are tendered, delivered or identified to the contract for sale (P01). -/
  goodsTenderedDeliveredOrIdentified : Bool := true
  /-- The parties agreed that the buyer has NO right to inspect before payment or acceptance (P01 "unless otherwise agreed"). -/
  agreedNoInspectionBeforePayment : Bool := false
  /-- The parties expressly agreed that the buyer MAY inspect before payment despite C.O.D. or payment-against-documents terms (P04 "unless otherwise agreed"). Independent of the field above. -/
  agreedInspectionDespiteCodOrDocuments : Bool := false
  /-- The contract provides for delivery C.O.D. or on other like terms (P05). -/
  codTerms : Bool := false
  /-- The contract provides for payment against documents of title (P06). -/
  paymentAgainstDocuments : Bool := false
  /-- Payment against documents is due only after the goods are to become available for inspection (P06 exception). -/
  paymentDueOnlyAfterGoodsAvailable : Bool := false
  /-- The contract is a C.I.F. contract governed by Section 2321(3) (P04). -/
  cifContract : Bool := false
  /-- Goods do not conform and the buyer rejected them (P03). -/
  nonconformingAndRejected : Bool := false
  /-- The parties fixed a place or method of inspection (P07). -/
  placeOrMethodFixed : Bool := false
  /-- The parties expressly agreed the fixed place/method is not exclusive (P07). -/
  expresslyNotExclusive : Bool := false
  /-- Compliance with the fixed place or method has become impossible (P08). -/
  compliancePossibleNoLonger : Bool := false
  /-- The fixed place or method was clearly intended as an indispensable condition, failure of which avoids the contract (P08). -/
  indispensableCondition : Bool := false
  deriving DecidableEq, Repr

-- (3)(a) C.O.D. or like terms, or (3)(b) payment against documents, except where payment
-- is due only after the goods are to become available for inspection. The "except" attaches
-- to (b) only.
def noInspectionTerms (c : Case) : Bool :=
  c.codTerms || (c.paymentAgainstDocuments && !c.paymentDueOnlyAfterGoodsAvailable)

/-- True if the buyer has a right to inspect before payment or acceptance (P01, P04-P06).
Does NOT cover where/how inspection happens. -/
-- "(1) Unless otherwise agreed and subject to subdivision (3), where goods are tendered or
-- delivered or identified to the contract for sale, the buyer has a right before payment or
-- acceptance to inspect them" / "(3) Unless otherwise agreed ..., the buyer is not entitled to
-- inspect the goods before payment of the price when the contract provides (a) For delivery
-- C.O.D. or on other like terms; or (b) For payment against documents of title, except where
-- such payment is due only after the goods are to become available for inspection."
-- The C.I.F. proviso (Section 2321(3)) is not in this text, so cifContract is ignored.
def hasRightToInspectBeforePayment (c : Case) : Bool :=
  c.goodsTenderedDeliveredOrIdentified
    && !c.agreedNoInspectionBeforePayment
    && !(noInspectionTerms c && !c.agreedInspectionDespiteCodOrDocuments)

/-- True if the buyer may recover inspection expenses from the seller (P03): goods nonconforming and rejected.
Does NOT cover the amount. -/
-- "Expenses of inspection must be borne by the buyer but may be recovered from the seller if
-- the goods do not conform and are rejected."
def mayRecoverInspectionExpenses (c : Case) : Bool := c.nonconformingAndRejected

/-- True if a fixed place or method of inspection is presumed exclusive (P07).
Does NOT address whether it postpones identification or shifts delivery or risk of loss; it never does unless expressly agreed. -/
-- "A place or method of inspection fixed by the parties is presumed to be exclusive but
-- unless otherwise expressly agreed ..."
-- Reading: "unless otherwise expressly agreed" is the express non-exclusivity field.
def fixedPlaceIsExclusive (c : Case) : Bool := c.placeOrMethodFixed && !c.expresslyNotExclusive

/-- True if, after impossibility of the fixed method, inspection falls back to the general rule of this section (P08), rather than the contract being avoided. -/
-- "If compliance becomes impossible, inspection shall be as provided in this section unless
-- the place or method fixed was clearly intended as an indispensable condition failure of
-- which avoids the contract."
def fallsBackToGeneralInspection (c : Case) : Bool :=
  c.placeOrMethodFixed && c.compliancePossibleNoLonger && !c.indispensableCondition

#guard hasRightToInspectBeforePayment {} == true
#guard hasRightToInspectBeforePayment { goodsTenderedDeliveredOrIdentified := false } == false
#guard hasRightToInspectBeforePayment { agreedNoInspectionBeforePayment := true } == false
#guard hasRightToInspectBeforePayment { codTerms := true } == false
#guard hasRightToInspectBeforePayment { codTerms := true, agreedInspectionDespiteCodOrDocuments := true } == true
#guard hasRightToInspectBeforePayment { paymentAgainstDocuments := true } == false
#guard hasRightToInspectBeforePayment { paymentAgainstDocuments := true, paymentDueOnlyAfterGoodsAvailable := true } == true
#guard hasRightToInspectBeforePayment { codTerms := true, paymentDueOnlyAfterGoodsAvailable := true } == false
#guard hasRightToInspectBeforePayment { agreedNoInspectionBeforePayment := true, agreedInspectionDespiteCodOrDocuments := true } == false
#guard mayRecoverInspectionExpenses { nonconformingAndRejected := true } == true
#guard mayRecoverInspectionExpenses {} == false
#guard fixedPlaceIsExclusive { placeOrMethodFixed := true } == true
#guard fixedPlaceIsExclusive { placeOrMethodFixed := true, expresslyNotExclusive := true } == false
#guard fixedPlaceIsExclusive {} == false
#guard fallsBackToGeneralInspection { placeOrMethodFixed := true, compliancePossibleNoLonger := true } == true
#guard fallsBackToGeneralInspection { placeOrMethodFixed := true, compliancePossibleNoLonger := true, indispensableCondition := true } == false
#guard fallsBackToGeneralInspection { placeOrMethodFixed := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- goods tendered, ordinary terms (P01): buyer has right to inspect before payment
#guard (hasRightToInspectBeforePayment {} == true)

-- goods not tendered/delivered/identified (P01): right arises where goods tendered, delivered or identified
#guard (hasRightToInspectBeforePayment {goodsTenderedDeliveredOrIdentified := false} == false)

-- agreed no inspection (P01): unless otherwise agreed
#guard (hasRightToInspectBeforePayment {agreedNoInspectionBeforePayment := true} == false)

-- C.O.D. (P04 P05): not entitled before payment on C.O.D.
#guard (hasRightToInspectBeforePayment {codTerms := true} == false)

-- C.O.D. but agreed inspection (P04 P05): unless otherwise agreed
#guard (hasRightToInspectBeforePayment {codTerms := true, agreedInspectionDespiteCodOrDocuments := true} == true)

-- payment against documents (P04 P06): not entitled before payment
#guard (hasRightToInspectBeforePayment {paymentAgainstDocuments := true} == false)

-- documents, payment due after goods available (P06): exception in (b)
#guard (hasRightToInspectBeforePayment {paymentAgainstDocuments := true, paymentDueOnlyAfterGoodsAvailable := true} == true)

-- documents, agreed inspection (P04 P06): unless otherwise agreed
#guard (hasRightToInspectBeforePayment {paymentAgainstDocuments := true, agreedInspectionDespiteCodOrDocuments := true} == true)

-- C.O.D. plus documents with due-after exception (P05 P06): C.O.D. alone still bars inspection
#guard (hasRightToInspectBeforePayment {codTerms := true, paymentAgainstDocuments := true, paymentDueOnlyAfterGoodsAvailable := true} == false)

-- recover expenses, nonconforming and rejected (P03): expenses recoverable if goods nonconforming and rejected
#guard (mayRecoverInspectionExpenses {nonconformingAndRejected := true} == true)

-- no recovery otherwise (P03): borne by buyer
#guard (mayRecoverInspectionExpenses {nonconformingAndRejected := false} == false)

-- fixed place presumed exclusive (P07): presumed exclusive
#guard (fixedPlaceIsExclusive {placeOrMethodFixed := true} == true)

-- no fixed place (P07): nothing fixed
#guard (fixedPlaceIsExclusive {placeOrMethodFixed := false} == false)

-- fixed but expressly not exclusive (P07): presumption rebutted by express agreement
#guard (fixedPlaceIsExclusive {placeOrMethodFixed := true, expresslyNotExclusive := true} == false)

-- impossible, not indispensable (P08): inspection as provided in this section
#guard (fallsBackToGeneralInspection {placeOrMethodFixed := true, compliancePossibleNoLonger := true} == true)

-- impossible, indispensable (P08): contract avoided instead
#guard (fallsBackToGeneralInspection {placeOrMethodFixed := true, compliancePossibleNoLonger := true, indispensableCondition := true} == false)

-- still possible (P08): fallback only if compliance impossible
#guard (fallsBackToGeneralInspection {placeOrMethodFixed := true, compliancePossibleNoLonger := false} == false)

end CaliforniaLaw.COM.S2513
