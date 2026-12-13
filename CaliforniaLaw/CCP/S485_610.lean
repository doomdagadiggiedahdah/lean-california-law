/-!
# Code of Civil Procedure § 485.610

Status: **passed**

## The law

Stats. 1984, Ch. 538, Sec. 2. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** (a) The defendant may claim an exemption as to real or personal property levied upon pursuant to a writ of attachment issued under this chapter by following the procedure set forth in Article 2 (commencing with Section 703.510) of Chapter 4 of Division 2 of Title 9, except that the defendant shall claim the exemption as to personal property not later than 30 days after the levying officer serves the defendant with the notice of attachment describing such property and may claim an exemption for real property within the time provided in Section 487.030.

**P02** For this purpose, references in Article 2 (commencing with Section 703.510)
of Chapter 4 of Division 2 of Title 9 to the “judgment debtor” shall be deemed references to the defendant, and references to the “judgment creditor” shall be deemed references to the plaintiff.

**P03** (b) The defendant may claim the exemption provided by subdivision (b) of Section 487.020 within the time provided by subdivision (a) of this section either (1) by following the procedure set forth in Article 2 (commencing with Section 703. 510) of Chapter 4 of Division 2 of Title 9 or (2) by following the procedure set forth in subdivision (c) of Section 482.100 except that the requirement of showing changed circumstances under subdivision (a) of Section 482.100 does not apply.
-/

/-!
## Choices made where the text is open

- "Not later than 30 days after" service: I counted day 30 as in time, with service day as day 0.
- For real property the text says the defendant "may claim ... within the time provided in Section 487.030"; I treated that as the deadline, decided under that section.
- Subdivision (b) lets the defendant claim the 487.020(b) exemption within the subdivision (a) time; for real property I assumed the 487.030 time applies to it as well.
-/

namespace CaliforniaLaw.CCP.S485_610

/-- Kind of property levied upon under a writ of attachment (P01). -/
inductive PropertyKind where
  /-- Personal property: must be claimed within 30 days after service of the notice of attachment describing it (P01). -/
  | personal
  /-- Real property: time limit is the one in Section 487.030 (P01). -/
  | real
  deriving DecidableEq, Repr

/-- Facts about one defendant's exemption claim. -/
structure Case where
  /-- Kind of property claimed as exempt. -/
  kind : PropertyKind := PropertyKind.personal
  /-- Personal property: whole days from the day the levying officer served the defendant with the notice of attachment describing the property until the claim was made (P01). -/
  daysFromServiceToClaim : Nat := 0
  /-- Real property: the claim was made within the time provided in Section 487.030, decided under that section (P01). -/
  realPropertyClaimWithinSection487030Time : Bool := false
  /-- The claim is for the exemption in Section 487.020(b); it has the same time limit, and may use either procedure in P03. Does not change timeliness. -/
  claimUnderSection487020b : Bool := false
  deriving DecidableEq, Repr

/-- True if the defendant's claim of exemption was made in time: for personal property, not later than 30 days after service of the notice of attachment; for real property, within the Section 487.030 time (P01, P03). Does NOT cover whether the property is actually exempt or which procedure is used. -/
/- "the defendant shall claim the exemption as to personal property not later than 30 days after
   the levying officer serves the defendant with the notice of attachment describing such
   property and may claim an exemption for real property within the time provided in Section
   487.030." And (b): the 487.020(b) exemption is claimed "within the time provided by
   subdivision (a)", so the same limits apply. Day 30 is in time; day 31 is late. -/
def claimTimely (c : Case) : Bool :=
  match c.kind with
  | PropertyKind.personal => decide (c.daysFromServiceToClaim ≤ 30)
  | PropertyKind.real => c.realPropertyClaimWithinSection487030Time

#guard claimTimely { kind := PropertyKind.personal, daysFromServiceToClaim := 0 } = true
#guard claimTimely { kind := PropertyKind.personal, daysFromServiceToClaim := 29 } = true
#guard claimTimely { kind := PropertyKind.personal, daysFromServiceToClaim := 30 } = true
#guard claimTimely { kind := PropertyKind.personal, daysFromServiceToClaim := 31 } = false
#guard claimTimely { kind := PropertyKind.personal, daysFromServiceToClaim := 31, realPropertyClaimWithinSection487030Time := true } = false
#guard claimTimely { kind := PropertyKind.real, daysFromServiceToClaim := 100, realPropertyClaimWithinSection487030Time := true } = true
#guard claimTimely { kind := PropertyKind.real, realPropertyClaimWithinSection487030Time := false } = false
#guard claimTimely { kind := PropertyKind.personal, daysFromServiceToClaim := 31, claimUnderSection487020b := true } = false
#guard claimTimely { kind := PropertyKind.personal, daysFromServiceToClaim := 30, claimUnderSection487020b := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- personal, day 30 (P01): not later than 30 days
#guard (claimTimely {kind := PropertyKind.personal, daysFromServiceToClaim := 30} == true)

-- personal, day 29 (P01): within 30
#guard (claimTimely {kind := PropertyKind.personal, daysFromServiceToClaim := 29} == true)

-- personal, day 31 (P01): later than 30 days
#guard (claimTimely {kind := PropertyKind.personal, daysFromServiceToClaim := 31} == false)

-- personal, day 0 (P01): within 30
#guard (claimTimely {kind := PropertyKind.personal, daysFromServiceToClaim := 0} == true)

-- personal, day 365 (P01): far too late
#guard (claimTimely {kind := PropertyKind.personal, daysFromServiceToClaim := 365} == false)

-- personal, real-flag true does not help at day 31 (P01): personal uses 30-day rule
#guard (claimTimely {kind := PropertyKind.personal, daysFromServiceToClaim := 31, realPropertyClaimWithinSection487030Time := true} == false)

-- personal, real-flag false irrelevant at day 10 (P01): personal uses 30-day rule
#guard (claimTimely {kind := PropertyKind.personal, daysFromServiceToClaim := 10, realPropertyClaimWithinSection487030Time := false} == true)

-- real, within 487.030 time (P01): 487.030 time
#guard (claimTimely {kind := PropertyKind.real, realPropertyClaimWithinSection487030Time := true} == true)

-- real, outside 487.030 time (P01): 487.030 time missed
#guard (claimTimely {kind := PropertyKind.real, realPropertyClaimWithinSection487030Time := false} == false)

-- real, within 487.030, day 100 (P01): 30-day rule only for personal
#guard (claimTimely {kind := PropertyKind.real, daysFromServiceToClaim := 100, realPropertyClaimWithinSection487030Time := true} == true)

-- real, outside 487.030, day 5 (P01): 30-day rule only for personal
#guard (claimTimely {kind := PropertyKind.real, daysFromServiceToClaim := 5, realPropertyClaimWithinSection487030Time := false} == false)

-- 487.020(b) personal, day 30 (P01 P03): same time as (a)
#guard (claimTimely {kind := PropertyKind.personal, daysFromServiceToClaim := 30, claimUnderSection487020b := true} == true)

-- 487.020(b) personal, day 31 (P01 P03): same time as (a)
#guard (claimTimely {kind := PropertyKind.personal, daysFromServiceToClaim := 31, claimUnderSection487020b := true} == false)

-- 487.020(b) real, outside time (P01 P03): same time as (a)
#guard (claimTimely {kind := PropertyKind.real, claimUnderSection487020b := true, realPropertyClaimWithinSection487030Time := false} == false)

end CaliforniaLaw.CCP.S485_610
