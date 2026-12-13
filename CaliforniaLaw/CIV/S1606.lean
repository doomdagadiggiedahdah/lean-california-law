/-!
# Civil Code § 1606

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** An existing legal obligation resting upon the promisor, or a moral obligation originating in some benefit conferred upon the promisor, or prejudice suffered by the promisee, is also a good consideration for a promise, to an extent corresponding with the extent of the obligation, but no further or otherwise.
-/

/-!
## Choices made where the text is open

- "Or prejudice suffered by the promisee" may attach to "a moral obligation originating in" (a moral obligation from prejudice) or stand alone as a separate ground. The header models it as a moral obligation from prejudice; that reading is used.
- How a moral or legal obligation's "extent" is measured in money is not stated; it is taken as the given obligationExtentCents.
- "Corresponding with the extent of the obligation": read as capped at the obligation's extent, with the promise supported only up to the promise's own extent.
-/

/-!
## Points a checker marked as unclear or missing

- 'or prejudice suffered by the promisee' can be read as a third independent basis or as a second origin of a moral obligation. Both readings give the same result in this model.
- 'to an extent corresponding with the extent of the obligation' is modeled as min(obligation, promise). That is a fair reading.
- 'no further or otherwise' also excludes support that differs in kind or character from the obligation. Extents in cents only capture amount, so a promise that is of a different kind but within the same amount gets full support in this model.
- the enum assumes the legal obligation rests on the promisor and the benefit went to the promisor. There is no fact for an obligation resting on a third party, or a benefit conferred on someone else, which by the text should give 0.
-/

namespace CaliforniaLaw.CIV.S1606

/-- The kind of prior obligation resting behind a promise (CIV 1606, P01). -/
inductive ObligationKind where
  /-- No existing obligation. -/
  | none
  /-- An existing legal obligation resting upon the promisor (P01). -/
  | legalObligation
  /-- A moral obligation originating in a benefit conferred upon the promisor (P01). -/
  | moralFromBenefit
  /-- A moral obligation originating in prejudice suffered by the promisee (P01). -/
  | moralFromPrejudice
  deriving DecidableEq, Repr

/-- One promise and the obligation offered as its consideration (CIV 1606). -/
structure Case where
  /-- Kind of obligation relied on as consideration (P01). -/
  kind : ObligationKind := ObligationKind.none
  /-- Extent of that obligation, in cents (P01). -/
  obligationExtentCents : Nat := 0
  /-- Extent of the promise to be supported, in cents (P01). -/
  promiseExtentCents : Nat := 0
  deriving DecidableEq, Repr

/-- Amount of the promise, in cents, that is supported by good consideration under this section:
zero if there is no qualifying obligation, otherwise the smaller of the obligation's extent and the promise's extent (P01).
Does NOT cover other forms of consideration or whether the promise is otherwise enforceable. -/
-- P01: "An existing legal obligation resting upon the promisor, or a moral obligation originating in
-- some benefit conferred upon the promisor, or prejudice suffered by the promisee, is also a good
-- consideration for a promise, to an extent corresponding with the extent of the obligation, but no
-- further or otherwise."
-- "To an extent corresponding with the extent of the obligation, but no further" = the smaller of the two extents.
def supportedPromiseCents (c : Case) : Nat :=
  match c.kind with
  | ObligationKind.none => 0
  | _ => min c.obligationExtentCents c.promiseExtentCents

#guard supportedPromiseCents { kind := .legalObligation, obligationExtentCents := 500, promiseExtentCents := 800 } == 500
#guard supportedPromiseCents { kind := .legalObligation, obligationExtentCents := 800, promiseExtentCents := 500 } == 500
#guard supportedPromiseCents { kind := .legalObligation, obligationExtentCents := 500, promiseExtentCents := 500 } == 500
#guard supportedPromiseCents { kind := .moralFromBenefit, obligationExtentCents := 300, promiseExtentCents := 301 } == 300
#guard supportedPromiseCents { kind := .moralFromBenefit, obligationExtentCents := 301, promiseExtentCents := 300 } == 300
#guard supportedPromiseCents { kind := .moralFromPrejudice, obligationExtentCents := 100, promiseExtentCents := 200 } == 100
#guard supportedPromiseCents { obligationExtentCents := 100, promiseExtentCents := 200 } == 0
#guard supportedPromiseCents { kind := .legalObligation, obligationExtentCents := 0, promiseExtentCents := 200 } == 0
#guard supportedPromiseCents { kind := .legalObligation, obligationExtentCents := 100, promiseExtentCents := 0 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- legal obligation smaller than promise (P01): no further than obligation
#guard (supportedPromiseCents {kind := ObligationKind.legalObligation, obligationExtentCents := 5000, promiseExtentCents := 8000} == 5000)

-- legal obligation larger than promise (P01): whole promise supported
#guard (supportedPromiseCents {kind := ObligationKind.legalObligation, obligationExtentCents := 8000, promiseExtentCents := 5000} == 5000)

-- moral from benefit, smaller (P01): extent of obligation
#guard (supportedPromiseCents {kind := ObligationKind.moralFromBenefit, obligationExtentCents := 3000, promiseExtentCents := 10000} == 3000)

-- moral from benefit, larger (P01): promise fully supported
#guard (supportedPromiseCents {kind := ObligationKind.moralFromBenefit, obligationExtentCents := 8000, promiseExtentCents := 5000} == 5000)

-- prejudice equal (P01): equal extents
#guard (supportedPromiseCents {kind := ObligationKind.moralFromPrejudice, obligationExtentCents := 5000, promiseExtentCents := 5000} == 5000)

-- prejudice one under (P01): no further
#guard (supportedPromiseCents {kind := ObligationKind.moralFromPrejudice, obligationExtentCents := 4999, promiseExtentCents := 5000} == 4999)

-- prejudice one over (P01): promise is 5000
#guard (supportedPromiseCents {kind := ObligationKind.moralFromPrejudice, obligationExtentCents := 5001, promiseExtentCents := 5000} == 5000)

-- no obligation (P01): no qualifying obligation
#guard (supportedPromiseCents {kind := ObligationKind.none, obligationExtentCents := 5000, promiseExtentCents := 5000} == 0)

-- legal obligation zero extent (P01): extent zero
#guard (supportedPromiseCents {kind := ObligationKind.legalObligation, obligationExtentCents := 0, promiseExtentCents := 5000} == 0)

-- zero promise (P01): nothing to support
#guard (supportedPromiseCents {kind := ObligationKind.legalObligation, obligationExtentCents := 5000, promiseExtentCents := 0} == 0)

-- defaults (P01): no obligation
#guard (supportedPromiseCents ({} : Case) == 0)

-- legal obligation 1 vs 1000000 (P01): to an extent corresponding
#guard (supportedPromiseCents {kind := ObligationKind.legalObligation, obligationExtentCents := 1, promiseExtentCents := 1000000} == 1)

end CaliforniaLaw.CIV.S1606
