/-!
# Commercial Code § 4110

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 16 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) “Agreement for electronic presentment” means an agreement, clearing house rule, or Federal Reserve regulation or operating circular, providing that presentment of an item may be made by transmission of an image of an item or information describing the item (“presentment notice”) rather than delivery of the item itself.

**P02** The agreement may provide for procedures governing retention, presentment, payment, dishonor, and other matters concerning items subject to the agreement.

**P03** (b) Presentment of an item pursuant to an agreement for presentment is made when the presentment notice is received.

**P04** (c) If presentment is made by presentment notice, a reference to “item” or “check” in this division means the presentment notice unless the context otherwise indicates.
-/

/-!
## Choices made where the text is open

- P03 says "an agreement for presentment" while P01 defines "agreement for electronic presentment"; I treated them as the same thing.
- If an agreement exists but presentment was by delivery of the item itself, this section gives no presentment time (result `none`).
-/

/-!
## Points a checker marked as unclear or missing

- P02 (the agreement may set procedures) and P04 ('item'/'check' means the presentment notice unless context indicates otherwise) are definitional and not modeled. They do not change the presentment time computed for P03.
-/

namespace CaliforniaLaw.COM.S4110

/-- Facts about presentment of an item by electronic presentment (COM 4110). -/
structure Case where
  /-- P01: true if an agreement, clearing house rule, or Federal Reserve regulation or operating circular provides that presentment may be made by transmitting an image of the item or information describing it (a presentment notice). -/
  hasElectronicPresentmentAgreement : Bool := false
  /-- P03: true if presentment was made by presentment notice rather than delivery of the item. -/
  presentedByNotice : Bool := false
  /-- P03: minute (any consistent clock, in minutes) at which the presentment notice was received; `none` if not received. -/
  noticeReceivedMinute : Option Nat := none
  deriving DecidableEq, Repr

/-- The minute at which presentment is made (P03): the minute the presentment notice is received, if the agreement exists and presentment is by notice; `none` otherwise. Does not cover payment or dishonor deadlines. -/
/- "Presentment of an item pursuant to an agreement for presentment is made when the presentment notice is received." -/
def presentmentMinute (c : Case) : Option Nat :=
  if c.hasElectronicPresentmentAgreement && c.presentedByNotice then c.noticeReceivedMinute else none

#guard presentmentMinute { hasElectronicPresentmentAgreement := true, presentedByNotice := true, noticeReceivedMinute := some 5 } == some 5
#guard presentmentMinute { hasElectronicPresentmentAgreement := true, presentedByNotice := true, noticeReceivedMinute := some 0 } == some 0
#guard presentmentMinute { hasElectronicPresentmentAgreement := true, presentedByNotice := true, noticeReceivedMinute := none } == none
#guard presentmentMinute { presentedByNotice := true, noticeReceivedMinute := some 5 } == none
#guard presentmentMinute { hasElectronicPresentmentAgreement := true, noticeReceivedMinute := some 5 } == none
#guard presentmentMinute {} == none
#guard presentmentMinute { hasElectronicPresentmentAgreement := true, presentedByNotice := true, noticeReceivedMinute := some 1440 } == some 1440
#guard presentmentMinute { noticeReceivedMinute := some 7 } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- agreement, by notice, received 100 (P03): presentment made when notice received
#guard (presentmentMinute {hasElectronicPresentmentAgreement := true, presentedByNotice := true, noticeReceivedMinute := some 100} == some 100)

-- received at minute 0 (P03): receipt time
#guard (presentmentMinute {hasElectronicPresentmentAgreement := true, presentedByNotice := true, noticeReceivedMinute := some 0} == some 0)

-- received at minute 1 (P03): receipt time
#guard (presentmentMinute {hasElectronicPresentmentAgreement := true, presentedByNotice := true, noticeReceivedMinute := some 1} == some 1)

-- received at large minute (P03): receipt time
#guard (presentmentMinute {hasElectronicPresentmentAgreement := true, presentedByNotice := true, noticeReceivedMinute := some 525600} == some 525600)

-- not received (P03): presentment not made until received
#guard (presentmentMinute {hasElectronicPresentmentAgreement := true, presentedByNotice := true, noticeReceivedMinute := none} == (none : Option Nat))

-- no agreement (P01 P03): rule applies only under an agreement
#guard (presentmentMinute {hasElectronicPresentmentAgreement := false, presentedByNotice := true, noticeReceivedMinute := some 100} == (none : Option Nat))

-- delivered physically (P03): not presentment by notice
#guard (presentmentMinute {hasElectronicPresentmentAgreement := true, presentedByNotice := false, noticeReceivedMinute := some 100} == (none : Option Nat))

-- neither (P01 P03): no agreement, no notice
#guard (presentmentMinute {hasElectronicPresentmentAgreement := false, presentedByNotice := false, noticeReceivedMinute := some 100} == (none : Option Nat))

-- no agreement, not received (P01): none
#guard (presentmentMinute {hasElectronicPresentmentAgreement := false, presentedByNotice := true, noticeReceivedMinute := none} == (none : Option Nat))

-- defaults (P03): nothing set
#guard (presentmentMinute {} == (none : Option Nat))

-- received 59 (P03): receipt time
#guard (decide (presentmentMinute {hasElectronicPresentmentAgreement := true, presentedByNotice := true, noticeReceivedMinute := some 59} = some 59))

-- physical delivery, not received (P03): not by notice
#guard (presentmentMinute {hasElectronicPresentmentAgreement := true, presentedByNotice := false, noticeReceivedMinute := none} == (none : Option Nat))

end CaliforniaLaw.COM.S4110
