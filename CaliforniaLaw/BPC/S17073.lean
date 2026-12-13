/-!
# Business and Professions Code § 17073

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** Proof of average overall cost of doing business for any particular inventory period when added to the cost of production of each article or product, as to a producer, or invoice or replacement cost, whichever is lower, of each article or product, as to a distributor, is presumptive evidence of cost of each such article or product involved in any action brought under this chapter.
-/

/-!
## Choices made where the text is open

- The text says the overhead is added to cost of production "of each article"; I take overheadCents as already a per-article figure, as the header says. No change to the header needed.
- The result is only presumptive evidence; whether it is rebutted is left to a court and not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- overheadCents is taken to be the average overall cost of doing business already allocated per article. The section does not say how the period cost is apportioned to each article.
- P01 applies only 'in any action brought under this chapter'. The Case has no field for the kind of action, so presumptiveCostCents gives a figure in any context.
-/

namespace CaliforniaLaw.BPC.S17073

/-- Whether the seller of the article is a producer or a distributor (P01). -/
inductive Role where
  /-- Producer of the article (P01). -/
  | producer
  /-- Distributor of the article (P01). -/
  | distributor
  deriving DecidableEq, Repr

/-- Facts about proof of the cost of one article in an action under this chapter. -/
structure Case where
  /-- Whether the seller is a producer or distributor (P01). -/
  role : Role := Role.producer
  /-- Proof of the average overall cost of doing business for the inventory period was made (P01). -/
  overheadProven : Bool := false
  /-- Average overall cost of doing business for the inventory period, per article, in cents (P01). -/
  overheadCents : Nat := 0
  /-- Producer's cost of production of the article, in cents (P01). -/
  productionCostCents : Nat := 0
  /-- Distributor's invoice cost of the article, in cents (P01). -/
  invoiceCostCents : Nat := 0
  /-- Distributor's replacement cost of the article, in cents (P01). -/
  replacementCostCents : Nat := 0
  deriving DecidableEq, Repr

/-- The presumptive cost of the article in cents (P01): overhead plus production cost for a producer,
or overhead plus the lower of invoice and replacement cost for a distributor. None if overhead is not proven.
This is only presumptive evidence; it does NOT say the cost is conclusively that amount. -/
/- "Proof of average overall cost of doing business for any particular inventory period when added to the cost of production of
   each article or product, as to a producer, or invoice or replacement cost, whichever is lower, of each article or product,
   as to a distributor, is presumptive evidence of cost of each such article or product." -/
def presumptiveCostCents (c : Case) : Option Nat :=
  if c.overheadProven then
    match c.role with
    | Role.producer => some (c.overheadCents + c.productionCostCents)
    | Role.distributor => some (c.overheadCents + min c.invoiceCostCents c.replacementCostCents)
  else none

#guard presumptiveCostCents {} == none
#guard presumptiveCostCents { overheadProven := true, overheadCents := 10, productionCostCents := 90 } == some 100
#guard presumptiveCostCents { overheadProven := false, overheadCents := 10, productionCostCents := 90 } == none
#guard presumptiveCostCents { role := Role.distributor, overheadProven := true, overheadCents := 5, invoiceCostCents := 80, replacementCostCents := 70 } == some 75
#guard presumptiveCostCents { role := Role.distributor, overheadProven := true, overheadCents := 5, invoiceCostCents := 70, replacementCostCents := 80 } == some 75
#guard presumptiveCostCents { role := Role.distributor, overheadProven := true, overheadCents := 5, invoiceCostCents := 70, replacementCostCents := 70 } == some 75
#guard presumptiveCostCents { role := Role.distributor, overheadProven := false, invoiceCostCents := 70, replacementCostCents := 80 } == none
#guard presumptiveCostCents { overheadProven := true, overheadCents := 0, productionCostCents := 0 } == some 0
#guard presumptiveCostCents { overheadProven := true, overheadCents := 7, productionCostCents := 100, invoiceCostCents := 1 } == some 107

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Producer: overhead plus production cost (P01): 100 + 500
#guard (presumptiveCostCents { role := Role.producer, overheadProven := true, overheadCents := 100, productionCostCents := 500 } == some 600)

-- Producer: overhead not proven (P01): presumption needs proof of overhead
#guard (presumptiveCostCents { role := Role.producer, overheadCents := 100, productionCostCents := 500 } == (none : Option Nat))

-- Producer ignores invoice/replacement (P01): producer uses cost of production
#guard (presumptiveCostCents { role := Role.producer, overheadProven := true, overheadCents := 100, productionCostCents := 500, invoiceCostCents := 50, replacementCostCents := 20 } == some 600)

-- Producer zero overhead proven (P01): 0 + 500
#guard (presumptiveCostCents { role := Role.producer, overheadProven := true, productionCostCents := 500 } == some 500)

-- Distributor: replacement lower (P01): 100 + min(300,250)=350
#guard (presumptiveCostCents { role := Role.distributor, overheadProven := true, overheadCents := 100, invoiceCostCents := 300, replacementCostCents := 250 } == some 350)

-- Distributor: invoice lower (P01): 100 + 250
#guard (presumptiveCostCents { role := Role.distributor, overheadProven := true, overheadCents := 100, invoiceCostCents := 250, replacementCostCents := 300 } == some 350)

-- Distributor: equal costs (P01): 100 + 300
#guard (presumptiveCostCents { role := Role.distributor, overheadProven := true, overheadCents := 100, invoiceCostCents := 300, replacementCostCents := 300 } == some 400)

-- Distributor: replacement one below invoice (P01): 100 + 299
#guard (presumptiveCostCents { role := Role.distributor, overheadProven := true, overheadCents := 100, invoiceCostCents := 300, replacementCostCents := 299 } == some 399)

-- Distributor: invoice one below replacement (P01): 100 + 299
#guard (presumptiveCostCents { role := Role.distributor, overheadProven := true, overheadCents := 100, invoiceCostCents := 299, replacementCostCents := 300 } == some 399)

-- Distributor ignores production cost (P01): 100 + 300
#guard (presumptiveCostCents { role := Role.distributor, overheadProven := true, overheadCents := 100, productionCostCents := 10, invoiceCostCents := 300, replacementCostCents := 400 } == some 400)

-- Distributor: overhead not proven (P01): no proof of overhead
#guard (presumptiveCostCents { role := Role.distributor, overheadCents := 100, invoiceCostCents := 300, replacementCostCents := 250 } == (none : Option Nat))

-- Distributor: zero replacement cost (P01): 75 + min(300,0)=75
#guard (presumptiveCostCents { role := Role.distributor, overheadProven := true, overheadCents := 75, invoiceCostCents := 300 } == some 75)

end CaliforniaLaw.BPC.S17073
