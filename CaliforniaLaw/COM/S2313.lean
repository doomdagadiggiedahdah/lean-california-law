/-!
# Commercial Code § 2313

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Express warranties by the seller are created as follows:

**P02** (a) Any affirmation of fact or promise made by the seller to the buyer which relates to the goods and becomes part of the basis of the bargain creates an express warranty that the goods shall conform to the affirmation or promise.

**P03** (b) Any description of the goods which is made part of the basis of the bargain creates an express warranty that the goods shall conform to the description.

**P04** (c) Any sample or model which is made part of the basis of the bargain creates an express warranty that the whole of the goods shall conform to the sample or model.

**P05** (2) It is not necessary to the creation of an express warranty that the seller use formal words such as “warrant” or “guarantee” or that he have a specific intention to make a warranty, but an affirmation merely of the value of the goods or a statement
purporting to be merely the seller’s opinion or commendation of the goods does not create a warranty.
-/

/-!
## Choices made where the text is open

- Whether the "merely value or opinion" exclusion in P05 also applies to descriptions, samples and models is unclear; applied only to affirmations or promises.
- Whether "relates to the goods" is also needed for descriptions and samples; read as not needed (a description of the goods relates to them by nature).
- Whether a statement not made by the seller can create an express warranty under (b) or (c): read as no, because the lead-in says "by the seller".
- Whether one statement can create more than one warranty is not decided; each statement counts once as the header says.
- Whether a description or sample/model not made by the seller (madeBySeller false), or flagged as not relating to the goods, creates a warranty; (b) and (c) do not repeat the "made by the seller to the buyer" and "relates to the goods" wording of (a).
- Whether a description or sample flagged merelyValueOrOpinion is excluded; P05 speaks of affirmations of value and statements of opinion.
- A statement flagged as mere opinion that uses formal words such as "guarantee".
-/

/-!
## Points a checker marked as unclear or missing

- the P05 value/opinion exclusion is applied only to affirmations, not to descriptions or samples. That matches the wording, which speaks of 'affirmation' and 'statement'.
- madeBySeller is required for descriptions and samples as well. That rests on the P01 lead-in, 'Express warranties by the seller'.
-/

namespace CaliforniaLaw.COM.S2313

/-- Kind of statement or item made part of a sale (P02-P04). -/
inductive StatementKind where
  /-- An affirmation of fact or promise relating to the goods (P02). -/
  | affirmationOrPromise
  /-- A description of the goods (P03). -/
  | description
  /-- A sample or model of the goods (P04). -/
  | sampleOrModel
  deriving DecidableEq, Repr

/-- One statement, description, sample or model given in connection with a sale. -/
structure Statement where
  /-- Which kind of statement it is (P02-P04). -/
  kind : StatementKind := StatementKind.affirmationOrPromise
  /-- True if it was made by the seller to the buyer (P02). -/
  madeBySeller : Bool := true
  /-- True if it relates to the goods (P02). -/
  relatesToGoods : Bool := true
  /-- True if it became part of the basis of the bargain (P02-P04). -/
  partOfBasisOfBargain : Bool := false
  /-- True if it is merely an affirmation of the value of the goods, or merely the seller's opinion or commendation of the goods (P05). -/
  merelyValueOrOpinion : Bool := false
  /-- True if the seller used formal words such as "warrant" or "guarantee" (P05). Not required either way. -/
  usedFormalWords : Bool := false
  deriving DecidableEq, Repr

/-- The facts of one sale. -/
structure Case where
  /-- All statements, descriptions, samples and models in the sale (P01-P05). -/
  statements : List Statement := []
  deriving DecidableEq, Repr

-- "Express warranties by the seller are created as follows: (a) Any affirmation of fact or promise
-- made by the seller to the buyer which relates to the goods and becomes part of the basis of the
-- bargain ... (b) Any description of the goods which is made part of the basis of the bargain ...
-- (c) Any sample or model which is made part of the basis of the bargain ..."
-- "an affirmation merely of the value of the goods or a statement purporting to be merely the
-- seller's opinion or commendation of the goods does not create a warranty."
-- Formal words are irrelevant. All kinds require the seller (P01 lead-in); "relates to the goods"
-- and the value/opinion exclusion are applied only to affirmations, as the text places them there.
def createsWarranty (s : Statement) : Bool :=
  s.madeBySeller && s.partOfBasisOfBargain &&
  (match s.kind with
   | StatementKind.affirmationOrPromise => s.relatesToGoods && !s.merelyValueOrOpinion
   | StatementKind.description => true
   | StatementKind.sampleOrModel => true)

