/-!
# Code of Civil Procedure § 484.530

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 39. In force from 1983-07-01.

**P01** (a) The defendant may claim an exemption as to real or personal property levied upon pursuant to a writ issued under this article by following the procedure set forth in Article 2 (commencing with Section 703.510) of Chapter 4 of Division 2 of Title 9, except that the defendant shall claim the exemption as to personal property not later than 30 days after the levying officer serves the defendant with the notice of attachment describing such property.

**P02** For this purpose, references in Article 2 (commencing with Section 703.510) of Chapter 4 of Division 2 of Title 9 to the “judgment debtor” shall be deemed references to the
defendant, and references to the “judgment creditor” shall be deemed references to the plaintiff.

**P03** (b) The defendant may claim the exemption provided by subdivision (b) of Section 487.020 within the time provided by subdivision (a) of this section either (1) by following the procedure set forth in Article 2 (commencing with Section 703. 510) of Chapter 4 of Division 2 of Title 9 or (2) by following the procedure set forth in subdivision (c) of Section 482.100 except that the requirement of showing changed circumstances under subdivision (a) of Section 482.100 does not apply.

**P04** (c) Notwithstanding subdivisions (a) and (b), a claim of exemption shall be denied if the claim has been denied earlier in the action and there is no change in circumstances affecting the claim.
-/

/-!
## Choices made where the text is open

- P03: for the 487.020(b) exemption, "within the time provided by subdivision (a)" - I apply the 30-day limit only when the property is personal property. Is a 487.020(b) claim always subject to the 30 days?
- P01: "not later than 30 days after" read as day 30 still allowed.
- P03: the 482.100(c) route is allowed only for 487.020(b) claims; the text says the defendant "may" use either route for those claims but is silent on other claims. I read it as not available for other claims.
- A 487.020(b) exemption for real property claimed by the 482.100(c) procedure: P03 ties the time to subdivision (a), which sets no time for real property, so it is unclear whether any limit applies.
- Whether a claim that must be denied under P04 is still "timely and proper" (left out of claimIsTimelyAndProper tests).
-/

/-!
## Points a checker marked as unclear or missing

- The 30-day limit applies only to personal property; a claim on day 30 is on time. The 482.100(c) procedure is allowed only for the 487.020(b) exemption. Both readings follow the text.
-/

namespace CaliforniaLaw.CCP.S484_530

/-- Procedure the defendant used to claim an exemption (P01, P03). -/
inductive Procedure where
  /-- Article 2 procedure (Section 703.510 et seq.) (P01, P03). -/
  | article2
  /-- Procedure in Section 482.100(c) (P03). -/
  | section482_100c
  deriving DecidableEq, Repr

/-- Facts about one defendant's exemption claim after attachment (CCP 484.530). -/
structure Case where
  /-- The claimed property is personal property (false means real property) (P01). -/
  isPersonalProperty : Bool := false
  /-- Days from the levying officer serving the defendant with the notice of attachment describing the property to the claim (P01). -/
  daysSinceNoticeServed : Nat := 0
  /-- The exemption claimed is the one provided by subdivision (b) of Section 487.020 (P03). -/
  isExemption487_020b : Bool := false
  /-- Procedure used (P01, P03). -/
  procedure : Procedure := Procedure.article2
  /-- The same claim was denied earlier in the action (P04). -/
  deniedEarlierInAction : Bool := false
  /-- There is a change in circumstances affecting the claim (P04). -/
  changeInCircumstances : Bool := false
  deriving DecidableEq, Repr

/-- True if the claim is within the time and procedure allowed: personal property claims within 30 days of service of the notice (P01), and the Section 482.100(c) procedure only for 487.020(b) exemptions (P03). Does NOT cover whether the claim succeeds on the merits. -/
-- (a) "the defendant shall claim the exemption as to personal property not later than 30 days after
-- the levying officer serves the defendant with the notice of attachment"
-- (b) "The defendant may claim the exemption provided by subdivision (b) of Section 487.020 within the
-- time provided by subdivision (a) ... either (1) by following [Article 2] or (2) by following ... 482.100(c)"
-- Reading chosen: the 30-day limit is applied to personal property only (day 30 is still in time);
-- the 482.100(c) route is only for the 487.020(b) exemption.
def claimIsTimelyAndProper (c : Case) : Bool :=
  (!c.isPersonalProperty || decide (c.daysSinceNoticeServed ≤ 30)) &&
  (!(c.procedure == Procedure.section482_100c) || c.isExemption487_020b)

/-- True if the claim must be denied because it was denied earlier in the action and nothing has changed (P04). -/
-- (c) "a claim of exemption shall be denied if the claim has been denied earlier in the action and
-- there is no change in circumstances affecting the claim."
def mustDenyClaim (c : Case) : Bool :=
  c.deniedEarlierInAction && !c.changeInCircumstances

