/-!
# Code of Civil Procedure § 116.221

Status: **passed**

## The law

Stats. 2023, Ch. 861, Sec. 6 (SB 71, 2023-24 session). In force from 2024-01-01.

**P01** In addition to the jurisdiction conferred by Section 116.220, the small claims court has jurisdiction in an action brought by a natural person, if the amount of the demand does not exceed twelve thousand five hundred dollars ($12,500), except as otherwise prohibited by subdivision (c) of Section 116.220 or subdivision (a) of Section 116.231.
-/

/-!
## Points a checker marked as unclear or missing

- demand is a whole number of cents (Nat). A demand with a fractional cent just above $12,500 (e.g. $12,500.005) cannot be expressed; it would exceed the limit by the words. Negligible in practice but not representable.
-/

namespace CaliforniaLaw.CCP.S116_221

/-- Facts about one small claims action, for Code of Civil Procedure Section 116.221 (in force from 2024-01-01). -/
structure Case where
  /-- P01: true if the action is brought by a natural person (a human being). False if the plaintiff is a corporation, partnership, public entity or other non-natural person. -/
  plaintiffIsNaturalPerson : Bool := true
  /-- P01: the amount of the demand, in cents (for example $12,500 is 1250000). -/
  demandCents : Nat := 0
  /-- P01: true if subdivision (c) of Section 116.220 prohibits this action from being heard in small claims court. That subdivision is not in the section, so this is one yes/no fact decided outside it. -/
  prohibitedBy116_220c : Bool := false
  /-- P01: true if subdivision (a) of Section 116.231 prohibits this action. That subdivision is not in the section, so this is one yes/no fact decided outside it. -/
  prohibitedBy116_231a : Bool := false
  deriving DecidableEq, Repr

/-- P01: true if the small claims court has jurisdiction over this action under Section 116.221 (the additional jurisdiction for natural-person plaintiffs, demand up to $12,500). False means this section gives no jurisdiction. It does NOT cover jurisdiction conferred by Section 116.220 itself, and does not cover venue, filing limits, or any other requirement. -/
-- P01: "the small claims court has jurisdiction in an action brought by a natural person,
-- if the amount of the demand does not exceed twelve thousand five hundred dollars ($12,500),
-- except as otherwise prohibited by subdivision (c) of Section 116.220 or subdivision (a)
-- of Section 116.231."
-- The "except" covers both prohibitions: either one removes jurisdiction.
-- "does not exceed" means demand <= 1250000 cents (exactly $12,500 is allowed).
def hasJurisdiction (c : Case) : Bool :=
  c.plaintiffIsNaturalPerson && decide (c.demandCents ≤ 1250000)
    && !c.prohibitedBy116_220c && !c.prohibitedBy116_231a

-- Tests
#guard hasJurisdiction {} == true
#guard hasJurisdiction { demandCents := 1250000 } == true
#guard hasJurisdiction { demandCents := 1250001 } == false
#guard hasJurisdiction { demandCents := 1249999 } == true
#guard hasJurisdiction { plaintiffIsNaturalPerson := false } == false
#guard hasJurisdiction { prohibitedBy116_220c := true } == false
#guard hasJurisdiction { prohibitedBy116_231a := true } == false
#guard hasJurisdiction { prohibitedBy116_220c := true, prohibitedBy116_231a := true } == false
#guard hasJurisdiction { demandCents := 0 } == true
#guard hasJurisdiction { plaintiffIsNaturalPerson := false, demandCents := 1250001 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- natural person, exactly $12,500 (P01): does not exceed $12,500: equal is allowed
#guard (hasJurisdiction {plaintiffIsNaturalPerson := true, demandCents := 1250000} == true)

-- natural person, $12,499.99 (P01): one cent under the limit
#guard (hasJurisdiction {plaintiffIsNaturalPerson := true, demandCents := 1249999} == true)

-- natural person, $12,500.01 (P01): one cent over the limit exceeds $12,500
#guard (hasJurisdiction {plaintiffIsNaturalPerson := true, demandCents := 1250001} == false)

-- natural person, $5,000 (P01): well under the limit
#guard (hasJurisdiction {plaintiffIsNaturalPerson := true, demandCents := 500000} == true)

-- natural person, $20,000 (P01): well over the limit
#guard (hasJurisdiction {plaintiffIsNaturalPerson := true, demandCents := 2000000} == false)

-- natural person, $0 demand (P01): zero does not exceed $12,500
#guard (hasJurisdiction {plaintiffIsNaturalPerson := true, demandCents := 0} == true)

-- non-natural person, $5,000 (P01): section covers only actions brought by a natural person
#guard (hasJurisdiction {plaintiffIsNaturalPerson := false, demandCents := 500000} == false)

-- non-natural person, exactly $12,500 (P01): not a natural person, even at the limit
#guard (hasJurisdiction {plaintiffIsNaturalPerson := false, demandCents := 1250000} == false)

-- non-natural person, over limit (P01): fails both conditions
#guard (hasJurisdiction {plaintiffIsNaturalPerson := false, demandCents := 1250001} == false)

-- natural person, under limit, 116.220(c) prohibits (P01): except as prohibited by 116.220(c)
#guard (hasJurisdiction {plaintiffIsNaturalPerson := true, demandCents := 500000, prohibitedBy116_220c := true} == false)

-- natural person, under limit, 116.231(a) prohibits (P01): except as prohibited by 116.231(a)
#guard (hasJurisdiction {plaintiffIsNaturalPerson := true, demandCents := 500000, prohibitedBy116_231a := true} == false)

-- natural person, under limit, both prohibit (P01): both exceptions apply
#guard (hasJurisdiction {plaintiffIsNaturalPerson := true, demandCents := 500000, prohibitedBy116_220c := true, prohibitedBy116_231a := true} == false)

-- natural person, exactly $12,500, 116.220(c) prohibits (P01): at the limit but prohibited
#guard (hasJurisdiction {plaintiffIsNaturalPerson := true, demandCents := 1250000, prohibitedBy116_220c := true} == false)

-- natural person, exactly $12,500, 116.231(a) prohibits (P01): at the limit but prohibited
#guard (hasJurisdiction {plaintiffIsNaturalPerson := true, demandCents := 1250000, prohibitedBy116_231a := true} == false)

-- natural person, over limit, prohibited (P01): over limit and prohibited
#guard (hasJurisdiction {plaintiffIsNaturalPerson := true, demandCents := 1250001, prohibitedBy116_220c := true} == false)

-- non-natural person, under limit, 116.231(a) prohibits (P01): not a natural person and prohibited
#guard (hasJurisdiction {plaintiffIsNaturalPerson := false, demandCents := 500000, prohibitedBy116_231a := true} == false)

-- all defaults (P01): natural person, $0 demand, no prohibition
#guard (hasJurisdiction {} == true)

end CaliforniaLaw.CCP.S116_221
