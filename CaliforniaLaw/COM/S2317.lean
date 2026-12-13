/-!
# Commercial Code § 2317

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** Warranties whether express or implied shall be construed as consistent with each other and as cumulative, but if such construction is unreasonable the intention of the parties shall determine which warranty is dominant.

**P02** In ascertaining that intention the following rules apply:

**P03** (a) Exact or technical specifications displace an inconsistent sample or model or general language of description.

**P04** (b) A sample from an existing bulk displaces inconsistent general language of description.

**P05** (c) Express warranties displaced inconsistent implied warranties other than an implied warranty of fitness for a particular purpose.
-/

/-!
## Choices made where the text is open

- Does "sample or model" in rule (a) include a sample from an existing bulk? The rule says yes (so technical specs beat a bulk sample too); the header describes sampleOrModel as "not drawn from an existing bulk", which may mean the drafter wanted it left to intention.
- Is general language of description an express warranty for rule (c)? The rule treats every kind except the two implied kinds as express.
- Rule (c) says "displaced" (apparently a typo for "displace"); read as "displace".
- When none of rules (a)-(c) settles the conflict (for example sample vs. general description, or express vs. implied fitness), the result is intentionDecides.
- Whether the warranties are inconsistent, and whether cumulative construction is unreasonable, are taken from the flag and left to a court.
- Does "if such construction is unreasonable the intention of the parties shall determine" mean rules (a)-(c) apply only after that finding? The rule applies them only when the flag is true.
- Technical specifications vs a sample from an existing bulk: (a) says specs displace "an inconsistent sample", and a bulk sample is a sample, but (b) treats bulk samples separately.
- Whether technical specs, samples/models, bulk samples and general description count as "express warranties" under (c), so as to displace an inconsistent non-fitness implied warranty.
- Two warranties of the same kind (e.g. spec vs spec).
-/

/-!
## Points a checker marked as unclear or missing

- P03 'sample or model' is read to include a sample from an existing bulk, so technical specs displace a bulk sample. That is a fair reading because a bulk sample is a sample.
-/

namespace CaliforniaLaw.COM.S2317

/-- Kind of warranty source (P03-P05). -/
inductive Kind where
  /-- Exact or technical specifications (P03). -/
  | technicalSpec
  /-- A sample or model not drawn from an existing bulk (P03). -/
  | sampleOrModel
  /-- A sample from an existing bulk (P04). -/
  | bulkSample
  /-- General language of description (P03, P04). -/
  | generalDescription
  /-- Any other express warranty (P05). -/
  | otherExpress
  /-- Implied warranty of fitness for a particular purpose (P05). -/
  | impliedFitness
  /-- Any other implied warranty (P05). -/
  | otherImplied
  deriving DecidableEq, Repr

/-- Result of resolving two warranties. -/
inductive Outcome where
  /-- Warranties are consistent/cumulative; neither dominates (P01). -/
  | cumulative
  /-- The first warranty (a) dominates. -/
  | firstDominates
  /-- The second warranty (b) dominates. -/
  | secondDominates
  /-- Parties' intention must be found; the rules in P03-P05 do not settle it. -/
  | intentionDecides
  deriving DecidableEq, Repr

/-- Two warranties in one contract (COM 2317). -/
structure Case where
  /-- Kind of the first warranty. -/
  first : Kind := Kind.otherExpress
  /-- Kind of the second warranty. -/
  second : Kind := Kind.otherExpress
  /-- Construing them as consistent and cumulative is unreasonable (P01). -/
  cumulativeConstructionUnreasonable : Bool := false
  deriving DecidableEq, Repr

-- Every kind except the two implied kinds is an express warranty.
def isExpress (k : Kind) : Bool :=
  match k with
  | Kind.impliedFitness => false
  | Kind.otherImplied => false
  | _ => true

-- True if warranty kind x displaces an inconsistent warranty of kind y under rules (a)-(c).
-- (a) "Exact or technical specifications displace an inconsistent sample or model or general
--     language of description." (a bulk sample is also a sample, so it is included)
-- (b) "A sample from an existing bulk displaces inconsistent general language of description."
-- (c) "Express warranties displace[] inconsistent implied warranties other than an implied
--     warranty of fitness for a particular purpose."
def displaces (x y : Kind) : Bool :=
  (x == Kind.technicalSpec
      && (y == Kind.sampleOrModel || y == Kind.bulkSample || y == Kind.generalDescription))
  || (x == Kind.bulkSample && y == Kind.generalDescription)
  || (isExpress x && y == Kind.otherImplied)

/-- Which warranty is dominant: cumulative if construction is reasonable; otherwise by rules (a)-(c), else intention decides. Rules: (a) technical spec over inconsistent sample/model/general description; (b) bulk sample over general description; (c) express over inconsistent implied, except implied fitness. Does NOT decide whether the warranties are actually inconsistent beyond the stated flag. -/
-- "Warranties whether express or implied shall be construed as consistent with each other and as
-- cumulative, but if such construction is unreasonable the intention of the parties shall
-- determine which warranty is dominant. In ascertaining that intention the following rules apply"
def dominant (c : Case) : Outcome :=
  if !c.cumulativeConstructionUnreasonable then Outcome.cumulative
  else if displaces c.first c.second then Outcome.firstDominates
  else if displaces c.second c.first then Outcome.secondDominates
  else Outcome.intentionDecides

