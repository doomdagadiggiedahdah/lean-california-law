/-!
# Civil Code § 1714.3

Status: **passed**

## The law

Stats. 1986, Ch. 1099, Sec. 1. In force from between 1986-01-01 and 1988-01-01 (exact day not in files).

**P01** Civil liability for any injury to the person or property of another proximately caused by the discharge of a firearm by a minor under the age of 18 years shall be imputed to a parent or guardian having custody and control of the minor for all purposes of civil damages, and such parent or guardian shall be jointly and severally liable with such minor for any damages resulting from such act, if such parent or guardian either permitted the minor to have the firearm or left the firearm in a place accessible to the minor.

**P02** The liability imposed by this section is in addition to any liability otherwise imposed by law.

**P03** However, no person, or group of persons collectively, shall incur liability under this section in any amount exceeding thirty thousand dollars ($30,000) for injury to or death of one person as a result of any one occurrence or, subject to the limit as to one person, exceeding sixty thousand dollars ($60,000) for injury to or death of all persons as a result of any one such occurrence.
-/

/-!
## Choices made where the text is open

- Does the $30,000 per-person cap apply before the $60,000 total cap? I read it that way ("subject to the limit as to one person"): each person is capped, then the sum is capped.
- The caps cover all liable parents or guardians collectively ("no person, or group of persons collectively"). I model one combined amount. Is that right?
- Does "left the firearm in a place accessible" need any knowledge or fault? I assumed it doesn't.
- The caps in P03 are written for "injury to or death of" persons, but P01 also covers damage to property. The section doesn't say whether property damage counts toward the $30,000 / $60,000 limits. The header puts property damage into the per-person figures, so no cases were written that split property damage from injury.
-/

/-!
## Points a checker marked as unclear or missing

- P03 caps liability for 'injury to or death of' persons and does not mention property damage, which P01 makes recoverable. The code puts all damages, property included, under the $30,000 per-person and $60,000 per-occurrence caps. That is a defensible reading, but property damage could be read as uncapped.
- The code applies the cap to the parents/guardians collectively, following 'no person, or group of persons collectively'. That is a fair reading.
- There is no field for whether the injury was proximately caused by the minor discharging the firearm. The code assumes it from the damages list.
-/

namespace CaliforniaLaw.CIV.S1714_3

/-- A firearm discharge by a minor and the resulting injuries (P01-P03). -/
structure Case where
  /-- Age of the minor who discharged the firearm, in years (P01). -/
  minorAge : Nat := 0
  /-- Parent or guardian has custody and control of the minor (P01). -/
  parentHasCustody : Bool := true
  /-- The parent or guardian permitted the minor to have the firearm (P01). -/
  permittedFirearm : Bool := false
  /-- The parent or guardian left the firearm in a place accessible to the minor (P01). -/
  leftAccessible : Bool := false
  /-- Damages in cents for each injured person (injury to person or property proximately caused by the discharge) in this one occurrence, one entry per person (P01, P03). -/
  damagesPerPersonCents : List Nat := []
  deriving DecidableEq, Repr

-- "a minor under the age of 18 years ... a parent or guardian having custody and control of the minor
-- ... if such parent or guardian either permitted the minor to have the firearm or left the firearm
-- in a place accessible to the minor."
def liableUnderSection (c : Case) : Bool :=
  c.minorAge < 18 && c.parentHasCustody && (c.permittedFirearm || c.leftAccessible)

-- "in any amount exceeding thirty thousand dollars ($30,000) for injury to or death of one person"
def perPersonCapCents : Nat := 3000000

-- "exceeding sixty thousand dollars ($60,000) for injury to or death of all persons ... subject to
-- the limit as to one person"
def perOccurrenceCapCents : Nat := 6000000

def cappedSum (l : List Nat) : Nat :=
  l.foldl (fun acc d => acc + min d perPersonCapCents) 0

/-- Maximum total amount in cents that the parent or guardian is liable for under this section for the one occurrence (P01, P03): 0 if not liable; otherwise each person's damages capped at $30,000 (3,000,000 cents), and the sum capped at $60,000 (6,000,000 cents). Does NOT cover liability otherwise imposed by law (P02), or the minor's own liability. -/
-- Each person is capped first, then the total ("subject to the limit as to one person").
-- The cap is applied to the parents/guardians collectively ("or group of persons collectively").
def parentLiabilityCents (c : Case) : Nat :=
  if liableUnderSection c then min (cappedSum c.damagesPerPersonCents) perOccurrenceCapCents else 0

