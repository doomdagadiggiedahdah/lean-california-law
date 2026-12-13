/-!
# Code of Civil Procedure § 371

Status: **passed**

## The law

Stats. 2016, Ch. 50, Sec. 15 (SB 1005, 2015-16 session). In force from 2017-01-01.

**P01** If spouses are sued together, each may defend for his or her own right, but if one spouse neglects to defend, the other spouse may defend for that spouse’s right also.
-/

/-!
## Choices made where the text is open

- Sued together, one spouse neglects, but the other spouse is not (yet) defending (otherSpouseDefends = false): the section says the other spouse "may defend" for that right, which can be read as a permission that exists whether or not they are currently defending.
-/

/-!
## Points a checker marked as unclear or missing

- if both spouses neglect to defend, the text does not clearly say who 'the other spouse' is. Even so, 'may' describes what a spouse is entitled to do, not what they are currently doing.
- audit 1 case 0: The only stated condition is that one spouse neglects to defend, so the permission ('may') arguably exists whether or not the other spouse is defending yet. But 'also' suggests the right is an add-on for a spouse who is defending in their own right, and if that spouse is not defending either, both have neglected and there is no defending spouse to hold the extra right.
-/

namespace CaliforniaLaw.CCP.S371

/-- Facts about spouses sued together (P01). -/
structure Case where
  /-- Both spouses are sued together in the same action (P01). -/
  suedTogether : Bool := false
  /-- The other spouse (the one who would be defending for the first) is a defendant and is defending the action (P01). -/
  otherSpouseDefends : Bool := true
  /-- One spouse has neglected to defend the action (P01). -/
  spouseNeglectsToDefend : Bool := false
  deriving DecidableEq, Repr

/-- True when the defending spouse may also defend for the neglecting spouse's right (P01).
Does NOT cover whether the defense succeeds, or other procedure. Each spouse may always defend their own right; this is only the extra right. -/
/- P01: "If spouses are sued together, each may defend for his or her own right, but if one spouse neglects to defend,
   the other spouse may defend for that spouse's right also." -/
def mayDefendForOtherSpouse (c : Case) : Bool :=
  c.suedTogether && c.spouseNeglectsToDefend && c.otherSpouseDefends

#guard mayDefendForOtherSpouse {} == false
#guard mayDefendForOtherSpouse { suedTogether := true, spouseNeglectsToDefend := true } == true
#guard mayDefendForOtherSpouse { suedTogether := true, spouseNeglectsToDefend := true, otherSpouseDefends := false } == false
#guard mayDefendForOtherSpouse { suedTogether := true } == false
#guard mayDefendForOtherSpouse { spouseNeglectsToDefend := true } == false
#guard mayDefendForOtherSpouse { suedTogether := false, spouseNeglectsToDefend := true, otherSpouseDefends := true } == false
#guard mayDefendForOtherSpouse { suedTogether := true, spouseNeglectsToDefend := false, otherSpouseDefends := true } == false
#guard mayDefendForOtherSpouse { suedTogether := true, spouseNeglectsToDefend := false, otherSpouseDefends := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- sued together, one neglects, other defends (P01): other may defend for that spouse's right
#guard (mayDefendForOtherSpouse { suedTogether := true, otherSpouseDefends := true, spouseNeglectsToDefend := true } == true)

-- sued together, neglect, default other defends (P01): other may defend for that spouse
#guard (mayDefendForOtherSpouse { suedTogether := true, spouseNeglectsToDefend := true } == true)

-- sued together, no neglect (P01): each defends own right only
#guard (mayDefendForOtherSpouse { suedTogether := true, otherSpouseDefends := true, spouseNeglectsToDefend := false } == false)

-- not sued together, neglect (P01): only when sued together
#guard (mayDefendForOtherSpouse { suedTogether := false, otherSpouseDefends := true, spouseNeglectsToDefend := true } == false)

-- not sued together, no neglect (P01): neither condition
#guard (mayDefendForOtherSpouse { suedTogether := false, otherSpouseDefends := true } == false)

-- not sued together, other not defending, neglect (P01): not sued together
#guard (mayDefendForOtherSpouse { suedTogether := false, otherSpouseDefends := false, spouseNeglectsToDefend := true } == false)

-- sued together, other not defending, no neglect (P01): no neglect
#guard (mayDefendForOtherSpouse { suedTogether := true, otherSpouseDefends := false, spouseNeglectsToDefend := false } == false)

-- nothing, other not defending (P01): not sued together
#guard (mayDefendForOtherSpouse { suedTogether := false, otherSpouseDefends := false } == false)

-- defaults (P01): not sued together
#guard (mayDefendForOtherSpouse {} == false)

-- positive (decide) (P01): neglect by one spouse
#guard (decide (mayDefendForOtherSpouse { suedTogether := true, spouseNeglectsToDefend := true, otherSpouseDefends := true } = true))

-- sued together only (decide) (P01): no neglect
#guard (decide (mayDefendForOtherSpouse { suedTogether := true } = false))

-- neglect only (P01): not sued together
#guard (!(mayDefendForOtherSpouse { spouseNeglectsToDefend := true }))

end CaliforniaLaw.CCP.S371
