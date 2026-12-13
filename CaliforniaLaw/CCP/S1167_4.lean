/-!
# Code of Civil Procedure § 1167.4

Status: **passed**

## The law

Stats. 1971, Ch. 1332. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** Notwithstanding any other provision of law, in any action under this chapter:

**P02** (a) Where the defendant files a notice of motion as provided for in subdivision (a) of Section 418.10, the time for making the motion shall be not less than three days nor more than seven days after the filing of the notice.

**P03** (b) The service and filing of a notice of motion under subdivision (a) shall extend the defendant’s time to plead until five days after service upon him of the written notice of entry of an order denying
his motion, except that for good cause shown the court may extend the defendant’s time to plead for an additional period not exceeding 15 days.
-/

/-!
## Choices made where the text is open

- Is the good-cause extension (up to 15 days) added on top of the 5-day period after service of the denial notice? I assumed yes (service day + 5 + extension).
- P02 sets the motion day relative to filing; the text does not say what happens if the motion day is outside 3-7 days. I only report whether the timing is valid.
-/

/-!
## Points a checker marked as unclear or missing

- P03's good-cause extension is read as added to the 5-day deadline (max day+20), which is the natural reading of 'additional period'.
- the time to plead is computed only after a denial order is served; P03 does not cover a granted motion, and the code returns none there, which fits the text.
- it is not checked whether the notice was both served and filed (P03 trigger); the model assumes it was.
-/

namespace CaliforniaLaw.CCP.S1167_4

/-- Facts in an action under this chapter where the defendant filed a notice of motion under Section 418.10(a). Days are counted as a day number on a single calendar (consecutive integers). -/
structure Case where
  /-- Day the defendant filed the notice of motion (P02). -/
  noticeFiledDay : Nat := 0
  /-- Day set for making the motion (P02). -/
  motionDay : Nat := 0
  /-- Day the defendant was served with written notice of entry of an order denying the motion; none if not yet served (P03). -/
  denialServedDay : Option Nat := none
  /-- Court found good cause to extend time to plead (P03). -/
  goodCause : Bool := false
  /-- Extra days the court granted for good cause (P03); only effective if goodCause is true, capped at 15. -/
  extensionDaysGranted : Nat := 0
  deriving DecidableEq, Repr

/-- True if the motion day is not less than 3 nor more than 7 days after the notice was filed (P02). -/
-- "the time for making the motion shall be not less than three days nor more than seven days after the filing of the notice."
def motionTimingValid (c : Case) : Bool :=
  decide (c.noticeFiledDay + 3 ≤ c.motionDay) && decide (c.motionDay ≤ c.noticeFiledDay + 7)

/-- Last day (same day numbering) by which the defendant must plead: 5 days after service of notice of entry of the denial order, plus any good-cause extension up to 15 days. None if no denial has been served yet. Does NOT cover the time to plead if the motion is granted. -/
-- "extend the defendant's time to plead until five days after service upon him of the written notice of entry of an order denying his motion, except that for good cause shown the court may extend the defendant's time to plead for an additional period not exceeding 15 days."
-- Plainest reading: the extension is added on top of the 5-day deadline.
def pleadDeadline (c : Case) : Option Nat :=
  match c.denialServedDay with
  | none => none
  | some d => some (d + 5 + (if c.goodCause then min c.extensionDaysGranted 15 else 0))

#guard motionTimingValid { noticeFiledDay := 10, motionDay := 13 } == true
#guard motionTimingValid { noticeFiledDay := 10, motionDay := 12 } == false
#guard motionTimingValid { noticeFiledDay := 10, motionDay := 17 } == true
#guard motionTimingValid { noticeFiledDay := 10, motionDay := 18 } == false
#guard pleadDeadline { denialServedDay := some 100 } == some 105
#guard pleadDeadline {} == none
#guard pleadDeadline { denialServedDay := some 100, goodCause := true, extensionDaysGranted := 15 } == some 120
#guard pleadDeadline { denialServedDay := some 100, goodCause := true, extensionDaysGranted := 16 } == some 120
#guard pleadDeadline { denialServedDay := some 100, goodCause := true, extensionDaysGranted := 14 } == some 119
#guard pleadDeadline { denialServedDay := some 100, goodCause := false, extensionDaysGranted := 10 } == some 105

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- motion 2 days after notice (P02): less than three days
#guard (motionTimingValid {noticeFiledDay := 10, motionDay := 12} == false)

-- motion exactly 3 days after (P02): not less than three days
#guard (motionTimingValid {noticeFiledDay := 10, motionDay := 13} == true)

-- motion 5 days after (P02): within 3 to 7
#guard (motionTimingValid {noticeFiledDay := 10, motionDay := 15} == true)

-- motion exactly 7 days after (P02): not more than seven days
#guard (motionTimingValid {noticeFiledDay := 10, motionDay := 17} == true)

-- motion 8 days after (P02): more than seven days
#guard (motionTimingValid {noticeFiledDay := 10, motionDay := 18} == false)

-- motion same day as notice (P02): 0 days, less than three
#guard (motionTimingValid {noticeFiledDay := 10, motionDay := 10} == false)

-- motion before notice (P02): not after filing at all
#guard (motionTimingValid {noticeFiledDay := 10, motionDay := 5} == false)

-- notice day 0 motion day 3 (P02): exactly three days
#guard (motionTimingValid {noticeFiledDay := 0, motionDay := 3} == true)

-- no denial served (P03): time runs from service of notice of denial
#guard (pleadDeadline {} == (none : Option Nat))

-- denial served day 20 (P03): five days after service
#guard (pleadDeadline {denialServedDay := some 20} == (some 25 : Option Nat))

-- good cause 10 extra days (P03): 20+5+10
#guard (pleadDeadline {denialServedDay := some 20, goodCause := true, extensionDaysGranted := 10} == (some 35 : Option Nat))

-- good cause 14 extra days (P03): under the 15 cap
#guard (pleadDeadline {denialServedDay := some 20, goodCause := true, extensionDaysGranted := 14} == (some 39 : Option Nat))

-- good cause exactly 15 extra days (P03): not exceeding 15 days
#guard (pleadDeadline {denialServedDay := some 20, goodCause := true, extensionDaysGranted := 15} == (some 40 : Option Nat))

-- good cause 16 extra days capped (P03): extension capped at 15
#guard (pleadDeadline {denialServedDay := some 20, goodCause := true, extensionDaysGranted := 16} == (some 40 : Option Nat))

-- good cause 30 extra days capped (P03): extension capped at 15
#guard (pleadDeadline {denialServedDay := some 20, goodCause := true, extensionDaysGranted := 30} == (some 40 : Option Nat))

-- extension without good cause (P03): extension only for good cause shown
#guard (pleadDeadline {denialServedDay := some 20, goodCause := false, extensionDaysGranted := 10} == (some 25 : Option Nat))

-- good cause but zero extension (P03): no extra days granted
#guard (pleadDeadline {denialServedDay := some 20, goodCause := true, extensionDaysGranted := 0} == (some 25 : Option Nat))

-- good cause but no denial served (P03): no service of denial yet
#guard (pleadDeadline {goodCause := true, extensionDaysGranted := 10} == (none : Option Nat))

end CaliforniaLaw.CCP.S1167_4
