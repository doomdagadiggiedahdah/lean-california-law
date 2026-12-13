/-!
# Code of Civil Procedure § 388

Status: **passed**

## The law

Stats. 1992, Ch. 178, Sec. 26 (SB 1496, 1991-92 session). In force from 1993-01-01.

**P01** In an action brought by a party for relief of any nature other than solely for money damages where a pleading alleges facts or issues concerning alleged pollution or adverse environmental effects which could affect the public generally, the party filing the pleading shall furnish a copy to the Attorney General of the State of California.

**P02** The copy shall be furnished by the party filing the pleading within 10 days after filing.
-/

/-!
## Choices made where the text is open

- "Within 10 days after filing": calendar days vs court days is not stated; modelled as the number 10 only.
- "Could affect the public generally" is a judgment for a court; taken as given by the header fact.
-/

/-!
## Points a checker marked as unclear or missing

- the facts do not say whether the case is an action brought by a party or which party filed the pleading. The duty is on 'the party filing the pleading', which can be any party and not only the plaintiff. The function only returns the deadline, not who owes it.
-/

namespace CaliforniaLaw.CCP.S388

/-- Facts about a pleading (CCP 388). -/
structure Case where
  /-- P01: the action is for relief of any nature other than solely money damages (false if only money damages are sought). -/
  reliefOtherThanSolelyMoneyDamages : Bool := false
  /-- P01: the pleading alleges facts or issues concerning alleged pollution or adverse environmental effects. -/
  allegesPollutionOrEnvironmentalEffects : Bool := false
  /-- P01: those alleged effects could affect the public generally. -/
  couldAffectPublicGenerally : Bool := false
  deriving DecidableEq, Repr

/-- Number of days after filing within which the filing party must furnish a copy of the pleading to the California Attorney General (P02), or `none` if no copy is required. Does NOT cover consequences of failing to furnish a copy. -/
-- P01: "In an action brought by a party for relief of any nature other than solely for money
-- damages where a pleading alleges facts or issues concerning alleged pollution or adverse
-- environmental effects which could affect the public generally, the party filing the pleading
-- shall furnish a copy to the Attorney General"
-- P02: "The copy shall be furnished by the party filing the pleading within 10 days after filing."
-- All three conditions must hold (plainest reading).
def copyDeadlineDays (c : Case) : Option Nat :=
  if c.reliefOtherThanSolelyMoneyDamages && c.allegesPollutionOrEnvironmentalEffects
      && c.couldAffectPublicGenerally then some 10 else none

#guard copyDeadlineDays {} == none
#guard copyDeadlineDays { reliefOtherThanSolelyMoneyDamages := true, allegesPollutionOrEnvironmentalEffects := true, couldAffectPublicGenerally := true } == some 10
#guard copyDeadlineDays { allegesPollutionOrEnvironmentalEffects := true, couldAffectPublicGenerally := true } == none
#guard copyDeadlineDays { reliefOtherThanSolelyMoneyDamages := true, couldAffectPublicGenerally := true } == none
#guard copyDeadlineDays { reliefOtherThanSolelyMoneyDamages := true, allegesPollutionOrEnvironmentalEffects := true } == none
#guard copyDeadlineDays { reliefOtherThanSolelyMoneyDamages := true } == none
#guard copyDeadlineDays { allegesPollutionOrEnvironmentalEffects := true } == none
#guard copyDeadlineDays { couldAffectPublicGenerally := true } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01 P02): copy within 10 days after filing
#guard (copyDeadlineDays {reliefOtherThanSolelyMoneyDamages := true, allegesPollutionOrEnvironmentalEffects := true, couldAffectPublicGenerally := true} == some 10)

-- solely money damages (P01): action solely for money damages is outside P01
#guard (copyDeadlineDays {reliefOtherThanSolelyMoneyDamages := false, allegesPollutionOrEnvironmentalEffects := true, couldAffectPublicGenerally := true} == (none : Option Nat))

-- no pollution allegations (P01): pleading must allege pollution/environmental effects
#guard (copyDeadlineDays {reliefOtherThanSolelyMoneyDamages := true, allegesPollutionOrEnvironmentalEffects := false, couldAffectPublicGenerally := true} == (none : Option Nat))

-- not affecting public generally (P01): effects must be ones that could affect the public generally
#guard (copyDeadlineDays {reliefOtherThanSolelyMoneyDamages := true, allegesPollutionOrEnvironmentalEffects := true, couldAffectPublicGenerally := false} == (none : Option Nat))

-- nothing true (P01): no condition met
#guard (copyDeadlineDays {} == (none : Option Nat))

-- only relief condition (P01): no environmental allegations
#guard (copyDeadlineDays {reliefOtherThanSolelyMoneyDamages := true} == (none : Option Nat))

-- only pollution allegation (P01): money damages only and no public effect
#guard (copyDeadlineDays {allegesPollutionOrEnvironmentalEffects := true} == (none : Option Nat))

-- only public effect (P01): other conditions missing
#guard (copyDeadlineDays {couldAffectPublicGenerally := true} == (none : Option Nat))

-- money damages only, no public effect (P01): two conditions fail
#guard (copyDeadlineDays {allegesPollutionOrEnvironmentalEffects := true, couldAffectPublicGenerally := false} == (none : Option Nat))

-- deadline is not 9 (P02): deadline is exactly 10 days
#guard (copyDeadlineDays {reliefOtherThanSolelyMoneyDamages := true, allegesPollutionOrEnvironmentalEffects := true, couldAffectPublicGenerally := true} != some 9)

-- deadline is not 11 (P02): deadline is exactly 10 days
#guard (copyDeadlineDays {reliefOtherThanSolelyMoneyDamages := true, allegesPollutionOrEnvironmentalEffects := true, couldAffectPublicGenerally := true} != some 11)

-- relief and public but no allegation (P01): no pollution allegation
#guard (copyDeadlineDays {reliefOtherThanSolelyMoneyDamages := true, couldAffectPublicGenerally := true} == (none : Option Nat))

end CaliforniaLaw.CCP.S388
