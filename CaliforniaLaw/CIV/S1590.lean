/-!
# Civil Code § 1590

Status: **passed**

## The law

Stats. 1939, Ch. 128. In force from between 1939-01-01 and 1941-01-01 (exact day not in files).

**P01** Where either party to a contemplated marriage in this State makes a gift of money or property to the other on the basis or assumption that the marriage will take place, in the event that the donee refuses to enter into the marriage as contemplated or that it is given up by mutual consent, the donor may recover such gift or such part of its value as may, under all of the circumstances of the case, be found by a court or jury to be just.
-/

/-!
## Choices made where the text is open

- The amount recoverable is left to the court or jury ("just" under all the circumstances); it is taken as an input and capped at the gift value. A person must decide whether any cap other than gift value applies.
- If the donor refuses or the engagement ends some other way, the text gives no right to recover; read as no recovery. Courts may read it differently (for example if the donor is without fault).
- If the marriage took place, no recovery is modelled.
-/

/-!
## Points a checker marked as unclear or missing

- 'recover such gift' (the gift itself, in specie) is modeled only as a cents amount capped at the gift's value. This is a fair simplification.
- when the donor refuses or the marriage fails for another reason (for example death), the section is silent. The code returns some 0, which is a fair reading of 'no right under this section'.
- 'in this State' could attach to the marriage or to the parties. A single Bool covers it.
- the requirement that the donor is a party to the marriage and the donee is the other party is folded into the giftOfMoneyOrProperty flag. A gift from a third party, or to a non-party, can only be shown by setting that flag false.
- the donee's 'refusal to enter into the marriage as contemplated' covers a donee who offers marriage only on different terms. That must be coded as doneeRefused; there is no separate fact for it.
-/

namespace CaliforniaLaw.CIV.S1590

/-- How the contemplated marriage ended up (P01). -/
inductive MarriageOutcome where
  /-- The marriage took place. -/
  | tookPlace
  /-- The donee refused to enter into the marriage. -/
  | doneeRefused
  /-- The marriage was given up by mutual consent. -/
  | mutualConsent
  /-- Ended some other way (for example the donor refused). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one engagement gift (CIV 1590). -/
structure Case where
  /-- The marriage was contemplated in this State (P01). -/
  marriageInState : Bool := true
  /-- The gift was of money or property made by one party to the other (P01). -/
  giftOfMoneyOrProperty : Bool := true
  /-- The gift was made on the basis or assumption that the marriage would take place (P01). -/
  madeOnAssumptionOfMarriage : Bool := true
  /-- How the marriage ended up (P01). -/
  outcome : MarriageOutcome := .other
  /-- Value of the gift in cents (P01). -/
  giftValueCents : Nat := 0
  /-- The part of the gift's value, in cents, that the court or jury finds just under all the circumstances; none if not yet found (P01). -/
  justAmountFoundCents : Option Nat := none
  deriving DecidableEq, Repr

/-- True when the outcome is one the section covers: donee refused or mutual consent. -/
def outcomeCovered (c : Case) : Bool :=
  match c.outcome with
  | MarriageOutcome.doneeRefused => true
  | MarriageOutcome.mutualConsent => true
  | _ => false

/-- Amount in cents the donor may recover (P01). Some 0 if no right to recover (conditions not met). none if the right exists but the court or jury has not found the just amount. Otherwise some of the found amount, not above the gift value. Does NOT cover costs or interest. -/
-- P01: "Where either party to a contemplated marriage in this State makes a gift of money or
-- property to the other on the basis or assumption that the marriage will take place, in the
-- event that the donee refuses to enter into the marriage as contemplated or that it is given up
-- by mutual consent, the donor may recover such gift or such part of its value as may, under all
-- of the circumstances of the case, be found by a court or jury to be just."
-- Plain reading: the amount is whatever the court finds just, capped at the gift value.
-- If the donor refuses (outcome other) the text gives no right, so Some 0.
def recoverableCents (c : Case) : Option Nat :=
  if c.marriageInState && c.giftOfMoneyOrProperty && c.madeOnAssumptionOfMarriage && outcomeCovered c then
    match c.justAmountFoundCents with
    | none => none
    | some a => some (min a c.giftValueCents)
  else
    some 0

