/-!
# Commercial Code § 3503

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) The obligation of an indorser stated in subdivision (a) of Section 3415 and the obligation of a drawer stated in subdivision (d) of Section 3414 may not be enforced unless (1) the indorser or drawer is given notice of dishonor of the instrument complying with this section or (2) notice of dishonor is excused under subdivision (b) of Section 3504.

**P02** (b) Notice of dishonor may be given by any person; may be given by any commercially reasonable means, including an oral, written, or
electronic communication; and is sufficient if it reasonably identifies the instrument and indicates that the instrument has been dishonored or has not been paid or accepted.

**P03** Return of an instrument given to a bank for collection is sufficient notice of dishonor.

**P04** (c) Subject to subdivision (c) of Section 3504, with respect to an instrument taken for collection by a collecting bank, notice of dishonor shall be given (1) by the bank before midnight of the next banking day following the banking day on which the bank receives notice of dishonor of the instrument, or (2) by any other person within 30 days following the day on which the person receives notice of dishonor.

**P05** With respect to any other instrument, notice of dishonor shall be given within 30 days following the day on which dishonor occurs.
-/

/-!
## Choices made where the text is open

- A return of an instrument to a bank for collection is treated as sufficient in content but still subject to the time limits; the text does not say whether timing applies to it.
- Where 3504(c) applies, the time limits are treated as waived entirely (as the header says); 3504(c) is not in this section, so its true effect is unknown.
- Whether notice given before dishonor or by a non-bank to a collecting-bank item before receiving notice counts is not addressed; no such fact is in the header.
- Whether 3504(c) affects the 30-day limit for "any other instrument" (P05): "Subject to subdivision (c) of Section 3504" opens only the P04 sentence, though the header says time limits are waived generally.
- Whether a return to a bank (P03) counts as notice when `noticeGiven` is false: the facts contradict each other.
-/

/-!
## Points a checker marked as unclear or missing

- P04/P05 - the words 'Subject to subdivision (c) of Section 3504' open the sentence about collecting banks (P04). The code also lets excusedUnder3504c waive the 30-day limit for 'any other instrument' (P05). P05 is still inside subdivision (c), and the text of 3504(c) is not in the files. So reading the qualifier as covering the whole subdivision is fair, but the plain placement points to P04 only.
-/

namespace CaliforniaLaw.COM.S3503

/-- Whose obligation is sought to be enforced (P01). -/
inductive Obligor where
  /-- Indorser's obligation under 3415(a). -/
  | indorser
  /-- Drawer's obligation under 3414(d). -/
  | drawer
  /-- Anyone else (this section does not apply). -/
  | other
  deriving DecidableEq, Repr

/-- Who gave notice of dishonor, and in what setting (P04, P05). -/
inductive Setting where
  /-- Instrument taken for collection by a collecting bank, and notice given by that bank. -/
  | collectingBank
  /-- Instrument taken for collection by a collecting bank, notice given by any other person. -/
  | otherPersonAfterBank
  /-- Any other instrument. -/
  | otherInstrument
  deriving DecidableEq, Repr

/-- Facts about notice of dishonor (Com. Code 3503). -/
structure Case where
  /-- Whose obligation is sought to be enforced (P01). -/
  obligor : Obligor := Obligor.other
  /-- Notice of dishonor was excused under 3504(b) (P01). -/
  excusedUnder3504b : Bool := false
  /-- Timing is excused or modified under 3504(c) (P04). -/
  excusedUnder3504c : Bool := false
  /-- Some notice of dishonor was given, by any person and by any commercially reasonable means, or the instrument given to a bank for collection was returned (P02, P03). -/
  noticeGiven : Bool := false
  /-- The notice reasonably identifies the instrument and indicates it was dishonored or not paid or accepted (P02). Not needed if the notice was a return of an instrument given to a bank for collection (P03). -/
  contentSufficient : Bool := false
  /-- The notice was the return of an instrument given to a bank for collection (P03). -/
  noticeWasReturnToBank : Bool := false
  /-- The setting of the notice (P04, P05). -/
  setting : Setting := Setting.otherInstrument
  /-- For collectingBank: the number of banking days after the banking day the bank received notice of dishonor that it gave notice (0 if the same day) (P04). Unit: banking days. -/
  bankDaysAfterReceipt : Nat := 0
  /-- For otherPersonAfterBank: days after the day the person received notice of dishonor that notice was given. For otherInstrument: days after the day dishonor occurred. Unit: days (P04, P05). -/
  daysAfterTrigger : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the obligation of the indorser or drawer may be enforced as far as this section's notice requirement goes (P01): true if the obligor is an indorser or drawer and notice was excused under 3504(b), or a sufficient notice was given within the time (bank: by end of next banking day, i.e. at most 1 banking day after receipt; others: at most 30 days; time limits are waived if excused under 3504(c)). If obligor is other, true. Does NOT cover other conditions of the obligation. -/
