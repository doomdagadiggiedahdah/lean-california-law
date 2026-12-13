/-!
# Code of Civil Procedure § 391.4

Status: **passed**

## The law

Stats. 1963, Ch. 1471. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** When security that has been ordered furnished is not furnished as ordered, the litigation shall be dismissed as to the defendant for whose benefit it was ordered furnished.
-/

/-!
## Choices made where the text is open

- "Furnished as ordered" is taken from the single boolean securityFurnished; whether late or partial furnishing counts as "as ordered" is left to the court.
-/

namespace CaliforniaLaw.CCP.S391_4

/-- One defendant in the litigation (P01). -/
structure Defendant where
  /-- Security was ordered furnished for this defendant's benefit (P01). -/
  securityOrdered : Bool := false
  /-- The security was furnished as ordered (P01). -/
  securityFurnished : Bool := false
  deriving DecidableEq, Repr

/-- Facts about the litigation (Code of Civil Procedure 391.4). -/
structure Case where
  /-- The defendants in the litigation (P01). -/
  defendants : List Defendant := []
  deriving DecidableEq, Repr

/-- Number of defendants as to whom the litigation must be dismissed: those for whom security
was ordered and not furnished as ordered (P01). -/
/- "When security that has been ordered furnished is not furnished as ordered, the litigation
shall be dismissed as to the defendant for whose benefit it was ordered furnished."
Counted per defendant: ordered and not furnished. -/
def isDismissed (d : Defendant) : Bool := d.securityOrdered && !d.securityFurnished

def dismissedDefendantCount (c : Case) : Nat :=
  (c.defendants.filter isDismissed).length

#guard dismissedDefendantCount {} = 0
#guard dismissedDefendantCount { defendants := [{ securityOrdered := true, securityFurnished := false }] } = 1
#guard dismissedDefendantCount { defendants := [{ securityOrdered := true, securityFurnished := true }] } = 0
#guard dismissedDefendantCount { defendants := [{ securityOrdered := false, securityFurnished := false }] } = 0
#guard dismissedDefendantCount { defendants := [{ securityOrdered := false, securityFurnished := true }] } = 0
#guard dismissedDefendantCount { defendants := [{ securityOrdered := true }, { securityOrdered := true, securityFurnished := true }] } = 1
#guard dismissedDefendantCount { defendants := [{ securityOrdered := true }, { securityOrdered := true }] } = 2
#guard dismissedDefendantCount { defendants := [{}, { securityOrdered := true }, { securityOrdered := true, securityFurnished := true }] } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no defendants (P01): nobody to dismiss as to
#guard (dismissedDefendantCount ({} : Case) == 0)

-- ordered, not furnished (P01): security ordered and not furnished: dismiss
#guard (dismissedDefendantCount ({defendants := [{securityOrdered := true, securityFurnished := false}]} : Case) == 1)

-- ordered and furnished (P01): security furnished as ordered
#guard (dismissedDefendantCount ({defendants := [{securityOrdered := true, securityFurnished := true}]} : Case) == 0)

-- not ordered (P01): no security was ordered
#guard (dismissedDefendantCount ({defendants := [{securityOrdered := false, securityFurnished := false}]} : Case) == 0)

-- not ordered but furnished flag (P01): no order
#guard (dismissedDefendantCount ({defendants := [{securityOrdered := false, securityFurnished := true}]} : Case) == 0)

-- two defendants both unfurnished (P01): dismissed as to each defendant for whose benefit unfurnished security was ordered
#guard (dismissedDefendantCount ({defendants := [{securityOrdered := true}, {securityOrdered := true}]} : Case) == 2)

-- mixed three (P01): only the first defendant's security unfurnished
#guard (dismissedDefendantCount ({defendants := [{securityOrdered := true}, {securityOrdered := true, securityFurnished := true}, {}]} : Case) == 1)

-- two furnished (P01): all furnished
#guard (dismissedDefendantCount ({defendants := [{securityOrdered := true, securityFurnished := true}, {securityOrdered := true, securityFurnished := true}]} : Case) == 0)

-- four mixed (P01): three ordered and unfurnished
#guard (dismissedDefendantCount ({defendants := [{securityOrdered := true}, {}, {securityOrdered := true}, {securityOrdered := true}]} : Case) == 3)

-- two not ordered (P01): no orders
#guard (dismissedDefendantCount ({defendants := [{}, {}]} : Case) == 0)

-- unfurnished and furnished (P01): one unfurnished
#guard (dismissedDefendantCount ({defendants := [{securityOrdered := true, securityFurnished := true}, {securityOrdered := true, securityFurnished := false}]} : Case) == 1)

-- single unfurnished, decide (P01): ordered and not furnished
#guard (decide (dismissedDefendantCount ({defendants := [{securityOrdered := true}]} : Case) = 1))

end CaliforniaLaw.CCP.S391_4
