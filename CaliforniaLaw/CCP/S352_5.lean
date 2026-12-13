/-!
# Code of Civil Procedure § 352.5

Status: **passed**

## The law

Stats. 1976, Ch. 282. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** If, after a cause of action accrues against a person, that person comes under an order for restitution as a condition of probation with respect to the specific act or omission giving rise to such person’s liability, the time during which the order is in effect is not a part of the time limited for the commencement of such an action based upon that act or omission.
-/

/-!
## Choices made where the text is open

- "Comes under an order ... after a cause of action accrues": I read this as the order beginning after accrual. An order that began before accrual and was still in effect is not counted at all, not even for the days after accrual. Should the days after accrual count?
- Days in effect are counted whole, from the header field. Whether the first and last day count is not stated.
- Whether time under an order before the action is filed, or only up to the filing date, is excluded is left to the caller; the function sums all given days.
-/

/-!
## Points a checker marked as unclear or missing

- the code assumes orders never overlap in time. With overlapping qualifying orders, summing would double-count days the words exclude only once. The input cannot express overlap.
-/

namespace CaliforniaLaw.CCP.S352_5

/-- One restitution order against the defendant (P01). -/
structure Order where
  /-- The order came into force after the cause of action accrued against the person (P01). -/
  cameAfterAccrual : Bool := false
  /-- The order is a restitution order imposed as a condition of probation (P01). -/
  isProbationRestitution : Bool := false
  /-- The order concerns the specific act or omission giving rise to the liability sued on (P01). -/
  sameActOrOmission : Bool := false
  /-- Number of days the order was in effect (P01). -/
  daysInEffect : Nat := 0
  deriving DecidableEq, Repr

/-- The facts about the defendant's restitution orders. -/
structure Case where
  /-- All restitution orders involving the defendant; orders do not overlap in time (assumed). -/
  orders : List Order := []
  deriving DecidableEq, Repr

/-- Number of days that do not count toward the time limit for commencing the action, being the total days in effect of orders that qualify under P01. Does NOT compute the limitation period itself or the final deadline. -/
-- "If, after a cause of action accrues against a person, that person comes under an order for
-- restitution as a condition of probation with respect to the specific act or omission giving rise
-- to such person's liability, the time during which the order is in effect is not a part of the
-- time limited for the commencement of such an action based upon that act or omission."
-- An order counts only if all three conditions hold; its days are then added up.
def excludedDays (c : Case) : Nat :=
  c.orders.foldl
    (fun acc o => if o.cameAfterAccrual && o.isProbationRestitution && o.sameActOrOmission then acc + o.daysInEffect else acc) 0

#guard excludedDays {} == 0
#guard excludedDays { orders := [{ cameAfterAccrual := true, isProbationRestitution := true, sameActOrOmission := true, daysInEffect := 100 }] } == 100
#guard excludedDays { orders := [{ cameAfterAccrual := false, isProbationRestitution := true, sameActOrOmission := true, daysInEffect := 100 }] } == 0
#guard excludedDays { orders := [{ cameAfterAccrual := true, isProbationRestitution := false, sameActOrOmission := true, daysInEffect := 100 }] } == 0
#guard excludedDays { orders := [{ cameAfterAccrual := true, isProbationRestitution := true, sameActOrOmission := false, daysInEffect := 100 }] } == 0
#guard excludedDays { orders := [{ cameAfterAccrual := true, isProbationRestitution := true, sameActOrOmission := true, daysInEffect := 0 }] } == 0
#guard excludedDays { orders := [{ cameAfterAccrual := true, isProbationRestitution := true, sameActOrOmission := true, daysInEffect := 100 }, { cameAfterAccrual := true, isProbationRestitution := true, sameActOrOmission := true, daysInEffect := 50 }] } == 150
#guard excludedDays { orders := [{ cameAfterAccrual := true, isProbationRestitution := true, sameActOrOmission := true, daysInEffect := 100 }, { daysInEffect := 50 }] } == 100
#guard excludedDays { orders := [{ cameAfterAccrual := true, isProbationRestitution := true, sameActOrOmission := true, daysInEffect := 1 }] } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no orders (P01): nothing to exclude
#guard (excludedDays {} == 0)

-- one qualifying order, 100 days (P01): time order is in effect is not part of the time limited
#guard (excludedDays {orders := [{cameAfterAccrual := true, isProbationRestitution := true, sameActOrOmission := true, daysInEffect := 100}]} == 100)

-- order before accrual (P01): must come under order after accrual
#guard (excludedDays {orders := [{cameAfterAccrual := false, isProbationRestitution := true, sameActOrOmission := true, daysInEffect := 100}]} == 0)

-- not probation restitution (P01): must be restitution as a condition of probation
#guard (excludedDays {orders := [{cameAfterAccrual := true, isProbationRestitution := false, sameActOrOmission := true, daysInEffect := 100}]} == 0)

-- different act (P01): must concern the specific act or omission
#guard (excludedDays {orders := [{cameAfterAccrual := true, isProbationRestitution := true, sameActOrOmission := false, daysInEffect := 100}]} == 0)

-- two qualifying orders (P01): 100 + 50
#guard (excludedDays {orders := [{cameAfterAccrual := true, isProbationRestitution := true, sameActOrOmission := true, daysInEffect := 100}, {cameAfterAccrual := true, isProbationRestitution := true, sameActOrOmission := true, daysInEffect := 50}]} == 150)

-- one qualifying, one not (P01): only the qualifying order counts
#guard (excludedDays {orders := [{cameAfterAccrual := true, isProbationRestitution := true, sameActOrOmission := true, daysInEffect := 100}, {cameAfterAccrual := true, isProbationRestitution := true, sameActOrOmission := false, daysInEffect := 50}]} == 100)

-- qualifying order, 0 days (P01): zero days in effect
#guard (excludedDays {orders := [{cameAfterAccrual := true, isProbationRestitution := true, sameActOrOmission := true, daysInEffect := 0}]} == 0)

-- qualifying order, 1 day (P01): one day excluded
#guard (excludedDays {orders := [{cameAfterAccrual := true, isProbationRestitution := true, sameActOrOmission := true, daysInEffect := 1}]} == 1)

-- three orders, middle not qualifying (P01): 10 + 30
#guard (excludedDays {orders := [{cameAfterAccrual := true, isProbationRestitution := true, sameActOrOmission := true, daysInEffect := 10}, {cameAfterAccrual := true, isProbationRestitution := true, sameActOrOmission := false, daysInEffect := 20}, {cameAfterAccrual := true, isProbationRestitution := true, sameActOrOmission := true, daysInEffect := 30}]} == 40)

-- before-accrual and qualifying (P01): only the post-accrual order counts
#guard (excludedDays {orders := [{cameAfterAccrual := false, isProbationRestitution := true, sameActOrOmission := true, daysInEffect := 200}, {cameAfterAccrual := true, isProbationRestitution := true, sameActOrOmission := true, daysInEffect := 30}]} == 30)

-- all flags false (P01): no condition met
#guard (excludedDays {orders := [{daysInEffect := 365}]} == 0)

-- non-probation and qualifying (P01): only the probation restitution order counts
#guard (excludedDays {orders := [{cameAfterAccrual := true, isProbationRestitution := false, sameActOrOmission := true, daysInEffect := 70}, {cameAfterAccrual := true, isProbationRestitution := true, sameActOrOmission := true, daysInEffect := 5}]} == 5)

end CaliforniaLaw.CCP.S352_5
