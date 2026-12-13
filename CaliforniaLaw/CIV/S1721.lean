/-!
# Civil Code § 1721

Status: **passed**

## The law

Stats. 1983, Ch. 474, Sec. 1. In force from between 1983-01-01 and 1985-01-01 (exact day not in files).

**P01** In an action for the intentional and malicious destruction of real or personal property at a site where substantial improvements to real property are under construction, upon judgment in favor of the plaintiff, the court may, in its discretion, award the plaintiff an amount not to exceed three times the amount of actual damages, and may award reasonable attorney’s fees.
-/

/-!
## Choices made where the text is open

- Is "not to exceed three times the amount of actual damages" a cap on the total award (read that way, as the header says) or on a punitive add-on beyond actual damages?
- Reasonable attorney's fees are not modelled (discretionary, no amount fixed by the text). Confirm that is intended.
- The award is discretionary ("may"); the rule only gives the ceiling, not whether the court awards anything.
- What counts as "substantial improvements" and "intentional and malicious" is taken as given in the facts.
- Whether "three times the amount of actual damages" is the total award or an amount on top of actual damages; the header treats it as the total, so only 3x cases are given.
- Whether destruction that is intentional but not malicious (or the reverse) qualifies; the header has one combined flag, so not tested separately.
-/

namespace CaliforniaLaw.CIV.S1721

/-- Facts about a lawsuit over destruction of property (CIV 1721). -/
structure Case where
  /-- True if the action is for destruction of real or personal property (P01). -/
  isPropertyDestruction : Bool := true
  /-- True if the destruction was intentional and malicious (P01). -/
  intentionalAndMalicious : Bool := false
  /-- True if the site is one where substantial improvements to real property are under construction (P01). -/
  atConstructionSite : Bool := false
  /-- True if judgment was entered in favor of the plaintiff (P01). -/
  judgmentForPlaintiff : Bool := false
  /-- Plaintiff's actual damages, in cents (P01). -/
  actualDamagesCents : Nat := 0
  deriving DecidableEq, Repr

/-- Largest total damages award in cents the court may give under this section (three times actual damages), or 0 if the section does not apply. The award is discretionary; attorney's fees are NOT included. -/
-- "In an action for the intentional and malicious destruction of real or personal property at a site
-- where substantial improvements to real property are under construction, upon judgment in favor of
-- the plaintiff, the court may, in its discretion, award the plaintiff an amount not to exceed three
-- times the amount of actual damages"
-- Reading: "not to exceed three times actual damages" is read as a cap on the total award, as the header says.
def maxAwardCents (c : Case) : Nat :=
  if c.isPropertyDestruction && c.intentionalAndMalicious && c.atConstructionSite && c.judgmentForPlaintiff then
    3 * c.actualDamagesCents
  else
    0

#guard maxAwardCents { intentionalAndMalicious := true, atConstructionSite := true, judgmentForPlaintiff := true, actualDamagesCents := 100 } == 300
#guard maxAwardCents { intentionalAndMalicious := true, atConstructionSite := true, judgmentForPlaintiff := true, actualDamagesCents := 0 } == 0
#guard maxAwardCents { intentionalAndMalicious := true, atConstructionSite := true, judgmentForPlaintiff := true, actualDamagesCents := 1 } == 3
#guard maxAwardCents { intentionalAndMalicious := false, atConstructionSite := true, judgmentForPlaintiff := true, actualDamagesCents := 100 } == 0
#guard maxAwardCents { intentionalAndMalicious := true, atConstructionSite := false, judgmentForPlaintiff := true, actualDamagesCents := 100 } == 0
#guard maxAwardCents { intentionalAndMalicious := true, atConstructionSite := true, judgmentForPlaintiff := false, actualDamagesCents := 100 } == 0
#guard maxAwardCents { isPropertyDestruction := false, intentionalAndMalicious := true, atConstructionSite := true, judgmentForPlaintiff := true, actualDamagesCents := 100 } == 0
#guard maxAwardCents { intentionalAndMalicious := true, atConstructionSite := true, judgmentForPlaintiff := true, actualDamagesCents := 12345 } == 37035

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met, 1000 actual (P01): not to exceed three times actual damages
#guard (maxAwardCents {isPropertyDestruction := true, intentionalAndMalicious := true, atConstructionSite := true, judgmentForPlaintiff := true, actualDamagesCents := 1000} == 3000)

-- all conditions met, 1 cent actual (P01): 3 x 1
#guard (maxAwardCents {isPropertyDestruction := true, intentionalAndMalicious := true, atConstructionSite := true, judgmentForPlaintiff := true, actualDamagesCents := 1} == 3)

-- all conditions met, 12345 actual (P01): 3 x 12345 = 37035
#guard (maxAwardCents {isPropertyDestruction := true, intentionalAndMalicious := true, atConstructionSite := true, judgmentForPlaintiff := true, actualDamagesCents := 12345} == 37035)

-- all conditions met, zero actual (P01): three times zero is zero
#guard (maxAwardCents {isPropertyDestruction := true, intentionalAndMalicious := true, atConstructionSite := true, judgmentForPlaintiff := true, actualDamagesCents := 0} == 0)

-- not intentional and malicious (P01): requires intentional and malicious destruction
#guard (maxAwardCents {isPropertyDestruction := true, intentionalAndMalicious := false, atConstructionSite := true, judgmentForPlaintiff := true, actualDamagesCents := 1000} == 0)

-- not at construction site (P01): requires site where substantial improvements are under construction
#guard (maxAwardCents {isPropertyDestruction := true, intentionalAndMalicious := true, atConstructionSite := false, judgmentForPlaintiff := true, actualDamagesCents := 1000} == 0)

-- judgment for defendant (P01): upon judgment in favor of the plaintiff
#guard (maxAwardCents {isPropertyDestruction := true, intentionalAndMalicious := true, atConstructionSite := true, judgmentForPlaintiff := false, actualDamagesCents := 1000} == 0)

-- not a property destruction action (P01): action must be for destruction of property
#guard (maxAwardCents {isPropertyDestruction := false, intentionalAndMalicious := true, atConstructionSite := true, judgmentForPlaintiff := true, actualDamagesCents := 1000} == 0)

-- defaults (P01): not malicious, not at site, no judgment
#guard (maxAwardCents {actualDamagesCents := 5000} == 0)

-- malicious but nothing else (P01): site and judgment missing
#guard (maxAwardCents {intentionalAndMalicious := true, actualDamagesCents := 5000} == 0)

-- site and judgment but not malicious, large damages (P01): malice missing
#guard (maxAwardCents {atConstructionSite := true, judgmentForPlaintiff := true, actualDamagesCents := 1000000} == 0)

-- all met, 1000000 actual (P01): 3 x 1000000
#guard (maxAwardCents {intentionalAndMalicious := true, atConstructionSite := true, judgmentForPlaintiff := true, actualDamagesCents := 1000000} == 3000000)

end CaliforniaLaw.CIV.S1721
