/-!
# Civil Code § 3338

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** One having a mere lien on personal property, cannot recover greater damages for its conversion, from one having a right thereto superior to his, after his lien is discharged, than the amount secured by the lien, and the compensation allowed by Section 3336 for loss of time and expenses.
-/

/-!
## Choices made where the text is open

- "the amount secured by the lien, and the compensation allowed by Section 3336" is read as a sum (secured amount plus Section 3336 compensation). Could it mean something else?
- "after his lien is discharged" is read as a condition of the cap (the cap applies only once the lien is discharged). Is that right?
-/

/-!
## Points a checker marked as unclear or missing

- 'after his lien is discharged' is ambiguous. It could mean the conversion happened after discharge, or that the defendant discharged the lien. The code uses a single lienDischarged flag as a condition, which is a fair reading.
-/

namespace CaliforniaLaw.CIV.S3338

/-- One conversion claim by a lien holder (CIV 3338). All money in cents. -/
structure Case where
  /-- P01: the claimant has a mere lien on the personal property (no other ownership right). -/
  isMereLienHolder : Bool := false
  /-- P01: the defendant has a right to the property superior to the claimant's. -/
  defendantHasSuperiorRight : Bool := false
  /-- P01: the claimant's lien has been discharged. -/
  lienDischarged : Bool := false
  /-- P01: the amount secured by the lien, in cents. -/
  amountSecuredByLien : Nat := 0
  /-- P01: compensation under Section 3336 for loss of time and expenses, in cents. -/
  section3336Compensation : Nat := 0
  /-- Damages for the conversion that would otherwise be recoverable, in cents. -/
  otherwiseRecoverableDamages : Nat := 0
  deriving DecidableEq, Repr

/-- Maximum damages in cents the claimant can recover for the conversion: if the cap applies
    (mere lien, superior right in defendant, lien discharged), the lesser of the otherwise
    recoverable damages and secured amount plus Section 3336 compensation; otherwise the
    otherwise recoverable damages. Does NOT decide liability or compute the otherwise
    recoverable damages. -/
-- "One having a mere lien on personal property, cannot recover greater damages for its
-- conversion, from one having a right thereto superior to his, after his lien is discharged,
-- than the amount secured by the lien, and the compensation allowed by Section 3336 for loss
-- of time and expenses."
-- Read "and" as a sum: cap = secured amount + Section 3336 compensation.
def maxRecoverable (c : Case) : Nat :=
  if c.isMereLienHolder && c.defendantHasSuperiorRight && c.lienDischarged then
    Nat.min c.otherwiseRecoverableDamages (c.amountSecuredByLien + c.section3336Compensation)
  else
    c.otherwiseRecoverableDamages

#guard maxRecoverable { isMereLienHolder := true, defendantHasSuperiorRight := true, lienDischarged := true, amountSecuredByLien := 100, section3336Compensation := 20, otherwiseRecoverableDamages := 500 } = 120
#guard maxRecoverable { isMereLienHolder := true, defendantHasSuperiorRight := true, lienDischarged := true, amountSecuredByLien := 100, section3336Compensation := 20, otherwiseRecoverableDamages := 120 } = 120
#guard maxRecoverable { isMereLienHolder := true, defendantHasSuperiorRight := true, lienDischarged := true, amountSecuredByLien := 100, section3336Compensation := 20, otherwiseRecoverableDamages := 119 } = 119
#guard maxRecoverable { isMereLienHolder := true, defendantHasSuperiorRight := true, lienDischarged := true, amountSecuredByLien := 100, section3336Compensation := 20, otherwiseRecoverableDamages := 121 } = 120
#guard maxRecoverable { isMereLienHolder := false, defendantHasSuperiorRight := true, lienDischarged := true, amountSecuredByLien := 100, otherwiseRecoverableDamages := 500 } = 500
#guard maxRecoverable { isMereLienHolder := true, defendantHasSuperiorRight := false, lienDischarged := true, amountSecuredByLien := 100, otherwiseRecoverableDamages := 500 } = 500
#guard maxRecoverable { isMereLienHolder := true, defendantHasSuperiorRight := true, lienDischarged := false, amountSecuredByLien := 100, otherwiseRecoverableDamages := 500 } = 500
#guard maxRecoverable { isMereLienHolder := true, defendantHasSuperiorRight := true, lienDischarged := true, otherwiseRecoverableDamages := 500 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- cap applies, damages above cap (P01): 1000 + 200 = 1200 < 1500
#guard (maxRecoverable {isMereLienHolder := true, defendantHasSuperiorRight := true, lienDischarged := true, amountSecuredByLien := 1000, section3336Compensation := 200, otherwiseRecoverableDamages := 1500} == 1200)