#guard parentLiabilityCents { minorAge := 17, permittedFirearm := true, damagesPerPersonCents := [1000000] } == 1000000
#guard parentLiabilityCents { minorAge := 18, permittedFirearm := true, damagesPerPersonCents := [1000000] } == 0
#guard parentLiabilityCents { minorAge := 17, leftAccessible := true, damagesPerPersonCents := [1000000] } == 1000000
#guard parentLiabilityCents { minorAge := 17, damagesPerPersonCents := [1000000] } == 0
#guard parentLiabilityCents { minorAge := 17, parentHasCustody := false, permittedFirearm := true, damagesPerPersonCents := [1000000] } == 0
#guard parentLiabilityCents { minorAge := 10, permittedFirearm := true, damagesPerPersonCents := [3000000] } == 3000000
#guard parentLiabilityCents { minorAge := 10, permittedFirearm := true, damagesPerPersonCents := [3000001] } == 3000000
#guard parentLiabilityCents { minorAge := 10, permittedFirearm := true, damagesPerPersonCents := [2999999] } == 2999999
#guard parentLiabilityCents { minorAge := 10, permittedFirearm := true, damagesPerPersonCents := [3000000, 3000000] } == 6000000
#guard parentLiabilityCents { minorAge := 10, permittedFirearm := true, damagesPerPersonCents := [5000000, 5000000, 5000000] } == 6000000
#guard parentLiabilityCents { minorAge := 10, permittedFirearm := true, damagesPerPersonCents := [] } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one person $10,000 (P01): under per-person cap
#guard (parentLiabilityCents {minorAge := 15, permittedFirearm := true, damagesPerPersonCents := [1000000]} == 1000000)

-- one person exactly $30,000 (P03): at cap
#guard (parentLiabilityCents {minorAge := 15, permittedFirearm := true, damagesPerPersonCents := [3000000]} == 3000000)

-- one person $29,999.99 (P03): under cap
#guard (parentLiabilityCents {minorAge := 15, permittedFirearm := true, damagesPerPersonCents := [2999999]} == 2999999)

-- one person $30,000.01 (P03): capped at $30,000
#guard (parentLiabilityCents {minorAge := 15, permittedFirearm := true, damagesPerPersonCents := [3000001]} == 3000000)

-- two at cap (P03): 30k+30k = 60k, at total cap
#guard (parentLiabilityCents {minorAge := 15, permittedFirearm := true, damagesPerPersonCents := [3000000, 3000000]} == 6000000)

-- three people over total (P03): 60,000.01 capped at 60k
#guard (parentLiabilityCents {minorAge := 15, permittedFirearm := true, damagesPerPersonCents := [3000000, 3000000, 1]} == 6000000)

-- three under per-person, sum one under total (P03): sum 5,999,999 under 6,000,000
#guard (parentLiabilityCents {minorAge := 15, permittedFirearm := true, damagesPerPersonCents := [2000000, 2000000, 1999999]} == 5999999)

-- three large (P03): each capped to 30k, sum 90k capped to 60k
#guard (parentLiabilityCents {minorAge := 15, permittedFirearm := true, damagesPerPersonCents := [5000000, 5000000, 5000000]} == 6000000)

-- per-person cap before sum (P03): 50k capped to 30k + 10k = 40k
#guard (parentLiabilityCents {minorAge := 15, permittedFirearm := true, damagesPerPersonCents := [5000000, 1000000]} == 4000000)

-- age 17 (P01): under 18
#guard (parentLiabilityCents {minorAge := 17, permittedFirearm := true, damagesPerPersonCents := [1000000]} == 1000000)

-- age 18 (P01): not under 18
#guard (parentLiabilityCents {minorAge := 18, permittedFirearm := true, damagesPerPersonCents := [1000000]} == 0)

-- age 19 (P01): not a minor
#guard (parentLiabilityCents {minorAge := 19, permittedFirearm := true, damagesPerPersonCents := [1000000]} == 0)

-- left accessible only (P01): either condition suffices
#guard (parentLiabilityCents {minorAge := 12, leftAccessible := true, damagesPerPersonCents := [1000000]} == 1000000)

-- neither permitted nor accessible (P01): one condition needed
#guard (parentLiabilityCents {minorAge := 12, damagesPerPersonCents := [1000000]} == 0)

-- no custody (P01): custody and control required
#guard (parentLiabilityCents {minorAge := 12, parentHasCustody := false, permittedFirearm := true, damagesPerPersonCents := [1000000]} == 0)

-- no injured persons (P01): no damages
#guard (parentLiabilityCents {minorAge := 12, permittedFirearm := true, damagesPerPersonCents := []} == 0)

-- both conditions, age 17, over caps (P01 P03): 30k+25k+5k = 60k
#guard (parentLiabilityCents {minorAge := 17, permittedFirearm := true, leftAccessible := true, damagesPerPersonCents := [4000000, 2500000, 500000]} == 6000000)

end CaliforniaLaw.CIV.S1714_3
