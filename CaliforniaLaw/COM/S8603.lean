/-!
# Commercial Code § 8603

Status: **passed**

## The law

Stats. 1999, Ch. 991, Sec. 33.5 (SB 45, 1999-00 session). In force from 2001-07-01.

**P01** (a) This division does not affect an action or proceeding commenced before this division becomes operative.

**P02** (b) If a security interest in a security is perfected at the date this division becomes operative, and the action by which the security interest was perfected would suffice to perfect a security interest under this division, no further action is required to continue perfection.

**P03** If a security interest in a security is perfected at the date this division takes effect but the action by which the security interest was perfected would not suffice to perfect a security interest under this division, the security interest remains perfected for a period of four months after the operative date and continues perfected thereafter if appropriate action to perfect under this division is taken within that period.

**P04** If a security interest is perfected at the date this division becomes operative and the security interest can be perfected by filing under
Division 9 (commencing with Section 9101), a financing statement signed by the secured party instead of the debtor may be filed within that period to continue perfection or thereafter to perfect and that financing statement shall contain a statement that it is being filed pursuant to this section.
-/

/-!
## Choices made where the text is open

- P03: is the four-month period still running when exactly four whole months have elapsed (the last day), or over? I treated it as over at 4 whole months (months < 4 is inside the period).
- P03: if proper action is taken during the period, I report "perfectedTemporarily" until the period ends and "continuedPerfected" afterwards. Please confirm this is the intended split.
- Exactly four whole months elapsed (monthsSinceOperative = 4) without action: whether the four-month period has ended (lapsed) or still runs.
- Within the period (months 0-3) when appropriate action has already been taken: perfectedTemporarily or continuedPerfected.
-/

/-!
## Points a checker marked as unclear or missing

- 'a period of four months after the operative date'. The code treats exactly 4 whole months elapsed as outside the period. Whole-month granularity can't settle the boundary day, and the choice is reasonable.
- within the 4 months the code reports perfectedTemporarily even when the appropriate action has already been taken. The interest is perfected either way, so only the label differs.
- P01 (proceedings commenced before the operative date) and the P04 secured-party-signed financing statement (including filing 'thereafter to perfect' after a lapse) are not modeled. A lapsed interest re-perfected by a P04 filing would still show as lapsed.
-/

namespace CaliforniaLaw.COM.S8603

/-- Result for a security interest's perfection. -/
inductive Perfection where
  /-- Remains perfected without further action (P02). -/
  | perfected
  /-- Perfected only during the four-month period unless proper action is taken in it (P03). -/
  | perfectedTemporarily
  /-- Continues perfected after the period because proper action was taken in it (P03). -/
  | continuedPerfected
  /-- Perfection lapsed after the period without action (P03). -/
  | lapsed
  /-- Not perfected at the operative date; this section gives no continuation. -/
  | notCovered
  deriving DecidableEq, Repr

/-- Facts about a security interest at the operative date of the division. -/
structure Case where
  /-- The security interest was perfected on the operative date (P02, P03). -/
  perfectedAtOperativeDate : Bool := false
  /-- The perfecting action would suffice to perfect under this division (P02, P03). -/
  actionSufficesUnderDivision : Bool := false
  /-- Whole months elapsed since the operative date (P03). -/
  monthsSinceOperative : Nat := 0
  /-- Appropriate action to perfect under this division was taken within four months after the operative date (P03). -/
  actionTakenWithinPeriod : Bool := false
  deriving DecidableEq, Repr

/-- Perfection status of the security interest now. Four months from operative date is the period (P03).
Does not cover pending actions (P01) or the P04 financing statement. -/
-- P02: "If a security interest in a security is perfected at the date this division becomes operative,
--       and the action by which the security interest was perfected would suffice to perfect a security
--       interest under this division, no further action is required to continue perfection."
-- P03: "... the security interest remains perfected for a period of four months after the operative
--       date and continues perfected thereafter if appropriate action to perfect under this division
--       is taken within that period."
-- Reading: the period is over once 4 whole months have elapsed (months < 4 is inside the period).
def perfectionStatus (c : Case) : Perfection :=
  if !c.perfectedAtOperativeDate then Perfection.notCovered
  else if c.actionSufficesUnderDivision then Perfection.perfected
  else if c.monthsSinceOperative < 4 then Perfection.perfectedTemporarily
  else if c.actionTakenWithinPeriod then Perfection.continuedPerfected
  else Perfection.lapsed

