/-!
# Labor Code § 219

Status: **passed**

## The law

Stats. 2002, Ch. 40, Sec. 8 (AB 1684, 2001-02 session). In force from 2002-05-16.

**P01** (a) Nothing in this article shall in any way limit or prohibit the payment of wages at more frequent intervals, or in greater amounts, or in full when or before due, but no provision of this article can in any way be contravened or set aside by a private agreement, whether written, oral, or implied.

**P02** (b) The state employer does not violate this section by authorizing employees who quit, or are discharged from, their employment with the state to take payment for any unused or accumulated vacation, annual leave, holiday leave, sick leave to which the employee is otherwise entitled due to a disability retirement, or time off to which the employee is entitled by reason of previous overtime work where compensating time off was given by the appointing power, as provided in Section 201 or 202.
-/

/-!
## Choices made where the text is open

- Does "as provided in Section 201 or 202" apply to every listed payout, or only to the last item (overtime time off)? Read as applying to all.
- Does "where compensating time off was given by the appointing power" apply only to overtime time off? Read that way.
- Does "to which the employee is otherwise entitled due to a disability retirement" apply only to sick leave? Read that way.
- Whether "as provided in Section 201 or 202" is a condition on every listed payout or only describes the quit/discharge payment, so cases with asProvidedIn201Or202 = false are left out.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'as provided in Section 201 or 202' could modify only the last item (overtime time off), or every payout type. The code requires it for all of them, which is a fair reading.
- P02 'to which the employee is otherwise entitled due to a disability retirement' is attached only to sick leave. Grammatically it could also reach the earlier items, but limiting it to sick leave is the natural reading.
- P01 (private agreements cannot set aside the article; paying more often or more is allowed) is not modelled. No function asks about it, so no answer changes.
-/

namespace CaliforniaLaw.LAB.S219

/-- Kind of payment made to a departing employee. -/
inductive Payout where
  /-- Unused or accumulated vacation (P02). -/
  | vacation
  /-- Unused or accumulated annual leave (P02). -/
  | annualLeave
  /-- Unused or accumulated holiday leave (P02). -/
  | holidayLeave
  /-- Unused or accumulated sick leave (P02). -/
  | sickLeave
  /-- Time off earned by previous overtime work (P02). -/
  | overtimeTimeOff
  /-- Any other payment. -/
  | other
  deriving DecidableEq, Repr

structure Case where
  /-- The employer is the state (P02). -/
  employerIsState : Bool := false
  /-- The employee quit or was discharged from state employment (P02). -/
  quitOrDischarged : Bool := false
  /-- What the state employer authorizes the employee to take payment for (P02). -/
  payout : Payout := Payout.other
  /-- For sick leave: the employee is otherwise entitled to it due to a disability retirement (P02). -/
  sickLeaveEntitledByDisabilityRetirement : Bool := false
  /-- For overtime time off: compensating time off was given by the appointing power (P02). -/
  compensatingTimeOffGiven : Bool := false
  /-- The payment is as provided in Section 201 or 202 (P02). -/
  asProvidedIn201Or202 : Bool := false
  deriving DecidableEq, Repr

/-- Whether the state employer's authorization of this payout is safe from violating section 219 under subdivision (b)
(P02). `true` means the exception protects it. Does NOT cover whether the payout violates other laws, or private agreements
setting aside the article (never effective, P01). -/
-- "The state employer does not violate this section by authorizing employees who quit, or are discharged from,
-- their employment with the state to take payment for any unused or accumulated vacation, annual leave, holiday
-- leave, sick leave to which the employee is otherwise entitled due to a disability retirement, or time off to
-- which the employee is entitled by reason of previous overtime work where compensating time off was given by the
-- appointing power, as provided in Section 201 or 202."
-- Reading: "as provided in Section 201 or 202" applies to every kind of payout; the disability-retirement
-- condition attaches only to sick leave; the compensating-time-off condition only to overtime time off.
def payoutExcepted (c : Case) : Bool :=
  c.employerIsState && c.quitOrDischarged && c.asProvidedIn201Or202 &&
  (match c.payout with
   | Payout.vacation => true
   | Payout.annualLeave => true
   | Payout.holidayLeave => true
   | Payout.sickLeave => c.sickLeaveEntitledByDisabilityRetirement
   | Payout.overtimeTimeOff => c.compensatingTimeOffGiven
   | Payout.other => false)

