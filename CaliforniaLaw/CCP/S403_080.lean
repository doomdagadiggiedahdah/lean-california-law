/-!
# Code of Civil Procedure § 403.080

Status: **passed**

## The law

Stats. 1999, Ch. 344, Sec. 11 (SB 210, 1999-00 session). In force from 1999-09-07.

**P01** When an order is made by the superior court granting or denying a motion to reclassify an action or proceeding pursuant to Section 403.040, the party aggrieved by the order may, within 20 days after service of a written notice of the order, petition the court of appeal for the district in which the court granting or denying the motion is situated for a writ of mandate requiring proper classification of the action or proceeding pursuant to Section 403.040.

**P02** The superior court may, for good cause, and prior to the expiration of the initial 20-day period, extend
the time for one additional period not to exceed 10 days.

**P03** The petitioner shall file a copy of the petition in the superior court immediately after the petition is filed in the court of appeal.

**P04** The court of appeal may stay all proceedings in the case, pending judgment on the petition becoming final.

**P05** The clerk of the court of appeal shall file with the clerk of the superior court, a copy of any final order or final judgment immediately after the order or judgment becomes final.
-/

/-!
## Choices made where the text is open

- An extension longer than 10 days is capped at 10 (header says so); a court might instead treat an over-long extension as void. Confirm.
- "Within 20 days after service": I count the service day as day 0 and allow filing on day 20 inclusive; how days are counted (court holidays, etc.) is not stated.
- "Good cause" is the superior court's judgment; the header flag extensionGranted is taken as given.
- If the order is not on a reclassify motion the section does not apply; I return deadline 0 and not timely. Confirm.
- The header has no flag for whether written notice of the order was actually served; the 20 days run only from service.
- An extension granted for more than 10 days: the section says it may not exceed 10 days, but doesn't say whether the excess is cut down to 10 or the whole extension is void. The header says "capped at 10" (deadline 30), but I left the deadline value out. Only the fact that day 31 is late, which holds under either reading, is tested.
- The deadline and timeliness when the order is not one granting or denying a motion to reclassify under Section 403.040. The section does not apply, so these were left untested.
-/

/-!
## Points a checker marked as unclear or missing

- When the order is not on a 403.040 motion, the code gives a deadline of 0 and treats the petition as not timely. The section simply does not apply, so this is a fair encoding.
- Good cause is folded into extensionGranted. The single-extension limit, the district venue, P03 (copy to superior court), P04 (discretionary stay) and P05 (clerk filing) are not modelled.
-/

namespace CaliforniaLaw.CCP.S403_080

/-- A petition for writ of mandate after an order on a motion to reclassify (CCP 403.080). -/
structure Case where
  /-- True if the superior court order grants or denies a motion to reclassify under Section 403.040 (P01). -/
  orderOnReclassifyMotion : Bool := true
  /-- True if the superior court extended the time for good cause (P02). -/
  extensionGranted : Bool := false
  /-- True if the extension was ordered before the initial 20-day period expired (P02). -/
  extensionOrderedBeforeExpiry : Bool := true
  /-- Number of days of extension the superior court granted (P02). -/
  extensionDaysGranted : Nat := 0
  /-- Days after service of written notice of the order on which the petition was filed in the court of appeal (P01). -/
  petitionFiledDaysAfterService : Nat := 0
  deriving DecidableEq, Repr

/-- Last day, counted in days after service of written notice of the order, on which the aggrieved party may petition the court of appeal (P01, P02): 20, plus any valid extension capped at 10. Does not cover other filing duties or stays. -/
-- "... may, within 20 days after service of a written notice of the order, petition the court of
-- appeal ... The superior court may, for good cause, and prior to the expiration of the initial
-- 20-day period, extend the time for one additional period not to exceed 10 days."
-- Reading: extension counts only if granted before expiry; capped at 10. If the order is not one
-- on a reclassify motion, the section does not apply and the deadline is 0.
def petitionDeadlineDays (c : Case) : Nat :=
  if !c.orderOnReclassifyMotion then 0
  else if c.extensionGranted && c.extensionOrderedBeforeExpiry then
    20 + (if c.extensionDaysGranted > 10 then 10 else c.extensionDaysGranted)
  else 20

