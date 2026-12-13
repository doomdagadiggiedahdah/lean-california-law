/-!
# Business and Professions Code § 16606

Status: **passed**

## The law

Stats. 1968, Ch. 720. In force from between 1968-01-01 and 1970-01-01 (exact day not in files).

**P01** The customer list, including the names, addresses, and identity of customers, of a telephone answering service shall constitute a trade secret and confidential information of, and shall belong to, the owner of the telephone answering service.
-/

namespace CaliforniaLaw.BPC.S16606

/-- Facts about one list of customers (BPC 16606). -/
structure Case where
  /-- The business that holds the list is a telephone answering service (P01). -/
  isTelephoneAnsweringService : Bool := false
  /-- The list is the service's customer list, including names, addresses and identity of customers (P01). -/
  isCustomerList : Bool := false
  /-- The person asking is the owner of the telephone answering service (P01). -/
  isOwnerOfService : Bool := false
  deriving DecidableEq, Repr

/-- Whether the list is a trade secret and confidential information belonging to the person in `isOwnerOfService` (P01). Does NOT cover remedies for misuse. -/
/- P01: "The customer list, including the names, addresses, and identity of customers, of a telephone answering service
   shall constitute a trade secret and confidential information of, and shall belong to, the owner of the telephone
   answering service." -/
def isOwnersTradeSecret (c : Case) : Bool :=
  c.isTelephoneAnsweringService && c.isCustomerList && c.isOwnerOfService

#guard isOwnersTradeSecret {} == false
#guard isOwnersTradeSecret { isTelephoneAnsweringService := true, isCustomerList := true, isOwnerOfService := true } == true
#guard isOwnersTradeSecret { isTelephoneAnsweringService := true, isCustomerList := true } == false
#guard isOwnersTradeSecret { isTelephoneAnsweringService := true, isOwnerOfService := true } == false
#guard isOwnersTradeSecret { isCustomerList := true, isOwnerOfService := true } == false
#guard isOwnersTradeSecret { isTelephoneAnsweringService := true } == false
#guard isOwnersTradeSecret { isCustomerList := true } == false
#guard isOwnersTradeSecret { isOwnerOfService := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- owner of TAS customer list (P01): belongs to owner as trade secret
#guard (isOwnersTradeSecret { isTelephoneAnsweringService := true, isCustomerList := true, isOwnerOfService := true } == true)

-- not owner (P01): belongs to owner only
#guard (isOwnersTradeSecret { isTelephoneAnsweringService := true, isCustomerList := true, isOwnerOfService := false } == false)

-- not TAS (P01): only telephone answering services
#guard (isOwnersTradeSecret { isTelephoneAnsweringService := false, isCustomerList := true, isOwnerOfService := true } == false)

-- not customer list (P01): only the customer list
#guard (isOwnersTradeSecret { isTelephoneAnsweringService := true, isCustomerList := false, isOwnerOfService := true } == false)

-- nothing (P01): no elements
#guard (isOwnersTradeSecret {} == false)

-- only TAS (P01): no customer list, not owner
#guard (isOwnersTradeSecret { isTelephoneAnsweringService := true } == false)

-- only customer list (P01): not TAS, not owner
#guard (isOwnersTradeSecret { isCustomerList := true } == false)

-- only owner (P01): no TAS customer list
#guard (isOwnersTradeSecret { isOwnerOfService := true } == false)

-- all true (decide) (P01): trade secret of owner
#guard (decide (isOwnersTradeSecret { isTelephoneAnsweringService := true, isCustomerList := true, isOwnerOfService := true } = true))

-- customer list of non-TAS, not owner (P01): not TAS
#guard (decide (isOwnersTradeSecret { isCustomerList := true, isOwnerOfService := false } = false))

-- TAS non-list, not owner (P01): no customer list
#guard (!(isOwnersTradeSecret { isTelephoneAnsweringService := true, isOwnerOfService := false }))

-- owner of TAS, not list (P01): not the customer list
#guard (!(isOwnersTradeSecret { isTelephoneAnsweringService := true, isOwnerOfService := true }))

end CaliforniaLaw.BPC.S16606
