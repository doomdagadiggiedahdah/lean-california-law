/-!
# Code of Civil Procedure § 405.37

Status: **passed**

## The law

Stats. 1992, Ch. 883, Sec. 2 (AB 3620, 1991-92 session). In force from 1993-01-01.

**P01** After notice and hearing, for good cause and upon such terms as are just, the court may exonerate or modify any undertaking required by an order issued pursuant to Section 405.33 or 405.34 or pursuant to a stipulation made in lieu of such an order.

**P02** An order of the court under this section may be made conditional upon the giving of a new undertaking under Section 405.33 or 405.34.
-/

namespace CaliforniaLaw.CCP.S405_37

/-- Facts about a request to change an undertaking (CCP 405.37). -/
structure Case where
  /-- The undertaking was required by an order under Section 405.33 or 405.34 (P01). -/
  requiredByOrder : Bool := false
  /-- The undertaking was given under a stipulation made in lieu of such an order (P01). -/
  requiredByStipulationInLieu : Bool := false
  /-- Notice has been given to the affected parties (P01). -/
  noticeGiven : Bool := false
  /-- A hearing has been held (P01). -/
  hearingHeld : Bool := false
  /-- The court finds good cause; a question left to the court (P01). -/
  goodCauseFound : Bool := false
  /-- The terms of the proposed order are just; a question left to the court (P01). -/
  termsJust : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the court has power under this section to exonerate or modify the undertaking, else 0.
Does NOT say whether the court will do so, and does NOT cover the new-undertaking condition (P02). -/
-- "After notice and hearing, for good cause and upon such terms as are just, the court may exonerate
-- or modify any undertaking required by an order issued pursuant to Section 405.33 or 405.34 or
-- pursuant to a stipulation made in lieu of such an order."
-- The "or" joins order and stipulation; notice AND hearing AND good cause AND just terms are all needed.
def courtMayExonerateOrModify (c : Case) : Nat :=
  if (c.requiredByOrder || c.requiredByStipulationInLieu) && c.noticeGiven && c.hearingHeld &&
     c.goodCauseFound && c.termsJust then 1 else 0

#guard courtMayExonerateOrModify {} == 0
#guard courtMayExonerateOrModify { requiredByOrder := true, noticeGiven := true, hearingHeld := true, goodCauseFound := true, termsJust := true } == 1
#guard courtMayExonerateOrModify { requiredByStipulationInLieu := true, noticeGiven := true, hearingHeld := true, goodCauseFound := true, termsJust := true } == 1
#guard courtMayExonerateOrModify { requiredByOrder := true, requiredByStipulationInLieu := true, noticeGiven := true, hearingHeld := true, goodCauseFound := true, termsJust := true } == 1
#guard courtMayExonerateOrModify { noticeGiven := true, hearingHeld := true, goodCauseFound := true, termsJust := true } == 0
#guard courtMayExonerateOrModify { requiredByOrder := true, hearingHeld := true, goodCauseFound := true, termsJust := true } == 0
#guard courtMayExonerateOrModify { requiredByOrder := true, noticeGiven := true, goodCauseFound := true, termsJust := true } == 0
#guard courtMayExonerateOrModify { requiredByOrder := true, noticeGiven := true, hearingHeld := true, termsJust := true } == 0
#guard courtMayExonerateOrModify { requiredByOrder := true, noticeGiven := true, hearingHeld := true, goodCauseFound := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- order, all conditions met (P01): notice, hearing, good cause, just terms, order under 405.33/405.34
#guard (courtMayExonerateOrModify {requiredByOrder := true, noticeGiven := true, hearingHeld := true, goodCauseFound := true, termsJust := true} == 1)

-- stipulation in lieu, all conditions met (P01): stipulation made in lieu of such an order
#guard (courtMayExonerateOrModify {requiredByStipulationInLieu := true, noticeGiven := true, hearingHeld := true, goodCauseFound := true, termsJust := true} == 1)

-- order and stipulation, all met (P01): either source suffices
#guard (courtMayExonerateOrModify {requiredByOrder := true, requiredByStipulationInLieu := true, noticeGiven := true, hearingHeld := true, goodCauseFound := true, termsJust := true} == 1)

-- neither order nor stipulation (P01): undertaking not of the covered kind
#guard (courtMayExonerateOrModify {noticeGiven := true, hearingHeld := true, goodCauseFound := true, termsJust := true} == 0)

-- no notice (P01): after notice and hearing
#guard (courtMayExonerateOrModify {requiredByOrder := true, hearingHeld := true, goodCauseFound := true, termsJust := true} == 0)

-- no hearing (P01): after notice and hearing
#guard (courtMayExonerateOrModify {requiredByOrder := true, noticeGiven := true, goodCauseFound := true, termsJust := true} == 0)

-- no good cause (P01): for good cause
#guard (courtMayExonerateOrModify {requiredByOrder := true, noticeGiven := true, hearingHeld := true, termsJust := true} == 0)

-- terms not just (P01): upon such terms as are just
#guard (courtMayExonerateOrModify {requiredByOrder := true, noticeGiven := true, hearingHeld := true, goodCauseFound := true} == 0)

-- nothing (P01): no condition met
#guard (courtMayExonerateOrModify {} == 0)

-- stipulation, no hearing (P01): hearing required
#guard (courtMayExonerateOrModify {requiredByStipulationInLieu := true, noticeGiven := true, goodCauseFound := true, termsJust := true} == 0)

-- stipulation, no notice (P01): notice required
#guard (courtMayExonerateOrModify {requiredByStipulationInLieu := true, hearingHeld := true, goodCauseFound := true, termsJust := true} == 0)

-- both sources, no good cause (P01): good cause required
#guard (courtMayExonerateOrModify {requiredByOrder := true, requiredByStipulationInLieu := true, noticeGiven := true, hearingHeld := true, termsJust := true} == 0)

-- only notice and hearing (P01): no good cause, no just terms
#guard (courtMayExonerateOrModify {requiredByOrder := true, noticeGiven := true, hearingHeld := true} == 0)

end CaliforniaLaw.CCP.S405_37
