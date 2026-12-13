/-!
# Commercial Code § 8307

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** Unless otherwise agreed, the transferor of a security on due demand shall supply the purchaser with proof of authority to transfer or with any other requisite necessary to obtain registration of the transfer of the security, but if the transfer is not for value, a transferor need not comply unless the purchaser pays the necessary expenses.

**P02** If the transferor fails within a reasonable time to comply with the demand, the purchaser may reject or rescind the transfer.
-/

/-!
## Choices made where the text is open

- Does "Unless otherwise agreed" in the first sentence also limit the rescission remedy in the second sentence? I treated rescission as unavailable when the parties agreed otherwise (because no obligation arises).
- If the transfer is not for value and the purchaser has not paid expenses, can the transferor still "fail to comply" so the purchaser may rescind? I read no, since the transferor "need not comply".
- "Reasonable time" is taken as the single input fact reasonableTimePassed; the court decides it.
- Whether the purchaser may reject or rescind when the transfer was not for value and the purchaser did not pay expenses, and the transferor did not comply: P02 speaks of failing to comply "with the demand" without saying whether a duty to comply must exist.
- Whether the purchaser may reject or rescind when the parties agreed otherwise and the transferor did not comply: "Unless otherwise agreed" may or may not govern P02.
-/

/-!
## Points a checker marked as unclear or missing

- Whether rescission under P02 is available when no duty to comply existed (non-value transfer with unpaid expenses, or contrary agreement); the code says no, the natural reading.
-/

namespace CaliforniaLaw.COM.S8307

/-- Facts about a transfer of a security and a purchaser's demand. -/
structure Case where
  /-- The parties agreed otherwise than this section provides (P01). -/
  agreedOtherwise : Bool := false
  /-- The purchaser made a due demand for proof of authority to transfer or other requisite needed to register the transfer (P01). -/
  dueDemandMade : Bool := false
  /-- The transfer was for value (P01). -/
  transferForValue : Bool := true
  /-- The purchaser paid the necessary expenses (P01). -/
  purchaserPaidExpenses : Bool := false
  /-- The transferor supplied what was demanded (P01-P02). -/
  transferorComplied : Bool := false
  /-- A reasonable time has passed since the demand (a question for the court as one yes/no) (P02). -/
  reasonableTimePassed : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the transferor is obliged to comply with the demand (P01), else 0. Does NOT cover the form or content of the proof. -/
-- "Unless otherwise agreed, the transferor of a security on due demand shall supply the
-- purchaser with proof of authority to transfer or with any other requisite ..., but if the
-- transfer is not for value, a transferor need not comply unless the purchaser pays the
-- necessary expenses."
def transferorMustComply (c : Case) : Nat :=
  if !c.agreedOtherwise && c.dueDemandMade && (c.transferForValue || c.purchaserPaidExpenses)
  then 1 else 0

/-- 1 if the purchaser may reject or rescind the transfer because the transferor failed to comply within a reasonable time (P02), else 0. Does NOT cover other remedies. -/
-- "If the transferor fails within a reasonable time to comply with the demand, the purchaser
-- may reject or rescind the transfer."
-- Plainest reading: a failure to comply exists only if the transferor was obliged to comply.
def purchaserMayRescind (c : Case) : Nat :=
  if transferorMustComply c == 1 && !c.transferorComplied && c.reasonableTimePassed
  then 1 else 0

#guard transferorMustComply ({ dueDemandMade := true } : Case) = 1
#guard transferorMustComply ({} : Case) = 0
#guard transferorMustComply ({ dueDemandMade := true, agreedOtherwise := true } : Case) = 0
#guard transferorMustComply ({ dueDemandMade := true, transferForValue := false } : Case) = 0
#guard transferorMustComply ({ dueDemandMade := true, transferForValue := false, purchaserPaidExpenses := true } : Case) = 1
#guard purchaserMayRescind ({ dueDemandMade := true, reasonableTimePassed := true } : Case) = 1
#guard purchaserMayRescind ({ dueDemandMade := true, reasonableTimePassed := false } : Case) = 0
#guard purchaserMayRescind ({ dueDemandMade := true, reasonableTimePassed := true, transferorComplied := true } : Case) = 0
#guard purchaserMayRescind ({ dueDemandMade := true, transferForValue := false, reasonableTimePassed := true } : Case) = 0
#guard purchaserMayRescind ({ dueDemandMade := true, agreedOtherwise := true, reasonableTimePassed := true } : Case) = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- due demand, for value (P01): transferor shall supply on due demand
#guard (transferorMustComply {dueDemandMade := true} == 1)

-- no demand (P01): duty arises only on due demand
#guard (transferorMustComply {} == 0)

-- agreed otherwise (P01): unless otherwise agreed
#guard (transferorMustComply {dueDemandMade := true, agreedOtherwise := true} == 0)

-- not for value, expenses unpaid (P01): need not comply unless purchaser pays expenses
#guard (transferorMustComply {dueDemandMade := true, transferForValue := false} == 0)

-- not for value, expenses paid (P01): purchaser paid necessary expenses
#guard (transferorMustComply {dueDemandMade := true, transferForValue := false, purchaserPaidExpenses := true} == 1)

-- for value, expenses paid anyway (P01): for value: duty regardless of expenses
#guard (transferorMustComply {dueDemandMade := true, purchaserPaidExpenses := true} == 1)

-- no demand, not for value, paid (P01): no demand
#guard (transferorMustComply {transferForValue := false, purchaserPaidExpenses := true} == 0)

-- failed after reasonable time (P01 P02): failed within reasonable time to comply
#guard (purchaserMayRescind {dueDemandMade := true, reasonableTimePassed := true} == 1)

-- reasonable time not yet passed (P02): must fail within a reasonable time
#guard (purchaserMayRescind {dueDemandMade := true, reasonableTimePassed := false} == 0)

-- transferor complied (P02): no failure to comply
#guard (purchaserMayRescind {dueDemandMade := true, transferorComplied := true, reasonableTimePassed := true} == 0)

-- no demand made (P02): no demand to fail to comply with
#guard (purchaserMayRescind {reasonableTimePassed := true} == 0)

-- not for value, expenses paid, failed (P01 P02): duty arose and transferor failed
#guard (purchaserMayRescind {dueDemandMade := true, transferForValue := false, purchaserPaidExpenses := true, reasonableTimePassed := true} == 1)

-- not for value, paid, complied (P01 P02): complied
#guard (purchaserMayRescind {dueDemandMade := true, transferForValue := false, purchaserPaidExpenses := true, transferorComplied := true, reasonableTimePassed := true} == 0)

end CaliforniaLaw.COM.S8307
