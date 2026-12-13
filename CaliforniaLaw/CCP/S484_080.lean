/-!
# Code of Civil Procedure § 484.080

Status: **passed**

## The law

Stats. 1974, Ch. 1516. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** (a) At the time set for the hearing, the plaintiff shall be ready to proceed.

**P02** If the plaintiff is not ready, or if he has failed to comply with Section 484.040, the court may either deny the application for the order or, for good cause shown, grant the plaintiff a continuance for a reasonable period.

**P03** If such a continuance is granted, the effective period of any protective order issued pursuant to Chapter 6 (commencing with Section 486.010) may be extended by the court for a period ending not more than 10 days after the new hearing date if the plaintiff shows a continuing need for such protective order.

**P04** (b) The court may, in its discretion and for good cause shown, grant the defendant a continuance for a reasonable period to enable him to oppose the issuance of the right to attach order.

**P05** If such a continuance is granted, the court shall extend the effective period of any protective order issued pursuant to Chapter 6 (commencing with Section 486.010) for a period ending not more than 10 days after the new hearing date unless the defendant shows pursuant to Section 486.100 that the protective order should be modified or vacated.
-/

/-!
## Choices made where the text is open

- P05 says the court "shall extend" the order for a period "ending not more than 10 days after" the new hearing date. I read 10 days after the new hearing date as the latest allowed end day, and the extension as mandatory (unless the defendant shows modification or vacating). Is the exact length left to the court?
- currentProtectiveOrderEndDay is not used: the text does not say what happens if the order already runs past the new hearing date plus 10 days.
- The plaintiff's readiness duty and the court's power to deny the application (P01, P02) are not modelled; the case only starts once a continuance was granted or not.
- What happens when the current protective order already ends later than 10 days after the new hearing date: the "extension" would shorten it.
-/

namespace CaliforniaLaw.CCP.S484_080

/-- Facts about a continued attachment hearing (CCP 484.080). Days are day numbers on one shared calendar count. -/
structure Case where
  /-- P02/P04: the continuance was granted to the plaintiff (true) or to the defendant (false). -/
  continuanceToPlaintiff : Bool := true
  /-- P02/P04: a continuance was granted. -/
  continuanceGranted : Bool := true
  /-- P03/P05: day the effective period of the existing protective order currently ends. -/
  currentProtectiveOrderEndDay : Nat := 0
  /-- P03/P05: the new hearing date after the continuance. -/
  newHearingDay : Nat := 0
  /-- P03: the plaintiff showed a continuing need for the protective order. -/
  plaintiffShowedContinuingNeed : Bool := false
  /-- P05: the defendant showed under Section 486.100 that the protective order should be modified or vacated. -/
  defendantShowedModifyOrVacate : Bool := false
  deriving DecidableEq, Repr

/-- P03/P05: the latest day the protective order's effective period may end after the continuance (10 days after newHearingDay), or `none` if the section does not allow or require an extension (no continuance; plaintiff continuance without a showed continuing need; defendant continuance where defendant showed modification/vacating). If the result is some d, the answer is the latest allowed end day, not a promise that the court extends. -/
/- P03: "If such a continuance is granted, the effective period of any protective order ... may be extended by the court for a period ending not more than 10 days after the new hearing date if the plaintiff shows a continuing need for such protective order."
   P05: "... the court shall extend the effective period of any protective order ... for a period ending not more than 10 days after the new hearing date unless the defendant shows pursuant to Section 486.100 that the protective order should be modified or vacated."
   The "unless" attaches to the duty to extend (P05); the "if" attaches to the permission (P03). -/
def latestProtectiveOrderEndDay (c : Case) : Option Nat :=
  if !c.continuanceGranted then none
  else if c.continuanceToPlaintiff then
    (if c.plaintiffShowedContinuingNeed then some (c.newHearingDay + 10) else none)
  else
    (if c.defendantShowedModifyOrVacate then none else some (c.newHearingDay + 10))