-- (a) "may not be enforced unless (1) the indorser or drawer is given notice of dishonor of the instrument complying with this section or (2) notice of dishonor is excused under subdivision (b) of Section 3504."
-- (b) notice "is sufficient if it reasonably identifies the instrument and indicates that the instrument has been dishonored or has not been paid or accepted." "Return of an instrument given to a bank for collection is sufficient notice of dishonor."
-- (c) "(1) by the bank before midnight of the next banking day ... or (2) by any other person within 30 days"; "any other instrument ... within 30 days following the day on which dishonor occurs."
-- Reading: a return to bank is still subject to the timing rules (plainest reading).
def noticeRequirementMet (c : Case) : Bool :=
  match c.obligor with
  | Obligor.other => true
  | _ =>
    c.excusedUnder3504b ||
      (c.noticeGiven && (c.noticeWasReturnToBank || c.contentSufficient) &&
        (c.excusedUnder3504c ||
          match c.setting with
          | Setting.collectingBank => decide (c.bankDaysAfterReceipt ≤ 1)
          | _ => decide (c.daysAfterTrigger ≤ 30)))

#guard noticeRequirementMet { obligor := Obligor.other } = true
#guard noticeRequirementMet { obligor := Obligor.drawer } = false
#guard noticeRequirementMet { obligor := Obligor.drawer, excusedUnder3504b := true } = true
#guard noticeRequirementMet { obligor := Obligor.indorser, noticeGiven := true, contentSufficient := true, daysAfterTrigger := 30 } = true
#guard noticeRequirementMet { obligor := Obligor.indorser, noticeGiven := true, contentSufficient := true, daysAfterTrigger := 31 } = false
#guard noticeRequirementMet { obligor := Obligor.indorser, noticeGiven := true, contentSufficient := true, daysAfterTrigger := 29 } = true
#guard noticeRequirementMet { obligor := Obligor.drawer, noticeGiven := true, contentSufficient := false } = false
#guard noticeRequirementMet { obligor := Obligor.drawer, noticeGiven := true, noticeWasReturnToBank := true } = true
#guard noticeRequirementMet { obligor := Obligor.drawer, noticeGiven := true, contentSufficient := true, setting := Setting.collectingBank, bankDaysAfterReceipt := 1 } = true
#guard noticeRequirementMet { obligor := Obligor.drawer, noticeGiven := true, contentSufficient := true, setting := Setting.collectingBank, bankDaysAfterReceipt := 2 } = false
#guard noticeRequirementMet { obligor := Obligor.drawer, noticeGiven := true, contentSufficient := true, setting := Setting.collectingBank, bankDaysAfterReceipt := 0 } = true
#guard noticeRequirementMet { obligor := Obligor.drawer, noticeGiven := true, contentSufficient := true, setting := Setting.collectingBank, bankDaysAfterReceipt := 5, excusedUnder3504c := true } = true
#guard noticeRequirementMet { obligor := Obligor.drawer, noticeGiven := true, contentSufficient := true, setting := Setting.otherPersonAfterBank, daysAfterTrigger := 31 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- other obligor always true (P01): section governs only indorser/drawer
#guard (noticeRequirementMet {obligor := Obligor.other} == true)

-- indorser no notice (P01): no notice and not excused
#guard (noticeRequirementMet {obligor := Obligor.indorser} == false)

