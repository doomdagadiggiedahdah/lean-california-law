/-!
# Business and Professions Code § 17042

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** Nothing in this chapter prohibits any of the following:

**P02** (a) A selection of customers.

**P03** (b) A functional classification by any person of any customer as broker, jobber, wholesaler or retailer.

**P04** (c) A differential in price for any article or product as between any customers in different functional classifications.
-/

/-!
## Choices made where the text is open

- "A selection of customers" is protected with no limit. The text sets none, but it may be read as limited by the rest of the chapter, which is not in this section.
- A price differential is protected only between customers in different functional classifications. I did not check that those classes are only broker, jobber, wholesaler or retailer, since (c) just says "different functional classifications".
-/

namespace CaliforniaLaw.BPC.S17042

/-- What the seller did (P02-P04). -/
inductive Practice where
  /-- A selection of customers. (P02) -/
  | selectionOfCustomers
  /-- Classifying a customer by function as broker, jobber, wholesaler or retailer. (P03) -/
  | functionalClassification
  /-- A price differential for an article or product between customers. (P04) -/
  | priceDifferential
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one practice of a seller (P01-P04). -/
structure Case where
  /-- The practice in question. (P01) -/
  practice : Practice := Practice.other
  /-- For a classification: it is a functional classification of the customer as broker, jobber, wholesaler or retailer. (P03) -/
  classifiesAsBrokerJobberWholesalerOrRetailer : Bool := false
  /-- For a price differential: the customers compared are in different functional classifications. (P04) -/
  customersInDifferentFunctionalClassifications : Bool := false
  deriving DecidableEq, Repr

/-- True if this section says the chapter does not prohibit the practice. False means only that this section gives no protection, not that the practice is prohibited. -/
-- "Nothing in this chapter prohibits any of the following: (a) A selection of customers. (b) A functional classification by any person of any customer as broker, jobber, wholesaler or retailer. (c) A differential in price for any article or product as between any customers in different functional classifications."
def practiceNotProhibited (c : Case) : Bool :=
  match c.practice with
  | Practice.selectionOfCustomers => true
  | Practice.functionalClassification => c.classifiesAsBrokerJobberWholesalerOrRetailer
  | Practice.priceDifferential => c.customersInDifferentFunctionalClassifications
  | Practice.other => false

#guard practiceNotProhibited { practice := Practice.selectionOfCustomers }
#guard practiceNotProhibited { practice := Practice.functionalClassification, classifiesAsBrokerJobberWholesalerOrRetailer := true }
#guard !practiceNotProhibited { practice := Practice.functionalClassification }
#guard practiceNotProhibited { practice := Practice.priceDifferential, customersInDifferentFunctionalClassifications := true }
#guard !practiceNotProhibited { practice := Practice.priceDifferential }
#guard !practiceNotProhibited { practice := Practice.other }
#guard !practiceNotProhibited { practice := Practice.other, classifiesAsBrokerJobberWholesalerOrRetailer := true, customersInDifferentFunctionalClassifications := true }
#guard practiceNotProhibited { practice := Practice.selectionOfCustomers, classifiesAsBrokerJobberWholesalerOrRetailer := false }
#guard !practiceNotProhibited { practice := Practice.priceDifferential, classifiesAsBrokerJobberWholesalerOrRetailer := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- selection of customers (P01 P02): (a)
#guard (practiceNotProhibited {practice := Practice.selectionOfCustomers} == true)

-- selection of customers, flags set (P02): (a) unconditional
#guard (practiceNotProhibited {practice := Practice.selectionOfCustomers, classifiesAsBrokerJobberWholesalerOrRetailer := true, customersInDifferentFunctionalClassifications := true} == true)

-- functional classification as wholesaler (P03): (b)
#guard (practiceNotProhibited {practice := Practice.functionalClassification, classifiesAsBrokerJobberWholesalerOrRetailer := true} == true)

-- classification not into listed classes (P03): (b) covers broker, jobber, wholesaler or retailer only
#guard (practiceNotProhibited {practice := Practice.functionalClassification, classifiesAsBrokerJobberWholesalerOrRetailer := false} == false)

-- classification not listed, other flag set (P03 P04): price-differential flag irrelevant to (b)
#guard (practiceNotProhibited {practice := Practice.functionalClassification, classifiesAsBrokerJobberWholesalerOrRetailer := false, customersInDifferentFunctionalClassifications := true} == false)

-- classification both flags (P03): (b)
#guard (practiceNotProhibited {practice := Practice.functionalClassification, classifiesAsBrokerJobberWholesalerOrRetailer := true, customersInDifferentFunctionalClassifications := true} == true)

-- price differential across classifications (P04): (c)
#guard (practiceNotProhibited {practice := Practice.priceDifferential, customersInDifferentFunctionalClassifications := true} == true)

-- price differential within one classification (P04): (c) needs different functional classifications
#guard (practiceNotProhibited {practice := Practice.priceDifferential, customersInDifferentFunctionalClassifications := false} == false)

-- price differential, classification flag only (P03 P04): (c) still needs different classifications
#guard (practiceNotProhibited {practice := Practice.priceDifferential, classifiesAsBrokerJobberWholesalerOrRetailer := true, customersInDifferentFunctionalClassifications := false} == false)

-- price differential both flags (P04): (c)
#guard (practiceNotProhibited {practice := Practice.priceDifferential, classifiesAsBrokerJobberWholesalerOrRetailer := true, customersInDifferentFunctionalClassifications := true} == true)

-- other practice (P01): not listed
#guard (practiceNotProhibited {practice := Practice.other} == false)

-- other practice, flags set (P01): not listed
#guard (practiceNotProhibited {practice := Practice.other, classifiesAsBrokerJobberWholesalerOrRetailer := true, customersInDifferentFunctionalClassifications := true} == false)

end CaliforniaLaw.BPC.S17042
