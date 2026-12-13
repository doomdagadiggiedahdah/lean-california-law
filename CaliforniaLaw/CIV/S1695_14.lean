/-!
# Civil Code § 1695.14

Status: **passed**

## The law

Stats. 1980, Ch. 423, Sec. 11. In force from 1980-07-11.

**P01** (a) In any transaction involving residential real property in foreclosure, as defined in Section 1695.1, which is in violation of Section 1695.13 is voidable and the transaction may be rescinded by the property owner within two years of the date of the recordation of the conveyance of the residential real property in foreclosure.

**P02** (b) Such rescission shall be effected by giving written notice as provided in Section 1691 to the equity purchaser and his successor in interest, if the successor is not a bona fide purchaser or encumbrancer for
value as set forth in subdivision (c), and by recording such notice with the county recorder of the county in which the property is located, within two years of the date of the recordation of the conveyance to the equity purchaser.

**P03** The notice of rescission shall contain the names of the property owner and the name of the equity purchaser in addition to any successor in interest holding record title to the real property and shall particularly describe such real property.

**P04** The equity purchaser and his successor in interest if the successor is not a bona fide purchaser or encumbrancer for value as set forth in subdivision (c), shall have 20 days after the delivery of the notice in which to reconvey title to the property free and clear of encumbrances created subsequent to the rescinded transaction.

**P05** Upon failure to reconvey title within such time, the rescinding party may bring an action to enforce the rescission and for cancellation of the deed.

**P06** (c) The provisions of this section shall not affect the interest of a bona fide purchaser or encumbrancer for value if such purchase or encumbrance occurred prior to the recordation of the notice of rescission pursuant to subdivision (b).

**P07** Knowledge that the property was residential real property in foreclosure shall not impair the status of such persons or entities as bona fide purchasers or encumbrancers for value.

**P08** This subdivision shall not be deemed to abrogate any duty of inquiry which exists as to rights or interests of persons in possession of the residential real property in foreclosure.

**P09** (d) In any action brought to enforce a rescission pursuant to this section, the prevailing party shall be entitled to costs and reasonable attorneys fees.

**P10** (e) The remedies provided by this section shall be in addition to any other remedies provided by law.
-/

/-!
## Choices made where the text is open

- Subdivision (b) says rescission is effected by giving written notice and by recording it, "within two years". This could mean both the delivery and the recording must fall within two years. I tested only noticeRecorded, as the header describes. noticeDelivered is not checked against the deadline. Please confirm.
- "Within two years of" a conveyance recorded on Feb 29 has no same-day target two years later. I made the last day Feb 28 of the second year after. It could be Mar 1.
- The notice date is not checked to be on or after the conveyance recording date. A notice recorded before the conveyance would count as timely.
- Header gap: the notice-of-rescission contents (P03) and the duty of inquiry about persons in possession (P08) have no facts. Whether a holder is bona fide is a given fact, and its timing relative to the notice is assumed to be already settled in it.
- mayBringEnforcementAction requires more than 20 days since delivery, so day 20 is still inside the reconveyance period. The text says "20 days after the delivery", so day 21 is the first day to sue. Please confirm.
- Conveyance recorded on February 29: what counts as the two-year anniversary (Feb 28 or Mar 1) is not stated.
- Notice recorded before the conveyance was recorded: "within two years of the date of recordation" does not say whether an earlier date counts.
- Enforcement action when the holder is a bona fide purchaser before notice but the equity purchaser itself failed to reconvey: P05 lets the rescinding party sue, and P06 protects only the BFP's interest, so whether an action against the equity purchaser still lies is not settled by a single yes/no.
-/

/-!
## Points a checker marked as unclear or missing

- P01-P02 - 'within two years of the date' is read as inclusive of the anniversary date. For a Feb 29 conveyance, the last day is taken to be Feb 28. Both are fair readings.
- P06 - when a BFP took before the notice was recorded, the code makes the rescission wholly ineffective and bars the enforcement action. The text says only that the BFP's interest is unaffected, so rescission against the equity purchaser might still have effect. The single holder flag is documented as being about the interest-holder in question.
- P02 - only the recording date is tested against the two-year limit. The date the written notice was given is a Bool (noticeWasGivenAndRecorded), so a notice given late but recorded on time cannot be caught.
- P03, P09 - the notice contents and prevailing-party fees are not modeled. noticeDelivered is unused; daysSinceDelivery is used instead.
-/

