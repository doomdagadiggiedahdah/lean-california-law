/-!
# Code of Civil Procedure § 361

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** When a cause of action has arisen in another State, or in a foreign country, and by the laws thereof an action thereon cannot there be maintained against a person by reason of the lapse of time, an action thereon shall not be maintained against him in this State, except in favor of one who has been a citizen of this State, and who has held the cause of action from the time it accrued.
-/

/-!
## Choices made where the text is open

- "One who has been a citizen of this State": must the plaintiff have been a citizen when the cause of action accrued, when suing, or at any time? The header has one flag, so I used it as given.
- Does the exception reach a plaintiff who got the claim by assignment? The text requires holding it "from the time it accrued", so I treated a later holder as not excepted.
-/

/-!
## Points a checker marked as unclear or missing

- 'one who has been a citizen of this State' could mean a citizen at any time, or a citizen throughout. Both readings are folded into the single plaintiffCalifornian flag.
- the case where the cause of action arose partly in California and partly elsewhere can't be expressed with a single aroseElsewhere Bool.
-/

namespace CaliforniaLaw.CCP.S361

/-- Facts about one cause of action (CCP 361). -/
structure Case where
  /-- The cause of action arose in another State or in a foreign country (P01). -/
  aroseElsewhere : Bool := false
  /-- By the laws of that place, an action on it cannot be maintained there against the person because of lapse of time (P01). -/
  barredByTimeThere : Bool := false
  /-- The plaintiff has been a citizen of California (P01). -/
  plaintiffCalifornian : Bool := false
  /-- The plaintiff has held the cause of action continuously since it accrued (P01). -/
  heldSinceAccrual : Bool := false
  deriving DecidableEq, Repr

/-- Whether this section bars the action in California (true = may not be maintained here). Does NOT cover California's own limitation periods or other defenses. -/
-- "When a cause of action has arisen in another State, or in a foreign country, and by the laws
--  thereof an action thereon cannot there be maintained against a person by reason of the lapse of
--  time, an action thereon shall not be maintained against him in this State, except in favor of one
--  who has been a citizen of this State, and who has held the cause of action from the time it
--  accrued."
-- The exception needs BOTH being a citizen AND holding since accrual ("and" attaches to the two
-- conditions of the one person), so the bar is lifted only if both are true.
def barredInCalifornia (c : Case) : Bool :=
  c.aroseElsewhere && c.barredByTimeThere && !(c.plaintiffCalifornian && c.heldSinceAccrual)

#guard barredInCalifornia { aroseElsewhere := true, barredByTimeThere := true } == true
#guard barredInCalifornia { aroseElsewhere := true, barredByTimeThere := true, plaintiffCalifornian := true } == true
#guard barredInCalifornia { aroseElsewhere := true, barredByTimeThere := true, heldSinceAccrual := true } == true
#guard barredInCalifornia { aroseElsewhere := true, barredByTimeThere := true, plaintiffCalifornian := true, heldSinceAccrual := true } == false
#guard barredInCalifornia { aroseElsewhere := false, barredByTimeThere := true } == false
#guard barredInCalifornia { aroseElsewhere := true, barredByTimeThere := false } == false
#guard barredInCalifornia {} == false
#guard barredInCalifornia { aroseElsewhere := true, barredByTimeThere := true, plaintiffCalifornian := false, heldSinceAccrual := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- foreign, barred there, non-citizen (P01): barred elsewhere so barred here
#guard (barredInCalifornia { aroseElsewhere := true, barredByTimeThere := true } == true)

-- citizen who held since accrual (P01): exception
#guard (barredInCalifornia { aroseElsewhere := true, barredByTimeThere := true, plaintiffCalifornian := true, heldSinceAccrual := true } == false)

-- citizen, not held since accrual (P01): both exception conditions needed
#guard (barredInCalifornia { aroseElsewhere := true, barredByTimeThere := true, plaintiffCalifornian := true, heldSinceAccrual := false } == true)

-- held since accrual, not citizen (P01): both exception conditions needed
#guard (barredInCalifornia { aroseElsewhere := true, barredByTimeThere := true, plaintiffCalifornian := false, heldSinceAccrual := true } == true)

-- not barred there (P01): no foreign time bar
#guard (barredInCalifornia { aroseElsewhere := true, barredByTimeThere := false } == false)

-- arose in California (P01): section only for causes arising elsewhere
#guard (barredInCalifornia { aroseElsewhere := false, barredByTimeThere := true } == false)

-- nothing (P01): conditions absent
#guard (barredInCalifornia {} == false)

-- not barred there, citizen holder (P01): no foreign time bar
#guard (barredInCalifornia { aroseElsewhere := true, barredByTimeThere := false, plaintiffCalifornian := true, heldSinceAccrual := true } == false)

-- arose here, barred-there flag, citizen holder (P01): did not arise elsewhere
#guard (barredInCalifornia { aroseElsewhere := false, barredByTimeThere := true, plaintiffCalifornian := true, heldSinceAccrual := true } == false)

-- not barred there, citizen not holder (P01): no foreign time bar
#guard (barredInCalifornia { aroseElsewhere := true, barredByTimeThere := false, plaintiffCalifornian := true, heldSinceAccrual := false } == false)

-- arose here, non-citizen (P01): did not arise elsewhere
#guard (barredInCalifornia { aroseElsewhere := false, barredByTimeThere := true, plaintiffCalifornian := false, heldSinceAccrual := false } == false)

-- arose here, citizen (P01): conditions absent
#guard (barredInCalifornia { aroseElsewhere := false, barredByTimeThere := false, plaintiffCalifornian := true, heldSinceAccrual := true } == false)

end CaliforniaLaw.CCP.S361
