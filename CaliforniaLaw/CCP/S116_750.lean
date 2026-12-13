/-!
# Code of Civil Procedure § 116.750

Status: **passed**

## The law

Stats. 1991, Ch. 915, Sec. 23 (SB 771, 1991-92 session). In force from 1992-01-01.

**P01** (a) An appeal from a judgment in a small claims action is taken by filing a notice of appeal with the clerk of the small claims court.

**P02** (b) A notice of appeal shall be filed not later than 30 days after the clerk has delivered or mailed notice of entry of the judgment to the parties.

**P03** A notice of appeal filed after the 30-day period is ineffective for any purpose.

**P04** (c) The time for filing a notice of appeal is not extended by the filing of a request to correct a mistake or by virtue of any subsequent
proceedings on that request, except that a new period for filing notice of appeal shall begin on the delivery or mailing of notice of entry of any modified judgment.
-/

/-!
## Choices made where the text is open

- Is the 30th day itself timely? I read "not later than 30 days after" as inclusive (day notice + 30 is timely).
- After a modified judgment, does the original 30-day period also survive? I use only the new period from the modified notice, which gives the same result whenever the modified notice is after the original notice.
- "Modified judgment" is read as any modified judgment notice (supplied as modifiedNoticeDay); if there are several, only the latest one should be given.
- Header gap: no field for whether the clerk actually mailed or delivered notice at all (the period would not start); not modelled.
- A notice of appeal filed before the clerk delivered or mailed notice of entry of the judgment (filing day earlier than notice day).
- A notice of appeal filed after the original 30 days have run but before notice of entry of a modified judgment is delivered or mailed (before the new period begins).
- A modified-judgment notice day earlier than the original notice-of-entry day.
-/

/-!
## Points a checker marked as unclear or missing

- A notice filed before the notice of entry is delivered or mailed (filingDay < noticeOfEntryDay) is treated as timely. The words only say 'not later than', so this is fair.
- audit 1 case 0: Reading 1 (untimely): the filing on day 50 came after the original period ended (day 40) and before the new period began (day 60), so P03 makes it 'ineffective for any purpose', and a period that had not yet begun cannot save it. Reading 2 (timely): P02 only sets an outer limit ('not later than 30 days after'), and once the modified notice restarts the period, a day-50 filing is not later than day 90 and is not 'after the 30-day period' now in force. The words fairly support both readings.
- There is no way to express which judgment (original or modified) the notice of appeal is directed at.
-/

namespace CaliforniaLaw.CCP.S116_750

/-- One small claims appeal filing (CCP 116.750). Days are counted on a single day-number line. -/
structure Case where
  /-- P01: the notice of appeal was filed with the clerk of the small claims court. -/
  filedWithClerk : Bool := true
  /-- P02: day number on which the clerk delivered or mailed notice of entry of the judgment. -/
  noticeOfEntryDay : Nat := 0
  /-- P02, P03: day number on which the notice of appeal was filed. -/
  filingDay : Nat := 0
  /-- P04: a request to correct a mistake was filed (does not extend time by itself). -/
  correctionRequested : Bool := false
  /-- P04: day number on which notice of entry of a modified judgment was delivered or mailed;
      none if the judgment was not modified. -/
  modifiedNoticeDay : Option Nat := none
  deriving DecidableEq, Repr

/-- True when the notice of appeal is effective: filed with the clerk not later than 30 days
    after the notice of entry (or after notice of a modified judgment, if any). Does NOT cover
    the merits of the appeal. -/
-- (a) "An appeal ... is taken by filing a notice of appeal with the clerk of the small claims court."
-- (b) "A notice of appeal shall be filed not later than 30 days after the clerk has delivered or
-- mailed notice of entry of the judgment to the parties. A notice of appeal filed after the
-- 30-day period is ineffective for any purpose."
-- (c) "The time ... is not extended by the filing of a request to correct a mistake ... except
-- that a new period ... shall begin on the delivery or mailing of notice of entry of any
-- modified judgment." The correction request alone changes nothing; only a modified-judgment
-- notice starts a new period, which replaces the old base day.
def appealTimely (c : Case) : Bool :=
  let base := match c.modifiedNoticeDay with
    | some m => m
    | none => c.noticeOfEntryDay
  c.filedWithClerk && decide (c.filingDay ≤ base + 30)

