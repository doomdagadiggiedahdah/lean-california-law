/-!
# Civil Code § 1952.4

Status: **passed**

## The law

Stats. 1970, Ch. 89. In force from between 1970-01-01 and 1972-01-01 (exact day not in files).

**P01** An agreement for the exploration for or the removal of natural resources is not a lease of real property within the meaning of Sections 1951 to 1952.2, inclusive.
-/

/-!
## Points a checker marked as unclear or missing

- whether an agreement would otherwise be a lease comes from outside this section and is taken as an input.
-/

namespace CaliforniaLaw.CIV.S1952_4

/-- Facts about an agreement (Civ. Code 1952.4). -/
structure Case where
  /-- The agreement is for the exploration for or removal of natural resources (P01). -/
  forExplorationOrRemovalOfNaturalResources : Bool := false
  /-- Apart from this section, the agreement would be a lease of real property under Sections 1951 to 1952.2 (P01). -/
  otherwiseLeaseOfRealProperty : Bool := true
  deriving DecidableEq, Repr

/-- Whether the agreement is a lease of real property within the meaning of Civ. Code 1951 to 1952.2 inclusive (P01). Does not cover other statutes. -/
/- P01: "An agreement for the exploration for or the removal of natural resources is not a lease of real property within the meaning of Sections 1951 to 1952.2, inclusive." -/
def isLeaseUnder1951 (c : Case) : Bool :=
  c.otherwiseLeaseOfRealProperty && !c.forExplorationOrRemovalOfNaturalResources

#guard isLeaseUnder1951 ({} : Case) == true
#guard isLeaseUnder1951 ({ forExplorationOrRemovalOfNaturalResources := true } : Case) == false
#guard isLeaseUnder1951 ({ otherwiseLeaseOfRealProperty := false } : Case) == false
#guard isLeaseUnder1951 ({ otherwiseLeaseOfRealProperty := false, forExplorationOrRemovalOfNaturalResources := true } : Case) == false
#guard isLeaseUnder1951 ({ otherwiseLeaseOfRealProperty := true, forExplorationOrRemovalOfNaturalResources := false } : Case) == true
#guard (isLeaseUnder1951 ({ forExplorationOrRemovalOfNaturalResources := true } : Case)) = false
#guard (isLeaseUnder1951 ({} : Case)) = true
#guard (!isLeaseUnder1951 ({ forExplorationOrRemovalOfNaturalResources := true } : Case)) = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary lease (P01): not a natural resources agreement
#guard (isLeaseUnder1951 {} == true)

-- ordinary lease, fields explicit (P01): not a natural resources agreement
#guard (isLeaseUnder1951 {forExplorationOrRemovalOfNaturalResources := false, otherwiseLeaseOfRealProperty := true} == true)

-- natural resources agreement (P01): not a lease within 1951-1952.2
#guard (isLeaseUnder1951 {forExplorationOrRemovalOfNaturalResources := true} == false)

-- natural resources, fields explicit (P01): exclusion applies even if otherwise a lease
#guard (isLeaseUnder1951 {forExplorationOrRemovalOfNaturalResources := true, otherwiseLeaseOfRealProperty := true} == false)

-- natural resources, not otherwise a lease (P01): not a lease either way
#guard (isLeaseUnder1951 {forExplorationOrRemovalOfNaturalResources := true, otherwiseLeaseOfRealProperty := false} == false)

-- not a lease anyway (P01): section does not create leases
#guard (isLeaseUnder1951 {otherwiseLeaseOfRealProperty := false} == false)

-- not a lease anyway, fields explicit (P01): section does not create leases
#guard (isLeaseUnder1951 {forExplorationOrRemovalOfNaturalResources := false, otherwiseLeaseOfRealProperty := false} == false)

-- exclusion flips an otherwise lease (P01): only the natural resources fact changes the answer
#guard (isLeaseUnder1951 {} != isLeaseUnder1951 {forExplorationOrRemovalOfNaturalResources := true})

-- natural resources same whether or not otherwise lease (P01): natural resources agreement is never a lease under these sections
#guard (isLeaseUnder1951 {forExplorationOrRemovalOfNaturalResources := true} == isLeaseUnder1951 {forExplorationOrRemovalOfNaturalResources := true, otherwiseLeaseOfRealProperty := false})

-- negated natural resources (P01): not a lease
#guard (!(isLeaseUnder1951 {forExplorationOrRemovalOfNaturalResources := true}))

-- decide form, ordinary lease (P01): ordinary lease stays a lease
#guard (decide (isLeaseUnder1951 {} = true))

-- decide form, exploration agreement (P01): exploration agreement is not a lease
#guard (decide (isLeaseUnder1951 {forExplorationOrRemovalOfNaturalResources := true} = false))

end CaliforniaLaw.CIV.S1952_4
