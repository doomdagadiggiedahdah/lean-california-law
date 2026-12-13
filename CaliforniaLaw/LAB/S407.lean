/-!
# Labor Code § 407

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** Investments and the sale of stock or an interest in a business in connection with the securing of a position are illegal as against the public policy of the State and shall not be advertised or held out in any way as a part of the consideration for any employment.
-/

/-!
## Choices made where the text is open

- P01: the ban on advertising might cover any such arrangement held out as consideration, or only ones that are illegal. I followed the header: advertising violates only when the arrangement is illegal and held out.
- P01: the section does not say what a violation leads to (penalty or other effect); not modelled.
-/

namespace CaliforniaLaw.LAB.S407

/-- Facts about an arrangement connected to a job (P01). -/
structure Case where
  /-- The arrangement is an investment, or the sale of stock or an interest in a business (P01). -/
  isInvestmentOrSaleOfStockOrInterest : Bool := false
  /-- It is made in connection with securing a position (P01). -/
  inConnectionWithSecuringPosition : Bool := false
  /-- It is advertised or held out in any way as part of the consideration for employment (P01). -/
  heldOutAsConsiderationForEmployment : Bool := false
  deriving DecidableEq, Repr

/-- True when the arrangement is illegal as against public policy (P01). Does NOT cover penalties. -/
-- P01: "Investments and the sale of stock or an interest in a business in connection with the securing of a position are illegal as against the public policy of the State"
def arrangementIllegal (c : Case) : Bool :=
  c.isInvestmentOrSaleOfStockOrInterest && c.inConnectionWithSecuringPosition

/-- True when the advertising or holding out of the arrangement violates the section: it is an illegal arrangement and is advertised or held out as part of the consideration for employment (P01). -/
-- P01: "shall not be advertised or held out in any way as a part of the consideration for any employment"
def advertisingViolates (c : Case) : Bool :=
  arrangementIllegal c && c.heldOutAsConsiderationForEmployment

#guard arrangementIllegal { isInvestmentOrSaleOfStockOrInterest := true, inConnectionWithSecuringPosition := true }
#guard !arrangementIllegal { isInvestmentOrSaleOfStockOrInterest := true }
#guard !arrangementIllegal { inConnectionWithSecuringPosition := true }
#guard !arrangementIllegal {}
#guard advertisingViolates { isInvestmentOrSaleOfStockOrInterest := true, inConnectionWithSecuringPosition := true, heldOutAsConsiderationForEmployment := true }
#guard !advertisingViolates { isInvestmentOrSaleOfStockOrInterest := true, inConnectionWithSecuringPosition := true }
#guard !advertisingViolates { isInvestmentOrSaleOfStockOrInterest := true, heldOutAsConsiderationForEmployment := true }
#guard !advertisingViolates { inConnectionWithSecuringPosition := true, heldOutAsConsiderationForEmployment := true }
#guard !advertisingViolates { heldOutAsConsiderationForEmployment := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- investment for position (P01): illegal
#guard (arrangementIllegal {isInvestmentOrSaleOfStockOrInterest := true, inConnectionWithSecuringPosition := true} == true)

-- investment not for position (P01): needs connection to securing position
#guard (arrangementIllegal {isInvestmentOrSaleOfStockOrInterest := true, inConnectionWithSecuringPosition := false} == false)

-- position but no investment (P01): needs investment or sale
#guard (arrangementIllegal {isInvestmentOrSaleOfStockOrInterest := false, inConnectionWithSecuringPosition := true} == false)

-- nothing (P01): no facts
#guard (arrangementIllegal {} == false)

-- illegal and held out (P01): illegal regardless of advertising
#guard (arrangementIllegal {isInvestmentOrSaleOfStockOrInterest := true, inConnectionWithSecuringPosition := true, heldOutAsConsiderationForEmployment := true} == true)

-- advertising illegal arrangement (P01): shall not be advertised
#guard (advertisingViolates {isInvestmentOrSaleOfStockOrInterest := true, inConnectionWithSecuringPosition := true, heldOutAsConsiderationForEmployment := true} == true)

-- illegal not advertised (P01): not held out
#guard (advertisingViolates {isInvestmentOrSaleOfStockOrInterest := true, inConnectionWithSecuringPosition := true, heldOutAsConsiderationForEmployment := false} == false)

-- advertised, not connected to position (P01): not an illegal arrangement
#guard (advertisingViolates {isInvestmentOrSaleOfStockOrInterest := true, inConnectionWithSecuringPosition := false, heldOutAsConsiderationForEmployment := true} == false)

-- advertised, no investment (P01): not an illegal arrangement
#guard (advertisingViolates {isInvestmentOrSaleOfStockOrInterest := false, inConnectionWithSecuringPosition := true, heldOutAsConsiderationForEmployment := true} == false)

-- only held out (P01): not an illegal arrangement
#guard (advertisingViolates {heldOutAsConsiderationForEmployment := true} == false)

-- only held out not illegal (P01): holding out alone is not the arrangement
#guard (arrangementIllegal {heldOutAsConsiderationForEmployment := true} == false)

-- advertising nothing (P01): no facts
#guard (advertisingViolates {} == false)

end CaliforniaLaw.LAB.S407
