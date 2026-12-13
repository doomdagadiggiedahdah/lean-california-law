/-!
# Labor Code § 1182.16

Status: **passed**

## The law

Stats. 2024, Ch. 40, Sec. 29 (SB 159, 2023-24 session). In force from 2024-06-29.

**P01** Notwithstanding subdivision (c) of Section 1182.14 and subdivision (c) of Section 1182.15, the effective dates of the minimum wage increases required by subparagraph (A) of paragraph (1) of subdivision (c), subparagraph (A) of paragraph (2) of subdivision (c), clause (i) of subparagraph (B) of paragraph (3) of subdivision (c), and subparagraph (A) of paragraph (4) of subdivision (c) of Section 1182.14 and paragraph (1) of subdivision (c) of Section 1182.15 shall be delayed until either subdivision (a) or (b) occur:

**P02** (a) (1) If, on or before October 15, 2024, the Director of Finance notifies the Joint Legislative Budget Committee that the Department of Finance has determined that agency cash receipts for the period from July 1, 2024, through
September 30, 2024, are at least 3 percent higher than the agency cash receipts projected at the time the 2024 Budget Act was enacted for the July 1, 2024, through September 30, 2024 period, based on current law as of the 2024 Budget Act, the minimum wage increases set forth in subparagraph (A) of paragraph (1) of subdivision (c), subparagraph (A) of paragraph (2) of subdivision (c), clause (i) of subparagraph (B) of paragraph (3) of subdivision (c), and subparagraph (A) of paragraph (4) of subdivision (c) of Section 1182.14 and paragraph (1) of subdivision (c) of Section 1182.15 shall be effective October 15, 2024.

**P03** (2) For purposes of this subdivision, “agency cash receipts” means the total amount of the following:

**P04** (A) Amounts received under Parts 10, 10.2, and 11 of Division 2 of the Revenue and Taxation Code, that are reported by the Franchise Tax Board to the Department of
Finance as total net collections, excluding elective tax payments pursuant to Part 10.4 of Division 2 of the Revenue and Taxation Code, pursuant to law, regulation, procedure, and practice (commonly referred to as the “102 Report”) in effect on the effective date of the act establishing this section.

**P05** (B) Sales and use tax net cash receipts, as reported by the California Department of Tax and Fee Administration.

**P06** (b) If the State Department of Health Care Services notifies the Joint Legislative Budget Committee that it has initiated the data retrieval required in accordance with subdivision (b) of Section 14169.59 of the Welfare and Institutions Code necessary to implement an increase to hospital quality assurance fee revenues for the program period beginning on January 1, 2025, in accordance with Article 5.230 (commencing with Section 14169.50) of Chapter 7 of Part 3 of Division 9
of the Welfare and Institutions Code, which would fund increases to supplemental Medi-Cal program payments to hospitals that will provide significant new revenues to hospitals and could support hospitals in complying with, and partially mitigate Medi-Cal program costs of, Sections 1182.14 and 1182.15, the minimum wage increases set forth in subparagraph (A) of paragraph (1) of subdivision (c), subparagraph (A) of paragraph (2) of subdivision (c), clause (i) of subparagraph (B) of paragraph (3) of subdivision (c), and subparagraph (A) of paragraph (4) of subdivision (c) of Section 1182.14 and paragraph (1) of subdivision (c) of Section 1182.15 shall be effective the earlier of January 1, 2025, or 15 days after the date of the State Department of Health Care Service’s notification to the Joint Legislative Budget Committee.
-/

/-!
## Choices made where the text is open

