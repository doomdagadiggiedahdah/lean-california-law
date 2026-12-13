/-!
# Vehicle Code § 22851.2

Status: **passed**

## The law

Stats. 2004, Ch. 650, Sec. 12 (AB 3047, 2003-04 session). In force from 2005-01-01.

**P01** (a) Excepting a vehicle removed pursuant to Section 22669, if the vehicle is determined to have a value not exceeding five hundred dollars ($500) pursuant to Section 22670, the public agency that removed the vehicle shall do all of the following:

**P02** (1) Within 48 hours after removal of the vehicle, notify the Stolen Vehicle System of the Department of Justice in Sacramento of the removal.

**P03** (2) Prepare and give to the lienholder a report that includes all of the following:

**P04** (A) The value of the vehicle estimated pursuant to Section 22670.

**P05** (B) The identification of the estimator.

**P06** (C) The location of the vehicle.

**P07** (D) A description of the vehicle, including the make, year model, identification number, license number, state of registration, and, if a motorcycle, an engine number.

**P08** (E) The statutory authority for storage.

**P09** (b) If the vehicle is in a condition that there is no means of determining ownership, the public agency that removed the vehicle may give authorization to dispose of the vehicle.

**P10** If authorization for disposal is not issued, a vehicle identification number shall be assigned prior to commencing the lien sale proceedings.
-/

/-!
## Choices made where the text is open

- "Within 48 hours" is read so that exactly 48 hours is still on time and the notice is overdue only after more than 48 hours.
- Subdivision (b) is read as applying on its own, not only to vehicles covered by subdivision (a) (value of $500 or less, not removed under 22669). The header function ignores value. Please confirm.
- The "Excepting" clause is read as attaching only to vehicles removed under Section 22669, which are left out of subdivision (a).
- The report to the lienholder (P03-P08) has no header fact or function, so it is not modelled. Possible missing fact: whether the report was given.
- Whether (b)'s "may give authorization to dispose" is a discretionary choice by the agency is left to the agency; the rule only reacts to whether authorization was issued.
- VIN assignment when ownership CAN be determined and no disposal authorization: P10 might be read alone ("If authorization for disposal is not issued") or only within P09's no-ownership situation.
- Whether subdivision (b) (P09, P10) applies only to vehicles within subdivision (a) (value $500 or less, not removed under 22669).
-/

/-!
## Points a checker marked as unclear or missing

- vinMustBeAssigned requires noMeansOfDeterminingOwnership. P10 says only 'If authorization for disposal is not issued'. Reading it in the context of P09 (an unidentifiable vehicle) is fair, since otherwise a VIN would already exist.
- the lienholder report contents (P03-P08) are not modeled. Missing report items cannot be expressed, though no computed answer depends on them.
-/

namespace CaliforniaLaw.VEH.S22851_2

/-- Facts about a vehicle removed by a public agency (P01-P10). -/
structure Case where
  /-- The vehicle was removed pursuant to Section 22669 (P01). -/
  removedUnderSection22669 : Bool := false
  /-- Value of the vehicle determined under Section 22670, in cents. $500 is 50000 (P01). -/
  valueCents : Nat := 0
  /-- Hours elapsed since removal of the vehicle (P02). -/
  hoursSinceRemoval : Nat := 0
  /-- The agency has notified the Stolen Vehicle System of the Department of Justice of the removal (P02). -/
  notifiedStolenVehicleSystem : Bool := false
  /-- The vehicle is in a condition that there is no means of determining ownership (P09). -/
  noMeansOfDeterminingOwnership : Bool := false
  /-- The agency issued authorization to dispose of the vehicle (P09, P10). -/
  disposalAuthorizationIssued : Bool := false
  deriving DecidableEq, Repr

/-- Whether the agency's duties in subdivision (a) apply: 1 if yes, 0 if no (P01). -/
/- P01: "Excepting a vehicle removed pursuant to Section 22669, if the vehicle is determined to have a value
not exceeding five hundred dollars ($500) pursuant to Section 22670, the public agency that removed the
vehicle shall do all of the following" -/
def dutiesApply (c : Case) : Nat :=
  if !c.removedUnderSection22669 && decide (c.valueCents ≤ 50000) then 1 else 0

