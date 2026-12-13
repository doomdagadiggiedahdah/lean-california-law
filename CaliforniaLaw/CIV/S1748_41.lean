/-!
# Civil Code § 1748.41

Status: **passed**

## The law

Stats. 2019, Ch. 130, Sec. 1 (AB 1428, 2019-20 session). In force from 2020-01-01.

**P01** If a business offers a refund to a customer via a prepaid debit card for a purchase initiated by the customer in California, the business shall provide the customer with at least one other method of receiving the refund other than a prepaid debit card.
-/

/-!
## Choices made where the text is open

- The section applies only to a "business" and a "refund" as defined in Section 1748.40, which is outside this section; they are taken from the header facts as given.
-/

/-!
## Points a checker marked as unclear or missing

- the code imports a restaurant exclusion and a 'refund' definition from CIV 1748.40, which are not in the section's text. By the section's text alone a restaurant is a business and would owe another refund method; the single field isBusinessNotRestaurant conflates 'not a business' with 'restaurant', so a restaurant case cannot be expressed separately from a non-business case, but where it applies the answer would differ from the section's words.
-/

namespace CaliforniaLaw.CIV.S1748_41

/-- Facts about a refund under CIV 1748.41 (definitions from 1748.40). -/
structure Case where
  /-- The seller is a business: proprietorship, partnership, corporation or other commercial enterprise, and not a restaurant (CIV 1748.40(b)). -/
  isBusinessNotRestaurant : Bool := false
  /-- The sum returned is a refund: money returned to a customer who overpaid or is otherwise owed money by the business (CIV 1748.40(f)). -/
  isRefund : Bool := false
  /-- The business offers to give the refund via a prepaid debit card (P01). -/
  offersRefundViaPrepaidDebitCard : Bool := false
  /-- The purchase was initiated by the customer in California (P01). -/
  purchaseInitiatedByCustomerInCalifornia : Bool := false
  /-- Number of methods of receiving the refund the business offers other than a prepaid debit card (P01). -/
  otherRefundMethodsOffered : Nat := 0
  deriving DecidableEq, Repr

/-- Minimum number of non-prepaid-debit-card refund methods the business must provide (0 if the section does not apply) (P01). Does not cover penalties. -/
-- P01: "If a business offers a refund to a customer via a prepaid debit card for a purchase initiated by the customer in California, the business shall provide the customer with at least one other method of receiving the refund other than a prepaid debit card."
def requiredOtherMethods (c : Case) : Nat :=
  if c.isBusinessNotRestaurant && c.isRefund && c.offersRefundViaPrepaidDebitCard
      && c.purchaseInitiatedByCustomerInCalifornia then 1 else 0

/-- True if the business complies with the section (P01). Does not cover penalties. -/
-- P01: complies when the other methods offered meet the required minimum.
def complies (c : Case) : Bool :=
  decide (c.otherRefundMethodsOffered ≥ requiredOtherMethods c)

def app : Case := { isBusinessNotRestaurant := true, isRefund := true, offersRefundViaPrepaidDebitCard := true, purchaseInitiatedByCustomerInCalifornia := true }

#guard requiredOtherMethods app = 1
#guard requiredOtherMethods {} = 0
#guard requiredOtherMethods { app with isBusinessNotRestaurant := false } = 0
#guard requiredOtherMethods { app with isRefund := false } = 0
#guard requiredOtherMethods { app with offersRefundViaPrepaidDebitCard := false } = 0
#guard requiredOtherMethods { app with purchaseInitiatedByCustomerInCalifornia := false } = 0
#guard complies app = false
#guard complies { app with otherRefundMethodsOffered := 1 } = true
#guard complies { app with otherRefundMethodsOffered := 2 } = true
#guard complies { app with offersRefundViaPrepaidDebitCard := false } = true
#guard complies {} = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- applies: one other method required (P01): at least one other method
#guard (requiredOtherMethods {isBusinessNotRestaurant := true, isRefund := true, offersRefundViaPrepaidDebitCard := true, purchaseInitiatedByCustomerInCalifornia := true} == 1)

-- not a business (P01): only businesses
#guard (requiredOtherMethods {isBusinessNotRestaurant := false, isRefund := true, offersRefundViaPrepaidDebitCard := true, purchaseInitiatedByCustomerInCalifornia := true} == 0)

-- not a refund (P01): only refunds
#guard (requiredOtherMethods {isBusinessNotRestaurant := true, isRefund := false, offersRefundViaPrepaidDebitCard := true, purchaseInitiatedByCustomerInCalifornia := true} == 0)

-- no prepaid card offered (P01): trigger is prepaid card offer
#guard (requiredOtherMethods {isBusinessNotRestaurant := true, isRefund := true, offersRefundViaPrepaidDebitCard := false, purchaseInitiatedByCustomerInCalifornia := true} == 0)

-- purchase outside California (P01): purchase initiated in California
#guard (requiredOtherMethods {isBusinessNotRestaurant := true, isRefund := true, offersRefundViaPrepaidDebitCard := true, purchaseInitiatedByCustomerInCalifornia := false} == 0)

-- required count unchanged by offers (P01): minimum is one
#guard (requiredOtherMethods {isBusinessNotRestaurant := true, isRefund := true, offersRefundViaPrepaidDebitCard := true, purchaseInitiatedByCustomerInCalifornia := true, otherRefundMethodsOffered := 3} == 1)

-- applies, zero others (P01): below one
#guard (complies {isBusinessNotRestaurant := true, isRefund := true, offersRefundViaPrepaidDebitCard := true, purchaseInitiatedByCustomerInCalifornia := true, otherRefundMethodsOffered := 0} == false)

-- applies, one other (P01): exactly at least one
#guard (complies {isBusinessNotRestaurant := true, isRefund := true, offersRefundViaPrepaidDebitCard := true, purchaseInitiatedByCustomerInCalifornia := true, otherRefundMethodsOffered := 1} == true)

-- applies, two others (P01): above one
#guard (complies {isBusinessNotRestaurant := true, isRefund := true, offersRefundViaPrepaidDebitCard := true, purchaseInitiatedByCustomerInCalifornia := true, otherRefundMethodsOffered := 2} == true)

-- outside CA, zero others (P01): section does not apply
#guard (complies {isBusinessNotRestaurant := true, isRefund := true, offersRefundViaPrepaidDebitCard := true, purchaseInitiatedByCustomerInCalifornia := false, otherRefundMethodsOffered := 0} == true)

-- no prepaid offer, zero others (P01): no duty
#guard (complies {isBusinessNotRestaurant := true, isRefund := true, offersRefundViaPrepaidDebitCard := false, purchaseInitiatedByCustomerInCalifornia := true, otherRefundMethodsOffered := 0} == true)

-- not a business, zero others (P01): no duty
#guard (complies {isBusinessNotRestaurant := false, isRefund := true, offersRefundViaPrepaidDebitCard := true, purchaseInitiatedByCustomerInCalifornia := true, otherRefundMethodsOffered := 0} == true)

end CaliforniaLaw.CIV.S1748_41