/-- P05: whether the court is required (not merely permitted) to extend the protective order. 1 = required (defendant's continuance granted and defendant did not show modify/vacate), 0 = not required. -/
/- P05: "If such a continuance is granted, the court shall extend ... unless the defendant shows ... that the protective order should be modified or vacated." -/
def extensionRequired (c : Case) : Nat :=
  if c.continuanceGranted && !c.continuanceToPlaintiff && !c.defendantShowedModifyOrVacate then 1 else 0

#guard latestProtectiveOrderEndDay { newHearingDay := 100, plaintiffShowedContinuingNeed := true } = some 110
#guard latestProtectiveOrderEndDay { newHearingDay := 100 } = none
#guard latestProtectiveOrderEndDay { newHearingDay := 100, continuanceGranted := false, plaintiffShowedContinuingNeed := true } = none
#guard latestProtectiveOrderEndDay { newHearingDay := 100, continuanceToPlaintiff := false } = some 110
#guard latestProtectiveOrderEndDay { newHearingDay := 100, continuanceToPlaintiff := false, defendantShowedModifyOrVacate := true } = none
#guard latestProtectiveOrderEndDay { newHearingDay := 0, continuanceToPlaintiff := false } = some 10
#guard extensionRequired { continuanceToPlaintiff := false } = 1
#guard extensionRequired { continuanceToPlaintiff := false, defendantShowedModifyOrVacate := true } = 0
#guard extensionRequired { continuanceToPlaintiff := true, plaintiffShowedContinuingNeed := true } = 0
#guard extensionRequired { continuanceToPlaintiff := false, continuanceGranted := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plaintiff continuance with need (P02 P03): not more than 10 days after the new hearing
#guard (latestProtectiveOrderEndDay {continuanceToPlaintiff := true, currentProtectiveOrderEndDay := 20, newHearingDay := 40, plaintiffShowedContinuingNeed := true} == some 50)

-- plaintiff continuance without need (P03): extension only if a continuing need is shown
#guard (latestProtectiveOrderEndDay {continuanceToPlaintiff := true, currentProtectiveOrderEndDay := 20, newHearingDay := 40} == (none : Option Nat))

-- no continuance (P03 P05): applies only if a continuance is granted
#guard (latestProtectiveOrderEndDay {continuanceGranted := false, currentProtectiveOrderEndDay := 20, newHearingDay := 40, plaintiffShowedContinuingNeed := true} == (none : Option Nat))

-- defendant continuance (P04 P05): the court shall extend to not more than 10 days after
#guard (latestProtectiveOrderEndDay {continuanceToPlaintiff := false, currentProtectiveOrderEndDay := 20, newHearingDay := 40} == some 50)

-- defendant continuance, modify shown (P05): the unless clause
#guard (latestProtectiveOrderEndDay {continuanceToPlaintiff := false, currentProtectiveOrderEndDay := 20, newHearingDay := 40, defendantShowedModifyOrVacate := true} == (none : Option Nat))

-- plaintiff continuance, defendant showing irrelevant (P03): P03 has no unless clause
#guard (latestProtectiveOrderEndDay {continuanceToPlaintiff := true, currentProtectiveOrderEndDay := 5, newHearingDay := 30, plaintiffShowedContinuingNeed := true, defendantShowedModifyOrVacate := true} == some 40)

-- defendant continuance, plaintiff need irrelevant (P05): P05 doesn't need a showing of continuing need
#guard (latestProtectiveOrderEndDay {continuanceToPlaintiff := false, currentProtectiveOrderEndDay := 5, newHearingDay := 30, plaintiffShowedContinuingNeed := false} == some 40)

-- required: defendant continuance (P05): shall extend
#guard (extensionRequired {continuanceToPlaintiff := false, currentProtectiveOrderEndDay := 20, newHearingDay := 40} == 1)

-- not required: defendant showed modify (P05): the unless clause
#guard (extensionRequired {continuanceToPlaintiff := false, currentProtectiveOrderEndDay := 20, newHearingDay := 40, defendantShowedModifyOrVacate := true} == 0)

-- not required: plaintiff continuance (P03): may, not shall
#guard (extensionRequired {continuanceToPlaintiff := true, currentProtectiveOrderEndDay := 20, newHearingDay := 40, plaintiffShowedContinuingNeed := true} == 0)

-- not required: no continuance to defendant (P05): no continuance was granted
#guard (extensionRequired {continuanceToPlaintiff := false, continuanceGranted := false, currentProtectiveOrderEndDay := 20, newHearingDay := 40} == 0)

-- defendant continuance, no continuance granted (P05): no continuance was granted
#guard (latestProtectiveOrderEndDay {continuanceToPlaintiff := false, continuanceGranted := false, currentProtectiveOrderEndDay := 20, newHearingDay := 40} == (none : Option Nat))

-- new hearing day 0 (P05): 0 + 10
#guard (latestProtectiveOrderEndDay {continuanceToPlaintiff := false} == some 10)

end CaliforniaLaw.CCP.S484_080