/-- Whether the agency has missed the 48-hour deadline to notify the Stolen Vehicle System: 1 if
the duty applies, the notice has not been given, and more than 48 hours have passed since removal;
else 0 (P01, P02). Does not cover the report to the lienholder. -/
/- P02: "Within 48 hours after removal of the vehicle, notify the Stolen Vehicle System of the Department of
Justice in Sacramento of the removal." Exactly 48 hours is still in time. -/
def notificationOverdue (c : Case) : Nat :=
  if dutiesApply c == 1 && !c.notifiedStolenVehicleSystem && decide (48 < c.hoursSinceRemoval) then 1 else 0

/-- Whether a vehicle identification number must be assigned before lien sale proceedings begin:
1 if no means of determining ownership and disposal authorization was not issued, else 0 (P09, P10). -/
/- P09: "If the vehicle is in a condition that there is no means of determining ownership, the public agency
that removed the vehicle may give authorization to dispose of the vehicle."
P10: "If authorization for disposal is not issued, a vehicle identification number shall be assigned prior to
commencing the lien sale proceedings." -/
def vinMustBeAssigned (c : Case) : Nat :=
  if c.noMeansOfDeterminingOwnership && !c.disposalAuthorizationIssued then 1 else 0

#guard dutiesApply {} == 1
#guard dutiesApply { valueCents := 50000 } == 1
#guard dutiesApply { valueCents := 50001 } == 0
#guard dutiesApply { valueCents := 49999 } == 1
#guard dutiesApply { removedUnderSection22669 := true } == 0
#guard notificationOverdue { hoursSinceRemoval := 48 } == 0
#guard notificationOverdue { hoursSinceRemoval := 49 } == 1
#guard notificationOverdue { hoursSinceRemoval := 49, notifiedStolenVehicleSystem := true } == 0
#guard notificationOverdue { hoursSinceRemoval := 100, valueCents := 50001 } == 0
#guard notificationOverdue { hoursSinceRemoval := 100, removedUnderSection22669 := true } == 0
#guard vinMustBeAssigned { noMeansOfDeterminingOwnership := true } == 1
#guard vinMustBeAssigned { noMeansOfDeterminingOwnership := true, disposalAuthorizationIssued := true } == 0
#guard vinMustBeAssigned { disposalAuthorizationIssued := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- value exactly $500 (P01): not exceeding $500
#guard (dutiesApply {valueCents := 50000} == 1)

-- value $499.99 (P01): under $500
#guard (dutiesApply {valueCents := 49999} == 1)

-- value $500.01 (P01): exceeds $500
#guard (dutiesApply {valueCents := 50001} == 0)

-- removed under 22669 (P01): 22669 removals excepted
#guard (dutiesApply {removedUnderSection22669 := true, valueCents := 10000} == 0)

-- 48 hours, not notified (P01 P02): still within 48 hours
#guard (notificationOverdue {valueCents := 50000, hoursSinceRemoval := 48} == 0)

-- 47 hours, not notified (P02): within 48 hours
#guard (notificationOverdue {valueCents := 10000, hoursSinceRemoval := 47} == 0)

-- 49 hours, not notified (P01 P02): past 48 hours without notice
#guard (notificationOverdue {valueCents := 50000, hoursSinceRemoval := 49} == 1)

-- 49 hours, notified (P02): notice given
#guard (notificationOverdue {valueCents := 50000, hoursSinceRemoval := 49, notifiedStolenVehicleSystem := true} == 0)

-- 49 hours, value over $500 (P01 P02): duty does not apply
#guard (notificationOverdue {valueCents := 50001, hoursSinceRemoval := 49} == 0)

-- 49 hours, 22669 removal (P01 P02): duty does not apply
#guard (notificationOverdue {removedUnderSection22669 := true, valueCents := 100, hoursSinceRemoval := 49} == 0)

-- no ownership means, no authorization (P09 P10): VIN assigned before lien sale
#guard (vinMustBeAssigned {noMeansOfDeterminingOwnership := true, disposalAuthorizationIssued := false} == 1)

-- no ownership means, authorization issued (P09 P10): disposal authorized
#guard (vinMustBeAssigned {noMeansOfDeterminingOwnership := true, disposalAuthorizationIssued := true} == 0)

-- VIN rule with high hours, no ownership (P10): hours irrelevant
#guard (vinMustBeAssigned {noMeansOfDeterminingOwnership := true, hoursSinceRemoval := 100} == 1)

-- value 0 duties apply (P01): $0 does not exceed $500
#guard (dutiesApply {} == 1)

end CaliforniaLaw.VEH.S22851_2
