/-!
# Commercial Code § 7404

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** A bailee that in good faith has received goods and delivered or otherwise disposed of the goods according to the terms of a document of title or pursuant to this division is not liable for the goods even if:

**P02** (1) the person from which the bailee received the goods did not have authority to procure the document or to dispose of the goods; or

**P03** (2) the person to which the bailee delivered the goods did not have authority to receive the goods.
-/

/-!
## Choices made where the text is open

- "in good faith" is read as attaching to receiving the goods (and the header has one good-faith fact for receipt). It is unclear whether good faith is also required when delivering or disposing of them.
-/

/-!
## Points a checker marked as unclear or missing

- 'in good faith has received goods and delivered' could put good faith on both the receipt and the delivery. The code attaches it to receipt only (receivedInGoodFaith). Read together with disposedPerDocumentOrDivision, this is a fair reading.
-/

namespace CaliforniaLaw.COM.S7404

/-- Facts about a bailee's liability for goods, under COM 7404. -/
structure Case where
  /-- The bailee received the goods in good faith (P01). -/
  receivedInGoodFaith : Bool := false
  /-- The bailee delivered or otherwise disposed of the goods according to the terms of a document of title or pursuant to this division (P01). -/
  disposedPerDocumentOrDivision : Bool := false
  deriving DecidableEq, Repr

/-- True if the bailee is not liable for the goods under this section. It applies even if the supplier lacked authority to procure the document or dispose of the goods, or the recipient lacked authority to receive them (P02, P03). False means only that this section gives no protection, not that the bailee is liable. -/
/- P01: "A bailee that in good faith has received goods and delivered or otherwise disposed of the goods according to the terms of a document of title or pursuant to this division is not liable for the goods even if:"
   P02: "(1) the person from which the bailee received the goods did not have authority to procure the document or to dispose of the goods; or"
   P03: "(2) the person to which the bailee delivered the goods did not have authority to receive the goods."
   Lack of authority (P02, P03) never removes the protection, so it is not an input. -/
def baileeNotLiable (c : Case) : Bool :=
  c.receivedInGoodFaith && c.disposedPerDocumentOrDivision

#guard baileeNotLiable { receivedInGoodFaith := true, disposedPerDocumentOrDivision := true } = true
#guard baileeNotLiable { receivedInGoodFaith := true } = false
#guard baileeNotLiable { disposedPerDocumentOrDivision := true } = false
#guard baileeNotLiable {} = false
#guard baileeNotLiable { receivedInGoodFaith := false, disposedPerDocumentOrDivision := false } = false
#guard baileeNotLiable { receivedInGoodFaith := true, disposedPerDocumentOrDivision := false } = false
#guard baileeNotLiable { receivedInGoodFaith := false, disposedPerDocumentOrDivision := true } = false
#guard (baileeNotLiable { receivedInGoodFaith := true, disposedPerDocumentOrDivision := true }) == true
#guard (!baileeNotLiable { disposedPerDocumentOrDivision := true }) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- good faith and per document (P01): both conditions are met
#guard (baileeNotLiable {receivedInGoodFaith := true, disposedPerDocumentOrDivision := true} == true)

-- no good faith (P01): good faith is required
#guard (baileeNotLiable {receivedInGoodFaith := false, disposedPerDocumentOrDivision := true} == false)

-- not per document (P01): the goods must be disposed of according to the document or the division
#guard (baileeNotLiable {receivedInGoodFaith := true, disposedPerDocumentOrDivision := false} == false)

-- neither (P01): neither condition is met
#guard (baileeNotLiable {receivedInGoodFaith := false, disposedPerDocumentOrDivision := false} == false)

-- default case (P01): by default neither condition is met
#guard (baileeNotLiable {} == false)

-- protected despite supplier lacking authority (P01 P02): applies even if the supplier lacked authority
#guard (decide (baileeNotLiable {receivedInGoodFaith := true, disposedPerDocumentOrDivision := true} = true))

-- protected despite recipient lacking authority (P01 P03): applies even if the recipient lacked authority
#guard (baileeNotLiable ({receivedInGoodFaith := true, disposedPerDocumentOrDivision := true} : Case))

-- bad faith, not protected even with document (P01 P02): receipt in good faith is required
#guard (!baileeNotLiable {disposedPerDocumentOrDivision := true})

-- good faith alone not enough (P01 P03): the disposal must follow the document or the division
#guard (!baileeNotLiable {receivedInGoodFaith := true})

-- only both together (P01): both conditions are needed
#guard (baileeNotLiable {receivedInGoodFaith := true, disposedPerDocumentOrDivision := true} && !baileeNotLiable {receivedInGoodFaith := true})

-- both missing, checked with decide (P01): no protection
#guard (decide (baileeNotLiable {receivedInGoodFaith := false, disposedPerDocumentOrDivision := false} = false))

-- only disposal, checked with decide (P01): good faith is missing
#guard (decide (baileeNotLiable {receivedInGoodFaith := false, disposedPerDocumentOrDivision := true} = false))

end CaliforniaLaw.COM.S7404
