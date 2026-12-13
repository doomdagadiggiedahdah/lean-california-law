/-!
# Labor Code § 1155.5

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** It shall be unlawful for any person to request, demand, receive, or accept, or agree to receive or accept, any payment, loan, or delivery of any money or other thing of value prohibited by Section 1155.4.
-/

/-!
## Choices made where the text is open

- What Section 1155.4 prohibits is not in this section; it is taken as one yes/no input (prohibitedBySection1155_4). Someone must supply that answer from Section 1155.4.
-/

namespace CaliforniaLaw.LAB.S1155_5

/-- Facts about a payment or demand (LAB 1155.5). -/
structure Case where
  /-- P01: the person requested, demanded, received or accepted, or agreed to receive or accept, a payment, loan or delivery of money or other thing of value. -/
  requestedOrReceived : Bool := false
  /-- P01: that payment, loan or delivery is prohibited by Section 1155.4 (a question left to that section; one yes/no field). -/
  prohibitedBySection1155_4 : Bool := false
  deriving DecidableEq, Repr

/-- True if the person's act is unlawful under this section. Does NOT cover penalties. -/
-- "It shall be unlawful for any person to request, demand, receive, or accept, or agree to
-- receive or accept, any payment, loan, or delivery of any money or other thing of value
-- prohibited by Section 1155.4."
def isUnlawful (c : Case) : Bool :=
  c.requestedOrReceived && c.prohibitedBySection1155_4

#guard isUnlawful {} = false
#guard isUnlawful { requestedOrReceived := true } = false
#guard isUnlawful { prohibitedBySection1155_4 := true } = false
#guard isUnlawful { requestedOrReceived := true, prohibitedBySection1155_4 := true } = true
#guard isUnlawful { requestedOrReceived := false, prohibitedBySection1155_4 := false } = false
#guard (isUnlawful { requestedOrReceived := true, prohibitedBySection1155_4 := true } && !isUnlawful {}) = true
#guard isUnlawful { prohibitedBySection1155_4 := false, requestedOrReceived := true } = false
#guard isUnlawful { prohibitedBySection1155_4 := true, requestedOrReceived := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing (P01): no act and no prohibited payment
#guard (isUnlawful {} == false)

-- received prohibited payment (P01): receiving a payment prohibited by 1155.4 is unlawful
#guard (isUnlawful {requestedOrReceived := true, prohibitedBySection1155_4 := true} == true)

-- received payment not prohibited (P01): only payments prohibited by 1155.4
#guard (isUnlawful {requestedOrReceived := true, prohibitedBySection1155_4 := false} == false)

-- prohibited but no request or receipt (P01): no act by this person
#guard (isUnlawful {requestedOrReceived := false, prohibitedBySection1155_4 := true} == false)

-- received prohibited payment (decide) (P01): same as above
#guard (decide (isUnlawful {requestedOrReceived := true, prohibitedBySection1155_4 := true} = true))

-- only request field set (P01): default: not prohibited
#guard (isUnlawful {requestedOrReceived := true} == false)

-- only prohibited field set (P01): default: no request or receipt
#guard (isUnlawful {prohibitedBySection1155_4 := true} == false)

-- both false explicit (P01): neither element
#guard (isUnlawful {requestedOrReceived := false, prohibitedBySection1155_4 := false} == false)

-- agreed to accept prohibited thing (P01): agreeing to accept a prohibited thing of value is unlawful
#guard (!(isUnlawful {prohibitedBySection1155_4 := true, requestedOrReceived := true}) == false)

-- prohibited matters (P01): changing prohibition changes the outcome
#guard (isUnlawful {requestedOrReceived := true, prohibitedBySection1155_4 := true} != isUnlawful {requestedOrReceived := true, prohibitedBySection1155_4 := false})

-- act matters (P01): changing the act changes the outcome
#guard (isUnlawful {requestedOrReceived := true, prohibitedBySection1155_4 := true} != isUnlawful {requestedOrReceived := false, prohibitedBySection1155_4 := true})

-- demand of prohibited loan (P01): demanding a prohibited loan is unlawful
#guard (decide (isUnlawful {requestedOrReceived := true, prohibitedBySection1155_4 := true} ≠ false))

end CaliforniaLaw.LAB.S1155_5
