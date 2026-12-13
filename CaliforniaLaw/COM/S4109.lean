/-!
# Commercial Code § 4109

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 15 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) Unless otherwise instructed, a collecting bank in a good faith effort to secure payment of a specific item drawn on a payor other than a bank, and with or without the approval of any person involved, may waive, modify, or extend time limits imposed or permitted by this code for a period not exceeding two additional banking days without discharge of drawers or indorsers or liability to its transferor or a prior party.

**P02** (b) Delay by a collecting bank or payor bank
beyond time limits prescribed or permitted by this code or by instructions is excused if (1) the delay is caused by interruption of communication or computer facilities, suspension of payments by another bank, war, emergency conditions, failure of equipment, or other circumstances beyond the control of the bank, and (2) the bank exercises such diligence as the circumstances require.
-/

/-!
## Choices made where the text is open

- "Not exceeding two additional banking days": I read this as a total cap of 2 days for the item, using the single extension figure in the header. Is it per extension or in total?
- Delay is treated as excused only if there is a delay at all. When there is no delay, delayExcused returns false. Is that the wanted result?
- delayExcused when there was no delay (delayed = false): the section says nothing about whether a non-existent delay counts as "excused".
- extensionPermitted with 0 extension days: it's unclear whether that counts as an extension at all.
-/

/-!
## Points a checker marked as unclear or missing

- Whether the delaying bank is a collecting or payor bank is not modeled for P02. Both are covered, so this does not change the result.
-/

namespace CaliforniaLaw.COM.S4109

/-- Facts about a collecting bank's extension or delay (P01-P02). -/
structure Case where
  /-- The item is drawn on a payor other than a bank (P01). -/
  drawnOnNonBank : Bool := false
  /-- The collecting bank acts in a good faith effort to secure payment of a specific item (P01). -/
  goodFaithEffort : Bool := false
  /-- The bank was otherwise instructed not to waive, modify or extend (P01). -/
  instructedOtherwise : Bool := false
  /-- Additional banking days by which the bank extends or modifies the time limits (P01). -/
  extensionBankingDays : Nat := 0
  /-- A bank (collecting or payor) delayed beyond the time limits of the code or instructions (P02). -/
  delayed : Bool := false
  /-- The delay was caused by interruption of communication or computer facilities, suspension of payments by another bank, war, emergency conditions, equipment failure, or other circumstances beyond the bank's control (P02). -/
  causeBeyondControl : Bool := false
  /-- The bank exercised such diligence as the circumstances required (P02). -/
  exercisedDiligence : Bool := false
  deriving DecidableEq, Repr

/-- Whether the collecting bank may extend the time limits as described, without
discharging drawers or indorsers or incurring liability to transferor or prior party (P01). -/
/- "Unless otherwise instructed, a collecting bank in a good faith effort to secure payment of a
   specific item drawn on a payor other than a bank ... may waive, modify, or extend time limits
   ... for a period not exceeding two additional banking days". Exactly 2 days is allowed.
   Approval of any person is not required ("with or without the approval"). -/
def extensionPermitted (c : Case) : Bool :=
  c.drawnOnNonBank && c.goodFaithEffort && !c.instructedOtherwise &&
  decide (c.extensionBankingDays ≤ 2)

/-- Whether the bank's delay is excused (P02). Does NOT cover consequences of unexcused delay. -/
/- "Delay ... is excused if (1) the delay is caused by [circumstances beyond the control of the
   bank], and (2) the bank exercises such diligence as the circumstances require." Both needed. -/
def delayExcused (c : Case) : Bool :=
  c.delayed && c.causeBeyondControl && c.exercisedDiligence

def ok : Case := { drawnOnNonBank := true, goodFaithEffort := true, extensionBankingDays := 2 }

#guard extensionPermitted ok == true
#guard extensionPermitted { ok with extensionBankingDays := 3 } == false
#guard extensionPermitted { ok with extensionBankingDays := 1 } == true
#guard extensionPermitted { ok with extensionBankingDays := 0 } == true
#guard extensionPermitted { ok with drawnOnNonBank := false } == false
#guard extensionPermitted { ok with goodFaithEffort := false } == false
#guard extensionPermitted { ok with instructedOtherwise := true } == false
#guard delayExcused { delayed := true, causeBeyondControl := true, exercisedDiligence := true } == true
#guard delayExcused { delayed := true, causeBeyondControl := true, exercisedDiligence := false } == false
#guard delayExcused { delayed := true, causeBeyondControl := false, exercisedDiligence := true } == false
#guard delayExcused { delayed := false, causeBeyondControl := true, exercisedDiligence := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- extend 2 days (P01): not exceeding two additional banking days
#guard (extensionPermitted {drawnOnNonBank := true, goodFaithEffort := true, extensionBankingDays := 2} == true)

-- extend 1 day (P01): under two days
#guard (extensionPermitted {drawnOnNonBank := true, goodFaithEffort := true, extensionBankingDays := 1} == true)

-- extend 3 days (P01): exceeds two days
#guard (extensionPermitted {drawnOnNonBank := true, goodFaithEffort := true, extensionBankingDays := 3} == false)

-- extend 10 days (P01): exceeds two days
#guard (extensionPermitted {drawnOnNonBank := true, goodFaithEffort := true, extensionBankingDays := 10} == false)

-- instructed otherwise (P01): unless otherwise instructed
#guard (extensionPermitted {drawnOnNonBank := true, goodFaithEffort := true, instructedOtherwise := true, extensionBankingDays := 1} == false)

-- drawn on a bank (P01): only items drawn on payor other than a bank
#guard (extensionPermitted {drawnOnNonBank := false, goodFaithEffort := true, extensionBankingDays := 1} == false)

-- no good faith (P01): requires good faith effort
#guard (extensionPermitted {drawnOnNonBank := true, goodFaithEffort := false, extensionBankingDays := 1} == false)

-- instructed otherwise and 3 days (P01): both bar it
#guard (extensionPermitted {drawnOnNonBank := true, goodFaithEffort := true, instructedOtherwise := true, extensionBankingDays := 3} == false)

-- delay excused (P02): both (1) and (2) met
#guard (delayExcused {delayed := true, causeBeyondControl := true, exercisedDiligence := true} == true)

-- delay no diligence (P02): (2) required
#guard (delayExcused {delayed := true, causeBeyondControl := true, exercisedDiligence := false} == false)

-- delay cause within control (P02): (1) required
#guard (delayExcused {delayed := true, causeBeyondControl := false, exercisedDiligence := true} == false)

-- delay neither (P02): neither met
#guard (delayExcused {delayed := true, causeBeyondControl := false, exercisedDiligence := false} == false)

-- delay excused, drawn on bank (P02): P02 applies to any collecting or payor bank delay
#guard (delayExcused {delayed := true, causeBeyondControl := true, exercisedDiligence := true, drawnOnNonBank := false} == true)

end CaliforniaLaw.COM.S4109
