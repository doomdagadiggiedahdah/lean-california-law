/-!
# Business and Professions Code § 16804

Status: **passed**

## The law

Stats. 1953, Ch. 67. In force from between 1953-01-01 and 1955-01-01 (exact day not in files).

**P01** A violation of any provision of this chapter is a misdemeanor punishable by a fine of not less than five hundred dollars ($500) and not more than five thousand dollars ($5,000), or by imprisonment in the county jail not exceeding one year, or both.

**P02** A person violating any provision of this chapter shall be liable, in civil action, to any person aggrieved thereby, for the full amount of damages sustained by reason of the violation.
-/

/-!
## Choices made where the text is open

- "Imprisonment ... not exceeding one year" is taken as 365 days (as the header says); no rule for leap years.
- The section says "by a fine ... or by imprisonment ... or both"; the functions only give the limits, not which punishment a court picks.
-/

/-!
## Points a checker marked as unclear or missing

- one year is taken as 365 days. A year containing Feb 29 would allow 366 days.
- the model gives only bounds. It cannot test whether a particular sentence is valid (fine, jail, or both, with at least one imposed).
-/

namespace CaliforniaLaw.BPC.S16804

/-- Facts about a possible violation of a provision of this chapter. -/
structure Case where
  /-- True if the person violated a provision of this chapter (P01, P02). -/
  violated : Bool := false
  /-- True if the claimant is a person aggrieved by the violation (P02). -/
  claimantAggrieved : Bool := false
  /-- Damages the aggrieved person sustained by reason of the violation, in cents (P02). -/
  damagesSustainedCents : Nat := 0
  deriving DecidableEq, Repr

/-- Minimum fine for the misdemeanor, in cents (P01). 0 if no violation. Fine is an alternative or addition to jail. -/
-- "a fine of not less than five hundred dollars ($500)"
def minFineCents (c : Case) : Nat :=
  if c.violated then 50000 else 0

/-- Maximum fine for the misdemeanor, in cents (P01). 0 if no violation. -/
-- "and not more than five thousand dollars ($5,000)"
def maxFineCents (c : Case) : Nat :=
  if c.violated then 500000 else 0

/-- Maximum county jail term, in days (P01), taking one year as 365 days. 0 if no violation. -/
-- "imprisonment in the county jail not exceeding one year"
def maxJailDays (c : Case) : Nat :=
  if c.violated then 365 else 0

/-- Civil damages owed to the aggrieved person, in cents: the full amount sustained (P02). 0 if no violation or the claimant is not aggrieved. Does NOT cover fines. -/
-- "liable, in civil action, to any person aggrieved thereby, for the full amount of damages
-- sustained by reason of the violation."
def civilDamagesCents (c : Case) : Nat :=
  if c.violated && c.claimantAggrieved then c.damagesSustainedCents else 0

#guard minFineCents { violated := true } == 50000
#guard maxFineCents { violated := true } == 500000
#guard maxJailDays { violated := true } == 365
#guard minFineCents {} == 0
#guard maxFineCents {} == 0
#guard maxJailDays {} == 0
#guard civilDamagesCents { violated := true, claimantAggrieved := true, damagesSustainedCents := 12345 } == 12345
#guard civilDamagesCents { violated := true, claimantAggrieved := false, damagesSustainedCents := 12345 } == 0
#guard civilDamagesCents { violated := false, claimantAggrieved := true, damagesSustainedCents := 12345 } == 0
#guard civilDamagesCents { violated := true, claimantAggrieved := true, damagesSustainedCents := 0 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- minimum fine on violation (P01): $500
#guard (minFineCents {violated := true} == 50000)

-- minimum fine no violation (P01): no violation
#guard (minFineCents {} == 0)

-- maximum fine on violation (P01): $5,000
#guard (maxFineCents {violated := true} == 500000)

-- maximum fine no violation (P01): no violation
#guard (maxFineCents {} == 0)

-- jail maximum (P01): not exceeding one year
#guard (maxJailDays {violated := true} == 365)

-- jail no violation (P01): no violation
#guard (maxJailDays {} == 0)

-- civil damages full amount (P02): full amount of damages
#guard (civilDamagesCents {violated := true, claimantAggrieved := true, damagesSustainedCents := 123456} == 123456)

-- civil damages over max fine (P02): full damages are not capped by fine limits
#guard (civilDamagesCents {violated := true, claimantAggrieved := true, damagesSustainedCents := 900000} == 900000)

-- claimant not aggrieved (P02): liable only to persons aggrieved
#guard (civilDamagesCents {violated := true, damagesSustainedCents := 123456} == 0)

-- no violation, damages claimed (P02): no violation
#guard (civilDamagesCents {claimantAggrieved := true, damagesSustainedCents := 123456} == 0)

-- violation, zero damages (P02): no damages sustained
#guard (civilDamagesCents {violated := true, claimantAggrieved := true} == 0)

-- fine unaffected by damages (P01 P02): fine range fixed
#guard (minFineCents {violated := true, claimantAggrieved := true, damagesSustainedCents := 900000} == 50000)

-- max fine unaffected by damages (P01 P02): fine range fixed
#guard (maxFineCents {violated := true, claimantAggrieved := true, damagesSustainedCents := 900000} == 500000)

end CaliforniaLaw.BPC.S16804
