/-!
# Business and Professions Code § 16604

Status: **passed**

## The law

Stats. 1983, Ch. 1092, Sec. 50. In force from 1984-01-01.

**P01** Every person who, as a condition to a sale or consignment of any magazine, book, or other publication, requires that the purchaser or consignee purchase or receive for sale any other magazine, book, or other publication is guilty of a misdemeanor, punishable by imprisonment in the county jail not exceeding six months, or by fine not exceeding one thousand dollars ($1,000), or by both such imprisonment and such fine.

**P02** This section is not intended to prohibit an agreement requiring a person to purchase or accept on consignment a minimum number of copies of a single edition or issue of a magazine or of a particular book or other particular publication.

**P03** As used in this section, “person” includes a corporation, partnership, or other association.

**P04** This section does not apply with respect to any contract relating exclusively to the sale or consignment of any newspaper of general circulation as defined by Section 6000 of the Government Code.
-/

/-!
## Choices made where the text is open

- The minimum-copies exception is read as removing the violation only when the minimum-copies agreement is the only requirement (header flag). If a seller also ties another publication, it stays a violation.
- "Not intended to prohibit" is read as a real exception, not just a statement of intent.
- Punishment is "imprisonment ... or fine ... or both"; the rules give only the maximums, not which applies.
-/

/-!
## Points a checker marked as unclear or missing

- P02 is phrased as 'not intended to prohibit' a minimum-copies agreement for a single publication; the code models it as an exclusion flag that applies when that is the only requirement. Such an agreement would not require an 'other' publication anyway, so the result matches.
-/

namespace CaliforniaLaw.BPC.S16604

/-- Facts about a seller's requirement. -/
structure Case where
  /-- The sale or consignment is of a magazine, book, or other publication (P01). -/
  isSaleOrConsignmentOfPublication : Bool := false
  /-- The person required, as a condition of the sale or consignment, that the purchaser or consignee purchase or receive for sale another magazine, book, or other publication (P01). -/
  requiredOtherPublicationAsCondition : Bool := false
  /-- The only requirement is an agreement to buy or take on consignment a minimum number of copies of a single edition or issue, or of a particular publication (P02). -/
  isMinimumCopiesAgreementOnly : Bool := false
  /-- The contract relates exclusively to sale or consignment of a newspaper of general circulation as defined in Government Code 6000, looked up elsewhere (P04). -/
  isExclusivelyGeneralCirculationNewspaper : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person is guilty of the misdemeanor of tying a sale or consignment to another publication (P01, P02, P04). Person includes corporations, partnerships, associations (P03). -/
-- "Every person who, as a condition to a sale or consignment of any magazine, book, or other
-- publication, requires that the purchaser or consignee purchase or receive for sale any other
-- magazine, book, or other publication is guilty of a misdemeanor."
-- "This section is not intended to prohibit an agreement requiring a person to purchase or
-- accept on consignment a minimum number of copies of a single edition ..."
-- "This section does not apply with respect to any contract relating exclusively to ... any newspaper of general circulation"
def violation (c : Case) : Bool :=
  c.isSaleOrConsignmentOfPublication && c.requiredOtherPublicationAsCondition &&
  !c.isMinimumCopiesAgreementOnly && !c.isExclusivelyGeneralCirculationNewspaper

/-- Maximum fine in cents on conviction: 100000 if violation, else 0 (P01). -/
-- "fine not exceeding one thousand dollars ($1,000)"
def maxFineCents (c : Case) : Nat :=
  if violation c then 100000 else 0

/-- Maximum county jail term in months on conviction: 6 if violation, else 0 (P01). -/
-- "imprisonment in the county jail not exceeding six months"
def maxJailMonths (c : Case) : Nat :=
  if violation c then 6 else 0

#guard violation ({} : Case) == false
#guard violation ({ isSaleOrConsignmentOfPublication := true, requiredOtherPublicationAsCondition := true } : Case) == true
#guard violation ({ isSaleOrConsignmentOfPublication := true } : Case) == false
#guard violation ({ requiredOtherPublicationAsCondition := true } : Case) == false
#guard violation ({ isSaleOrConsignmentOfPublication := true, requiredOtherPublicationAsCondition := true, isMinimumCopiesAgreementOnly := true } : Case) == false
#guard violation ({ isSaleOrConsignmentOfPublication := true, requiredOtherPublicationAsCondition := true, isExclusivelyGeneralCirculationNewspaper := true } : Case) == false
#guard maxFineCents ({ isSaleOrConsignmentOfPublication := true, requiredOtherPublicationAsCondition := true } : Case) == 100000
#guard maxFineCents ({} : Case) == 0
#guard maxJailMonths ({ isSaleOrConsignmentOfPublication := true, requiredOtherPublicationAsCondition := true } : Case) == 6
#guard maxJailMonths ({ isSaleOrConsignmentOfPublication := true, requiredOtherPublicationAsCondition := true, isMinimumCopiesAgreementOnly := true } : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- tying violation (P01): condition requiring other publication
#guard (violation {isSaleOrConsignmentOfPublication := true, requiredOtherPublicationAsCondition := true} == true)

-- tying fine (P01): fine not exceeding $1,000
#guard (maxFineCents {isSaleOrConsignmentOfPublication := true, requiredOtherPublicationAsCondition := true} == 100000)

-- tying jail (P01): jail not exceeding six months
#guard (maxJailMonths {isSaleOrConsignmentOfPublication := true, requiredOtherPublicationAsCondition := true} == 6)

-- nothing (P01): no tying
#guard (violation {} == false)

-- nothing fine (P01): no violation
#guard (maxFineCents {} == 0)

-- not a publication sale (P01): requires sale or consignment of a publication
#guard (violation {requiredOtherPublicationAsCondition := true} == false)

-- publication sale, no condition (P01): no tying condition
#guard (maxJailMonths {isSaleOrConsignmentOfPublication := true} == 0)

-- minimum copies only (P02): minimum-copies agreement not prohibited
#guard (violation {isSaleOrConsignmentOfPublication := true, requiredOtherPublicationAsCondition := true, isMinimumCopiesAgreementOnly := true} == false)

-- minimum copies fine (P02): no violation
#guard (maxFineCents {isSaleOrConsignmentOfPublication := true, requiredOtherPublicationAsCondition := true, isMinimumCopiesAgreementOnly := true} == 0)

-- newspaper of general circulation (P04): section does not apply
#guard (violation {isSaleOrConsignmentOfPublication := true, requiredOtherPublicationAsCondition := true, isExclusivelyGeneralCirculationNewspaper := true} == false)

-- newspaper jail (P04): section does not apply
#guard (maxJailMonths {isSaleOrConsignmentOfPublication := true, requiredOtherPublicationAsCondition := true, isExclusivelyGeneralCirculationNewspaper := true} == 0)

-- newspaper and minimum copies (P02 P04): both exceptions
#guard (maxFineCents {isSaleOrConsignmentOfPublication := true, requiredOtherPublicationAsCondition := true, isMinimumCopiesAgreementOnly := true, isExclusivelyGeneralCirculationNewspaper := true} == 0)

end CaliforniaLaw.BPC.S16604
