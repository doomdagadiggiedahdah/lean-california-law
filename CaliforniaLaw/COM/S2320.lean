/-!
# Commercial Code § 2320

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) The term C.I.F. means that the price includes in a lump sum the cost of the goods and the insurance and freight to the named destination.

**P02** The term C. & F. or C.F. means that the price so includes cost and freight to the named destination.

**P03** (2) Unless otherwise agreed and even though used only in connection with the stated price and destination, the term C.I.F. destination or its equivalent requires the seller at his own expense and risk to

**P04** (a) Put the goods into the possession of a carrier at the port for shipment and obtain a negotiable bill or bills of lading covering the entire transportation to the named destination; and

**P05** (b) Load the goods and obtain a receipt from the carrier (which may be contained in the bill of lading) showing that the freight has been paid or provided for; and

**P06** (c) Obtain a policy or certificate of insurance, including any
war risk insurance, of a kind and on terms then current at the port of shipment in the usual amount, in the currency of the contract, shown to cover the same goods covered by the bill of lading and providing for payment of loss to the order of the buyer or for the account of whom it may concern; but the seller may add to the price the amount of the premium for any such war risk insurance; and

**P07** (d) Prepare an invoice of the goods and procure any other documents required to effect shipment or to comply with the contract; and

**P08** (e) Forward and tender with commercial promptness all the documents in due form and with any indorsement necessary to perfect the buyer’s rights.

**P09** (3) Unless otherwise agreed the term C. & F. or its equivalent has the same effect and imposes upon the seller the same obligations and risks as a C.I.F. term except the obligation as to insurance.

**P10** (4) Under the term C.I.F. or C.
& F. unless otherwise agreed the buyer must make payment against tender of the required documents and the seller may not tender nor the buyer demand delivery of the goods in substitution for the documents.
-/

/-!
## Choices made where the text is open

- "Or its equivalent" (P03, P09) is taken to be already captured by the Term value chosen; a person must decide what counts as an equivalent term.
- The two "agreed otherwise" facts are treated as independent: agreeing otherwise on seller duties does not affect the payment-against-documents rule, and the reverse.
-/

/-!
## Points a checker marked as unclear or missing

- seller duties (a), (b), (d), (e), the war-risk premium add-on, and the price definitions (P01/P02) are not modeled.
-/

namespace CaliforniaLaw.COM.S2320

/-- The shipping price term used in the contract (P01, P02). -/
inductive Term where
  /-- C.I.F. (or its equivalent): price includes cost, insurance and freight to the named destination (P01). -/
  | cif
  /-- C. & F. or C.F. (or its equivalent): price includes cost and freight only (P02). -/
  | cAndF
  /-- Any other term. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a sale contract with a shipping term. -/
structure Case where
  /-- Price term used in the contract (P01, P02, P03, P09). -/
  term : Term := Term.cif
  /-- The parties agreed otherwise about the seller's obligations (including insurance) (P03, P09). -/
  agreedOtherwiseOnSellerDuties : Bool := false
  /-- The parties agreed otherwise about payment against tender of documents (P10). -/
  agreedOtherwiseOnPayment : Bool := false
  deriving DecidableEq, Repr

/-- True if the seller must, at its own expense and risk, obtain a policy or certificate of insurance (including war risk insurance, whose premium it may add to the price) covering the goods (P03(c), P09). Only a C.I.F. term requires it, and only if the parties have not agreed otherwise. Does NOT cover the other seller duties. -/
/- P03: "Unless otherwise agreed ... the term C.I.F. destination or its equivalent requires the seller at his own expense and risk to ... (c) Obtain a policy or certificate of insurance, including any war risk insurance..."
   P09: "Unless otherwise agreed the term C. & F. or its equivalent has the same effect and imposes upon the seller the same obligations and risks as a C.I.F. term except the obligation as to insurance." -/
def sellerMustInsure (c : Case) : Bool :=
  c.term == Term.cif && !c.agreedOtherwiseOnSellerDuties

/-- True if the buyer must make payment against tender of the required documents, with neither party entitled to substitute tender or demand of the goods for the documents (P10). Applies only to C.I.F. and C. & F. terms, unless otherwise agreed. -/
/- P10: "Under the term C.I.F. or C. & F. unless otherwise agreed the buyer must make payment against tender of the required documents and the seller may not tender nor the buyer demand delivery of the goods in substitution for the documents." -/
def buyerMustPayAgainstDocuments (c : Case) : Bool :=
  (c.term == Term.cif || c.term == Term.cAndF) && !c.agreedOtherwiseOnPayment

#guard sellerMustInsure {} == true
#guard sellerMustInsure { agreedOtherwiseOnSellerDuties := true } == false
#guard sellerMustInsure { term := Term.cAndF } == false
#guard sellerMustInsure { term := Term.other } == false
#guard sellerMustInsure { agreedOtherwiseOnPayment := true } == true
#guard buyerMustPayAgainstDocuments {} == true
#guard buyerMustPayAgainstDocuments { term := Term.cAndF } == true
#guard buyerMustPayAgainstDocuments { term := Term.other } == false
#guard buyerMustPayAgainstDocuments { agreedOtherwiseOnPayment := true } == false
#guard buyerMustPayAgainstDocuments { agreedOtherwiseOnSellerDuties := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- CIF insure (P03 P06): CIF seller obtains insurance
#guard (sellerMustInsure ({term := Term.cif} : Case) == true)

-- CIF agreed otherwise on duties (P03): unless otherwise agreed
#guard (sellerMustInsure ({term := Term.cif, agreedOtherwiseOnSellerDuties := true} : Case) == false)

-- C&F no insurance (P09): except the obligation as to insurance
#guard (sellerMustInsure ({term := Term.cAndF} : Case) == false)

-- other term no insurance (P03): only CIF
#guard (sellerMustInsure ({term := Term.other} : Case) == false)

-- CIF insure with payment agreed otherwise (P03 P06 P10): payment agreement does not touch insurance
#guard (sellerMustInsure ({term := Term.cif, agreedOtherwiseOnPayment := true} : Case) == true)

-- C&F agreed otherwise on duties (P09): C&F never requires insurance here
#guard (sellerMustInsure ({term := Term.cAndF, agreedOtherwiseOnSellerDuties := true} : Case) == false)

-- CIF pay against documents (P10): CIF
#guard (buyerMustPayAgainstDocuments ({term := Term.cif} : Case) == true)

-- C&F pay against documents (P10): C&F
#guard (buyerMustPayAgainstDocuments ({term := Term.cAndF} : Case) == true)

-- other term (P10): only CIF and C&F
#guard (buyerMustPayAgainstDocuments ({term := Term.other} : Case) == false)

-- CIF payment agreed otherwise (P10): unless otherwise agreed
#guard (buyerMustPayAgainstDocuments ({term := Term.cif, agreedOtherwiseOnPayment := true} : Case) == false)

-- C&F payment agreed otherwise (P10): unless otherwise agreed
#guard (buyerMustPayAgainstDocuments ({term := Term.cAndF, agreedOtherwiseOnPayment := true} : Case) == false)

-- CIF duties agreed otherwise, payment not (P10): only a payment agreement displaces P10
#guard (buyerMustPayAgainstDocuments ({term := Term.cif, agreedOtherwiseOnSellerDuties := true} : Case) == true)

end CaliforniaLaw.COM.S2320
