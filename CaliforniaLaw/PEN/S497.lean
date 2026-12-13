/-!
# Penal Code § 497

Status: **passed**

## The law

Stats. 1905, Ch. 554. In force from between 1905-01-01 and 1907-01-01 (exact day not in files).

**P01** Every person who, in another state or country steals or embezzles the property of another, or receives such property knowing it to have been stolen or embezzled, and brings the same into this state, may be convicted and punished in the same manner as if such larceny, or embezzlement, or receiving, had been committed in this state.
-/

/-!
## Choices made where the text is open

- Does "and brings the same into this state" apply to stealing and embezzling as well as receiving? I assumed yes for all three.
- Does "knowing it to have been stolen or embezzled" apply only to receiving? I assumed yes.
- Header has no flag for who must have brought the property in; I assumed any bringing by the person.
- Whether the function should be true or false when the theft/embezzlement/receipt took place in California (actOutsideCalifornia false): this section does not apply, but the person may be punishable in California anyway.
-/

namespace CaliforniaLaw.PEN.S497

/-- What the person did outside California (P01). -/
inductive Act where
  /-- Stole property (larceny). -/
  | stole
  /-- Embezzled property. -/
  | embezzled
  /-- Received property. -/
  | received
  /-- Some other act. -/
  | other
  deriving DecidableEq, Repr

structure Case where
  /-- The act done in another state or country (P01). -/
  act : Act := Act.stole
  /-- The act took place in another state or country, not California (P01). -/
  actOutsideCalifornia : Bool := true
  /-- The property belonged to another (P01). -/
  propertyOfAnother : Bool := true
  /-- For receiving: the person knew the property was stolen or embezzled (P01). -/
  knewStolenOrEmbezzled : Bool := false
  /-- The person brought the property into California (P01). -/
  broughtIntoCalifornia : Bool := false
  deriving DecidableEq, Repr

/-- True if the person may be convicted and punished in California as if the act had been committed here. Does NOT cover the punishment itself. -/
/- "Every person who, in another state or country steals or embezzles the property of another, or receives such
   property knowing it to have been stolen or embezzled, and brings the same into this state, may be convicted
   and punished in the same manner as if such larceny, or embezzlement, or receiving, had been committed in this state."
   "and brings the same into this state" applies to all three acts; knowledge is needed only for receiving. -/
def mayBePunishedInCalifornia (c : Case) : Bool :=
  c.actOutsideCalifornia && c.propertyOfAnother && c.broughtIntoCalifornia &&
    (match c.act with
      | Act.stole => true
      | Act.embezzled => true
      | Act.received => c.knewStolenOrEmbezzled
      | Act.other => false)

-- Tests
#guard mayBePunishedInCalifornia { broughtIntoCalifornia := true } == true
#guard mayBePunishedInCalifornia { broughtIntoCalifornia := false } == false
#guard mayBePunishedInCalifornia { act := Act.embezzled, broughtIntoCalifornia := true } == true
#guard mayBePunishedInCalifornia { act := Act.received, broughtIntoCalifornia := true } == false
#guard mayBePunishedInCalifornia { act := Act.received, broughtIntoCalifornia := true, knewStolenOrEmbezzled := true } == true
#guard mayBePunishedInCalifornia { act := Act.other, broughtIntoCalifornia := true, knewStolenOrEmbezzled := true } == false
#guard mayBePunishedInCalifornia { broughtIntoCalifornia := true, actOutsideCalifornia := false } == false
#guard mayBePunishedInCalifornia { broughtIntoCalifornia := true, propertyOfAnother := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- stole abroad, brought in (P01): steals property of another elsewhere and brings it in
#guard (mayBePunishedInCalifornia {act := Act.stole, broughtIntoCalifornia := true} == true)

-- stole abroad, not brought in (P01): must bring the property into this state
#guard (mayBePunishedInCalifornia {act := Act.stole, broughtIntoCalifornia := false} == false)

-- embezzled, brought in (P01): embezzles and brings in
#guard (mayBePunishedInCalifornia {act := Act.embezzled, broughtIntoCalifornia := true} == true)

-- embezzled, not brought in (P01): not brought in
#guard (mayBePunishedInCalifornia {act := Act.embezzled, broughtIntoCalifornia := false} == false)

-- received knowingly, brought in (P01): receives knowing stolen and brings in
#guard (mayBePunishedInCalifornia {act := Act.received, knewStolenOrEmbezzled := true, broughtIntoCalifornia := true} == true)

-- received unknowingly, brought in (P01): receiving requires knowledge
#guard (mayBePunishedInCalifornia {act := Act.received, knewStolenOrEmbezzled := false, broughtIntoCalifornia := true} == false)

-- received knowingly, not brought (P01): not brought in
#guard (mayBePunishedInCalifornia {act := Act.received, knewStolenOrEmbezzled := true, broughtIntoCalifornia := false} == false)

-- other act, brought in (P01): only stealing, embezzling, or knowing receipt
#guard (mayBePunishedInCalifornia {act := Act.other, knewStolenOrEmbezzled := true, broughtIntoCalifornia := true} == false)

-- own property (P01): must be property of another
#guard (mayBePunishedInCalifornia {act := Act.stole, propertyOfAnother := false, broughtIntoCalifornia := true} == false)

-- received own property (P01): must be property of another
#guard (mayBePunishedInCalifornia {act := Act.received, propertyOfAnother := false, knewStolenOrEmbezzled := true, broughtIntoCalifornia := true} == false)

-- stole, knowledge flag irrelevant (P01): stealing does not depend on knowledge flag
#guard (mayBePunishedInCalifornia {act := Act.stole, knewStolenOrEmbezzled := true, broughtIntoCalifornia := true} == true)

-- other act not brought (P01): no qualifying act
#guard (mayBePunishedInCalifornia {act := Act.other} == false)

end CaliforniaLaw.PEN.S497