namespace CaliforniaLaw.CIV.S1695_14

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts of one equity-purchase transaction involving residential real property in foreclosure. -/
structure Case where
  /-- P01: the transaction involves residential real property in foreclosure (Section 1695.1) and violates Section 1695.13 (a one-field yes/no left to those sections). -/
  violatesSection1695_13 : Bool := false
  /-- P01-P02: date the conveyance to the equity purchaser was recorded. -/
  conveyanceRecorded : Date := {}
  /-- P02: date the written notice of rescission (Section 1691) was recorded with the county recorder. -/
  noticeRecorded : Date := {}
  /-- P02: whether notice was in fact both given to the equity purchaser (and any non-bona-fide successor) and recorded. -/
  noticeWasGivenAndRecorded : Bool := false
  /-- P06: the holder of the interest is a bona fide purchaser or encumbrancer for value whose purchase or encumbrance occurred before the notice of rescission was recorded; knowledge of foreclosure status does not defeat this. -/
  holderIsBonaFideBeforeNotice : Bool := false
  /-- P04: the date notice was delivered to the equity purchaser. -/
  noticeDelivered : Date := {}
  /-- P04-P05: the title was reconveyed within the 20 days, free of later encumbrances. -/
  reconveyed : Bool := false
  /-- P04: days elapsed since delivery of the notice. -/
  daysSinceDelivery : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: date a is on or before date b (year, then month, then day). -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year)
  || (a.year == b.year
      && (decide (a.month < b.month) || (a.month == b.month && decide (a.day ≤ b.day))))

/-- Whether the owner's rescission is timely and effective against the equity purchaser or the successor in interest holding (P01-P02, P06): 1 yes, 0 no. The two-year period runs from the recording date to the notice date, inclusive of the same calendar day. Does NOT cover fees or other remedies. -/
-- "(a) ... a transaction ... in violation of Section 1695.13 is voidable and the transaction may be
-- rescinded by the property owner within two years of the date of the recordation of the conveyance"
-- "(b) Such rescission shall be effected by giving written notice ... and by recording such notice ...
-- within two years of the date of the recordation of the conveyance to the equity purchaser."
-- "(c) The provisions of this section shall not affect the interest of a bona fide purchaser or
-- encumbrancer for value if such purchase or encumbrance occurred prior to the recordation of the notice"
-- Deadline = same month and day two years later (inclusive). For a Feb 29 conveyance the target
-- Feb 29 does not exist two years later, so the last day is Feb 28 (see the open points above).
-- Only noticeRecorded is tested against the deadline (see the open points above).
def rescissionEffective (c : Case) : Nat :=
  let deadline : Date :=
    { year := c.conveyanceRecorded.year + 2, month := c.conveyanceRecorded.month,
      day := c.conveyanceRecorded.day }
  if c.violatesSection1695_13 && c.noticeWasGivenAndRecorded
      && dateLe c.noticeRecorded deadline && !c.holderIsBonaFideBeforeNotice then 1 else 0

/-- Whether the owner may now bring an action to enforce rescission and cancel the deed (P04-P05): 1 yes, 0 no. Requires effective rescission, no reconveyance, and more than 20 days since delivery. -/
-- "The equity purchaser ... shall have 20 days after the delivery of the notice in which to
-- reconvey title ... Upon failure to reconvey title within such time, the rescinding party may
-- bring an action to enforce the rescission and for cancellation of the deed."
def mayBringEnforcementAction (c : Case) : Nat :=
  if rescissionEffective c == 1 && !c.reconveyed && decide (20 < c.daysSinceDelivery) then 1 else 0

def testBase : Case :=
  { violatesSection1695_13 := true, noticeWasGivenAndRecorded := true,
    conveyanceRecorded := { year := 2020, month := 6, day := 15 },
    noticeRecorded := { year := 2022, month := 6, day := 15 } }