-- Tests
#guard claimIsTimelyAndProper { isPersonalProperty := true, daysSinceNoticeServed := 30 }
#guard !(claimIsTimelyAndProper { isPersonalProperty := true, daysSinceNoticeServed := 31 })
#guard claimIsTimelyAndProper { isPersonalProperty := true, daysSinceNoticeServed := 29 }
#guard claimIsTimelyAndProper { isPersonalProperty := true, daysSinceNoticeServed := 0 }
#guard claimIsTimelyAndProper { isPersonalProperty := false, daysSinceNoticeServed := 90 }
#guard claimIsTimelyAndProper { isPersonalProperty := true, daysSinceNoticeServed := 10, isExemption487_020b := true, procedure := Procedure.section482_100c }
#guard !(claimIsTimelyAndProper { isPersonalProperty := true, daysSinceNoticeServed := 10, isExemption487_020b := false, procedure := Procedure.section482_100c })
#guard !(claimIsTimelyAndProper { isPersonalProperty := true, daysSinceNoticeServed := 31, isExemption487_020b := true, procedure := Procedure.section482_100c })
#guard mustDenyClaim { deniedEarlierInAction := true, changeInCircumstances := false }
#guard !(mustDenyClaim { deniedEarlierInAction := true, changeInCircumstances := true })
#guard !(mustDenyClaim { deniedEarlierInAction := false, changeInCircumstances := false })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- personal property claim at exactly 30 days (P01): not later than 30 days after service: day 30 is allowed
#guard (claimIsTimelyAndProper {isPersonalProperty := true, daysSinceNoticeServed := 30} == true)

-- personal property claim at 31 days (P01): past the 30 day limit
#guard (claimIsTimelyAndProper {isPersonalProperty := true, daysSinceNoticeServed := 31} == false)

-- personal property claim at 29 days (P01): within 30 days
#guard (claimIsTimelyAndProper {isPersonalProperty := true, daysSinceNoticeServed := 29} == true)

-- personal property claim on day 0 (P01): within 30 days
#guard (claimIsTimelyAndProper {isPersonalProperty := true, daysSinceNoticeServed := 0} == true)

-- real property claim at 100 days via Article 2 (P01): the 30 day limit applies only to personal property
#guard (claimIsTimelyAndProper {isPersonalProperty := false, daysSinceNoticeServed := 100, procedure := Procedure.article2} == true)

-- 487.020(b) exemption via 482.100(c) at 10 days (P01 P03): P03 allows the 482.100(c) procedure for this exemption within the (a) time
#guard (claimIsTimelyAndProper {isPersonalProperty := true, daysSinceNoticeServed := 10, isExemption487_020b := true, procedure := Procedure.section482_100c} == true)

-- other exemption via 482.100(c) (P01 P03): 482.100(c) procedure is only allowed for the 487.020(b) exemption; others must use Article 2
#guard (claimIsTimelyAndProper {isPersonalProperty := true, daysSinceNoticeServed := 10, isExemption487_020b := false, procedure := Procedure.section482_100c} == false)

-- 487.020(b) via 482.100(c) at 30 days (P01 P03): within the time provided by (a), day 30 included
#guard (claimIsTimelyAndProper {isPersonalProperty := true, daysSinceNoticeServed := 30, isExemption487_020b := true, procedure := Procedure.section482_100c} == true)

-- 487.020(b) via 482.100(c) at 31 days (P01 P03): must be within the time provided by (a)
#guard (claimIsTimelyAndProper {isPersonalProperty := true, daysSinceNoticeServed := 31, isExemption487_020b := true, procedure := Procedure.section482_100c} == false)

-- 487.020(b) via Article 2 at 31 days (P01 P03): late for personal property regardless of procedure
#guard (claimIsTimelyAndProper {isPersonalProperty := true, daysSinceNoticeServed := 31, isExemption487_020b := true, procedure := Procedure.article2} == false)

-- 487.020(b) via Article 2 at 5 days (P01 P03): P03 option (1) Article 2, timely
#guard (claimIsTimelyAndProper {isPersonalProperty := true, daysSinceNoticeServed := 5, isExemption487_020b := true, procedure := Procedure.article2} == true)

-- real property other exemption via 482.100(c) (P01 P03): 482.100(c) procedure is not available for this exemption
#guard (claimIsTimelyAndProper {isPersonalProperty := false, daysSinceNoticeServed := 5, isExemption487_020b := false, procedure := Procedure.section482_100c} == false)

-- denied earlier, no change (P04): denied earlier and no change: shall be denied
#guard (mustDenyClaim {deniedEarlierInAction := true, changeInCircumstances := false} == true)

-- denied earlier, changed circumstances (P04): change in circumstances removes the mandatory denial
#guard (mustDenyClaim {deniedEarlierInAction := true, changeInCircumstances := true} == false)

-- not denied earlier, no change (P04): no earlier denial
#guard (mustDenyClaim {deniedEarlierInAction := false, changeInCircumstances := false} == false)

-- not denied earlier, change (P04): no earlier denial
#guard (mustDenyClaim {deniedEarlierInAction := false, changeInCircumstances := true} == false)

-- timely claim previously denied, no change (P01 P04): notwithstanding (a) and (b), denial is required even for a timely claim
#guard (mustDenyClaim {isPersonalProperty := true, daysSinceNoticeServed := 5, deniedEarlierInAction := true, changeInCircumstances := false} == true)

end CaliforniaLaw.CCP.S484_530