/-- True if the petition was filed in time under the deadline (P01, P02). Does not cover merits. -/
def petitionTimely (c : Case) : Bool :=
  c.orderOnReclassifyMotion && decide (c.petitionFiledDaysAfterService ≤ petitionDeadlineDays c)

#guard petitionDeadlineDays {} == 20
#guard petitionDeadlineDays { extensionGranted := true, extensionDaysGranted := 10 } == 30
#guard petitionDeadlineDays { extensionGranted := true, extensionDaysGranted := 11 } == 30
#guard petitionDeadlineDays { extensionGranted := true, extensionDaysGranted := 5 } == 25
#guard petitionDeadlineDays { extensionGranted := true, extensionOrderedBeforeExpiry := false, extensionDaysGranted := 5 } == 20
#guard petitionTimely { petitionFiledDaysAfterService := 20 } == true
#guard petitionTimely { petitionFiledDaysAfterService := 21 } == false
#guard petitionTimely { petitionFiledDaysAfterService := 19 } == true
#guard petitionTimely { extensionGranted := true, extensionDaysGranted := 10, petitionFiledDaysAfterService := 30 } == true
#guard petitionTimely { extensionGranted := true, extensionDaysGranted := 10, petitionFiledDaysAfterService := 31 } == false
#guard petitionTimely { orderOnReclassifyMotion := false, petitionFiledDaysAfterService := 1 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no extension, deadline 20 (P01): within 20 days after service
#guard (petitionDeadlineDays {} == 20)

-- 10-day extension before expiry (P02): 20 + 10
#guard (petitionDeadlineDays {extensionGranted := true, extensionOrderedBeforeExpiry := true, extensionDaysGranted := 10} == 30)

-- 9-day extension (P02): 20 + 9
#guard (petitionDeadlineDays {extensionGranted := true, extensionOrderedBeforeExpiry := true, extensionDaysGranted := 9} == 29)

-- extension ordered after expiry (P02): extension must be prior to expiration of initial 20-day period
#guard (petitionDeadlineDays {extensionGranted := true, extensionOrderedBeforeExpiry := false, extensionDaysGranted := 10} == 20)

-- days set but no extension granted (P02): no extension
#guard (petitionDeadlineDays {extensionGranted := false, extensionDaysGranted := 10} == 20)

-- extension of 0 days (P02): 20 + 0
#guard (petitionDeadlineDays {extensionGranted := true, extensionDaysGranted := 0} == 20)

-- filed day 20, timely (P01): within 20 days
#guard (petitionTimely {petitionFiledDaysAfterService := 20} == true)

-- filed day 21, late (P01): past 20 days
#guard (petitionTimely {petitionFiledDaysAfterService := 21} == false)

-- filed day 19, timely (P01): within 20 days
#guard (petitionTimely {petitionFiledDaysAfterService := 19} == true)

-- ext 10, filed day 30 (P01 P02): deadline 30
#guard (petitionTimely {extensionGranted := true, extensionDaysGranted := 10, petitionFiledDaysAfterService := 30} == true)

-- ext 10, filed day 31 (P01 P02): past 30
#guard (petitionTimely {extensionGranted := true, extensionDaysGranted := 10, petitionFiledDaysAfterService := 31} == false)

-- late-ordered ext 5, filed day 22 (P02): extension invalid; deadline 20
#guard (petitionTimely {extensionGranted := true, extensionOrderedBeforeExpiry := false, extensionDaysGranted := 5, petitionFiledDaysAfterService := 22} == false)

-- ext 5, filed day 25 (P02): deadline 25
#guard (petitionTimely {extensionGranted := true, extensionDaysGranted := 5, petitionFiledDaysAfterService := 25} == true)

-- ext 5, filed day 26 (P02): past 25
#guard (petitionTimely {extensionGranted := true, extensionDaysGranted := 5, petitionFiledDaysAfterService := 26} == false)

-- ext 11, filed day 31 (P02): extension cannot exceed 10 days, so latest is day 30
#guard (petitionTimely {extensionGranted := true, extensionDaysGranted := 11, petitionFiledDaysAfterService := 31} == false)

-- filed day 0 (P01): within 20 days
#guard (petitionTimely {petitionFiledDaysAfterService := 0} == true)

end CaliforniaLaw.CCP.S403_080
