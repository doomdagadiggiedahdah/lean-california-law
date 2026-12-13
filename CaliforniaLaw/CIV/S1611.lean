/-!
# Civil Code § 1611

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** When a contract does not determine the amount of the consideration, nor the method by which it is to be ascertained, or when it leaves the amount thereof to the discretion of an interested party, the consideration must be so much money as the object of the contract is reasonably worth.
-/

/-!
## Choices made where the text is open

- "does not determine the amount ... nor the method": I read it as both missing. If a contract fixes the method but not the amount, the section does not apply. Could also be read as either missing.
- If the contract fixes the amount but also leaves it to an interested party's discretion, the facts conflict; I let the discretion limb apply.
- "Reasonably worth" is a court question; taken as the given figure.
- Contract that both determines the amount and leaves the amount to an interested party's discretion: the facts contradict each other, so the words give no answer; left out.
-/

namespace CaliforniaLaw.CIV.S1611

/-- Facts about one contract's consideration. -/
structure Case where
  /-- The contract determines the amount of the consideration (P01). -/
  determinesAmount : Bool := false
  /-- The contract determines the method by which the amount is to be ascertained (P01). -/
  determinesMethod : Bool := false
  /-- The contract leaves the amount to the discretion of an interested party (P01). -/
  leftToInterestedPartyDiscretion : Bool := false
  /-- What the object of the contract is reasonably worth, in cents (P01). -/
  reasonableWorthCents : Nat := 0
  deriving DecidableEq, Repr

/-- The consideration in cents supplied by this section: `some` reasonable worth when the contract determines neither amount nor method, or leaves the amount to an interested party's discretion; `none` when the section does not apply. -/
-- "When a contract does not determine the amount of the consideration, nor the method by which it is to be ascertained, or when it leaves the amount thereof to the discretion of an interested party, the consideration must be so much money as the object of the contract is reasonably worth."
-- "does not determine amount, nor method" = neither; "or" then adds the discretion case.
def considerationCents (c : Case) : Option Nat :=
  if (!c.determinesAmount && !c.determinesMethod) || c.leftToInterestedPartyDiscretion then
    some c.reasonableWorthCents
  else
    none

#guard considerationCents {} == some 0
#guard considerationCents { reasonableWorthCents := 1000 } == some 1000
#guard considerationCents { determinesAmount := true, reasonableWorthCents := 1000 } == none
#guard considerationCents { determinesMethod := true, reasonableWorthCents := 1000 } == none
#guard considerationCents { determinesAmount := true, determinesMethod := true } == none
#guard considerationCents { determinesAmount := true, leftToInterestedPartyDiscretion := true, reasonableWorthCents := 5 } == some 5
#guard considerationCents { determinesMethod := true, leftToInterestedPartyDiscretion := true, reasonableWorthCents := 7 } == some 7
#guard considerationCents { leftToInterestedPartyDiscretion := true, reasonableWorthCents := 1 } == some 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Neither amount nor method (P01): reasonable worth supplied
#guard (considerationCents {reasonableWorthCents := 10000} == some 10000)

-- Neither, worth zero (P01): reasonable worth is 0
#guard (considerationCents {reasonableWorthCents := 0} == some 0)

-- Neither, worth 1 cent (P01): reasonable worth
#guard (considerationCents {reasonableWorthCents := 1} == some 1)

-- Amount determined (P01): contract determines amount
#guard (considerationCents {determinesAmount := true, reasonableWorthCents := 10000} == (none : Option Nat))

-- Method determined (P01): contract determines method
#guard (considerationCents {determinesMethod := true, reasonableWorthCents := 10000} == (none : Option Nat))

-- Both amount and method (P01): section does not apply
#guard (considerationCents {determinesAmount := true, determinesMethod := true, reasonableWorthCents := 500} == (none : Option Nat))

-- Left to interested party discretion (P01): discretion of interested party
#guard (considerationCents {leftToInterestedPartyDiscretion := true, reasonableWorthCents := 7500} == some 7500)

-- Method is interested party discretion (P01): second 'or' branch applies even if a method is given
#guard (considerationCents {determinesMethod := true, leftToInterestedPartyDiscretion := true, reasonableWorthCents := 2500} == some 2500)

-- Neither, plus discretion (P01): applies, worth 0
#guard (considerationCents {leftToInterestedPartyDiscretion := true, reasonableWorthCents := 0} == some 0)

-- Method determined, worth zero (P01): does not apply
#guard (considerationCents {determinesMethod := true} == (none : Option Nat))

-- Large worth (P01): reasonable worth
#guard (considerationCents {reasonableWorthCents := 123456789} == some 123456789)

-- Amount determined, worth zero (P01): does not apply
#guard (considerationCents {determinesAmount := true} == (none : Option Nat))

end CaliforniaLaw.CIV.S1611