- If DHCS notified but no notification date is given, I return none (cannot compute). Should it instead fall back to January 1, 2025?
- If both (a) and (b) occur, I take the earlier date ("either ... occur" suggests the first one triggers). A person should confirm.
- "At least 3 percent higher" is read as actual >= 1.03 x projected, compared exactly. If the projected figure is 0 this is trivially met; not decided.
- Is (a) lost if the Director of Finance notifies after October 15, 2024? I assume yes (the flag is "by Oct 15").
- If the DHCS notification is before October 15, 2024 and (a) is also met, the (b) date could precede October 15; I take the earlier.
- DHCS notification made after January 1, 2025: "the earlier of January 1, 2025" would make the increase effective before the event that ends the delay occurred.
- dhcsNotified true but no notification date given, or a date given with dhcsNotified false.
- Projected receipts of zero: "3 percent higher" than zero is not meaningful.
-/

/-!
## Points a checker marked as unclear or missing

- when both (a) and (b) occur, the code takes the earlier resulting date ('delayed until either ... occur'); fair reading.
- under (b), a notification after 2024-12-17 gives an effective date of 2025-01-01, which can come before the notification itself. That is what 'the earlier of January 1, 2025, or 15 days after' literally says.
- the P03-P05 definition of agency cash receipts (102 Report net collections, excluding Part 10.4 elective tax payments, plus sales and use tax) is left to the input numbers. A projected value of 0 makes the 3% test trivially true.
- dhcsNotified true with no date gives none (no effective date), though the section would set some date; the facts are incomplete there.
-/

namespace CaliforniaLaw.LAB.S1182_16

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat
  /-- Month 1-12. -/
  month : Nat
  /-- Day of month. -/
  day : Nat
  deriving DecidableEq, Repr

/-- Facts about the delayed minimum wage increases (the ones listed in P01). -/
structure Case where
  /-- The Director of Finance notified the Joint Legislative Budget Committee, on or before October 15, 2024, of a determination about cash receipts (P02). -/
  dofNotifiedByOct15 : Bool := false
  /-- Agency cash receipts actually determined for July 1 - Sept 30, 2024, in cents (P02, P03-P05). -/
  actualReceiptsCents : Nat := 0
  /-- Agency cash receipts projected when the 2024 Budget Act was enacted for the same period, in cents (P02). -/
  projectedReceiptsCents : Nat := 0
  /-- The Department of Health Care Services notified the Joint Legislative Budget Committee that it initiated the data retrieval described in P06. -/
  dhcsNotified : Bool := false
  /-- Date of the DHCS notification, if any (P06). -/
  dhcsNotifyDate : Option Date := none
  deriving DecidableEq, Repr

def isLeapYear (y : Nat) : Bool :=
  y % 4 == 0 && (y % 100 != 0 || y % 400 == 0)

def daysInMonth (y m : Nat) : Nat :=
  if m == 2 then (if isLeapYear y then 29 else 28)
  else if m == 4 || m == 6 || m == 9 || m == 11 then 30
  else 31

def nextDay (d : Date) : Date :=
  if d.day < daysInMonth d.year d.month then { d with day := d.day + 1 }
  else if d.month < 12 then { year := d.year, month := d.month + 1, day := 1 }
  else { year := d.year + 1, month := 1, day := 1 }

def addDays (d : Date) : Nat → Date
  | 0 => d
  | n + 1 => addDays (nextDay d) n

def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year) ||
    (a.year == b.year && (decide (a.month < b.month) || (a.month == b.month && decide (a.day ≤ b.day))))

def earlierDate (a b : Date) : Date :=
  if dateLe a b then a else b

-- "(a)(1) If, on or before October 15, 2024, the Director of Finance notifies the Joint Legislative Budget Committee that ... agency cash receipts ... are at least 3 percent higher than the agency cash receipts projected ... shall be effective October 15, 2024."
-- "At least 3 percent higher" is actual * 100 >= projected * 103.
def conditionA (c : Case) : Option Date :=
  if c.dofNotifiedByOct15 && decide (c.projectedReceiptsCents * 103 ≤ c.actualReceiptsCents * 100)
  then some { year := 2024, month := 10, day := 15 } else none

