/-!
# Business and Professions Code § 17082

Status: **passed**

## The law

Stats. 1959, Ch. 2074. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** In any action under this chapter, it is not necessary to allege or prove actual damages or the threat thereof, or actual injury or the threat thereof, to the plaintiff.

**P02** But, in addition to injunctive relief, any plaintiff in any such action shall be entitled to recover three times the amount of the actual damages, if any, sustained by the plaintiff, as well as three times the actual damages, if any, sustained by any person who has assigned to the plaintiff his claim for damages resulting from a violation of this chapter.

**P03** In any action under this chapter in which judgment is entered against the defendant the plaintiff shall be awarded
a reasonable attorney’s fee together with the costs of suit.

**P04** The amendments to this section adopted at the 1959 Regular Session of the Legislature do not apply to any action commenced prior to September 18, 1959.
-/

/-!
## Choices made where the text is open

- For actions begun before Sept 18, 1959 the section does not say which version applies; the functions return none.
- P04 says "do not apply to any action commenced prior to September 18, 1959": I treat exactly Sept 18, 1959 as covered by the amendments (the header flag decides).
- "Three times the actual damages" could be read as including or replacing the actual damages (trebled total vs. extra double); I read it as total of three times.
- The section does not say if fees and costs are awarded when the plaintiff has no actual damages; judgment alone triggers them.
- Whether treble damages can be recovered when no judgment is entered against the defendant. P02 says "entitled to recover" without tying it to judgment, so I did not test this.
-/

/-!
## Points a checker marked as unclear or missing

- P04 only says the 1959 amendments do not apply to actions commenced before 1959-09-18. The files do not show which text the amendments changed, so returning none for both damages and fees in those actions is a fair reading. The code models the boundary date as a Bool, so it cannot misplace it.
- injunctive relief (P02) is not modeled. The output docs say it is excluded, so no answer changes.
- the reasonable fee and the costs are inputs, not computed. The section gives no formula for them.
-/

namespace CaliforniaLaw.BPC.S17082

/-- A plaintiff's action under the chapter (BPC 17082). -/
structure Case where
  /-- Actual damages sustained by the plaintiff, in cents; 0 if none (P02). -/
  plaintiffActualDamagesCents : Nat := 0
  /-- Actual damages, in cents, sustained by persons who assigned their damage claims to the plaintiff (P02). -/
  assignorsActualDamagesCents : Nat := 0
  /-- True if judgment was entered against the defendant (P03). -/
  judgmentAgainstDefendant : Bool := true
  /-- Reasonable attorney's fee in cents (P03). -/
  reasonableAttorneyFeeCents : Nat := 0
  /-- Costs of suit in cents (P03). -/
  costsOfSuitCents : Nat := 0
  /-- True if the action was commenced before September 18, 1959, so the 1959 amendments do not apply (P04). -/
  commencedBeforeSept18_1959 : Bool := false
  deriving DecidableEq, Repr

/-- Money damages in cents the plaintiff may recover: three times (plaintiff's plus assignors' actual damages) (P02). Returns none if the action began before Sept 18, 1959, since the section does not say what applies then. Excludes injunctive relief, fees and costs. -/
-- "any plaintiff in any such action shall be entitled to recover three times the amount of the
-- actual damages, if any, sustained by the plaintiff, as well as three times the actual damages,
-- if any, sustained by any person who has assigned to the plaintiff his claim"
-- "The amendments ... do not apply to any action commenced prior to September 18, 1959."
def trebleDamagesCents (c : Case) : Option Nat :=
  if c.commencedBeforeSept18_1959 then none
  else some (3 * (c.plaintiffActualDamagesCents + c.assignorsActualDamagesCents))

/-- Attorney's fee plus costs in cents awarded to the plaintiff (P03); 0 if no judgment against the defendant. None if the action began before Sept 18, 1959. Excludes damages. -/
-- "In any action under this chapter in which judgment is entered against the defendant the
-- plaintiff shall be awarded a reasonable attorney's fee together with the costs of suit."
def feesAndCostsCents (c : Case) : Option Nat :=
  if c.commencedBeforeSept18_1959 then none
  else if c.judgmentAgainstDefendant then some (c.reasonableAttorneyFeeCents + c.costsOfSuitCents)
  else some 0

