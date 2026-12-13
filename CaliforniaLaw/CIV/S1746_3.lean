/-!
# Civil Code § 1746.3

Status: **passed**

## The law

Stats. 2005, Ch. 638, Sec. 2 (AB 1179, 2005-06 session). In force from 2006-01-01.

**P01** Any person who violates any provision of this title shall be liable in an amount of up to one thousand dollars ($1,000), or a lesser amount as determined by the court.

**P02** However, this liability shall not apply to any person who violates those provisions if he or she is employed solely in the capacity of a salesclerk or other, similar position and he or she does not have an ownership interest in the business in which the violation occurred and is not employed as a manager in that business.
-/

namespace CaliforniaLaw.CIV.S1746_3

/-- Facts about a person who violated Title (CIV 1746 et seq.) and their role in the business (CIV 1746.3). -/
structure Case where
  /-- The person violated a provision of this title (P01). -/
  violatedTitle : Bool := false
  /-- The person is employed solely as a salesclerk or other similar position (P02). -/
  employedSolelyAsSalesclerkOrSimilar : Bool := false
  /-- The person has an ownership interest in the business where the violation occurred (P02). -/
  hasOwnershipInterest : Bool := false
  /-- The person is employed as a manager in that business (P02). -/
  employedAsManager : Bool := false
  deriving DecidableEq, Repr

/- Helper. "this liability shall not apply to any person who violates those provisions if he or she is employed solely in the capacity of a salesclerk or other, similar position and he or she does not have an ownership interest in the business in which the violation occurred and is not employed as a manager in that business."
   All three conditions must hold together (the "and"s join them). -/
def salesclerkExempt (c : Case) : Bool :=
  c.employedSolelyAsSalesclerkOrSimilar && !c.hasOwnershipInterest && !c.employedAsManager

/-- The most, in cents, that the person may be held liable for under this section: 100000 if liable, 0 if not liable (no violation, or the salesclerk exemption applies) (P01-P02).
The court may set a lesser amount; this is only the ceiling. -/
/- "Any person who violates any provision of this title shall be liable in an amount of up to one thousand dollars ($1,000), or a lesser amount as determined by the court." -/
def max_liability_cents (c : Case) : Nat :=
  if c.violatedTitle && !salesclerkExempt c then 100000 else 0

#guard max_liability_cents ({} : Case) = 0
#guard max_liability_cents ({ violatedTitle := true } : Case) = 100000
#guard max_liability_cents ({ violatedTitle := true, employedSolelyAsSalesclerkOrSimilar := true } : Case) = 0
#guard max_liability_cents ({ violatedTitle := true, employedSolelyAsSalesclerkOrSimilar := true, hasOwnershipInterest := true } : Case) = 100000
#guard max_liability_cents ({ violatedTitle := true, employedSolelyAsSalesclerkOrSimilar := true, employedAsManager := true } : Case) = 100000
#guard max_liability_cents ({ violatedTitle := true, hasOwnershipInterest := true } : Case) = 100000
#guard max_liability_cents ({ violatedTitle := true, employedAsManager := true } : Case) = 100000
#guard max_liability_cents ({ employedSolelyAsSalesclerkOrSimilar := true } : Case) = 0
#guard max_liability_cents ({ violatedTitle := true, employedSolelyAsSalesclerkOrSimilar := true, hasOwnershipInterest := true, employedAsManager := true } : Case) = 100000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violator, no special role (P01): liable up to $1,000
#guard (max_liability_cents {violatedTitle := true} == 100000)

-- no violation (P01): liability only for a person who violates
#guard (max_liability_cents {} == 0)

-- no violation, salesclerk (P01 P02): no violation, no liability
#guard (max_liability_cents {employedSolelyAsSalesclerkOrSimilar := true} == 0)

-- no violation, owner manager (P01): no violation, no liability
#guard (max_liability_cents {hasOwnershipInterest := true, employedAsManager := true} == 0)

-- pure salesclerk exempt (P02): salesclerk, no ownership, not manager
#guard (max_liability_cents {violatedTitle := true, employedSolelyAsSalesclerkOrSimilar := true} == 0)

-- salesclerk with ownership (P02): ownership interest defeats exemption
#guard (max_liability_cents {violatedTitle := true, employedSolelyAsSalesclerkOrSimilar := true, hasOwnershipInterest := true} == 100000)

-- salesclerk also manager (P02): manager defeats exemption
#guard (max_liability_cents {violatedTitle := true, employedSolelyAsSalesclerkOrSimilar := true, employedAsManager := true} == 100000)

-- salesclerk owner manager (P02): all exemption conditions failed
#guard (max_liability_cents {violatedTitle := true, employedSolelyAsSalesclerkOrSimilar := true, hasOwnershipInterest := true, employedAsManager := true} == 100000)

-- manager not salesclerk (P01 P02): not a salesclerk
#guard (max_liability_cents {violatedTitle := true, employedAsManager := true} == 100000)

-- owner not salesclerk (P01 P02): not a salesclerk
#guard (max_liability_cents {violatedTitle := true, hasOwnershipInterest := true} == 100000)

-- owner manager not salesclerk (P01 P02): no exemption
#guard (max_liability_cents {violatedTitle := true, hasOwnershipInterest := true, employedAsManager := true} == 100000)

-- salesclerk exemption result differs from base (P01 P02): exemption removes liability
#guard (max_liability_cents {violatedTitle := true, employedSolelyAsSalesclerkOrSimilar := true} != max_liability_cents {violatedTitle := true})

end CaliforniaLaw.CIV.S1746_3