-- "(b) ... shall be effective the earlier of January 1, 2025, or 15 days after the date of the State Department of Health Care Service's notification"
-- If notified but no date is given, the date cannot be computed: none (see questions).
def conditionB (c : Case) : Option Date :=
  if c.dhcsNotified then
    match c.dhcsNotifyDate with
    | some d => some (earlierDate { year := 2025, month := 1, day := 1 } (addDays d 15))
    | none => none
  else none

/-- The date the delayed minimum wage increases take effect: October 15, 2024 if the (a) condition is met; the earlier of January 1, 2025 or 15 days after the DHCS notification if (b) is met; if both are met, the earlier resulting date; none if neither has occurred. Does NOT cover the wage amounts. -/
-- "shall be delayed until either subdivision (a) or (b) occur" -- if both occur, the earlier date is taken.
def effectiveDate (c : Case) : Option Date :=
  match conditionA c, conditionB c with
  | some x, some y => some (earlierDate x y)
  | some x, none => some x
  | none, some y => some y
  | none, none => none

#guard effectiveDate {} == none
#guard effectiveDate { dofNotifiedByOct15 := true, projectedReceiptsCents := 10000, actualReceiptsCents := 10300 } == some { year := 2024, month := 10, day := 15 }
#guard effectiveDate { dofNotifiedByOct15 := true, projectedReceiptsCents := 10000, actualReceiptsCents := 10299 } == none
#guard effectiveDate { dofNotifiedByOct15 := false, projectedReceiptsCents := 10000, actualReceiptsCents := 20000 } == none
#guard effectiveDate { dhcsNotified := true, dhcsNotifyDate := some { year := 2024, month := 12, day := 10 } } == some { year := 2024, month := 12, day := 25 }
#guard effectiveDate { dhcsNotified := true, dhcsNotifyDate := some { year := 2024, month := 12, day := 17 } } == some { year := 2025, month := 1, day := 1 }
#guard effectiveDate { dhcsNotified := true, dhcsNotifyDate := some { year := 2024, month := 12, day := 16 } } == some { year := 2024, month := 12, day := 31 }
#guard effectiveDate { dhcsNotified := true, dhcsNotifyDate := some { year := 2024, month := 12, day := 20 } } == some { year := 2025, month := 1, day := 1 }
#guard effectiveDate { dhcsNotified := true, dhcsNotifyDate := some { year := 2024, month := 9, day := 1 }, dofNotifiedByOct15 := true, projectedReceiptsCents := 100, actualReceiptsCents := 103 } == some { year := 2024, month := 9, day := 16 }
#guard effectiveDate { dhcsNotified := true, dhcsNotifyDate := some { year := 2024, month := 11, day := 20 }, dofNotifiedByOct15 := true, projectedReceiptsCents := 100, actualReceiptsCents := 103 } == some { year := 2024, month := 10, day := 15 }
#guard effectiveDate { dhcsNotified := true } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing happened (P01): delayed until (a) or (b)
#guard (effectiveDate {} == (none : Option Date))

-- exactly 3 percent higher (P02): at least 3 percent
#guard (effectiveDate {dofNotifiedByOct15 := true, actualReceiptsCents := 10300, projectedReceiptsCents := 10000} == (some ⟨2024, 10, 15⟩ : Option Date))

-- just under 3 percent (P02): below 3 percent
#guard (effectiveDate {dofNotifiedByOct15 := true, actualReceiptsCents := 10299, projectedReceiptsCents := 10000} == (none : Option Date))

-- just over 3 percent (P02): over 3 percent
#guard (effectiveDate {dofNotifiedByOct15 := true, actualReceiptsCents := 10301, projectedReceiptsCents := 10000} == (some ⟨2024, 10, 15⟩ : Option Date))

-- receipts high but no notice (P02): notice required
#guard (effectiveDate {actualReceiptsCents := 20000, projectedReceiptsCents := 10000} == (none : Option Date))