-- cap applies, damages equal cap (P01): at the cap
#guard (maxRecoverable {isMereLienHolder := true, defendantHasSuperiorRight := true, lienDischarged := true, amountSecuredByLien := 1000, section3336Compensation := 200, otherwiseRecoverableDamages := 1200} == 1200)

-- cap applies, damages one under cap (P01): lesser of 1199 and 1200
#guard (maxRecoverable {isMereLienHolder := true, defendantHasSuperiorRight := true, lienDischarged := true, amountSecuredByLien := 1000, section3336Compensation := 200, otherwiseRecoverableDamages := 1199} == 1199)

-- cap applies, damages one over cap (P01): cannot recover greater than 1200
#guard (maxRecoverable {isMereLienHolder := true, defendantHasSuperiorRight := true, lienDischarged := true, amountSecuredByLien := 1000, section3336Compensation := 200, otherwiseRecoverableDamages := 1201} == 1200)

-- lien not discharged (P01): cap only after lien discharged
#guard (maxRecoverable {isMereLienHolder := true, defendantHasSuperiorRight := true, lienDischarged := false, amountSecuredByLien := 1000, section3336Compensation := 200, otherwiseRecoverableDamages := 1500} == 1500)

-- not a mere lien holder (P01): cap only for mere lien
#guard (maxRecoverable {isMereLienHolder := false, defendantHasSuperiorRight := true, lienDischarged := true, amountSecuredByLien := 1000, section3336Compensation := 200, otherwiseRecoverableDamages := 1500} == 1500)

-- defendant without superior right (P01): cap only against one with superior right
#guard (maxRecoverable {isMereLienHolder := true, defendantHasSuperiorRight := false, lienDischarged := true, amountSecuredByLien := 1000, section3336Compensation := 200, otherwiseRecoverableDamages := 1500} == 1500)

-- no 3336 compensation (P01): only secured amount
#guard (maxRecoverable {isMereLienHolder := true, defendantHasSuperiorRight := true, lienDischarged := true, amountSecuredByLien := 1000, section3336Compensation := 0, otherwiseRecoverableDamages := 5000} == 1000)

-- only 3336 compensation (P01): 0 + 300
#guard (maxRecoverable {isMereLienHolder := true, defendantHasSuperiorRight := true, lienDischarged := true, amountSecuredByLien := 0, section3336Compensation := 300, otherwiseRecoverableDamages := 5000} == 300)

-- cap applies, large numbers (P01): 250000 + 12345 = 262345
#guard (maxRecoverable {isMereLienHolder := true, defendantHasSuperiorRight := true, lienDischarged := true, amountSecuredByLien := 250000, section3336Compensation := 12345, otherwiseRecoverableDamages := 1000000} == 262345)

-- none of the conditions (P01): no cap
#guard (maxRecoverable {otherwiseRecoverableDamages := 777, amountSecuredByLien := 100} == 777)

-- two conditions missing (P01): no cap
#guard (maxRecoverable {isMereLienHolder := true, defendantHasSuperiorRight := false, lienDischarged := false, amountSecuredByLien := 10, section3336Compensation := 10, otherwiseRecoverableDamages := 900} == 900)

-- cap applies, zero damages (P01): cap does not raise damages
#guard (maxRecoverable {isMereLienHolder := true, defendantHasSuperiorRight := true, lienDischarged := true, amountSecuredByLien := 1000, section3336Compensation := 200, otherwiseRecoverableDamages := 0} == 0)

end CaliforniaLaw.CIV.S3338
