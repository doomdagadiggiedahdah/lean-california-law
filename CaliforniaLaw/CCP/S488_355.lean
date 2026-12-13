/-!
# Code of Civil Procedure § 488.355

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 50. In force from 1983-07-01.

**P01** (a) To attach personal property in the custody of a levying officer, the plaintiff or levying officer shall comply with subdivision (a) of Section 700.050.

**P02** (b) The levying officer having custody of the property shall comply with the writs in the order they are received and is not subject to the provisions of Article 4 (commencing with Section 488.600).
-/

/-!
## Choices made where the text is open

- The exemption from Article 4 (Sections 488.600 and following) in P02 is not modelled, since the header has no fact for it.
- Receipt-time ties are broken by list order, as the header states. The law does not say how to break them.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says nothing about writs received at the same time. The code breaks ties by list order.
-/

namespace CaliforniaLaw.CCP.S488_355

/-- One writ held by a levying officer against personal property in the officer's custody (CCP 488.355). -/
structure Writ where
  /-- When the levying officer received this writ, in minutes since any fixed common starting point (P02). Earlier means received first. -/
  receivedAtMinutes : Nat := 0
  deriving DecidableEq, Repr

/-- Facts about writs against personal property in a levying officer's custody. -/
structure Case where
  /-- All writs held by the levying officer for the property, in the order they are listed (ties in receipt time are broken by list order) (P02). -/
  writs : List Writ := []
  /-- Zero-based index in `writs` of the writ being asked about (P02). -/
  target : Nat := 0
  deriving DecidableEq, Repr

/-- Number of writs that come before the target writ (index `t`, receipt time `tm`): earlier receipt, or same time and earlier in the list. -/
def countBefore (ws : List Writ) (t : Nat) (tm : Nat) : Nat :=
  (List.range ws.length).foldl
    (fun acc i =>
      match ws[i]? with
      | some w =>
        if w.receivedAtMinutes < tm || (w.receivedAtMinutes == tm && i < t) then acc + 1 else acc
      | none => acc) 0

/-- The 1-based position in which the levying officer must comply with the target writ, ordering writs by time received (P02). Returns 0 if the target index is not in the list. Does NOT cover the compliance steps of Section 700.050 (P01). -/
-- "The levying officer having custody of the property shall comply with the writs in the order
-- they are received"
-- Ties in receipt time are broken by list order (as the header says).
def complianceOrder (c : Case) : Nat :=
  match c.writs[c.target]? with
  | some w => countBefore c.writs c.target w.receivedAtMinutes + 1
  | none => 0

#guard complianceOrder { } = 0
#guard complianceOrder { writs := [{ receivedAtMinutes := 5 }], target := 0 } = 1
#guard complianceOrder { writs := [{ receivedAtMinutes := 5 }], target := 1 } = 0
#guard complianceOrder { writs := [{ receivedAtMinutes := 5 }, { receivedAtMinutes := 3 }], target := 0 } = 2
#guard complianceOrder { writs := [{ receivedAtMinutes := 5 }, { receivedAtMinutes := 3 }], target := 1 } = 1
#guard complianceOrder { writs := [{ receivedAtMinutes := 4 }, { receivedAtMinutes := 4 }], target := 0 } = 1
#guard complianceOrder { writs := [{ receivedAtMinutes := 4 }, { receivedAtMinutes := 4 }], target := 1 } = 2
#guard complianceOrder { writs := [{ receivedAtMinutes := 4 }, { receivedAtMinutes := 3 }, { receivedAtMinutes := 4 }], target := 2 } = 3
#guard complianceOrder { writs := [{ receivedAtMinutes := 1 }, { receivedAtMinutes := 2 }], target := 1 } = 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- empty list (P02): target not in list
#guard (complianceOrder {} == 0)

-- single writ (P02): only writ is first
#guard (complianceOrder {writs := [{receivedAtMinutes := 500}], target := 0} == 1)

-- single writ, index out of range (P02): index 1 not in list of length 1
#guard (complianceOrder {writs := [{receivedAtMinutes := 500}], target := 1} == 0)

-- middle-received first in list (P02): 50 then 100 then 200
#guard (complianceOrder {writs := [{receivedAtMinutes := 100}, {receivedAtMinutes := 50}, {receivedAtMinutes := 200}], target := 0} == 2)

-- earliest received (P02): received first
#guard (complianceOrder {writs := [{receivedAtMinutes := 100}, {receivedAtMinutes := 50}, {receivedAtMinutes := 200}], target := 1} == 1)

-- latest received (P02): received last
#guard (complianceOrder {writs := [{receivedAtMinutes := 100}, {receivedAtMinutes := 50}, {receivedAtMinutes := 200}], target := 2} == 3)

-- out of range on three (P02): not in list
#guard (complianceOrder {writs := [{receivedAtMinutes := 100}, {receivedAtMinutes := 50}, {receivedAtMinutes := 200}], target := 3} == 0)

-- tie, first listed (P02): ties broken by list order
#guard (complianceOrder {writs := [{receivedAtMinutes := 50}, {receivedAtMinutes := 50}], target := 0} == 1)

-- tie, second listed (P02): ties broken by list order
#guard (complianceOrder {writs := [{receivedAtMinutes := 50}, {receivedAtMinutes := 50}], target := 1} == 2)

-- tie with later writ in between (P02): order: idx0(10), idx2(10), idx1(20)
#guard (complianceOrder {writs := [{receivedAtMinutes := 10}, {receivedAtMinutes := 20}, {receivedAtMinutes := 10}], target := 2} == 2)

-- later writ after ties (P02): 20 is after both 10s
#guard (complianceOrder {writs := [{receivedAtMinutes := 10}, {receivedAtMinutes := 20}, {receivedAtMinutes := 10}], target := 1} == 3)

-- one minute apart reversed list (P02): 301 received after 300
#guard (complianceOrder {writs := [{receivedAtMinutes := 301}, {receivedAtMinutes := 300}], target := 0} == 2)

-- received at zero (P02): order 0,5,6,7
#guard (complianceOrder {writs := [{receivedAtMinutes := 5}, {receivedAtMinutes := 7}, {receivedAtMinutes := 0}, {receivedAtMinutes := 6}], target := 3} == 3)

end CaliforniaLaw.CCP.S488_355
