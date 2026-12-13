/-!
# Code of Civil Procedure § 404.6

Status: **passed**

## The law

Stats. 1989, Ch. 1416, Sec. 13 (AB 157, 1989-90 session). In force from 1990-01-01.

**P01** Within 20 days after service upon him or her of a written notice of entry of an order of the court under this chapter, any party may petition the appropriate reviewing court for a writ of mandate to require the court to make such order as the reviewing court finds appropriate.

**P02** The superior court may, for good cause, and prior to the expiration of the initial 20-day period, extend the time for one additional period not to exceed 10 days.
-/

/-!
## Choices made where the text is open

- An extension longer than 10 days is capped at 10 days rather than treated as invalid. Confirm.
- "Within 20 days after service" is read as including day 20 and day 0.
- The facts do not record whether good cause existed; extensionGranted is assumed to mean a valid, timely extension.
- Extension granted for more than 10 days (e.g. 15): unclear whether it is capped at 10 (deadline 30) or invalid entirely (deadline 20).
-/

/-!
## Points a checker marked as unclear or missing

- an extension longer than 10 days is capped at 10 rather than treated as void. The section doesn't say which.
- extensionGranted folds 'for good cause' and 'before the initial 20-day period expires' into one Bool. An extension granted late, or without good cause, can only be entered as extensionGranted := false.
- there is no way to represent a second extension. The model allows only one, which is correct.
-/

namespace CaliforniaLaw.CCP.S404_6

/-- Facts about a petition for a writ of mandate after a coordination order (CCP 404.6). -/
structure Case where
  /-- The superior court extended the time for good cause before the initial 20-day period expired (P02). -/
  extensionGranted : Bool := false
  /-- Days of extension granted, if any; the section caps it at 10 (P02). -/
  extensionDays : Nat := 0
  /-- Days after service of written notice of entry of the order on the party that the petition is filed (P01). -/
  filedDaysAfterService : Nat := 0
  deriving DecidableEq, Repr

/-- Last day, counted in days after service of written notice of entry, on which the petition may be filed: 20 plus any valid extension (at most 10). -/
/- "The superior court may, for good cause, and prior to the expiration of the initial 20-day
   period, extend the time for one additional period not to exceed 10 days."
   Reading: an extension longer than 10 days is capped at 10 (not void). -/
def deadlineDays (c : Case) : Nat :=
  if c.extensionGranted then 20 + Nat.min c.extensionDays 10 else 20

/-- Whether the petition is timely: 1 if filed within the deadline, 0 otherwise. Does NOT cover whether the writ will be granted. -/
/- "Within 20 days after service upon him or her of a written notice of entry of an order ...
   any party may petition the appropriate reviewing court for a writ of mandate" -/
def petitionTimely (c : Case) : Nat :=
  if c.filedDaysAfterService ≤ deadlineDays c then 1 else 0

#guard deadlineDays {} = 20
#guard deadlineDays { extensionGranted := true, extensionDays := 10 } = 30
#guard deadlineDays { extensionGranted := true, extensionDays := 11 } = 30
#guard deadlineDays { extensionGranted := true, extensionDays := 5 } = 25
#guard deadlineDays { extensionGranted := false, extensionDays := 5 } = 20
#guard petitionTimely { filedDaysAfterService := 20 } = 1
#guard petitionTimely { filedDaysAfterService := 21 } = 0
#guard petitionTimely { filedDaysAfterService := 19 } = 1
#guard petitionTimely { filedDaysAfterService := 30, extensionGranted := true, extensionDays := 10 } = 1
#guard petitionTimely { filedDaysAfterService := 31, extensionGranted := true, extensionDays := 10 } = 0
#guard petitionTimely { filedDaysAfterService := 21, extensionGranted := true, extensionDays := 0 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no extension deadline (P01): within 20 days
#guard (deadlineDays {} == 20)

-- 10-day extension (P02): 20 + 10
#guard (deadlineDays {extensionGranted := true, extensionDays := 10} == 30)

-- 5-day extension (P02): 20 + 5
#guard (deadlineDays {extensionGranted := true, extensionDays := 5} == 25)

-- 9-day extension (P02): 20 + 9
#guard (deadlineDays {extensionGranted := true, extensionDays := 9} == 29)

-- extension days but not granted (P02): no extension granted
#guard (deadlineDays {extensionGranted := false, extensionDays := 5} == 20)

-- filed day 20 (P01): within 20 days
#guard (petitionTimely {filedDaysAfterService := 20} == 1)

-- filed day 21 (P01): after 20 days
#guard (petitionTimely {filedDaysAfterService := 21} == 0)

-- filed day 19 (P01): within 20 days
#guard (petitionTimely {filedDaysAfterService := 19} == 1)

-- filed day 30 with 10-day ext (P02): deadline 30
#guard (petitionTimely {extensionGranted := true, extensionDays := 10, filedDaysAfterService := 30} == 1)

-- filed day 31 with 10-day ext (P02): deadline 30
#guard (petitionTimely {extensionGranted := true, extensionDays := 10, filedDaysAfterService := 31} == 0)

-- filed day 29 with 10-day ext (P02): deadline 30
#guard (petitionTimely {extensionGranted := true, extensionDays := 10, filedDaysAfterService := 29} == 1)

-- filed day 25 with 5-day ext (P02): deadline 25
#guard (petitionTimely {extensionGranted := true, extensionDays := 5, filedDaysAfterService := 25} == 1)

-- filed day 26 with 5-day ext (P02): deadline 25
#guard (petitionTimely {extensionGranted := true, extensionDays := 5, filedDaysAfterService := 26} == 0)

-- filed day 25, ext days but not granted (P01 P02): no extension; deadline 20
#guard (petitionTimely {extensionGranted := false, extensionDays := 10, filedDaysAfterService := 25} == 0)

-- filed day 1 (P01): within 20 days
#guard (petitionTimely {filedDaysAfterService := 1} == 1)

end CaliforniaLaw.CCP.S404_6