#guard rescissionEffective testBase == 1
#guard rescissionEffective { testBase with noticeRecorded := { year := 2022, month := 6, day := 16 } } == 0
#guard rescissionEffective { testBase with noticeRecorded := { year := 2022, month := 6, day := 14 } } == 1
#guard rescissionEffective { testBase with noticeRecorded := { year := 2022, month := 7, day := 1 } } == 0
#guard rescissionEffective { testBase with noticeRecorded := { year := 2021, month := 12, day := 31 } } == 1
#guard rescissionEffective { testBase with noticeRecorded := { year := 2023, month := 1, day := 1 } } == 0
#guard rescissionEffective { testBase with violatesSection1695_13 := false } == 0
#guard rescissionEffective { testBase with noticeWasGivenAndRecorded := false } == 0
#guard rescissionEffective { testBase with holderIsBonaFideBeforeNotice := true } == 0
#guard rescissionEffective { testBase with conveyanceRecorded := { year := 2024, month := 2, day := 29 }, noticeRecorded := { year := 2026, month := 2, day := 28 } } == 1
#guard rescissionEffective { testBase with conveyanceRecorded := { year := 2024, month := 2, day := 29 }, noticeRecorded := { year := 2026, month := 3, day := 1 } } == 0
#guard mayBringEnforcementAction { testBase with daysSinceDelivery := 21 } == 1
#guard mayBringEnforcementAction { testBase with daysSinceDelivery := 20 } == 0
#guard mayBringEnforcementAction { testBase with daysSinceDelivery := 21, reconveyed := true } == 0
#guard mayBringEnforcementAction { testBase with daysSinceDelivery := 21, holderIsBonaFideBeforeNotice := true } == 0
#guard mayBringEnforcementAction { testBase with daysSinceDelivery := 0 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- timely rescission one year in (P01 P02): violation, notice given and recorded within two years
#guard (rescissionEffective {violatesSection1695_13 := true, conveyanceRecorded := {year := 2020, month := 3, day := 10}, noticeRecorded := {year := 2021, month := 3, day := 10}, noticeWasGivenAndRecorded := true} == 1)

-- notice on two-year anniversary (P01 P02): exactly at the two-year limit, same calendar day inclusive
#guard (rescissionEffective {violatesSection1695_13 := true, conveyanceRecorded := {year := 2020, month := 3, day := 10}, noticeRecorded := {year := 2022, month := 3, day := 10}, noticeWasGivenAndRecorded := true} == 1)

-- notice day before anniversary (P01 P02): one day under the limit
#guard (rescissionEffective {violatesSection1695_13 := true, conveyanceRecorded := {year := 2020, month := 3, day := 10}, noticeRecorded := {year := 2022, month := 3, day := 9}, noticeWasGivenAndRecorded := true} == 1)

-- notice day after anniversary (P01 P02): one day over two years
#guard (rescissionEffective {violatesSection1695_13 := true, conveyanceRecorded := {year := 2020, month := 3, day := 10}, noticeRecorded := {year := 2022, month := 3, day := 11}, noticeWasGivenAndRecorded := true} == 0)

-- notice month after anniversary (P01 P02): later month in the second anniversary year is late even though day number is smaller
#guard (rescissionEffective {violatesSection1695_13 := true, conveyanceRecorded := {year := 2020, month := 3, day := 10}, noticeRecorded := {year := 2022, month := 4, day := 1}, noticeWasGivenAndRecorded := true} == 0)

-- notice earlier month of anniversary year (P01 P02): before the anniversary date
#guard (rescissionEffective {violatesSection1695_13 := true, conveyanceRecorded := {year := 2020, month := 3, day := 10}, noticeRecorded := {year := 2022, month := 2, day := 28}, noticeWasGivenAndRecorded := true} == 1)

-- notice three years later (P01 P02): more than two years
#guard (rescissionEffective {violatesSection1695_13 := true, conveyanceRecorded := {year := 2020, month := 3, day := 10}, noticeRecorded := {year := 2023, month := 1, day := 1}, noticeWasGivenAndRecorded := true} == 0)

-- no violation (P01): only transactions violating 1695.13 are voidable
#guard (rescissionEffective {violatesSection1695_13 := false, conveyanceRecorded := {year := 2020, month := 3, day := 10}, noticeRecorded := {year := 2021, month := 3, day := 10}, noticeWasGivenAndRecorded := true} == 0)

