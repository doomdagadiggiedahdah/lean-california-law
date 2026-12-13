/-!
# Code of Civil Procedure § 415.10

Status: **passed**

## The law

Stats. 1976, Ch. 789. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** A summons may be served by personal delivery of a copy of the summons and of the complaint to the person to be served.

**P02** Service of a summons in this manner is deemed complete at the time of such delivery.

**P03** The date upon which personal delivery is made shall be entered on or affixed to the face of the copy of the summons at the time of its delivery.

**P04** However, service of a summons without such date shall be valid and effective.
-/

/-!
## Choices made where the text is open

- P03: the section says the date "shall be entered" but gives no penalty; I treat entering it as a duty with no effect on validity (P04). Whether it has other consequences is for a person to decide.
- Delivery day 0 is also the "no service" value in serviceCompleteDay, so a delivery on day 0 cannot be told apart from none.
-/

/-!
## Points a checker marked as unclear or missing

- serviceCompleteDay returns 0 both for invalid service and for valid delivery on day 0. A valid delivery on day 0 still correctly gives day 0, so no answer is wrong; the value is just ambiguous.
- delivery of the summons copy, the complaint copy, and the identity of the recipient are folded into one Bool. You cannot express delivery of the summons without the complaint, or delivery to someone else, except by setting the flag false, which gives the correct result.
-/

namespace CaliforniaLaw.CCP.S415_10

/-- A service of summons by personal delivery. -/
structure Case where
  /-- A copy of the summons and of the complaint was personally delivered to the person to be served (P01). -/
  copiesPersonallyDelivered : Bool := false
  /-- The date of delivery was entered on or affixed to the face of the summons copy at delivery (P03). -/
  dateEntered : Bool := false
  /-- Day number on which delivery was made (P02). -/
  deliveryDay : Nat := 0
  deriving DecidableEq, Repr

/-- 1 if service by personal delivery is valid and effective; else 0. A missing date does not matter (P04). Does NOT cover other methods of service. -/
-- P01 "A summons may be served by personal delivery of a copy of the summons and of the
-- complaint to the person to be served."
-- P04 "However, service of a summons without such date shall be valid and effective."
def serviceValid (c : Case) : Nat :=
  if c.copiesPersonallyDelivered then 1 else 0

/-- Day number on which service is deemed complete (the delivery day, P02); 0 if no valid personal delivery. -/
-- P02 "Service of a summons in this manner is deemed complete at the time of such delivery."
def serviceCompleteDay (c : Case) : Nat :=
  if serviceValid c == 1 then c.deliveryDay else 0

#guard serviceValid {} == 0
#guard serviceValid { copiesPersonallyDelivered := true } == 1
#guard serviceValid { copiesPersonallyDelivered := true, dateEntered := true } == 1
#guard serviceValid { copiesPersonallyDelivered := false, dateEntered := true } == 0
#guard serviceCompleteDay { copiesPersonallyDelivered := true, deliveryDay := 42 } == 42
#guard serviceCompleteDay { copiesPersonallyDelivered := true, deliveryDay := 42, dateEntered := true } == 42
#guard serviceCompleteDay { copiesPersonallyDelivered := false, deliveryDay := 42 } == 0
#guard serviceCompleteDay { copiesPersonallyDelivered := true, deliveryDay := 0 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- delivered with date (P01 P03): personal delivery of summons and complaint
#guard (serviceValid {copiesPersonallyDelivered := true, dateEntered := true, deliveryDay := 10} == 1)

-- delivered without date (P01 P04): service without date still valid and effective
#guard (serviceValid {copiesPersonallyDelivered := true, dateEntered := false, deliveryDay := 10} == 1)

-- not delivered, date entered (P01): no personal delivery
#guard (serviceValid {copiesPersonallyDelivered := false, dateEntered := true, deliveryDay := 10} == 0)

-- not delivered, no date (P01): no personal delivery
#guard (serviceValid {copiesPersonallyDelivered := false, deliveryDay := 10} == 0)

-- defaults (P01): no delivery
#guard (serviceValid {} == 0)

-- complete day with date (P02): complete at time of delivery
#guard (serviceCompleteDay {copiesPersonallyDelivered := true, dateEntered := true, deliveryDay := 10} == 10)

-- complete day without date (P02 P04): missing date does not change completion
#guard (serviceCompleteDay {copiesPersonallyDelivered := true, dateEntered := false, deliveryDay := 10} == 10)

-- complete day other day (P02): delivery day
#guard (serviceCompleteDay {copiesPersonallyDelivered := true, deliveryDay := 37} == 37)

-- complete day day 1 (P02): delivery day
#guard (serviceCompleteDay {copiesPersonallyDelivered := true, dateEntered := true, deliveryDay := 1} == 1)

-- no delivery complete day (P02): no valid personal delivery
#guard (serviceCompleteDay {copiesPersonallyDelivered := false, dateEntered := true, deliveryDay := 10} == 0)

-- no delivery no date complete day (P02): no valid personal delivery
#guard (serviceCompleteDay {deliveryDay := 25} == 0)

-- date irrelevant to validity (P04): service without date is valid and effective
#guard (serviceValid {copiesPersonallyDelivered := true, dateEntered := true, deliveryDay := 5} == serviceValid {copiesPersonallyDelivered := true, dateEntered := false, deliveryDay := 5})

end CaliforniaLaw.CCP.S415_10