-- drawer excused 3504b (P01): notice excused under 3504(b)
#guard (noticeRequirementMet {obligor := Obligor.drawer, excusedUnder3504b := true} == true)

-- indorser excused 3504b late (P01): excuse makes notice unnecessary
#guard (noticeRequirementMet {obligor := Obligor.indorser, excusedUnder3504b := true, setting := Setting.otherInstrument, daysAfterTrigger := 100} == true)

-- other instrument day 30 (P01 P02 P05): within 30 days
#guard (noticeRequirementMet {obligor := Obligor.indorser, noticeGiven := true, contentSufficient := true, setting := Setting.otherInstrument, daysAfterTrigger := 30} == true)

-- other instrument day 29 (P05): within 30 days
#guard (noticeRequirementMet {obligor := Obligor.drawer, noticeGiven := true, contentSufficient := true, setting := Setting.otherInstrument, daysAfterTrigger := 29} == true)

-- other instrument day 31 (P05): past 30 days
#guard (noticeRequirementMet {obligor := Obligor.drawer, noticeGiven := true, contentSufficient := true, setting := Setting.otherInstrument, daysAfterTrigger := 31} == false)

-- content insufficient (P02): notice must identify instrument and indicate dishonor
#guard (noticeRequirementMet {obligor := Obligor.indorser, noticeGiven := true, contentSufficient := false, setting := Setting.otherInstrument, daysAfterTrigger := 5} == false)

-- return to bank is sufficient (P03): return of instrument is sufficient notice
#guard (noticeRequirementMet {obligor := Obligor.indorser, noticeGiven := true, contentSufficient := false, noticeWasReturnToBank := true, setting := Setting.collectingBank, bankDaysAfterReceipt := 1} == true)

-- bank same day (P04): before midnight of next banking day
#guard (noticeRequirementMet {obligor := Obligor.indorser, noticeGiven := true, contentSufficient := true, setting := Setting.collectingBank, bankDaysAfterReceipt := 0} == true)

-- bank next banking day (P04): before midnight of next banking day
#guard (noticeRequirementMet {obligor := Obligor.indorser, noticeGiven := true, contentSufficient := true, setting := Setting.collectingBank, bankDaysAfterReceipt := 1} == true)

-- bank two banking days (P04): past midnight deadline
#guard (noticeRequirementMet {obligor := Obligor.drawer, noticeGiven := true, contentSufficient := true, setting := Setting.collectingBank, bankDaysAfterReceipt := 2} == false)

-- bank late but 3504c (P04): subject to 3504(c)
#guard (noticeRequirementMet {obligor := Obligor.drawer, noticeGiven := true, contentSufficient := true, setting := Setting.collectingBank, bankDaysAfterReceipt := 5, excusedUnder3504c := true} == true)

-- other person after bank day 30 (P04): within 30 days
#guard (noticeRequirementMet {obligor := Obligor.indorser, noticeGiven := true, contentSufficient := true, setting := Setting.otherPersonAfterBank, daysAfterTrigger := 30} == true)

-- other person after bank day 31 (P04): past 30 days
#guard (noticeRequirementMet {obligor := Obligor.indorser, noticeGiven := true, contentSufficient := true, setting := Setting.otherPersonAfterBank, daysAfterTrigger := 31} == false)

-- other person after bank late but 3504c (P04): subject to 3504(c)
#guard (noticeRequirementMet {obligor := Obligor.indorser, noticeGiven := true, contentSufficient := true, setting := Setting.otherPersonAfterBank, daysAfterTrigger := 45, excusedUnder3504c := true} == true)

-- other person not bound by bank 1-day limit (P04): other person has 30 days
#guard (noticeRequirementMet {obligor := Obligor.drawer, noticeGiven := true, contentSufficient := true, setting := Setting.otherPersonAfterBank, bankDaysAfterReceipt := 5, daysAfterTrigger := 10} == true)

-- 3504c does not excuse missing notice (P01 P04): 3504(c) only affects timing; notice still needed
#guard (noticeRequirementMet {obligor := Obligor.drawer, noticeGiven := false, setting := Setting.collectingBank, excusedUnder3504c := true} == false)

end CaliforniaLaw.COM.S3503