-- notice not given/recorded (P02): rescission effected by giving and recording notice
#guard (rescissionEffective {violatesSection1695_13 := true, conveyanceRecorded := {year := 2020, month := 3, day := 10}, noticeRecorded := {year := 2021, month := 3, day := 10}, noticeWasGivenAndRecorded := false} == 0)

-- holder is prior bona fide purchaser (P06): section does not affect interest of BFP whose purchase preceded notice recording
#guard (rescissionEffective {violatesSection1695_13 := true, conveyanceRecorded := {year := 2020, month := 3, day := 10}, noticeRecorded := {year := 2021, month := 3, day := 10}, noticeWasGivenAndRecorded := true, holderIsBonaFideBeforeNotice := true} == 0)

-- late and bona fide (P02 P06): both bars
#guard (rescissionEffective {violatesSection1695_13 := true, conveyanceRecorded := {year := 2020, month := 3, day := 10}, noticeRecorded := {year := 2022, month := 3, day := 11}, noticeWasGivenAndRecorded := true, holderIsBonaFideBeforeNotice := true} == 0)

-- enforcement 21 days no reconveyance (P04 P05): 20 days to reconvey have passed without reconveyance
#guard (mayBringEnforcementAction {violatesSection1695_13 := true, conveyanceRecorded := {year := 2020, month := 3, day := 10}, noticeRecorded := {year := 2021, month := 3, day := 10}, noticeWasGivenAndRecorded := true, reconveyed := false, daysSinceDelivery := 21} == 1)

-- enforcement at exactly 20 days (P04 P05): purchaser still has 20 days after delivery
#guard (mayBringEnforcementAction {violatesSection1695_13 := true, conveyanceRecorded := {year := 2020, month := 3, day := 10}, noticeRecorded := {year := 2021, month := 3, day := 10}, noticeWasGivenAndRecorded := true, reconveyed := false, daysSinceDelivery := 20} == 0)

-- enforcement at 19 days (P04 P05): within the 20-day period
#guard (mayBringEnforcementAction {violatesSection1695_13 := true, conveyanceRecorded := {year := 2020, month := 3, day := 10}, noticeRecorded := {year := 2021, month := 3, day := 10}, noticeWasGivenAndRecorded := true, reconveyed := false, daysSinceDelivery := 19} == 0)

-- enforcement after reconveyance (P04 P05): action only upon failure to reconvey
#guard (mayBringEnforcementAction {violatesSection1695_13 := true, conveyanceRecorded := {year := 2020, month := 3, day := 10}, noticeRecorded := {year := 2021, month := 3, day := 10}, noticeWasGivenAndRecorded := true, reconveyed := true, daysSinceDelivery := 30} == 0)

-- enforcement without effective rescission (no violation) (P01 P05): no rescission to enforce
#guard (mayBringEnforcementAction {violatesSection1695_13 := false, conveyanceRecorded := {year := 2020, month := 3, day := 10}, noticeRecorded := {year := 2021, month := 3, day := 10}, noticeWasGivenAndRecorded := true, reconveyed := false, daysSinceDelivery := 30} == 0)

-- enforcement after late notice (P02 P05): rescission untimely
#guard (mayBringEnforcementAction {violatesSection1695_13 := true, conveyanceRecorded := {year := 2020, month := 3, day := 10}, noticeRecorded := {year := 2022, month := 3, day := 11}, noticeWasGivenAndRecorded := true, reconveyed := false, daysSinceDelivery := 30} == 0)

-- enforcement notice not given (P02 P05): no rescission effected
#guard (mayBringEnforcementAction {violatesSection1695_13 := true, conveyanceRecorded := {year := 2020, month := 3, day := 10}, noticeRecorded := {year := 2021, month := 3, day := 10}, noticeWasGivenAndRecorded := false, reconveyed := false, daysSinceDelivery := 30} == 0)

-- enforcement on anniversary-day notice (P02 P04 P05): timely at limit, not reconveyed, past 20 days
#guard (mayBringEnforcementAction {violatesSection1695_13 := true, conveyanceRecorded := {year := 2020, month := 3, day := 10}, noticeRecorded := {year := 2022, month := 3, day := 10}, noticeWasGivenAndRecorded := true, reconveyed := false, daysSinceDelivery := 100} == 1)

end CaliforniaLaw.CIV.S1695_14