-- receipts lower than projected (P02): not higher
#guard (effectiveDate {dofNotifiedByOct15 := true, actualReceiptsCents := 9000, projectedReceiptsCents := 10000} == (none : Option Date))

-- DHCS Nov 1 (P06): 15 days after, before Jan 1
#guard (effectiveDate {dhcsNotified := true, dhcsNotifyDate := some ⟨2024, 11, 1⟩} == (some ⟨2024, 11, 16⟩ : Option Date))

-- DHCS Oct 25 crosses month (P06): Oct has 31 days
#guard (effectiveDate {dhcsNotified := true, dhcsNotifyDate := some ⟨2024, 10, 25⟩} == (some ⟨2024, 11, 9⟩ : Option Date))

-- DHCS Sep 16 crosses month (P06): Sep has 30 days
#guard (effectiveDate {dhcsNotified := true, dhcsNotifyDate := some ⟨2024, 9, 16⟩} == (some ⟨2024, 10, 1⟩ : Option Date))

-- DHCS Dec 16 (P06): one day before Jan 1
#guard (effectiveDate {dhcsNotified := true, dhcsNotifyDate := some ⟨2024, 12, 16⟩} == (some ⟨2024, 12, 31⟩ : Option Date))

-- DHCS Dec 17 (P06): both give Jan 1
#guard (effectiveDate {dhcsNotified := true, dhcsNotifyDate := some ⟨2024, 12, 17⟩} == (some ⟨2025, 1, 1⟩ : Option Date))

-- DHCS Dec 18 (P06): Jan 1 is earlier than Jan 2
#guard (effectiveDate {dhcsNotified := true, dhcsNotifyDate := some ⟨2024, 12, 18⟩} == (some ⟨2025, 1, 1⟩ : Option Date))

-- DHCS Dec 25 (P06): Jan 1 earlier
#guard (effectiveDate {dhcsNotified := true, dhcsNotifyDate := some ⟨2024, 12, 25⟩} == (some ⟨2025, 1, 1⟩ : Option Date))

-- both, DHCS Oct 1 (P02 P06): Oct 15 earlier than Oct 16
#guard (effectiveDate {dofNotifiedByOct15 := true, actualReceiptsCents := 10300, projectedReceiptsCents := 10000, dhcsNotified := true, dhcsNotifyDate := some ⟨2024, 10, 1⟩} == (some ⟨2024, 10, 15⟩ : Option Date))

-- both, DHCS Sep 20 (P02 P06): Oct 5 earlier than Oct 15
#guard (effectiveDate {dofNotifiedByOct15 := true, actualReceiptsCents := 10300, projectedReceiptsCents := 10000, dhcsNotified := true, dhcsNotifyDate := some ⟨2024, 9, 20⟩} == (some ⟨2024, 10, 5⟩ : Option Date))

-- both, DHCS Sep 30 (P02 P06): both Oct 15
#guard (effectiveDate {dofNotifiedByOct15 := true, actualReceiptsCents := 10300, projectedReceiptsCents := 10000, dhcsNotified := true, dhcsNotifyDate := some ⟨2024, 9, 30⟩} == (some ⟨2024, 10, 15⟩ : Option Date))

-- both, DHCS Dec 20 (P02 P06): Oct 15 earliest
#guard (effectiveDate {dofNotifiedByOct15 := true, actualReceiptsCents := 10300, projectedReceiptsCents := 10000, dhcsNotified := true, dhcsNotifyDate := some ⟨2024, 12, 20⟩} == (some ⟨2024, 10, 15⟩ : Option Date))

-- (a) fails, DHCS Nov 1 (P02 P06): only (b) met
#guard (effectiveDate {dofNotifiedByOct15 := true, actualReceiptsCents := 10299, projectedReceiptsCents := 10000, dhcsNotified := true, dhcsNotifyDate := some ⟨2024, 11, 1⟩} == (some ⟨2024, 11, 16⟩ : Option Date))

end CaliforniaLaw.LAB.S1182_16