#guard appealTimely { noticeOfEntryDay := 10, filingDay := 40 } = true
#guard appealTimely { noticeOfEntryDay := 10, filingDay := 41 } = false
#guard appealTimely { noticeOfEntryDay := 10, filingDay := 39 } = true
#guard appealTimely { noticeOfEntryDay := 10, filingDay := 40, filedWithClerk := false } = false
#guard appealTimely { noticeOfEntryDay := 10, filingDay := 50, correctionRequested := true } = false
#guard appealTimely { noticeOfEntryDay := 10, filingDay := 50, correctionRequested := true, modifiedNoticeDay := some 30 } = true
#guard appealTimely { noticeOfEntryDay := 10, filingDay := 60, modifiedNoticeDay := some 30 } = true
#guard appealTimely { noticeOfEntryDay := 10, filingDay := 61, modifiedNoticeDay := some 30 } = false
#guard appealTimely { noticeOfEntryDay := 0, filingDay := 0 } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- day 30 after notice (P02): not later than 30 days
#guard (appealTimely {noticeOfEntryDay := 10, filingDay := 40} == true)

-- day 31 after notice (P02 P03): after 30-day period is ineffective
#guard (appealTimely {noticeOfEntryDay := 10, filingDay := 41} == false)

-- day 29 after notice (P02): within 30 days
#guard (appealTimely {noticeOfEntryDay := 10, filingDay := 39} == true)

-- same day as notice (P02): within 30 days
#guard (appealTimely {noticeOfEntryDay := 10, filingDay := 10} == true)

-- not filed with clerk (P01): appeal taken by filing with the clerk
#guard (appealTimely {filedWithClerk := false, noticeOfEntryDay := 10, filingDay := 20} == false)

-- correction requested, no modification, day 31 (P04): correction request does not extend time
#guard (appealTimely {noticeOfEntryDay := 10, filingDay := 41, correctionRequested := true} == false)

-- correction requested, no modification, day 30 (P04): within original period
#guard (appealTimely {noticeOfEntryDay := 10, filingDay := 40, correctionRequested := true} == true)

-- modified judgment, day 30 after new notice (P04): new period begins at day 50; 50+30 = 80
#guard (appealTimely {noticeOfEntryDay := 10, filingDay := 80, correctionRequested := true, modifiedNoticeDay := some 50} == true)

-- modified judgment, day 31 after new notice (P04 P03): 81 > 80
#guard (appealTimely {noticeOfEntryDay := 10, filingDay := 81, correctionRequested := true, modifiedNoticeDay := some 50} == false)

-- modified judgment, day 29 after new notice (P04): 79 <= 80
#guard (appealTimely {noticeOfEntryDay := 10, filingDay := 79, correctionRequested := true, modifiedNoticeDay := some 50} == true)

-- modified judgment, after original period (P04): past day 40 but within new period
#guard (appealTimely {noticeOfEntryDay := 10, filingDay := 60, correctionRequested := true, modifiedNoticeDay := some 50} == true)

-- modified judgment without correction flag (P04): new period on notice of any modified judgment
#guard (appealTimely {noticeOfEntryDay := 10, filingDay := 70, modifiedNoticeDay := some 50} == true)

-- modified judgment, not with clerk (P01 P04): must be filed with clerk
#guard (appealTimely {filedWithClerk := false, noticeOfEntryDay := 10, filingDay := 60, correctionRequested := true, modifiedNoticeDay := some 50} == false)

-- notice day 0, filed 30 (P02): 30 days
#guard (appealTimely {noticeOfEntryDay := 0, filingDay := 30} == true)

-- notice day 0, filed 31 (P02 P03): 31 days
#guard (appealTimely {noticeOfEntryDay := 0, filingDay := 31} == false)

-- large day numbers (P02): 1030 at limit, 1031 over
#guard (appealTimely {noticeOfEntryDay := 1000, filingDay := 1030} == true && appealTimely {noticeOfEntryDay := 1000, filingDay := 1031} == false)

end CaliforniaLaw.CCP.S116_750