#guard perfectionStatus {} = Perfection.notCovered
#guard perfectionStatus { monthsSinceOperative := 10, actionTakenWithinPeriod := true } = Perfection.notCovered
#guard perfectionStatus { perfectedAtOperativeDate := true, actionSufficesUnderDivision := true } = Perfection.perfected
#guard perfectionStatus { perfectedAtOperativeDate := true, actionSufficesUnderDivision := true, monthsSinceOperative := 12 } = Perfection.perfected
#guard perfectionStatus { perfectedAtOperativeDate := true } = Perfection.perfectedTemporarily
#guard perfectionStatus { perfectedAtOperativeDate := true, monthsSinceOperative := 3 } = Perfection.perfectedTemporarily
#guard perfectionStatus { perfectedAtOperativeDate := true, monthsSinceOperative := 3, actionTakenWithinPeriod := true } = Perfection.perfectedTemporarily
#guard perfectionStatus { perfectedAtOperativeDate := true, monthsSinceOperative := 4, actionTakenWithinPeriod := true } = Perfection.continuedPerfected
#guard perfectionStatus { perfectedAtOperativeDate := true, monthsSinceOperative := 4 } = Perfection.lapsed
#guard perfectionStatus { perfectedAtOperativeDate := true, monthsSinceOperative := 9 } = Perfection.lapsed

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not perfected (P02 P03): not perfected at operative date
#guard (perfectionStatus {perfectedAtOperativeDate := false} == Perfection.notCovered)

-- not perfected though action suffices (P02): must be perfected at operative date
#guard (perfectionStatus {perfectedAtOperativeDate := false, actionSufficesUnderDivision := true, monthsSinceOperative := 2} == Perfection.notCovered)

-- sufficient action, month 0 (P02): no further action required
#guard (perfectionStatus {perfectedAtOperativeDate := true, actionSufficesUnderDivision := true, monthsSinceOperative := 0} == Perfection.perfected)

-- sufficient action, long after (P02): continues perfected with no further action
#guard (perfectionStatus {perfectedAtOperativeDate := true, actionSufficesUnderDivision := true, monthsSinceOperative := 30} == Perfection.perfected)

-- sufficient action, month 5 no new action (P02 P03): four-month rule only applies to insufficient action
#guard (perfectionStatus {perfectedAtOperativeDate := true, actionSufficesUnderDivision := true, monthsSinceOperative := 5, actionTakenWithinPeriod := false} == Perfection.perfected)

-- insufficient, month 0 (P03): within four-month period
#guard (perfectionStatus {perfectedAtOperativeDate := true, actionSufficesUnderDivision := false, monthsSinceOperative := 0} == Perfection.perfectedTemporarily)

-- insufficient, month 3 no action (P03): one under four months
#guard (perfectionStatus {perfectedAtOperativeDate := true, actionSufficesUnderDivision := false, monthsSinceOperative := 3} == Perfection.perfectedTemporarily)

-- insufficient, month 5 no action (P03): period over, no action taken
#guard (perfectionStatus {perfectedAtOperativeDate := true, actionSufficesUnderDivision := false, monthsSinceOperative := 5, actionTakenWithinPeriod := false} == Perfection.lapsed)

-- insufficient, month 5 action taken (P03): continues perfected thereafter
#guard (perfectionStatus {perfectedAtOperativeDate := true, actionSufficesUnderDivision := false, monthsSinceOperative := 5, actionTakenWithinPeriod := true} == Perfection.continuedPerfected)

-- insufficient, month 24 action taken (P03): continues perfected thereafter
#guard (perfectionStatus {perfectedAtOperativeDate := true, actionSufficesUnderDivision := false, monthsSinceOperative := 24, actionTakenWithinPeriod := true} == Perfection.continuedPerfected)

-- insufficient, month 24 no action (P03): lapsed after period
#guard (perfectionStatus {perfectedAtOperativeDate := true, actionSufficesUnderDivision := false, monthsSinceOperative := 24} == Perfection.lapsed)

-- not perfected, action taken late (P03): not perfected at operative date
#guard (perfectionStatus {perfectedAtOperativeDate := false, actionSufficesUnderDivision := false, monthsSinceOperative := 6, actionTakenWithinPeriod := true} == Perfection.notCovered)

end CaliforniaLaw.COM.S8603
