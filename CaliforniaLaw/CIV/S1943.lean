/-!
# Civil Code § 1943

Status: **passed**

## The law

Stats. 1953, Ch. 1541. In force from between 1953-01-01 and 1955-01-01 (exact day not in files).

**P01** A hiring of real property, other than lodgings and dwelling-houses, in places where there is no custom or usage on the subject, is presumed to be a month to month tenancy unless otherwise designated in writing; except that, in the case of real property used for agricultural or grazing purposes a hiring is presumed to be for one year from its commencement unless otherwise expressed in the hiring.
-/

/-!
## Choices made where the text is open

- Does the "no custom or usage" condition also govern the agricultural/grazing exception? Read as yes (as the header says).
- For agricultural or grazing property, does a term "designated in writing" also defeat the one-year presumption, or only a term "otherwise expressed in the hiring"? Read as only the latter.
- For other property, does a term expressed in the hiring but not in writing defeat the month-to-month presumption? Read as no; only a writing does.
- Agricultural or grazing property where a custom or usage exists (and nothing expressed): it is unclear whether the "no custom or usage" condition also governs the one-year exception.
- Agricultural property with `termDesignatedInWriting` true but `termOtherwiseExpressedInHiring` false: a written designation would seemingly be an expression in the hiring, but the flags split these.
-/

/-!
## Points a checker marked as unclear or missing

- the code requires 'no custom or usage' for the agricultural branch too. Reading 'except that' as carving out of the general rule, inside its scope, is fair.
- PropertyKind is a single choice, so property that is both agricultural or grazing and a dwelling-house cannot be expressed.
-/

namespace CaliforniaLaw.CIV.S1943

/-- Kind of real property hired (P01). -/
inductive PropertyKind where
  /-- Lodgings or a dwelling-house (excluded from this presumption). -/
  | lodgingOrDwelling
  /-- Real property used for agricultural or grazing purposes. -/
  | agriculturalOrGrazing
  /-- Any other real property. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one hiring of real property (P01). -/
structure Case where
  /-- Kind of property hired (P01). -/
  kind : PropertyKind := PropertyKind.other
  /-- True if, in the place where the property is, there is a custom or usage on the subject of the term of such hirings (P01). -/
  customOrUsageExists : Bool := false
  /-- True if the term of the hiring was designated in writing (P01). -/
  termDesignatedInWriting : Bool := false
  /-- True if the hiring otherwise expressed its term (relevant to agricultural/grazing property, P01). -/
  termOtherwiseExpressedInHiring : Bool := false
  deriving DecidableEq, Repr

/-- Length in months of the tenancy presumed by this section: `some 1` for month to month, `some 12` for one year from commencement,
`none` when this section creates no presumption (lodgings/dwelling-houses, a custom or usage exists, or the term is designated/expressed otherwise).
It does NOT say what the actual term is when no presumption applies. -/
-- "A hiring of real property, other than lodgings and dwelling-houses, in places where there is no custom or usage
-- on the subject, is presumed to be a month to month tenancy unless otherwise designated in writing; except that,
-- in the case of real property used for agricultural or grazing purposes a hiring is presumed to be for one year
-- from its commencement unless otherwise expressed in the hiring."
-- Reading: no custom or usage is required for both branches; the writing exception attaches to the month-to-month
-- branch, and the "otherwise expressed in the hiring" exception to the agricultural branch.
def presumedTermMonths (c : Case) : Option Nat :=
  if c.kind == PropertyKind.lodgingOrDwelling || c.customOrUsageExists then none
  else if c.kind == PropertyKind.agriculturalOrGrazing then
    (if c.termOtherwiseExpressedInHiring then none else some 12)
  else
    (if c.termDesignatedInWriting then none else some 1)

#guard presumedTermMonths {} == some 1
#guard presumedTermMonths { termDesignatedInWriting := true } == none
#guard presumedTermMonths { customOrUsageExists := true } == none
#guard presumedTermMonths { kind := PropertyKind.lodgingOrDwelling } == none
#guard presumedTermMonths { kind := PropertyKind.agriculturalOrGrazing } == some 12
#guard presumedTermMonths { kind := PropertyKind.agriculturalOrGrazing, termOtherwiseExpressedInHiring := true } == none
#guard presumedTermMonths { kind := PropertyKind.agriculturalOrGrazing, customOrUsageExists := true } == none
#guard presumedTermMonths { kind := PropertyKind.agriculturalOrGrazing, termDesignatedInWriting := true } == some 12
#guard presumedTermMonths { termOtherwiseExpressedInHiring := true } == some 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- other property, no custom, no writing (P01): month to month
#guard (presumedTermMonths {} == (some 1 : Option Nat))

-- other property, custom exists (P01): presumption only where no custom
#guard (presumedTermMonths { customOrUsageExists := true } == (none : Option Nat))

-- other property, designated in writing (P01): unless otherwise designated in writing
#guard (presumedTermMonths { termDesignatedInWriting := true } == (none : Option Nat))

-- other property, custom and writing (P01): both remove presumption
#guard (presumedTermMonths { customOrUsageExists := true, termDesignatedInWriting := true } == (none : Option Nat))

-- other property, expressed but not in writing (P01): only a writing defeats the month-to-month presumption
#guard (presumedTermMonths { termOtherwiseExpressedInHiring := true } == (some 1 : Option Nat))

-- other property, written and expressed (P01): designated in writing
#guard (presumedTermMonths { termDesignatedInWriting := true, termOtherwiseExpressedInHiring := true } == (none : Option Nat))

-- lodging (P01): lodgings and dwelling-houses excluded
#guard (presumedTermMonths { kind := PropertyKind.lodgingOrDwelling } == (none : Option Nat))

-- lodging with writing (P01): excluded
#guard (presumedTermMonths { kind := PropertyKind.lodgingOrDwelling, termDesignatedInWriting := true } == (none : Option Nat))

-- lodging with custom (P01): excluded
#guard (presumedTermMonths { kind := PropertyKind.lodgingOrDwelling, customOrUsageExists := true } == (none : Option Nat))

-- agricultural, nothing expressed (P01): one year from commencement
#guard (presumedTermMonths { kind := PropertyKind.agriculturalOrGrazing } == (some 12 : Option Nat))

-- agricultural, term expressed (P01): unless otherwise expressed in the hiring
#guard (presumedTermMonths { kind := PropertyKind.agriculturalOrGrazing, termOtherwiseExpressedInHiring := true } == (none : Option Nat))

-- agricultural, expressed and written (P01): otherwise expressed
#guard (presumedTermMonths { kind := PropertyKind.agriculturalOrGrazing, termOtherwiseExpressedInHiring := true, termDesignatedInWriting := true } == (none : Option Nat))

-- agricultural, expressed and custom (P01): otherwise expressed; no presumption either way
#guard (presumedTermMonths { kind := PropertyKind.agriculturalOrGrazing, termOtherwiseExpressedInHiring := true, customOrUsageExists := true } == (none : Option Nat))

-- audit 1 case 0 (whole section): For agricultural or grazing property, the 'except that' clause replaces the general rule. Its only exception is a term 'otherwise expressed in the hiring', and that fact is false here. The 'designated in writing' exception belongs to the month-to-month rule, so the one-year presumption applies (some 12), not none.
#guard !(presumedTermMonths { kind := PropertyKind.agriculturalOrGrazing, termDesignatedInWriting := true } == none)

end CaliforniaLaw.CIV.S1943
