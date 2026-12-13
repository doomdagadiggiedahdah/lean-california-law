/-!
# Code of Civil Procedure § 405.39

Status: **passed**

## The law

Stats. 1992, Ch. 883, Sec. 2 (AB 3620, 1991-92 session). In force from 1993-01-01.

**P01** No order or other action of the court under this chapter shall be appealable.

**P02** Any party aggrieved by an order made on a motion under this chapter may petition the proper reviewing court to review the order by writ of mandate.

**P03** The petition for writ of mandate shall be filed and served within 20 days of service of written notice of the order by the court or any party.

**P04** The court which issued the order may, within the initial 20-day period, extend the initial 20-day period for one additional period not to exceed 10 days.

**P05** A copy of the petition for writ of mandate shall be delivered to the clerk of the court which issued the order with a request that it be placed
in the court file.
-/

/-!
## Choices made where the text is open

- For an order not made under this chapter, the section says nothing about appeal; the rule answers "appealable" (true), which is only a placeholder. A person should decide whether it should instead be undefined.
- "one additional period not to exceed 10 days": read as a single extension, capped at 10 days; a longer order is treated as 10.
- The extension must be made within the initial 20-day period; the header supplies this as part of `extensionGranted`.
- How days are counted (calendar days, weekends, holidays) is not stated in the section.
- An extension granted for more than 10 days (e.g. 11): the section says it may not exceed 10 days, but does not say whether the excess is cut to 10 (30 days) or the extension fails entirely (20 days).
- Whether an order not made under this chapter is appealable: the section is silent.
-/

/-!
## Points a checker marked as unclear or missing

- an extension granted for more than 10 days is capped at 10 rather than treated as wholly ineffective; a fair reading of 'not to exceed 10 days'.
- for orders not under this chapter, isAppealable returns true, meaning only 'not barred by this section'.
- 'one additional period' — a second extension can't be expressed; extensionGranted presumes the grant was made within the initial 20 days.
- P02's standing requirement (party aggrieved, order made on a motion) and P05's duty to deliver a copy to the clerk are not modelled.
-/

namespace CaliforniaLaw.CCP.S405_39

/-- Facts about review of a court order under this chapter (CCP 405.39). -/
structure Case where
  /-- The order or other court action was made under this chapter (P01, P02). -/
  orderUnderThisChapter : Bool := true
  /-- The court that issued the order granted an extension of the initial 20-day period, made within that period (P04). -/
  extensionGranted : Bool := false
  /-- Length in days of the extension granted, if any (P04). Only counts if an extension was granted. -/
  extensionDays : Nat := 0
  deriving DecidableEq, Repr

/-- True if the order can be appealed (P01). False for orders under this chapter. -/
-- "No order or other action of the court under this chapter shall be appealable."
-- For an order not under this chapter the section says nothing; it is answered true (not barred
-- by this section) and listed in the open points above.
def isAppealable (c : Case) : Bool := !c.orderUnderThisChapter

/-- Number of days, counted from service of written notice of the order by the court or any party, within which the writ petition must be filed and served (P03, P04): 20, plus any extension capped at 10 days. Does NOT cover the clerk-copy delivery duty. -/
-- "The petition for writ of mandate shall be filed and served within 20 days of service of
-- written notice of the order ..." and "The court which issued the order may, within the initial
-- 20-day period, extend the initial 20-day period for one additional period not to exceed 10 days."
def writPetitionDeadlineDays (c : Case) : Nat :=
  20 + (if c.extensionGranted then Nat.min c.extensionDays 10 else 0)

#guard isAppealable {} = false
#guard isAppealable { orderUnderThisChapter := false } = true
#guard writPetitionDeadlineDays {} = 20
#guard writPetitionDeadlineDays { extensionGranted := true, extensionDays := 10 } = 30
#guard writPetitionDeadlineDays { extensionGranted := true, extensionDays := 11 } = 30
#guard writPetitionDeadlineDays { extensionGranted := true, extensionDays := 9 } = 29
#guard writPetitionDeadlineDays { extensionGranted := true, extensionDays := 0 } = 20
#guard writPetitionDeadlineDays { extensionGranted := false, extensionDays := 7 } = 20
#guard writPetitionDeadlineDays { extensionGranted := true, extensionDays := 1 } = 21

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- order under chapter not appealable (P01): no order under this chapter is appealable
#guard (isAppealable {orderUnderThisChapter := true} == false)

-- order under chapter with extension, not appealable (P01): extension does not affect appealability
#guard (isAppealable {orderUnderThisChapter := true, extensionGranted := true, extensionDays := 10} == false)

-- no extension (P03): 20 days
#guard (writPetitionDeadlineDays {} == 20)

-- extension 5 days (P03 P04): 20+5
#guard (writPetitionDeadlineDays {extensionGranted := true, extensionDays := 5} == 25)

-- extension 10 days, at limit (P03 P04): 20+10, not exceeding 10
#guard (writPetitionDeadlineDays {extensionGranted := true, extensionDays := 10} == 30)

-- extension 9 days (P03 P04): 20+9
#guard (writPetitionDeadlineDays {extensionGranted := true, extensionDays := 9} == 29)

-- extension 1 day (P03 P04): 20+1
#guard (writPetitionDeadlineDays {extensionGranted := true, extensionDays := 1} == 21)

-- days given but not granted (P03 P04): no extension granted
#guard (writPetitionDeadlineDays {extensionGranted := false, extensionDays := 5} == 20)

-- granted with 0 days (P03 P04): 20+0
#guard (writPetitionDeadlineDays {extensionGranted := true, extensionDays := 0} == 20)

-- not granted, 10 days field (P03 P04): only a granted extension counts
#guard (writPetitionDeadlineDays {extensionGranted := false, extensionDays := 10} == 20)

-- extension 7 days (P03 P04): 20+7
#guard (writPetitionDeadlineDays {extensionGranted := true, extensionDays := 7} == 27)

-- extension 3 days (P03 P04): 20+3
#guard (writPetitionDeadlineDays {orderUnderThisChapter := true, extensionGranted := true, extensionDays := 3} == 23)

end CaliforniaLaw.CCP.S405_39
