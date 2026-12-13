/-!
# Commercial Code § 4202

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 19 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) A collecting bank shall exercise ordinary care in all of the following:

**P02** (1) Presenting an item or sending it for presentment.

**P03** (2) Sending notice of dishonor or nonpayment or returning an item other than a documentary draft to the bank’s transferor after learning that the item has not been paid or accepted, as the case may be.

**P04** (3) Settling for an item when the bank receives final settlement.

**P05** (4) Notifying its transferor of any loss or delay in transit within a reasonable time after discovery thereof.

**P06** (b) A collecting bank exercises ordinary care under subdivision (a) by taking proper action before its midnight deadline following receipt of an item, notice, or settlement.

**P07** Taking proper action within a reasonably longer time may constitute the exercise of ordinary care, but the bank has the burden of establishing
timeliness.

**P08** (c) Subject to paragraph (1) of subdivision (a), a bank is not liable for the insolvency, neglect, misconduct, mistake, or default of another bank or person or for loss or destruction of an item in the possession of others or in transit.
-/

/-!
## Choices made where the text is open

- Is a reasonably longer time (P07) "may constitute" ordinary care or always? Used: constitutes ordinary care only if reasonable and the bank has established timeliness. Whether the time is reasonable is for the court.
- Does the burden of establishing timeliness (P07) also apply to acting before the midnight deadline (P06)? Used: no, only to the longer-time route.
- (c) "Subject to paragraph (1) of subdivision (a)": used that a bank failing ordinary care in presenting loses the protection of (c); failures of (a)(2)-(4) do not remove it.
- What counts as the "midnight deadline" and "proper action" is not defined here (header fields only).
- (a)(2) to (a)(4) duties have no header field and are not modelled; a person may want facts for them.
-/

namespace CaliforniaLaw.COM.S4202

/-- A collecting bank's case about one item. -/
structure Case where
  /-- The bank took proper action before its midnight deadline following receipt of the
  item, notice, or settlement (P06). -/
  actedBeforeMidnightDeadline : Bool := false
  /-- The bank took proper action later than the midnight deadline but within a longer time
  (P07). -/
  actedWithinLongerTime : Bool := false
  /-- That longer time was reasonable (a question for the court, one yes/no) (P07). -/
  longerTimeReasonable : Bool := false
  /-- The bank has established timeliness (burden is on the bank) (P07). -/
  bankEstablishedTimeliness : Bool := false
  /-- The loss comes from the insolvency, neglect, misconduct, mistake, or default of another
  bank or person, or from loss or destruction of an item in others' possession or in
  transit (P08). -/
  lossFromOthersOrTransit : Bool := false
  /-- The bank failed to exercise ordinary care in presenting the item or sending it for
  presentment, subdivision (a)(1) (P02, P08). -/
  failedOrdinaryCareInPresenting : Bool := false
  deriving DecidableEq, Repr

/-- True when the bank is deemed to have exercised ordinary care by timeliness: it acted
before the midnight deadline, or acted within a reasonably longer time and established
timeliness (P06, P07). False means only that timeliness does not show it; does NOT cover
other ways of exercising ordinary care. -/
-- "A collecting bank exercises ordinary care under subdivision (a) by taking proper action
-- before its midnight deadline following receipt of an item, notice, or settlement. Taking
-- proper action within a reasonably longer time may constitute the exercise of ordinary care,
-- but the bank has the burden of establishing timeliness."
-- The burden of establishing timeliness is attached to the longer-time route only.
def ordinaryCareByTimeliness (c : Case) : Bool :=
  c.actedBeforeMidnightDeadline
    || (c.actedWithinLongerTime && c.longerTimeReasonable && c.bankEstablishedTimeliness)

/-- True when the bank is not liable for the loss because it came from another's default or
transit loss, unless the bank failed ordinary care in presenting (P08). Does NOT cover
liability from the bank's own other failures. -/
-- "Subject to paragraph (1) of subdivision (a), a bank is not liable for the insolvency,
-- neglect, misconduct, mistake, or default of another bank or person or for loss or
-- destruction of an item in the possession of others or in transit."
-- Only (a)(1) is carved out, not (a)(2)-(4).
def notLiableForOthers (c : Case) : Bool :=
  c.lossFromOthersOrTransit && !c.failedOrdinaryCareInPresenting

#guard ordinaryCareByTimeliness {} = false
#guard ordinaryCareByTimeliness { actedBeforeMidnightDeadline := true } = true
#guard ordinaryCareByTimeliness { actedWithinLongerTime := true, longerTimeReasonable := true, bankEstablishedTimeliness := true } = true
#guard ordinaryCareByTimeliness { actedWithinLongerTime := true, longerTimeReasonable := true } = false
#guard ordinaryCareByTimeliness { actedWithinLongerTime := true, bankEstablishedTimeliness := true } = false
#guard ordinaryCareByTimeliness { longerTimeReasonable := true, bankEstablishedTimeliness := true } = false
#guard ordinaryCareByTimeliness { actedBeforeMidnightDeadline := true, bankEstablishedTimeliness := false } = true
#guard notLiableForOthers { lossFromOthersOrTransit := true } = true
#guard notLiableForOthers {} = false
#guard notLiableForOthers { lossFromOthersOrTransit := true, failedOrdinaryCareInPresenting := true } = false
#guard notLiableForOthers { failedOrdinaryCareInPresenting := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- acted before midnight deadline (P06): (b) first sentence
#guard (ordinaryCareByTimeliness {actedBeforeMidnightDeadline := true} == true)

-- nothing (P06): no timely action
#guard (ordinaryCareByTimeliness {} == false)

-- longer, reasonable, established (P07): reasonably longer time with burden met
#guard (ordinaryCareByTimeliness {actedWithinLongerTime := true, longerTimeReasonable := true, bankEstablishedTimeliness := true} == true)

-- longer, reasonable, not established (P07): bank bears burden
#guard (ordinaryCareByTimeliness {actedWithinLongerTime := true, longerTimeReasonable := true, bankEstablishedTimeliness := false} == false)

-- longer, unreasonable (P07): must be reasonable
#guard (ordinaryCareByTimeliness {actedWithinLongerTime := true, longerTimeReasonable := false, bankEstablishedTimeliness := true} == false)

-- longer only (P07): not reasonable, not established
#guard (ordinaryCareByTimeliness {actedWithinLongerTime := true} == false)

-- no later action (P07): no action taken
#guard (ordinaryCareByTimeliness {actedWithinLongerTime := false, longerTimeReasonable := true, bankEstablishedTimeliness := true} == false)

-- before deadline, nothing else (P06): no burden needed
#guard (ordinaryCareByTimeliness {actedBeforeMidnightDeadline := true, bankEstablishedTimeliness := false} == true)

-- loss from others, no presenting failure (P08): (c)
#guard (notLiableForOthers {lossFromOthersOrTransit := true} == true)

-- loss from others, failed in presenting (P08): subject to (a)(1)
#guard (notLiableForOthers {lossFromOthersOrTransit := true, failedOrdinaryCareInPresenting := true} == false)

-- loss not from others (P08): (c) does not apply
#guard (notLiableForOthers {lossFromOthersOrTransit := false} == false)

-- default (P08): (c) does not apply
#guard (notLiableForOthers {} == false)

-- presenting failure, no loss from others (P08): (c) does not apply
#guard (notLiableForOthers {failedOrdinaryCareInPresenting := true} == false)

-- loss from others, acted timely (P08): (c)
#guard (notLiableForOthers {lossFromOthersOrTransit := true, actedBeforeMidnightDeadline := true} == true)

end CaliforniaLaw.COM.S4202