#guard trebleDamagesCents {} == some 0
#guard trebleDamagesCents { plaintiffActualDamagesCents := 100 } == some 300
#guard trebleDamagesCents { plaintiffActualDamagesCents := 100, assignorsActualDamagesCents := 50 } == some 450
#guard trebleDamagesCents { assignorsActualDamagesCents := 1 } == some 3
#guard trebleDamagesCents { plaintiffActualDamagesCents := 100, commencedBeforeSept18_1959 := true } == none
#guard feesAndCostsCents { reasonableAttorneyFeeCents := 500, costsOfSuitCents := 70 } == some 570
#guard feesAndCostsCents { judgmentAgainstDefendant := false, reasonableAttorneyFeeCents := 500, costsOfSuitCents := 70 } == some 0
#guard feesAndCostsCents { commencedBeforeSept18_1959 := true, reasonableAttorneyFeeCents := 500 } == none
#guard feesAndCostsCents {} == some 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plaintiff damages only (P02): 3 x 10000
#guard (trebleDamagesCents {plaintiffActualDamagesCents := 10000} == some 30000)

-- plaintiff plus assignor damages (P02): 3 x 10000 + 3 x 5000
#guard (trebleDamagesCents {plaintiffActualDamagesCents := 10000, assignorsActualDamagesCents := 5000} == some 45000)

-- assignor damages only (P02): 3 x 2000
#guard (trebleDamagesCents {assignorsActualDamagesCents := 2000} == some 6000)

-- no damages (P01 P02): damages not required; three times zero is zero
#guard (trebleDamagesCents {} == some 0)

-- one cent (P02): 3 x 1
#guard (trebleDamagesCents {plaintiffActualDamagesCents := 1} == some 3)

-- odd amounts (P02): 3 x 19134 = 57402
#guard (trebleDamagesCents {plaintiffActualDamagesCents := 12345, assignorsActualDamagesCents := 6789} == some 57402)

-- pre-Sept 18 1959 action, damages (P04): amendments do not apply; section silent
#guard (trebleDamagesCents {plaintiffActualDamagesCents := 10000, commencedBeforeSept18_1959 := true} == (none : Option Nat))

-- fees and costs with judgment (P03): fee plus costs
#guard (feesAndCostsCents {judgmentAgainstDefendant := true, reasonableAttorneyFeeCents := 50000, costsOfSuitCents := 3000} == some 53000)

-- no judgment against defendant (P03): award only when judgment entered against defendant
#guard (feesAndCostsCents {judgmentAgainstDefendant := false, reasonableAttorneyFeeCents := 50000, costsOfSuitCents := 3000} == some 0)

-- pre-1959 action, fees (P04): amendments do not apply
#guard (feesAndCostsCents {reasonableAttorneyFeeCents := 50000, costsOfSuitCents := 3000, commencedBeforeSept18_1959 := true} == (none : Option Nat))

-- zero fee and costs (P03): 0 + 0
#guard (feesAndCostsCents {} == some 0)

-- pre-1959, no judgment (P04): pre-1959 gives none
#guard (feesAndCostsCents {judgmentAgainstDefendant := false, commencedBeforeSept18_1959 := true} == (none : Option Nat))

-- costs only (P03): default judgment against defendant; 0 + 1234
#guard (feesAndCostsCents {costsOfSuitCents := 1234} == some 1234)

-- treble excludes fees (P02): fees and costs not in damages
#guard (trebleDamagesCents {plaintiffActualDamagesCents := 100, reasonableAttorneyFeeCents := 50000, costsOfSuitCents := 3000} == some 300)

-- fees exclude damages (P03): damages not in fee award
#guard (feesAndCostsCents {plaintiffActualDamagesCents := 100000, reasonableAttorneyFeeCents := 700} == some 700)

end CaliforniaLaw.BPC.S17082