#guard recoverableCents { outcome := .doneeRefused, giftValueCents := 1000, justAmountFoundCents := some 600 } == some 600
#guard recoverableCents { outcome := .doneeRefused, giftValueCents := 1000, justAmountFoundCents := some 1000 } == some 1000
#guard recoverableCents { outcome := .doneeRefused, giftValueCents := 1000, justAmountFoundCents := some 1001 } == some 1000
#guard recoverableCents { outcome := .mutualConsent, giftValueCents := 1000, justAmountFoundCents := some 0 } == some 0
#guard recoverableCents { outcome := .mutualConsent, giftValueCents := 1000 } == none
#guard recoverableCents { outcome := .tookPlace, giftValueCents := 1000, justAmountFoundCents := some 500 } == some 0
#guard recoverableCents { outcome := .other, giftValueCents := 1000, justAmountFoundCents := some 500 } == some 0
#guard recoverableCents { outcome := .doneeRefused, marriageInState := false, giftValueCents := 1000, justAmountFoundCents := some 500 } == some 0
#guard recoverableCents { outcome := .doneeRefused, madeOnAssumptionOfMarriage := false, giftValueCents := 1000 } == some 0
#guard recoverableCents { outcome := .doneeRefused, giftOfMoneyOrProperty := false, giftValueCents := 1000 } == some 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- donee refused, half found just (P01): recover part found just
#guard (recoverableCents {outcome := .doneeRefused, giftValueCents := 10000, justAmountFoundCents := some 5000} == some 5000)

-- mutual consent, full found just (P01): may recover whole gift
#guard (recoverableCents {outcome := .mutualConsent, giftValueCents := 10000, justAmountFoundCents := some 10000} == some 10000)

-- donee refused, not yet found (P01): right exists; amount for court or jury
#guard (recoverableCents {outcome := .doneeRefused, giftValueCents := 10000} == (none : Option Nat))

-- mutual consent, not yet found (P01): right exists; amount not found
#guard (recoverableCents {outcome := .mutualConsent, giftValueCents := 10000, justAmountFoundCents := none} == (none : Option Nat))

-- marriage took place (P01): no refusal or mutual abandonment
#guard (recoverableCents {outcome := .tookPlace, giftValueCents := 10000, justAmountFoundCents := some 10000} == some 0)

-- other ending (donor refused) (P01): only donee refusal or mutual consent
#guard (recoverableCents {outcome := .other, giftValueCents := 10000, justAmountFoundCents := some 10000} == some 0)

-- found amount above value capped (P01): gift or part of its value only
#guard (recoverableCents {outcome := .doneeRefused, giftValueCents := 10000, justAmountFoundCents := some 12000} == some 10000)

-- found amount one over value (P01): cannot exceed value
#guard (recoverableCents {outcome := .mutualConsent, giftValueCents := 10000, justAmountFoundCents := some 10001} == some 10000)

-- found amount one under value (P01): part of value
#guard (recoverableCents {outcome := .mutualConsent, giftValueCents := 10000, justAmountFoundCents := some 9999} == some 9999)

-- found zero (P01): court found nothing just
#guard (recoverableCents {outcome := .doneeRefused, giftValueCents := 10000, justAmountFoundCents := some 0} == some 0)

-- marriage outside the State (P01): contemplated marriage in this State
#guard (recoverableCents {marriageInState := false, outcome := .doneeRefused, giftValueCents := 10000, justAmountFoundCents := some 5000} == some 0)

-- not money or property (P01): gift of money or property only
#guard (recoverableCents {giftOfMoneyOrProperty := false, outcome := .doneeRefused, giftValueCents := 10000, justAmountFoundCents := some 5000} == some 0)

-- not on assumption of marriage (P01): must be given on basis of marriage
#guard (recoverableCents {madeOnAssumptionOfMarriage := false, outcome := .mutualConsent, giftValueCents := 10000, justAmountFoundCents := some 5000} == some 0)

-- took place, nothing found (P01): no right, so some 0 not none
#guard (recoverableCents {outcome := .tookPlace, giftValueCents := 10000} == some 0)

end CaliforniaLaw.CIV.S1590
