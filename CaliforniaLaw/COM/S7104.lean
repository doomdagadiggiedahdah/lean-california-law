/-!
# Commercial Code § 7104

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) Except as otherwise provided in subdivision (c), a document of title is negotiable if by its terms the goods are to be delivered to bearer or to the order of a named person.

**P02** (b) A document of title other than one described in subdivision (a) is nonnegotiable.

**P03** A bill of lading that states that the goods are consigned to a named person is not made negotiable by a provision that the goods are to be delivered only against an order in a record signed by the same or another named person.

**P04** (c) A document of title is nonnegotiable if, at the time it is issued, the document has a conspicuous legend, however expressed, that it is nonnegotiable.
-/

/-!
## Choices made where the text is open

- P03 speaks only of a bill of lading consigned to a named person; the Delivery type applies it to any document of title with that wording. Confirm.
- "Conspicuous" and "however expressed" are left to the caller (a yes/no fact).
- A document that has the nonnegotiable legend added after issue is not covered; the fact is defined as at issue time.
-/

/-!
## Points a checker marked as unclear or missing

- P03 is about a bill of lading; the enum does not tell a bill of lading apart from other documents of title, but every non-(a) case is nonnegotiable under P02 anyway, so the answer is unchanged.
- P04's 'at the time it is issued' and 'conspicuous' are folded into one Bool; a legend added later, or one that is not conspicuous, cannot be expressed separately.
-/

namespace CaliforniaLaw.COM.S7104

/-- How the document's terms say the goods are to be delivered. -/
inductive Delivery where
  /-- Delivered to bearer (P01). -/
  | bearer
  /-- Delivered to the order of a named person (P01). -/
  | orderOfNamedPerson
  /-- Consigned to a named person, deliverable only against an order in a record signed by a named person (P03). -/
  | namedPersonOnlyAgainstOrder
  /-- Any other terms (P02). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one document of title (COM 7104). -/
structure Case where
  /-- P01-P03: by its terms, how the goods are to be delivered. -/
  delivery : Delivery := Delivery.other
  /-- P04: at the time it was issued, the document had a conspicuous legend, however expressed, that it is nonnegotiable. -/
  conspicuousNonnegotiableLegend : Bool := false
  deriving DecidableEq, Repr

/-- True if the document of title is negotiable (P01-P04). -/
-- (a) "Except as otherwise provided in subdivision (c), a document of title is negotiable if by
--     its terms the goods are to be delivered to bearer or to the order of a named person."
-- (b) "A document of title other than one described in subdivision (a) is nonnegotiable." and a
--     bill of lading consigned to a named person "is not made negotiable by a provision that the
--     goods are to be delivered only against an order in a record signed by ... a named person."
-- (c) "nonnegotiable if, at the time it is issued, the document has a conspicuous legend".
def isNegotiable (c : Case) : Bool :=
  if c.conspicuousNonnegotiableLegend then false
  else
    match c.delivery with
    | Delivery.bearer => true
    | Delivery.orderOfNamedPerson => true
    | Delivery.namedPersonOnlyAgainstOrder => false
    | Delivery.other => false

#guard isNegotiable { delivery := Delivery.bearer } == true
#guard isNegotiable { delivery := Delivery.orderOfNamedPerson } == true
#guard isNegotiable { delivery := Delivery.namedPersonOnlyAgainstOrder } == false
#guard isNegotiable { delivery := Delivery.other } == false
#guard isNegotiable {} == false
#guard isNegotiable { delivery := Delivery.bearer, conspicuousNonnegotiableLegend := true } == false
#guard isNegotiable { delivery := Delivery.orderOfNamedPerson, conspicuousNonnegotiableLegend := true } == false
#guard isNegotiable { delivery := Delivery.other, conspicuousNonnegotiableLegend := true } == false
#guard isNegotiable { delivery := Delivery.namedPersonOnlyAgainstOrder, conspicuousNonnegotiableLegend := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- bearer, no legend (P01): deliverable to bearer
#guard (isNegotiable {delivery := Delivery.bearer, conspicuousNonnegotiableLegend := false} == true)

-- bearer, nonnegotiable legend (P01 P04): (c) overrides (a)
#guard (isNegotiable {delivery := Delivery.bearer, conspicuousNonnegotiableLegend := true} == false)

-- order of named person, no legend (P01): to the order of named person
#guard (isNegotiable {delivery := Delivery.orderOfNamedPerson, conspicuousNonnegotiableLegend := false} == true)

-- order of named person, legend (P01 P04): (c)
#guard (isNegotiable {delivery := Delivery.orderOfNamedPerson, conspicuousNonnegotiableLegend := true} == false)

-- consigned to named person against order, no legend (P02 P03): not made negotiable by that provision
#guard (isNegotiable {delivery := Delivery.namedPersonOnlyAgainstOrder, conspicuousNonnegotiableLegend := false} == false)

-- consigned to named person against order, legend (P03 P04): nonnegotiable
#guard (isNegotiable {delivery := Delivery.namedPersonOnlyAgainstOrder, conspicuousNonnegotiableLegend := true} == false)

-- other terms, no legend (P02): (b)
#guard (isNegotiable {delivery := Delivery.other, conspicuousNonnegotiableLegend := false} == false)

-- other terms, legend (P02 P04): (b) and (c)
#guard (isNegotiable {delivery := Delivery.other, conspicuousNonnegotiableLegend := true} == false)

-- defaults (P02): other terms, nonnegotiable
#guard (isNegotiable {} == false)

-- bearer default legend (P01): no legend by default
#guard (isNegotiable {delivery := Delivery.bearer} == true)

-- order default legend (P01): no legend by default
#guard (isNegotiable {delivery := Delivery.orderOfNamedPerson} == true)

-- named person against order default legend (P03): P03
#guard (isNegotiable {delivery := Delivery.namedPersonOnlyAgainstOrder} == false)

end CaliforniaLaw.COM.S7104
