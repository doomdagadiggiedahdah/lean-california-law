/-!
# Business and Professions Code § 17041

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** Nothing in this chapter prohibits locality discriminations which make allowances for differences, if any, in the grade, quality or quantity when based and justified in the cost of manufacture, sale or delivery, or the actual cost of transportation from the point of production, if a raw product or commodity, or from the point of manufacture if a manufactured product or commodity, or from the point of shipment to the point of destination.
-/

/-!
## Choices made where the text is open

- Does "or the actual cost of transportation" give a separate saving (transport cost alone suffices, with no grade/quality/quantity allowance), or is it another way to justify the allowance? I chose the second: the allowance is required and either cost basis justifies it.
- "Based and justified in" is read as requiring both, supplied as a single justified flag per cost basis.
- The header has no field for the "point of production or manufacture or shipment" detail of the transport cost; it is folded into the transport flag.
- A locality discrimination justified only by actual transportation cost (or only by manufacture/sale/delivery cost) with no grade, quality or quantity difference: "differences, if any" and the trailing "or the actual cost of transportation" can be read as a separate, independent allowance, or as one more basis for a grade/quality/quantity allowance.
-/

/-!
## Points a checker marked as unclear or missing

- P01 could mean (i) allowances for grade/quality/quantity differences justified by cost of manufacture, sale or delivery, or by transport cost; or (ii) allowances for grade/quality/quantity differences justified by those costs, OR allowances for the actual cost of transportation by itself. The code follows (i) and always requires allowsForGradeQualityQuantityDifference, so a locality price difference that only reflects transport cost, with no grade/quality/quantity difference ('if any'), is not saved. Reading (i) follows the grammar of 'when based and justified in ... or the actual cost of transportation', so it is a fair choice.
- the transport-cost starting point that matches the type of item (point of production for raw goods, point of manufacture for manufactured goods, or shipment to destination) is packed into justifiedByActualTransportCost and cannot be tested.
-/

namespace CaliforniaLaw.BPC.S17041

/-- What the cost justification for a price difference between localities is based on (P01). -/
structure Case where
  /-- The practice is a locality discrimination (a price difference between localities) (P01). -/
  localityDiscrimination : Bool := true
  /-- The price difference only makes allowance for actual differences in grade, quality or quantity (P01). -/
  allowsForGradeQualityQuantityDifference : Bool := false
  /-- The difference is based on and justified by the cost of manufacture, sale or delivery (P01). -/
  justifiedByCostOfManufactureSaleDelivery : Bool := false
  /-- The difference is based on and justified by the actual cost of transportation, from the point of production (raw product) or manufacture (manufactured product) or shipment, to the point of destination (P01). -/
  justifiedByActualTransportCost : Bool := false
  deriving DecidableEq, Repr

/-- True if this chapter does NOT prohibit the locality discrimination, because it falls within the P01 saving clause. False means the clause does not apply (the practice may still be lawful or not under other provisions of the chapter). -/
-- "Nothing in this chapter prohibits locality discriminations which make allowances for
-- differences, if any, in the grade, quality or quantity when based and justified in the cost
-- of manufacture, sale or delivery, or the actual cost of transportation ..."
-- Reading: the allowance for grade/quality/quantity differences must be justified by either
-- kind of cost (the "or" joins the two cost bases).
def notProhibited (c : Case) : Bool :=
  c.localityDiscrimination && c.allowsForGradeQualityQuantityDifference &&
    (c.justifiedByCostOfManufactureSaleDelivery || c.justifiedByActualTransportCost)

#guard notProhibited { allowsForGradeQualityQuantityDifference := true, justifiedByCostOfManufactureSaleDelivery := true } == true
#guard notProhibited { allowsForGradeQualityQuantityDifference := true, justifiedByActualTransportCost := true } == true
#guard notProhibited { allowsForGradeQualityQuantityDifference := true } == false
#guard notProhibited { justifiedByCostOfManufactureSaleDelivery := true } == false
#guard notProhibited { justifiedByActualTransportCost := true } == false
#guard notProhibited { allowsForGradeQualityQuantityDifference := true, justifiedByCostOfManufactureSaleDelivery := true, justifiedByActualTransportCost := true } == true
#guard notProhibited { localityDiscrimination := false, allowsForGradeQualityQuantityDifference := true, justifiedByActualTransportCost := true } == false
#guard notProhibited {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- grade allowance justified by manufacture cost (P01): within saving clause
#guard (notProhibited {allowsForGradeQualityQuantityDifference := true, justifiedByCostOfManufactureSaleDelivery := true} == true)

-- grade allowance justified by transport cost (P01): within saving clause
#guard (notProhibited {allowsForGradeQualityQuantityDifference := true, justifiedByActualTransportCost := true} == true)

-- grade allowance justified by both (P01): within saving clause
#guard (notProhibited {allowsForGradeQualityQuantityDifference := true, justifiedByCostOfManufactureSaleDelivery := true, justifiedByActualTransportCost := true} == true)

-- nothing justified (P01): no allowance or justification
#guard (notProhibited {} == false)

-- grade allowance, no cost justification (P01): must be based and justified in cost
#guard (notProhibited {allowsForGradeQualityQuantityDifference := true} == false)

-- not a locality discrimination (P01): clause covers locality discriminations
#guard (notProhibited {localityDiscrimination := false, allowsForGradeQualityQuantityDifference := true, justifiedByCostOfManufactureSaleDelivery := true} == false)

-- not locality, transport (P01): clause covers locality discriminations
#guard (notProhibited {localityDiscrimination := false, allowsForGradeQualityQuantityDifference := true, justifiedByActualTransportCost := true} == false)

-- not locality, nothing (P01): nothing
#guard (notProhibited {localityDiscrimination := false} == false)

-- explicit locality, all (P01): within clause
#guard (notProhibited {localityDiscrimination := true, allowsForGradeQualityQuantityDifference := true, justifiedByCostOfManufactureSaleDelivery := true, justifiedByActualTransportCost := false} == true)

-- no allowance, no justification explicit (P01): nothing
#guard (notProhibited {localityDiscrimination := true, allowsForGradeQualityQuantityDifference := false, justifiedByCostOfManufactureSaleDelivery := false, justifiedByActualTransportCost := false} == false)

-- not locality, both costs, grade (P01): not a locality discrimination
#guard (notProhibited {localityDiscrimination := false, allowsForGradeQualityQuantityDifference := true, justifiedByCostOfManufactureSaleDelivery := true, justifiedByActualTransportCost := true} == false)

-- grade allowance, explicit no costs (P01): needs cost justification
#guard (notProhibited {allowsForGradeQualityQuantityDifference := true, justifiedByCostOfManufactureSaleDelivery := false, justifiedByActualTransportCost := false} == false)

end CaliforniaLaw.BPC.S17041
