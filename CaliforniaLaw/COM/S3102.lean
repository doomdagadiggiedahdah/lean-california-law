/-!
# Commercial Code § 3102

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) This division applies to negotiable instruments.

**P02** It does not apply to money, to payment orders governed by Division 11 (commencing with Section 11101), or to securities governed by Division 8 (commencing with Section 8101).

**P03** (b) If there is conflict between this division and Division 4 (commencing with Section 4101) or Division 9 (commencing with Section 9101), Divisions 4 and 9 govern.

**P04** (c) Regulations of the
Board of Governors of the Federal Reserve System and operating circulars of the Federal Reserve Banks supersede any inconsistent provision of this division to the extent of the inconsistency.
-/

/-!
## Points a checker marked as unclear or missing

- 'to the extent of the inconsistency' (P04) is partial. The Bool per provision cannot show that a provision survives in part.
-/

namespace CaliforniaLaw.COM.S3102

/-- Facts about one thing and one rule, for deciding whether Division 3 applies and which rule wins. -/
structure Case where
  /-- The item is a negotiable instrument (P01). -/
  isNegotiableInstrument : Bool := true
  /-- The item is money (P02). -/
  isMoney : Bool := false
  /-- The item is a payment order governed by Division 11 (commencing with Section 11101) (P02). -/
  isDivision11PaymentOrder : Bool := false
  /-- The item is a security governed by Division 8 (commencing with Section 8101) (P02). -/
  isDivision8Security : Bool := false
  /-- A provision of this division conflicts with a provision of Division 4 (commencing with Section 4101) (P03). -/
  conflictsWithDivision4 : Bool := false
  /-- A provision of this division conflicts with a provision of Division 9 (commencing with Section 9101) (P03). -/
  conflictsWithDivision9 : Bool := false
  /-- A Federal Reserve Board regulation or Federal Reserve Bank operating circular is inconsistent with the provision of this division (P04). -/
  inconsistentWithFederalReserveRule : Bool := false
  deriving DecidableEq, Repr

/-- True if this division applies to the item (P01, P02). Does not cover conflicts with other divisions or Federal Reserve rules. -/
-- "(a) This division applies to negotiable instruments. It does not apply to money, to payment
-- orders governed by Division 11 ..., or to securities governed by Division 8 ..."
def divisionApplies (c : Case) : Bool :=
  c.isNegotiableInstrument && !c.isMoney && !c.isDivision11PaymentOrder && !c.isDivision8Security

/-- True if the provision of this division still controls despite the conflict facts: false if Division 4, Division 9, or an inconsistent Federal Reserve rule overrides it (P03, P04). Does not cover whether the division applies to the item at all. -/
-- "(b) If there is conflict between this division and Division 4 ... or Division 9 ..., Divisions
-- 4 and 9 govern. (c) Regulations of the Board of Governors of the Federal Reserve System and
-- operating circulars of the Federal Reserve Banks supersede any inconsistent provision of this
-- division to the extent of the inconsistency."
def divisionProvisionPrevails (c : Case) : Bool :=
  !c.conflictsWithDivision4 && !c.conflictsWithDivision9 && !c.inconsistentWithFederalReserveRule

#guard divisionApplies {} = true
#guard divisionApplies { isNegotiableInstrument := false } = false
#guard divisionApplies { isMoney := true } = false
#guard divisionApplies { isDivision11PaymentOrder := true } = false
#guard divisionApplies { isDivision8Security := true } = false
#guard divisionProvisionPrevails {} = true
#guard divisionProvisionPrevails { conflictsWithDivision4 := true } = false
#guard divisionProvisionPrevails { conflictsWithDivision9 := true } = false
#guard divisionProvisionPrevails { inconsistentWithFederalReserveRule := true } = false
#guard divisionProvisionPrevails { conflictsWithDivision4 := true, conflictsWithDivision9 := true, inconsistentWithFederalReserveRule := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- negotiable instrument (P01): division applies to negotiable instruments
#guard (divisionApplies {} == true)

-- not negotiable (P01): only negotiable instruments
#guard (divisionApplies {isNegotiableInstrument := false} == false)

-- money (P02): does not apply to money
#guard (divisionApplies {isMoney := true} == false)

-- Division 11 payment order (P02): excluded
#guard (divisionApplies {isDivision11PaymentOrder := true} == false)

-- Division 8 security (P02): excluded
#guard (divisionApplies {isDivision8Security := true} == false)

-- money not negotiable (P01 P02): both fail
#guard (divisionApplies {isNegotiableInstrument := false, isMoney := true} == false)

-- applies despite Division 4 conflict (P01 P03): conflicts affect priority, not application
#guard (divisionApplies {conflictsWithDivision4 := true, inconsistentWithFederalReserveRule := true} == true)

-- no conflicts (P03 P04): nothing overrides
#guard (divisionProvisionPrevails {} == true)

-- conflict Division 4 (P03): Division 4 governs
#guard (divisionProvisionPrevails {conflictsWithDivision4 := true} == false)

-- conflict Division 9 (P03): Division 9 governs
#guard (divisionProvisionPrevails {conflictsWithDivision9 := true} == false)

-- Fed rule inconsistent (P04): Fed regulations supersede
#guard (divisionProvisionPrevails {inconsistentWithFederalReserveRule := true} == false)

-- all overrides (P03 P04): overridden
#guard (divisionProvisionPrevails {conflictsWithDivision4 := true, conflictsWithDivision9 := true, inconsistentWithFederalReserveRule := true} == false)

-- prevails regardless of money flag (P03 P04): prevails function ignores applicability
#guard (divisionProvisionPrevails {isMoney := true} == true)

end CaliforniaLaw.COM.S3102