/-- Number of statements in the case that create an express warranty (P02-P05). Counts statements, not distinct warranties. Does not cover implied warranties, breach, or remedies. -/
def expressWarrantyCount (c : Case) : Nat :=
  (c.statements.filter createsWarranty).length

#guard expressWarrantyCount {} == 0
#guard expressWarrantyCount { statements := [{ partOfBasisOfBargain := true }] } == 1
#guard expressWarrantyCount { statements := [{ partOfBasisOfBargain := false }] } == 0
#guard expressWarrantyCount { statements := [{ partOfBasisOfBargain := true, merelyValueOrOpinion := true }] } == 0
#guard expressWarrantyCount { statements := [{ partOfBasisOfBargain := true, relatesToGoods := false }] } == 0
#guard expressWarrantyCount { statements := [{ partOfBasisOfBargain := true, madeBySeller := false }] } == 0
#guard expressWarrantyCount { statements := [{ kind := StatementKind.description, partOfBasisOfBargain := true }] } == 1
#guard expressWarrantyCount { statements := [{ kind := StatementKind.sampleOrModel, partOfBasisOfBargain := true }] } == 1
#guard expressWarrantyCount { statements := [{ kind := StatementKind.sampleOrModel, partOfBasisOfBargain := false }] } == 0
#guard expressWarrantyCount { statements := [{ partOfBasisOfBargain := true, usedFormalWords := true }, { partOfBasisOfBargain := true }, { partOfBasisOfBargain := false }] } == 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no statements (P01): nothing made
#guard (expressWarrantyCount {} == 0)

-- affirmation in basis of bargain (P02): creates express warranty
#guard (expressWarrantyCount {statements := [{kind := StatementKind.affirmationOrPromise, partOfBasisOfBargain := true}]} == 1)

-- affirmation not in basis (P02): must become part of basis of the bargain
#guard (expressWarrantyCount {statements := [{kind := StatementKind.affirmationOrPromise, partOfBasisOfBargain := false}]} == 0)

-- affirmation not by seller (P02): must be made by the seller to the buyer
#guard (expressWarrantyCount {statements := [{kind := StatementKind.affirmationOrPromise, madeBySeller := false, partOfBasisOfBargain := true}]} == 0)

-- affirmation not about goods (P02): must relate to the goods
#guard (expressWarrantyCount {statements := [{kind := StatementKind.affirmationOrPromise, relatesToGoods := false, partOfBasisOfBargain := true}]} == 0)

-- mere opinion (P05): opinion or commendation creates no warranty
#guard (expressWarrantyCount {statements := [{kind := StatementKind.affirmationOrPromise, partOfBasisOfBargain := true, merelyValueOrOpinion := true}]} == 0)

-- formal words used (P05): formal words fine
#guard (expressWarrantyCount {statements := [{kind := StatementKind.affirmationOrPromise, partOfBasisOfBargain := true, usedFormalWords := true}]} == 1)

-- formal words but not basis (P02 P05): basis of bargain still needed
#guard (expressWarrantyCount {statements := [{kind := StatementKind.affirmationOrPromise, partOfBasisOfBargain := false, usedFormalWords := true}]} == 0)

-- description in basis (P03): description creates warranty
#guard (expressWarrantyCount {statements := [{kind := StatementKind.description, partOfBasisOfBargain := true}]} == 1)

-- description not in basis (P03): must be part of basis
#guard (expressWarrantyCount {statements := [{kind := StatementKind.description, partOfBasisOfBargain := false}]} == 0)

-- sample in basis (P04): sample creates warranty
#guard (expressWarrantyCount {statements := [{kind := StatementKind.sampleOrModel, partOfBasisOfBargain := true}]} == 1)

-- sample not in basis (P04): must be part of basis
#guard (expressWarrantyCount {statements := [{kind := StatementKind.sampleOrModel, partOfBasisOfBargain := false}]} == 0)

-- two identical affirmations (P02): counts statements
#guard (expressWarrantyCount {statements := [{kind := StatementKind.affirmationOrPromise, partOfBasisOfBargain := true}, {kind := StatementKind.affirmationOrPromise, partOfBasisOfBargain := true}]} == 2)

-- mixed list (P02 P03 P04 P05): affirmation and description count; sample not basis; opinion excluded
#guard (expressWarrantyCount {statements := [{kind := StatementKind.affirmationOrPromise, partOfBasisOfBargain := true}, {kind := StatementKind.description, partOfBasisOfBargain := true}, {kind := StatementKind.sampleOrModel, partOfBasisOfBargain := false}, {kind := StatementKind.affirmationOrPromise, partOfBasisOfBargain := true, merelyValueOrOpinion := true}]} == 2)

end CaliforniaLaw.COM.S2313