def unr (a b : Kind) : Case :=
  { first := a, second := b, cumulativeConstructionUnreasonable := true }

#guard dominant {} == Outcome.cumulative
#guard dominant { first := Kind.technicalSpec, second := Kind.generalDescription } == Outcome.cumulative
#guard dominant (unr Kind.technicalSpec Kind.sampleOrModel) == Outcome.firstDominates
#guard dominant (unr Kind.sampleOrModel Kind.technicalSpec) == Outcome.secondDominates
#guard dominant (unr Kind.technicalSpec Kind.generalDescription) == Outcome.firstDominates
#guard dominant (unr Kind.technicalSpec Kind.bulkSample) == Outcome.firstDominates
#guard dominant (unr Kind.bulkSample Kind.generalDescription) == Outcome.firstDominates
#guard dominant (unr Kind.generalDescription Kind.bulkSample) == Outcome.secondDominates
#guard dominant (unr Kind.sampleOrModel Kind.generalDescription) == Outcome.intentionDecides
#guard dominant (unr Kind.otherExpress Kind.otherImplied) == Outcome.firstDominates
#guard dominant (unr Kind.otherImplied Kind.otherExpress) == Outcome.secondDominates
#guard dominant (unr Kind.otherExpress Kind.impliedFitness) == Outcome.intentionDecides
#guard dominant (unr Kind.impliedFitness Kind.otherImplied) == Outcome.intentionDecides
#guard dominant (unr Kind.otherExpress Kind.otherExpress) == Outcome.intentionDecides

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- spec vs sample, reasonable (P01): cumulative construction reasonable
#guard (dominant {first := Kind.technicalSpec, second := Kind.sampleOrModel, cumulativeConstructionUnreasonable := false} == Outcome.cumulative)

-- bulk vs general, reasonable (P01): cumulative construction reasonable
#guard (dominant {first := Kind.bulkSample, second := Kind.generalDescription, cumulativeConstructionUnreasonable := false} == Outcome.cumulative)

-- spec over sample (P01 P03): (a)
#guard (dominant {first := Kind.technicalSpec, second := Kind.sampleOrModel, cumulativeConstructionUnreasonable := true} == Outcome.firstDominates)

-- sample under spec (P01 P03): (a), reversed order
#guard (dominant {first := Kind.sampleOrModel, second := Kind.technicalSpec, cumulativeConstructionUnreasonable := true} == Outcome.secondDominates)

-- spec over general (P01 P03): (a)
#guard (dominant {first := Kind.technicalSpec, second := Kind.generalDescription, cumulativeConstructionUnreasonable := true} == Outcome.firstDominates)

-- general under spec (P01 P03): (a)
#guard (dominant {first := Kind.generalDescription, second := Kind.technicalSpec, cumulativeConstructionUnreasonable := true} == Outcome.secondDominates)

-- bulk over general (P01 P04): (b)
#guard (dominant {first := Kind.bulkSample, second := Kind.generalDescription, cumulativeConstructionUnreasonable := true} == Outcome.firstDominates)

-- general under bulk (P01 P04): (b)
#guard (dominant {first := Kind.generalDescription, second := Kind.bulkSample, cumulativeConstructionUnreasonable := true} == Outcome.secondDominates)

-- express over other implied (P01 P05): (c)
#guard (dominant {first := Kind.otherExpress, second := Kind.otherImplied, cumulativeConstructionUnreasonable := true} == Outcome.firstDominates)

-- other implied under express (P01 P05): (c)
#guard (dominant {first := Kind.otherImplied, second := Kind.otherExpress, cumulativeConstructionUnreasonable := true} == Outcome.secondDominates)

-- express vs implied fitness (P01 P05): fitness excepted from (c)
#guard (dominant {first := Kind.otherExpress, second := Kind.impliedFitness, cumulativeConstructionUnreasonable := true} == Outcome.intentionDecides)

-- implied fitness vs express (P01 P05): fitness excepted from (c)
#guard (dominant {first := Kind.impliedFitness, second := Kind.otherExpress, cumulativeConstructionUnreasonable := true} == Outcome.intentionDecides)

-- express vs express (P01): no rule applies
#guard (dominant {first := Kind.otherExpress, second := Kind.otherExpress, cumulativeConstructionUnreasonable := true} == Outcome.intentionDecides)

-- sample vs general (P01 P03 P04): (b) only for sample from existing bulk
#guard (dominant {first := Kind.sampleOrModel, second := Kind.generalDescription, cumulativeConstructionUnreasonable := true} == Outcome.intentionDecides)

-- other implied vs implied fitness (P01 P05): no rule between implied warranties
#guard (dominant {first := Kind.otherImplied, second := Kind.impliedFitness, cumulativeConstructionUnreasonable := true} == Outcome.intentionDecides)

-- express vs other implied, reasonable (P01): cumulative first
#guard (dominant {first := Kind.otherExpress, second := Kind.otherImplied, cumulativeConstructionUnreasonable := false} == Outcome.cumulative)

end CaliforniaLaw.COM.S2317
