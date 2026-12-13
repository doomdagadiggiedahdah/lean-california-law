/-!
# Labor Code § 1018

Status: **passed**

## The law

Stats. 1983, Ch. 1092, Sec. 202. In force from 1984-01-01.

**P01** Any person who willfully wears the button of any labor union of this state, unless entitled to wear the button under the rules of such union, is guilty of a misdemeanor, and is punishable by imprisonment in the county jail for not more than 20 days or by a fine of not more than forty dollars ($40), or by both fine and imprisonment.
-/

/-!
## Points a checker marked as unclear or missing

- 'of a labor union of this state' is folded into wearsUnionButton. There is no separate fact for a union from another state. The field doc covers it, so no answer changes when the field is set correctly.
- the misdemeanor classification and the 'fine and/or jail' combination are not outputs. Only the maximums are modeled.
-/

namespace CaliforniaLaw.LAB.S1018

/-- A person wearing a labor union button (LAB 1018). -/
structure Case where
  /-- True if the person wears the button of a labor union of this state (P01). -/
  wearsUnionButton : Bool := false
  /-- True if the person wears it willfully (P01). -/
  willful : Bool := false
  /-- True if the person is entitled to wear the button under the union's rules (P01). -/
  entitledUnderUnionRules : Bool := false
  deriving DecidableEq, Repr

-- "Any person who willfully wears the button of any labor union of this state, unless entitled to
-- wear the button under the rules of such union, is guilty of a misdemeanor"
def offense (c : Case) : Bool :=
  c.wearsUnionButton && c.willful && !c.entitledUnderUnionRules

/-- Maximum fine in cents for the misdemeanor (P01); 0 if no offense is committed. -/
-- "a fine of not more than forty dollars ($40)": 4000 cents.
def maxFineCents (c : Case) : Nat :=
  if offense c then 4000 else 0

/-- Maximum county jail imprisonment in days (P01); 0 if no offense is committed. -/
-- "imprisonment in the county jail for not more than 20 days"
def maxJailDays (c : Case) : Nat :=
  if offense c then 20 else 0

#guard maxFineCents { wearsUnionButton := true, willful := true } == 4000
#guard maxJailDays { wearsUnionButton := true, willful := true } == 20
#guard maxFineCents { wearsUnionButton := true, willful := true, entitledUnderUnionRules := true } == 0
#guard maxJailDays { wearsUnionButton := true, willful := true, entitledUnderUnionRules := true } == 0
#guard maxFineCents { wearsUnionButton := true, willful := false } == 0
#guard maxJailDays { wearsUnionButton := false, willful := true } == 0
#guard maxFineCents {} == 0
#guard maxJailDays {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- offense, max fine (P01): fine not more than $40 = 4000 cents
#guard (maxFineCents {wearsUnionButton := true, willful := true, entitledUnderUnionRules := false} == 4000)

-- offense, max jail (P01): county jail not more than 20 days
#guard (maxJailDays {wearsUnionButton := true, willful := true, entitledUnderUnionRules := false} == 20)

-- entitled, fine (P01): entitled under union rules
#guard (maxFineCents {wearsUnionButton := true, willful := true, entitledUnderUnionRules := true} == 0)

-- entitled, jail (P01): entitled under union rules
#guard (maxJailDays {wearsUnionButton := true, willful := true, entitledUnderUnionRules := true} == 0)

-- not willful, fine (P01): must be willful
#guard (maxFineCents {wearsUnionButton := true, willful := false} == 0)

-- not willful, jail (P01): must be willful
#guard (maxJailDays {wearsUnionButton := true, willful := false} == 0)

-- not wearing, fine (P01): no button worn
#guard (maxFineCents {wearsUnionButton := false, willful := true} == 0)

-- not wearing, jail (P01): no button worn
#guard (maxJailDays {wearsUnionButton := false, willful := true} == 0)

-- defaults fine (P01): nothing done
#guard (maxFineCents {} == 0)

-- defaults jail (P01): nothing done
#guard (maxJailDays {} == 0)

-- offense fine not 40 cents (P01): $40 is 4000 cents
#guard (maxFineCents {wearsUnionButton := true, willful := true} != 40)

-- not willful but not entitled, jail (P01): willfulness missing
#guard (maxJailDays {wearsUnionButton := true, willful := false, entitledUnderUnionRules := false} == 0)

end CaliforniaLaw.LAB.S1018
