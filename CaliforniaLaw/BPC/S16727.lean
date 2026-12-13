/-!
# Business and Professions Code § 16727

Status: **passed**

## The law

Stats. 1961, Ch. 738. In force from between 1961-01-01 and 1963-01-01 (exact day not in files).

**P01** It shall be unlawful for any person to lease or make a sale or contract for the sale of goods, merchandise, machinery, supplies, commodities for use within the State, or to fix a price charged therefor, or discount from, or rebate upon, such price, on the condition, agreement or understanding that the lessee or purchaser thereof shall not use or deal in the goods, merchandise, machinery, supplies, commodities, or services of a competitor or competitors of the lessor or seller, where the effect of such lease, sale, or contract for sale or such condition, agreement or understanding may be to substantially lessen competition or tend to create a monopoly in any line of trade or
commerce in any section of the State.
-/

/-!
## Choices made where the text is open

- "Use within the State" is only stated for goods; the model also requires it for price, discount and rebate kinds (plainest reading, as the header's single flag implies).
- "Services of a competitor" appears in the condition but not in the list of goods sold; the model treats the condition flag as covering services too.
- "In any section of the State" is taken as already included in the two effect flags.
-/

/-!
## Points a checker marked as unclear or missing

- forUseWithinState is also required for the price/discount/rebate branch. 'therefor' refers back to goods for use within the State, so this is a fair reading.
- conditionNotToDealWithCompetitors is one flag. Whether the excluded party is a real competitor of the lessor/seller is left to the user.
-/

namespace CaliforniaLaw.BPC.S16727

/-- The kind of transaction (BPC 16727 P01). -/
inductive Kind where
  /-- A lease of goods, merchandise, machinery, supplies or commodities for use within the State. -/
  | lease
  /-- A sale of such goods for use within the State. -/
  | sale
  /-- A contract for the sale of such goods for use within the State. -/
  | contractForSale
  /-- Fixing a price charged, or a discount from or rebate upon the price, for such goods. -/
  | priceDiscountOrRebate
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a transaction. -/
structure Case where
  /-- P01: kind of transaction. -/
  kind : Kind := Kind.other
  /-- P01: the goods are for use within the State. -/
  forUseWithinState : Bool := false
  /-- P01: the lease, sale, contract, price, discount or rebate is on a condition, agreement or understanding that the lessee or purchaser shall not use or deal in the goods, merchandise, machinery, supplies, commodities or services of a competitor of the lessor or seller. -/
  conditionNotToDealWithCompetitors : Bool := false
  /-- P01: the effect of the transaction or condition may be to substantially lessen competition in a line of trade or commerce in any section of the State. -/
  mayLessenCompetitionSubstantially : Bool := false
  /-- P01: the effect of the transaction or condition may be to tend to create a monopoly in a line of trade or commerce in any section of the State. -/
  mayTendToCreateMonopoly : Bool := false
  deriving DecidableEq, Repr

/-- Whether the transaction is made unlawful by this section (true = unlawful). Requires a covered kind, use within the State, the exclusive-dealing condition, and either a possible substantial lessening of competition or a tendency toward monopoly. Does NOT cover penalties or other law. -/
-- P01: "It shall be unlawful for any person to lease or make a sale or contract for the sale of
-- goods ... for use within the State, or to fix a price charged therefor, or discount from, or
-- rebate upon, such price, on the condition, agreement or understanding that the lessee or
-- purchaser thereof shall not use or deal in the goods ... of a competitor or competitors of the
-- lessor or seller, where the effect ... may be to substantially lessen competition or tend to
-- create a monopoly in any line of trade or commerce in any section of the State."
def isUnlawful (c : Case) : Bool :=
  (c.kind != Kind.other)
  && c.forUseWithinState
  && c.conditionNotToDealWithCompetitors
  && (c.mayLessenCompetitionSubstantially || c.mayTendToCreateMonopoly)

#guard isUnlawful { kind := Kind.sale, forUseWithinState := true, conditionNotToDealWithCompetitors := true, mayLessenCompetitionSubstantially := true } = true
#guard isUnlawful { kind := Kind.lease, forUseWithinState := true, conditionNotToDealWithCompetitors := true, mayTendToCreateMonopoly := true } = true
#guard isUnlawful { kind := Kind.contractForSale, forUseWithinState := true, conditionNotToDealWithCompetitors := true, mayLessenCompetitionSubstantially := true, mayTendToCreateMonopoly := true } = true
#guard isUnlawful { kind := Kind.priceDiscountOrRebate, forUseWithinState := true, conditionNotToDealWithCompetitors := true, mayTendToCreateMonopoly := true } = true
#guard isUnlawful { kind := Kind.sale, forUseWithinState := true, conditionNotToDealWithCompetitors := true } = false
#guard isUnlawful { kind := Kind.sale, forUseWithinState := false, conditionNotToDealWithCompetitors := true, mayLessenCompetitionSubstantially := true } = false
#guard isUnlawful { kind := Kind.sale, forUseWithinState := true, conditionNotToDealWithCompetitors := false, mayLessenCompetitionSubstantially := true } = false
#guard isUnlawful { kind := Kind.other, forUseWithinState := true, conditionNotToDealWithCompetitors := true, mayLessenCompetitionSubstantially := true } = false
#guard isUnlawful {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- lease, all elements, lessen (P01): all elements met
#guard (isUnlawful {kind := Kind.lease, forUseWithinState := true, conditionNotToDealWithCompetitors := true, mayLessenCompetitionSubstantially := true} == true)

-- sale, all elements, monopoly (P01): tendency to monopoly suffices
#guard (isUnlawful {kind := Kind.sale, forUseWithinState := true, conditionNotToDealWithCompetitors := true, mayTendToCreateMonopoly := true} == true)

-- contract for sale, both effects (P01): all elements met
#guard (isUnlawful {kind := Kind.contractForSale, forUseWithinState := true, conditionNotToDealWithCompetitors := true, mayLessenCompetitionSubstantially := true, mayTendToCreateMonopoly := true} == true)

-- price/discount/rebate (P01): fixing price, discount or rebate on the condition
#guard (isUnlawful {kind := Kind.priceDiscountOrRebate, forUseWithinState := true, conditionNotToDealWithCompetitors := true, mayLessenCompetitionSubstantially := true} == true)

-- other kind (P01): not a covered transaction
#guard (isUnlawful {kind := Kind.other, forUseWithinState := true, conditionNotToDealWithCompetitors := true, mayLessenCompetitionSubstantially := true, mayTendToCreateMonopoly := true} == false)

-- not for use within State (P01): goods must be for use within the State
#guard (isUnlawful {kind := Kind.sale, forUseWithinState := false, conditionNotToDealWithCompetitors := true, mayLessenCompetitionSubstantially := true, mayTendToCreateMonopoly := true} == false)

-- no exclusive-dealing condition (P01): condition required
#guard (isUnlawful {kind := Kind.lease, forUseWithinState := true, conditionNotToDealWithCompetitors := false, mayLessenCompetitionSubstantially := true, mayTendToCreateMonopoly := true} == false)

-- no anticompetitive effect (P01): effect requirement not met
#guard (isUnlawful {kind := Kind.sale, forUseWithinState := true, conditionNotToDealWithCompetitors := true} == false)

-- defaults (P01): nothing met
#guard (isUnlawful {} == false)

-- contract for sale, monopoly only (P01): either effect suffices
#guard (isUnlawful {kind := Kind.contractForSale, forUseWithinState := true, conditionNotToDealWithCompetitors := true, mayTendToCreateMonopoly := true} == true)

-- lease, no effect (P01): effect requirement not met
#guard (isUnlawful {kind := Kind.lease, forUseWithinState := true, conditionNotToDealWithCompetitors := true} == false)

-- price, not in State (P01): price must be for goods for use within the State
#guard (isUnlawful {kind := Kind.priceDiscountOrRebate, forUseWithinState := false, conditionNotToDealWithCompetitors := true, mayLessenCompetitionSubstantially := true} == false)

-- price, no condition (P01): condition required
#guard (isUnlawful {kind := Kind.priceDiscountOrRebate, forUseWithinState := true, mayTendToCreateMonopoly := true} == false)

-- other kind, nothing else (P01): not covered
#guard (isUnlawful {kind := Kind.other} == false)

end CaliforniaLaw.BPC.S16727
