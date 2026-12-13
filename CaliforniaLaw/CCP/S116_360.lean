/-!
# Code of Civil Procedure § 116.360

Status: **passed**

## The law

Stats. 2006, Ch. 167, Sec. 4 (AB 2618, 2005-06 session). In force from 2007-01-01.

**P01** (a) The defendant may file a claim against the plaintiff in the same action in an amount not to exceed the jurisdictional limits stated in Sections 116.220, 116.221, and 116.231.

**P02** The claim need not relate to the same subject or event as the plaintiff’s claim.

**P03** (b) The defendant’s claim shall be filed and served in the manner provided for filing and serving a claim of the plaintiff under Sections 116.330 and 116.340.

**P04** (c) The defendant shall cause a copy of the claim and order to be served on the plaintiff at least five days before the hearing date, unless the defendant was served 10 days or less before the hearing date, in which event the defendant shall cause a copy of the defendant’s claim and order to be served on the plaintiff at least one day before the hearing date.
-/

/-!
## Choices made where the text is open

- "at least five days before the hearing date" and "served 10 days or less before": whether days are counted with or without the hearing day, and calendar vs court days, is not stated; I used the plain number as given.
- The case where the defendant was served after the hearing date or less than one day before (so one day's notice is impossible) is not addressed by the text.
-/

/-!
## Points a checker marked as unclear or missing

- P01 (the amount limit), P02 (an unrelated subject is allowed) and P03 (manner of filing and service) are not modeled. The dollar limits are in Sections 116.220, 116.221 and 116.231, which are not in the files.
-/

namespace CaliforniaLaw.CCP.S116_360

/-- A small claims defendant's claim against the plaintiff. -/
structure Case where
  /-- Number of days before the hearing date on which the defendant was served with the plaintiff's claim, in days (P04). -/
  defendantServedDaysBeforeHearing : Nat := 30
  deriving DecidableEq, Repr

/-- The minimum number of days before the hearing date by which the defendant must serve a copy of the claim and order on the plaintiff: 1 if the defendant was served 10 days or less before the hearing, otherwise 5 (P04). Does NOT cover the claim amount limit or the manner of filing. -/
-- P04: "The defendant shall cause a copy of the claim and order to be served on the plaintiff at least
-- five days before the hearing date, unless the defendant was served 10 days or less before the hearing
-- date, in which event ... at least one day before the hearing date."
def minServiceDaysBeforeHearing (c : Case) : Nat :=
  if c.defendantServedDaysBeforeHearing ≤ 10 then 1 else 5

#guard minServiceDaysBeforeHearing {} = 5
#guard minServiceDaysBeforeHearing { defendantServedDaysBeforeHearing := 10 } = 1
#guard minServiceDaysBeforeHearing { defendantServedDaysBeforeHearing := 11 } = 5
#guard minServiceDaysBeforeHearing { defendantServedDaysBeforeHearing := 9 } = 1
#guard minServiceDaysBeforeHearing { defendantServedDaysBeforeHearing := 0 } = 1
#guard minServiceDaysBeforeHearing { defendantServedDaysBeforeHearing := 1 } = 1
#guard minServiceDaysBeforeHearing { defendantServedDaysBeforeHearing := 12 } = 5
#guard minServiceDaysBeforeHearing { defendantServedDaysBeforeHearing := 100 } = 5

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- served 10 days before (P04): 10 days or less: one day
#guard (minServiceDaysBeforeHearing {defendantServedDaysBeforeHearing := 10} == 1)

-- served 11 days before (P04): more than 10: five days
#guard (minServiceDaysBeforeHearing {defendantServedDaysBeforeHearing := 11} == 5)

-- served 9 days before (P04): under 10
#guard (minServiceDaysBeforeHearing {defendantServedDaysBeforeHearing := 9} == 1)

-- served 12 days before (P04): over 10
#guard (minServiceDaysBeforeHearing {defendantServedDaysBeforeHearing := 12} == 5)

-- served 5 days before (P04): 10 or less
#guard (minServiceDaysBeforeHearing {defendantServedDaysBeforeHearing := 5} == 1)

-- served 1 day before (P04): 10 or less
#guard (minServiceDaysBeforeHearing {defendantServedDaysBeforeHearing := 1} == 1)

-- served 0 days before (P04): 10 or less
#guard (minServiceDaysBeforeHearing {defendantServedDaysBeforeHearing := 0} == 1)

-- served 30 days before (P04): general rule
#guard (minServiceDaysBeforeHearing {defendantServedDaysBeforeHearing := 30} == 5)

-- default (P04): default 30 days
#guard (minServiceDaysBeforeHearing {} == 5)

-- served 100 days before (P04): general rule
#guard (minServiceDaysBeforeHearing {defendantServedDaysBeforeHearing := 100} == 5)

-- served 6 days before (P04): 10 or less
#guard (minServiceDaysBeforeHearing {defendantServedDaysBeforeHearing := 6} == 1)

-- served 15 days before (P04): over 10
#guard (minServiceDaysBeforeHearing {defendantServedDaysBeforeHearing := 15} == 5)

end CaliforniaLaw.CCP.S116_360
