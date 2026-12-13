/-!
# Code of Civil Procedure § 405.35

Status: **passed**

## The law

Stats. 1992, Ch. 883, Sec. 2 (AB 3620, 1991-92 session). In force from 1993-01-01.

**P01** No order expunging a notice of pendency of action shall be effective, nor shall it be recorded in the office of any county recorder, until the time within which a petition for writ of mandate may be filed pursuant to Section 405.39 has expired.

**P02** No order expunging a notice of pendency of action shall be effective, nor shall it be recorded in the office of any county recorder, after a petition for writ of mandate has been timely filed pursuant to Section 405.39, until the proceeding commenced by the petition is finally adjudicated.

**P03** This section imposes no duty on the county recorder to determine whether the requirements of this section or of any order expunging
a notice of pendency of action have been met.
-/

/-!
## Choices made where the text is open

- "Finally adjudicated" and "timely filed" are given as facts; whether a petition is timely or final is for a court.
-/

/-!
## Points a checker marked as unclear or missing

- P03 (the recorder has no duty to verify) is not modeled. It does not change the effectiveness answer.
-/

namespace CaliforniaLaw.CCP.S405_35

/-- Facts about an order expunging a notice of pendency of action (CCP 405.35). -/
structure Case where
  /-- The time within which a petition for writ of mandate may be filed under Section 405.39 has expired (P01). -/
  petitionPeriodExpired : Bool := false
  /-- A petition for writ of mandate was timely filed under Section 405.39 (P02). -/
  petitionTimelyFiled : Bool := false
  /-- The proceeding commenced by the timely petition has been finally adjudicated (P02). Ignored if no timely petition was filed. -/
  petitionFinallyAdjudicated : Bool := false
  deriving DecidableEq, Repr

/-- Whether the expunging order is effective and may be recorded with a county recorder (P01, P02): true only once the petition period has expired and, if a timely petition was filed, it is finally adjudicated. Does NOT cover whether the order was correct, nor any duty of the recorder (P03). -/
-- P01: "No order expunging a notice of pendency of action shall be effective, nor shall it be recorded ..., until the time within which a petition for writ of mandate may be filed ... has expired."
-- P02: "... after a petition for writ of mandate has been timely filed ..., until the proceeding commenced by the petition is finally adjudicated."
-- Both conditions must hold (each is a bar).
def orderEffective (c : Case) : Bool :=
  c.petitionPeriodExpired && (!c.petitionTimelyFiled || c.petitionFinallyAdjudicated)

#guard orderEffective {} == false
#guard orderEffective { petitionPeriodExpired := true } == true
#guard orderEffective { petitionPeriodExpired := true, petitionTimelyFiled := true } == false
#guard orderEffective { petitionPeriodExpired := true, petitionTimelyFiled := true, petitionFinallyAdjudicated := true } == true
#guard orderEffective { petitionPeriodExpired := false, petitionTimelyFiled := true, petitionFinallyAdjudicated := true } == false
#guard orderEffective { petitionPeriodExpired := false, petitionTimelyFiled := false, petitionFinallyAdjudicated := true } == false
#guard orderEffective { petitionPeriodExpired := true, petitionTimelyFiled := false, petitionFinallyAdjudicated := true } == true
#guard orderEffective { petitionPeriodExpired := false, petitionTimelyFiled := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing has happened (P01): petition period not expired
#guard (orderEffective {} == false)

-- period not expired, no petition (P01): not effective until the period expires
#guard (orderEffective {petitionPeriodExpired := false, petitionTimelyFiled := false, petitionFinallyAdjudicated := false} == false)

-- period expired, no petition (P01): period expired and no petition filed
#guard (orderEffective {petitionPeriodExpired := true, petitionTimelyFiled := false, petitionFinallyAdjudicated := false} == true)

-- petition filed, not adjudicated (P02): not effective until petition proceeding finally adjudicated
#guard (orderEffective {petitionPeriodExpired := true, petitionTimelyFiled := true, petitionFinallyAdjudicated := false} == false)

-- petition filed and adjudicated, period expired (P01 P02): both waits are over
#guard (orderEffective {petitionPeriodExpired := true, petitionTimelyFiled := true, petitionFinallyAdjudicated := true} == true)

-- adjudicated but period not expired (P01 P02): P01 still requires the period to have expired
#guard (orderEffective {petitionPeriodExpired := false, petitionTimelyFiled := true, petitionFinallyAdjudicated := true} == false)

-- petition filed, period not expired, not adjudicated (P01 P02): neither condition met
#guard (orderEffective {petitionPeriodExpired := false, petitionTimelyFiled := true, petitionFinallyAdjudicated := false} == false)

-- no petition, adjudicated flag ignored (P01): no petition; period expired
#guard (orderEffective {petitionPeriodExpired := true, petitionTimelyFiled := false, petitionFinallyAdjudicated := true} == true)

-- no petition, period not expired, flag set (P01): period not expired
#guard (orderEffective {petitionPeriodExpired := false, petitionTimelyFiled := false, petitionFinallyAdjudicated := true} == false)

-- only period expired set (P01): defaults: no petition filed
#guard (orderEffective {petitionPeriodExpired := true} == true)

-- only petition filed set (P01 P02): period not expired, not adjudicated
#guard (orderEffective {petitionTimelyFiled := true} == false)

-- adjudication turns it effective (P02): effective only after final adjudication
#guard ((orderEffective {petitionPeriodExpired := true, petitionTimelyFiled := true} == false) && (orderEffective {petitionPeriodExpired := true, petitionTimelyFiled := true, petitionFinallyAdjudicated := true} == true))

end CaliforniaLaw.CCP.S405_35
