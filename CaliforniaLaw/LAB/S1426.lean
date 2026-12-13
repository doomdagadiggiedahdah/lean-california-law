/-!
# Labor Code § 1426

Status: **passed**

## The law

Stats. 2016, Ch. 373, Sec. 1 (AB 1978, 2015-16 session). In force from 2017-01-01.

**P01** At least 60 days prior to the expiration of each registrant’s registration, the Division of Labor Standards Enforcement shall send a renewal notice to the last known address of the registrant.

**P02** However, omission of the Division of Labor Standards Enforcement to provide the renewal notice in accordance with this section shall not excuse a registrant from making timely application for renewal of registration, shall not be a defense in any action or proceeding involving failure to renew registration, and shall not subject the Division of Labor Standards Enforcement to any legal liability.
-/

/-!
## Points a checker marked as unclear or missing

- daysBeforeExpiration is a Nat, so a notice sent after expiration cannot be expressed directly. Any such notice would still be non-compliant (fewer than 60 days), so no answer changes.
- P02 gives three separate consequences (no excuse, no defense, no Division liability). The code merges them into one constant omissionExcuses = 0. All three are uniformly 'no', so this is faithful.
-/

namespace CaliforniaLaw.LAB.S1426

/-- One registrant's renewal notice (P01, P02). -/
structure Case where
  /-- The Division sent a renewal notice (P01). -/
  noticeSent : Bool := false
  /-- Days before the registration expires that the notice was sent (P01). -/
  daysBeforeExpiration : Nat := 0
  /-- The notice was sent to the registrant's last known address (P01). -/
  sentToLastKnownAddress : Bool := false
  deriving DecidableEq, Repr

/-- Whether the Division complied with the notice duty: sent, at least 60 days before expiration,
    to the last known address (P01). -/
/- "At least 60 days prior to the expiration of each registrant's registration, the Division of Labor Standards Enforcement shall send a renewal notice to the last known address of the registrant." -/
def noticeCompliant (c : Case) : Bool :=
  c.noticeSent && decide (60 ≤ c.daysBeforeExpiration) && c.sentToLastKnownAddress

/-- Whether a missing or defective notice excuses the registrant from timely renewal, or is a
    defense, or creates Division liability (P02). 1 if it does, 0 if not. -/
/- "omission of the Division ... to provide the renewal notice in accordance with this section shall not excuse a registrant from making timely application for renewal of registration, shall not be a defense in any action or proceeding involving failure to renew registration, and shall not subject the Division ... to any legal liability."
   Always 0, whatever the facts. -/
def omissionExcuses (c : Case) : Nat := 0

#guard noticeCompliant { noticeSent := true, daysBeforeExpiration := 60, sentToLastKnownAddress := true }
#guard noticeCompliant { noticeSent := true, daysBeforeExpiration := 61, sentToLastKnownAddress := true }
#guard !noticeCompliant { noticeSent := true, daysBeforeExpiration := 59, sentToLastKnownAddress := true }
#guard !noticeCompliant { noticeSent := false, daysBeforeExpiration := 90, sentToLastKnownAddress := true }
#guard !noticeCompliant { noticeSent := true, daysBeforeExpiration := 90, sentToLastKnownAddress := false }
#guard !noticeCompliant {}
#guard omissionExcuses {} = 0
#guard omissionExcuses { noticeSent := false } = 0
#guard omissionExcuses { noticeSent := true, daysBeforeExpiration := 10, sentToLastKnownAddress := false } = 0
#guard omissionExcuses { noticeSent := true, daysBeforeExpiration := 60, sentToLastKnownAddress := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly 60 days (P01): at least 60 days
#guard (noticeCompliant {noticeSent := true, daysBeforeExpiration := 60, sentToLastKnownAddress := true} == true)

-- 59 days (P01): less than 60 days
#guard (noticeCompliant {noticeSent := true, daysBeforeExpiration := 59, sentToLastKnownAddress := true} == false)

-- 61 days (P01): more than 60 days
#guard (noticeCompliant {noticeSent := true, daysBeforeExpiration := 61, sentToLastKnownAddress := true} == true)

-- 90 days (P01): more than 60 days
#guard (noticeCompliant {noticeSent := true, daysBeforeExpiration := 90, sentToLastKnownAddress := true} == true)

-- wrong address (P01): must go to last known address
#guard (noticeCompliant {noticeSent := true, daysBeforeExpiration := 90, sentToLastKnownAddress := false} == false)

-- not sent (P01): notice must be sent
#guard (noticeCompliant {noticeSent := false, daysBeforeExpiration := 90, sentToLastKnownAddress := true} == false)

-- nothing (P01): not sent
#guard (noticeCompliant {} == false)

-- omission does not excuse (P02): omission shall not excuse or be defense
#guard (omissionExcuses {} == 0)

-- late notice does not excuse (P02): omission to provide notice in accordance does not excuse
#guard (omissionExcuses {noticeSent := true, daysBeforeExpiration := 10, sentToLastKnownAddress := true} == 0)

-- wrong address does not excuse (P02): no defense, no liability
#guard (omissionExcuses {noticeSent := true, daysBeforeExpiration := 59, sentToLastKnownAddress := false} == 0)

-- compliant notice (P02): nothing to excuse
#guard (omissionExcuses {noticeSent := true, daysBeforeExpiration := 60, sentToLastKnownAddress := true} == 0)

-- 0 days before expiration (P01): less than 60 days
#guard (noticeCompliant {noticeSent := true, daysBeforeExpiration := 0, sentToLastKnownAddress := true} == false)

-- 59 days and wrong address (P01): both conditions fail
#guard (noticeCompliant {noticeSent := true, daysBeforeExpiration := 59, sentToLastKnownAddress := false} == false)

-- not sent at all, no excuse (P02): omission shall not excuse
#guard (omissionExcuses {noticeSent := false, daysBeforeExpiration := 0, sentToLastKnownAddress := false} == 0)

end CaliforniaLaw.LAB.S1426