#guard payoutExcepted { employerIsState := true, quitOrDischarged := true, asProvidedIn201Or202 := true, payout := Payout.vacation } == true
#guard payoutExcepted { employerIsState := true, quitOrDischarged := true, asProvidedIn201Or202 := true, payout := Payout.annualLeave } == true
#guard payoutExcepted { employerIsState := true, quitOrDischarged := true, asProvidedIn201Or202 := true, payout := Payout.holidayLeave } == true
#guard payoutExcepted { employerIsState := true, quitOrDischarged := true, asProvidedIn201Or202 := true, payout := Payout.sickLeave } == false
#guard payoutExcepted { employerIsState := true, quitOrDischarged := true, asProvidedIn201Or202 := true, payout := Payout.sickLeave, sickLeaveEntitledByDisabilityRetirement := true } == true
#guard payoutExcepted { employerIsState := true, quitOrDischarged := true, asProvidedIn201Or202 := true, payout := Payout.overtimeTimeOff } == false
#guard payoutExcepted { employerIsState := true, quitOrDischarged := true, asProvidedIn201Or202 := true, payout := Payout.overtimeTimeOff, compensatingTimeOffGiven := true } == true
#guard payoutExcepted { employerIsState := true, quitOrDischarged := true, asProvidedIn201Or202 := true, payout := Payout.other } == false
#guard payoutExcepted { quitOrDischarged := true, asProvidedIn201Or202 := true, payout := Payout.vacation } == false
#guard payoutExcepted { employerIsState := true, asProvidedIn201Or202 := true, payout := Payout.vacation } == false
#guard payoutExcepted { employerIsState := true, quitOrDischarged := true, payout := Payout.vacation } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- vacation (P02): listed
#guard (payoutExcepted { employerIsState := true, quitOrDischarged := true, payout := Payout.vacation, asProvidedIn201Or202 := true } == true)

-- annual leave (P02): listed
#guard (payoutExcepted { employerIsState := true, quitOrDischarged := true, payout := Payout.annualLeave, asProvidedIn201Or202 := true } == true)

-- holiday leave (P02): listed
#guard (payoutExcepted { employerIsState := true, quitOrDischarged := true, payout := Payout.holidayLeave, asProvidedIn201Or202 := true } == true)

-- sick leave with disability retirement (P02): sick leave entitled due to disability retirement
#guard (payoutExcepted { employerIsState := true, quitOrDischarged := true, payout := Payout.sickLeave, sickLeaveEntitledByDisabilityRetirement := true, asProvidedIn201Or202 := true } == true)

-- sick leave without disability retirement (P02): sick leave only if due to disability retirement
#guard (payoutExcepted { employerIsState := true, quitOrDischarged := true, payout := Payout.sickLeave, asProvidedIn201Or202 := true } == false)

-- overtime time off with compensating time given (P02): listed with its condition
#guard (payoutExcepted { employerIsState := true, quitOrDischarged := true, payout := Payout.overtimeTimeOff, compensatingTimeOffGiven := true, asProvidedIn201Or202 := true } == true)

-- overtime time off without compensating time (P02): requires compensating time off given by appointing power
#guard (payoutExcepted { employerIsState := true, quitOrDischarged := true, payout := Payout.overtimeTimeOff, asProvidedIn201Or202 := true } == false)

-- other payout (P02): not listed
#guard (payoutExcepted { employerIsState := true, quitOrDischarged := true, payout := Payout.other, asProvidedIn201Or202 := true } == false)

-- vacation, not state employer (P02): only the state employer
#guard (payoutExcepted { quitOrDischarged := true, payout := Payout.vacation, asProvidedIn201Or202 := true } == false)

-- vacation, still employed (P02): employees who quit or are discharged
#guard (payoutExcepted { employerIsState := true, payout := Payout.vacation, asProvidedIn201Or202 := true } == false)

-- sick leave with disability, not state (P02): only the state employer
#guard (payoutExcepted { quitOrDischarged := true, payout := Payout.sickLeave, sickLeaveEntitledByDisabilityRetirement := true, asProvidedIn201Or202 := true } == false)

-- overtime with comp, not quit (P02): must quit or be discharged
#guard (payoutExcepted { employerIsState := true, payout := Payout.overtimeTimeOff, compensatingTimeOffGiven := true, asProvidedIn201Or202 := true } == false)

-- holiday leave, unrelated flags off (P02): sick/overtime conditions do not apply to holiday leave
#guard (payoutExcepted { employerIsState := true, quitOrDischarged := true, payout := Payout.holidayLeave, sickLeaveEntitledByDisabilityRetirement := false, compensatingTimeOffGiven := false, asProvidedIn201Or202 := true } == true)

-- other payout with all flags (P02): not listed
#guard (payoutExcepted { employerIsState := true, quitOrDischarged := true, payout := Payout.other, sickLeaveEntitledByDisabilityRetirement := true, compensatingTimeOffGiven := true, asProvidedIn201Or202 := true } == false)

end CaliforniaLaw.LAB.S219
