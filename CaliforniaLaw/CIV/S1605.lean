/-!
# Civil Code § 1605

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** Any benefit conferred, or agreed to be conferred, upon the promisor, by any other person, to which the promisor is not lawfully entitled, or any prejudice suffered, or agreed to be suffered, by such person, other than such as he is at the time of consent lawfully bound to suffer, as an inducement to the promisor, is a good consideration for a promise.
-/

/-!
## Choices made where the text is open

- Does "as an inducement to the promisor" qualify both the benefit and the prejudice, or only the prejudice? Read as qualifying both.
- Does "such person" in the prejudice limb mean the person who conferred the benefit, or the promisee? Taken as the same other person; the header has a single prejudiceSuffered fact.
- The section has no exact in-force date in the files; no date is modelled.
-/

/-!
## Points a checker marked as unclear or missing

- whether 'as an inducement' attaches to both limbs or only to the prejudice limb. The code applies it to both. That is the natural reading.
-/

namespace CaliforniaLaw.CIV.S1605

/-- A promise and the thing given for it (P01). -/
structure Case where
  /-- A benefit was conferred, or agreed to be conferred, upon the promisor by another person (P01). -/
  benefitConferred : Bool := false
  /-- The promisor was already lawfully entitled to that benefit (P01). -/
  promisorLawfullyEntitled : Bool := false
  /-- That person suffered, or agreed to suffer, a prejudice (P01). -/
  prejudiceSuffered : Bool := false
  /-- The person was at the time of consent already lawfully bound to suffer that prejudice (P01). -/
  lawfullyBoundToSuffer : Bool := false
  /-- The benefit or prejudice was given as an inducement to the promisor (P01). -/
  asInducement : Bool := false
  deriving DecidableEq, Repr

/-- True if there is good consideration for the promise under this section. Does NOT cover adequacy of
consideration or other validity requirements. -/
-- "Any benefit conferred, or agreed to be conferred, upon the promisor, by any other person, to
-- which the promisor is not lawfully entitled, or any prejudice suffered, or agreed to be
-- suffered, by such person, other than such as he is at the time of consent lawfully bound to
-- suffer, as an inducement to the promisor, is a good consideration for a promise."
-- Reading: either limb (unentitled benefit, or prejudice not already owed) suffices ("or"), and
-- "as an inducement to the promisor" applies to both limbs. This is the plainest reading.
def goodConsideration (c : Case) : Bool :=
  c.asInducement
    && ((c.benefitConferred && !c.promisorLawfullyEntitled)
        || (c.prejudiceSuffered && !c.lawfullyBoundToSuffer))

#guard goodConsideration { benefitConferred := true, asInducement := true }
#guard !goodConsideration { benefitConferred := true, promisorLawfullyEntitled := true, asInducement := true }
#guard goodConsideration { prejudiceSuffered := true, asInducement := true }
#guard !goodConsideration { prejudiceSuffered := true, lawfullyBoundToSuffer := true, asInducement := true }
#guard !goodConsideration { benefitConferred := true }
#guard !goodConsideration { prejudiceSuffered := true }
#guard !goodConsideration { asInducement := true }
#guard !goodConsideration {}
#guard goodConsideration { benefitConferred := true, promisorLawfullyEntitled := true, prejudiceSuffered := true, asInducement := true }
#guard !goodConsideration { benefitConferred := true, promisorLawfullyEntitled := true, prejudiceSuffered := true, lawfullyBoundToSuffer := true, asInducement := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- benefit not entitled, as inducement (P01): benefit to which promisor not lawfully entitled, given as inducement
#guard (goodConsideration {benefitConferred := true, asInducement := true} == true)

-- benefit promisor already entitled to (P01): benefit must be one promisor is not lawfully entitled to
#guard (goodConsideration {benefitConferred := true, promisorLawfullyEntitled := true, asInducement := true} == false)

-- benefit not as inducement (P01): must be an inducement to the promisor
#guard (goodConsideration {benefitConferred := true} == false)

-- prejudice not bound, as inducement (P01): prejudice not otherwise lawfully bound to suffer
#guard (goodConsideration {prejudiceSuffered := true, asInducement := true} == true)

-- prejudice already bound to suffer (P01): excluded: lawfully bound to suffer it
#guard (goodConsideration {prejudiceSuffered := true, lawfullyBoundToSuffer := true, asInducement := true} == false)

-- prejudice not as inducement (P01): inducement required
#guard (goodConsideration {prejudiceSuffered := true} == false)

-- inducement only (P01): neither benefit nor prejudice
#guard (goodConsideration {asInducement := true} == false)

-- nothing (P01): no consideration
#guard (goodConsideration {} == false)

-- entitled benefit but valid prejudice (P01): the prejudice alone suffices ('or')
#guard (goodConsideration {benefitConferred := true, promisorLawfullyEntitled := true, prejudiceSuffered := true, asInducement := true} == true)

-- valid benefit but bound prejudice (P01): the benefit alone suffices
#guard (goodConsideration {benefitConferred := true, prejudiceSuffered := true, lawfullyBoundToSuffer := true, asInducement := true} == true)

-- both disqualified (P01): neither branch qualifies
#guard (goodConsideration {benefitConferred := true, promisorLawfullyEntitled := true, prejudiceSuffered := true, lawfullyBoundToSuffer := true, asInducement := true} == false)

-- both valid, not inducement (P01): inducement required
#guard (goodConsideration {benefitConferred := true, prejudiceSuffered := true} == false)

-- both valid with inducement (P01): either branch qualifies
#guard (goodConsideration {benefitConferred := true, prejudiceSuffered := true, asInducement := true} == true)

end CaliforniaLaw.CIV.S1605
