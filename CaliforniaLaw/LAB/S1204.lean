/-!
# Labor Code § 1204

Status: **passed**

## The law

Stats. 1953, Ch. 208. In force from between 1953-01-01 and 1955-01-01 (exact day not in files).

**P01** No order made by the commission under the provisions of Sections 1182 or 1184 of this chapter shall be effective unless and until compliance is had with the provisions of Section 1178 of this code.
-/

/-!
## Choices made where the text is open

- What counts as "compliance" with Section 1178 is defined elsewhere; the header gives it as a single yes/no fact.
-/

namespace CaliforniaLaw.LAB.S1204

/-- Facts about a wage order of the commission (LAB 1204). -/
structure Case where
  /-- P01: the order was made under Labor Code section 1182 or 1184. -/
  orderMadeUnderSection1182Or1184 : Bool := false
  /-- P01: compliance was had with Labor Code section 1178 (what that requires is decided by Section 1178, not here). -/
  compliedWithSection1178 : Bool := false
  deriving DecidableEq, Repr

/-- What this section says about an order's effectiveness. -/
inductive Effect where
  /-- The order is not effective (yet): made under 1182/1184 without compliance with 1178. -/
  | notEffective
  /-- This section does not stop the order from being effective (other requirements may still apply). -/
  | notBlocked
  deriving DecidableEq, Repr

/- "No order made by the commission under the provisions of Sections 1182 or 1184 of this chapter
   shall be effective unless and until compliance is had with the provisions of Section 1178." -/
/-- Whether this section blocks the order from being effective: `notEffective` only when the order was made under 1182 or 1184 and compliance with 1178 has not been had; otherwise `notBlocked`. Does NOT decide whether the order is effective on other grounds. -/
def effectOfSection (c : Case) : Effect :=
  if c.orderMadeUnderSection1182Or1184 && !c.compliedWithSection1178 then Effect.notEffective
  else Effect.notBlocked

#guard effectOfSection ({} : Case) == Effect.notBlocked
#guard effectOfSection ({ orderMadeUnderSection1182Or1184 := true } : Case) == Effect.notEffective
#guard effectOfSection ({ orderMadeUnderSection1182Or1184 := true, compliedWithSection1178 := true } : Case) == Effect.notBlocked
#guard effectOfSection ({ compliedWithSection1178 := true } : Case) == Effect.notBlocked
#guard effectOfSection ({ orderMadeUnderSection1182Or1184 := false, compliedWithSection1178 := false } : Case) == Effect.notBlocked
#guard effectOfSection ({ orderMadeUnderSection1182Or1184 := true, compliedWithSection1178 := false } : Case) == Effect.notEffective
#guard effectOfSection ({ orderMadeUnderSection1182Or1184 := false, compliedWithSection1178 := true } : Case) == Effect.notBlocked
#guard effectOfSection ({ orderMadeUnderSection1182Or1184 := true, compliedWithSection1178 := true } : Case) != Effect.notEffective

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- neither (P01): not an 1182/1184 order
#guard (effectOfSection {} == Effect.notBlocked)

-- 1182/1184 order without 1178 compliance (P01): not effective unless and until compliance with 1178
#guard (effectOfSection {orderMadeUnderSection1182Or1184 := true} == Effect.notEffective)

-- 1182/1184 order with compliance (P01): compliance had
#guard (effectOfSection {orderMadeUnderSection1182Or1184 := true, compliedWithSection1178 := true} == Effect.notBlocked)

-- other order with compliance (P01): not covered by section
#guard (effectOfSection {compliedWithSection1178 := true} == Effect.notBlocked)

-- explicit fields, not complied (P01): not effective until compliance
#guard (effectOfSection {orderMadeUnderSection1182Or1184 := true, compliedWithSection1178 := false} == Effect.notEffective)

-- explicit fields, other order not complied (P01): section only reaches 1182/1184 orders
#guard (effectOfSection {orderMadeUnderSection1182Or1184 := false, compliedWithSection1178 := false} == Effect.notBlocked)

-- decide: not complied (P01): not effective
#guard (decide (effectOfSection {orderMadeUnderSection1182Or1184 := true} = Effect.notEffective))

-- decide: complied (P01): compliance had
#guard (decide (effectOfSection {orderMadeUnderSection1182Or1184 := true, compliedWithSection1178 := true} = Effect.notBlocked))

-- complied is not notEffective (P01): compliance removes block
#guard (effectOfSection {orderMadeUnderSection1182Or1184 := true, compliedWithSection1178 := true} != Effect.notEffective)

-- other order not notEffective (P01): not an 1182/1184 order
#guard (effectOfSection {compliedWithSection1178 := false} != Effect.notEffective)

-- not complied is not notBlocked (P01): blocked
#guard (effectOfSection {orderMadeUnderSection1182Or1184 := true, compliedWithSection1178 := false} != Effect.notBlocked)

-- decide: other order with compliance (P01): not covered
#guard (decide (effectOfSection {orderMadeUnderSection1182Or1184 := false, compliedWithSection1178 := true} = Effect.notBlocked))

end CaliforniaLaw.LAB.S1204
