/-!
# Commercial Code § 7403

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) A bailee shall deliver the goods to a person entitled under a document of title if the person complies with subdivisions (b) and (c), unless and to the extent that the bailee establishes any of the following:

**P02** (1) delivery of the goods to a person whose receipt was rightful as against the claimant;

**P03** (2) damage to or delay, loss, or destruction of the goods for which the bailee is not liable;

**P04** (3) previous sale or other disposition of the goods in lawful enforcement of a lien or on a warehouse’s lawful termination of storage;

**P05** (4) the exercise by a seller of its right to stop delivery pursuant to Section 2705 or by a lessor of its right to stop delivery pursuant to Section 10526;

**P06** (5) a
diversion, reconsignment, or other disposition pursuant to Section 7303;

**P07** (6) release, satisfaction, or any other personal defense against the claimant; or

**P08** (7) any other lawful excuse.

**P09** (b) A person claiming goods covered by a document of title shall satisfy the bailee’s lien if the bailee so requests or if the bailee is prohibited by law from delivering the goods until the charges are paid.

**P10** (c) Unless a person claiming the goods is a person against which the document of title does not confer a right under subdivision (a) of Section 7503:

**P11** (1) the person claiming under a document shall surrender possession or control of any outstanding negotiable document covering the goods for cancellation or indication of partial deliveries; and

**P12** (2) the bailee shall cancel the document or conspicuously indicate in the document the partial delivery or the bailee
is liable to any person to which the document is duly negotiated.
-/

/-!
## Choices made where the text is open

- Does the opening "Unless a person claiming the goods is a person against which the document does not confer a right under 7503(a)" in (c) also switch off (c)(2) (the bailee's duty to cancel or indicate, and its liability)? I assumed yes, so no liability then.
- What is a "any other lawful excuse" under (a)(7)? Left to a court; the caller supplies it through unitsExcused.
- (c)(1) "outstanding negotiable document": I treat the surrender requirement as applying only when negotiableDocumentOutstanding is true.
- (c)(2) liability: I assume it needs that the bailee delivered goods and did not cancel or indicate. Whether liability needs the document to be outstanding or negotiable is not stated, so I did not require it.
- The header has no fact for whether the (a) condition "complies with (b) and (c)" is judged at the time of demand; I assumed the facts are as at the time of the claim.
- Whether the (c) lead-in exception (claimant is a person against whom the document confers no right under 7503(a)) also removes the bailee's (c)(2) liability to a duly-negotiated holder when the bailee delivers to such a person without cancelling the document; the lead-in grammatically covers (2), but (2) speaks of the bailee's liability to third parties, not the claimant's duty.
- Whether (c)(2) liability arises when no negotiable document is outstanding but the document was nonetheless "duly negotiated" to someone (the flags are inconsistent; "the document" in (2) refers back to the negotiable document in (1)).
-/

/-!
## Points a checker marked as unclear or missing

- P10/P12 - the code applies the opening 'Unless' of (c) to the bailee's cancel-or-indicate duty in (c)(2) too, so there is no liability to a negotiatee when the claimant is a 7503(a) person. The text puts (c)(2) under that same 'Unless', so this is a fair reading, though one could argue the negotiatee's protection is independent of who the claimant is.
- P12 - liability is modeled as conditional on the bailee having delivered goods. The text implies delivery ('partial delivery', cancellation on delivery), so this is reasonable.
- P02-P08 - all seven excuses are merged into one count, unitsExcused. Whether each excuse applies (e.g. whether the bailee is 'not liable' for a loss under P03, or whether a lien sale was 'lawful' under P04) is taken as given, not decided.
-/

namespace CaliforniaLaw.COM.S7403

/-- Facts for COM 7403: a bailee's duty to deliver goods covered by a document of title. Quantities are in whole units of the goods (e.g. bales). -/
structure Case where
  /-- The claimant is a person entitled under the document of title (P01). -/
  claimantEntitledUnderDocument : Bool := true
  /-- Units of goods covered by the document that the claimant claims (P01). -/
  unitsClaimed : Nat := 0
  /-- The bailee requests that its lien be satisfied (P09). -/
  baileeRequestsLienSatisfied : Bool := false
  /-- The bailee is prohibited by law from delivering until charges are paid (P09). -/
  prohibitedUntilChargesPaid : Bool := false
  /-- The claimant has satisfied the bailee's lien (P09). -/
  lienSatisfied : Bool := false
  /-- The claimant is a person against whom the document does not confer a right under Section 7503(a) (P10). -/
  documentConfersNoRightAgainstClaimant : Bool := false
  /-- An outstanding negotiable document covers the goods (P11). -/
  negotiableDocumentOutstanding : Bool := false
  /-- The claimant has surrendered possession or control of that negotiable document for cancellation or indication of partial delivery (P11). -/
  surrendered : Bool := false
  /-- Units of the claimed goods for which the bailee established one or more excuses in (a)(1)-(7): rightful delivery to another, non-liable damage/delay/loss/destruction, lien sale or warehouse termination, stop delivery (2705/10526), diversion under 7303, release/satisfaction/personal defense, or any other lawful excuse (P02-P08). Counted once per unit. -/
  unitsExcused : Nat := 0
  /-- The bailee delivered goods against the document (P12). -/
  baileeDeliveredAnyGoods : Bool := false
  /-- The bailee cancelled the document or conspicuously indicated the partial delivery on it (P12). -/
  baileeCancelledOrIndicated : Bool := false
  /-- The document was duly negotiated to some person (P12). -/
  documentDulyNegotiatedToSomeone : Bool := false
  deriving DecidableEq, Repr

/-- (b) "shall satisfy the bailee's lien if the bailee so requests or if the bailee is
prohibited by law from delivering the goods until the charges are paid." -/
def lienRequired (c : Case) : Bool :=
  c.baileeRequestsLienSatisfied || c.prohibitedUntilChargesPaid

/-- (a) "A bailee shall deliver the goods to a person entitled under a document of title if the
person complies with subdivisions (b) and (c), unless and to the extent that the bailee
establishes any of the following: (1)-(7)".
(b) lien must be satisfied when required. (c) "Unless a person claiming the goods is a person
against which the document of title does not confer a right under subdivision (a) of Section 7503:
(1) the person claiming under a document shall surrender possession or control of any outstanding
negotiable document". The "unless" in (c) removes the whole of (c) for such a claimant.
Excuses reduce the amount ("to the extent"); subtraction floors at 0. -/
def unitsBaileeMustDeliver (c : Case) : Nat :=
  if !c.claimantEntitledUnderDocument then 0
  else if lienRequired c && !c.lienSatisfied then 0
  else if !c.documentConfersNoRightAgainstClaimant && c.negotiableDocumentOutstanding && !c.surrendered then 0
  else c.unitsClaimed - c.unitsExcused

/-- (c)(2) "the bailee shall cancel the document or conspicuously indicate in the document the
partial delivery or the bailee is liable to any person to which the document is duly negotiated."
Reading: (c) is subject to its opening "unless", so no liability under it when the claimant is
a person against whom the document confers no right. -/
def baileeLiableToNegotiatee (c : Case) : Nat :=
  if !c.documentConfersNoRightAgainstClaimant && c.baileeDeliveredAnyGoods
      && !c.baileeCancelledOrIndicated && c.documentDulyNegotiatedToSomeone then 1 else 0

#guard unitsBaileeMustDeliver { unitsClaimed := 10 } == 10
#guard unitsBaileeMustDeliver { unitsClaimed := 10, unitsExcused := 4 } == 6
#guard unitsBaileeMustDeliver { unitsClaimed := 10, unitsExcused := 10 } == 0
#guard unitsBaileeMustDeliver { unitsClaimed := 10, unitsExcused := 11 } == 0
#guard unitsBaileeMustDeliver { unitsClaimed := 10, unitsExcused := 9 } == 1
#guard unitsBaileeMustDeliver { unitsClaimed := 10, claimantEntitledUnderDocument := false } == 0
#guard unitsBaileeMustDeliver { unitsClaimed := 10, baileeRequestsLienSatisfied := true } == 0
#guard unitsBaileeMustDeliver { unitsClaimed := 10, prohibitedUntilChargesPaid := true, lienSatisfied := true } == 10
#guard unitsBaileeMustDeliver { unitsClaimed := 10, lienSatisfied := false } == 10
#guard unitsBaileeMustDeliver { unitsClaimed := 10, negotiableDocumentOutstanding := true } == 0
#guard unitsBaileeMustDeliver { unitsClaimed := 10, negotiableDocumentOutstanding := true, surrendered := true } == 10
#guard unitsBaileeMustDeliver { unitsClaimed := 10, negotiableDocumentOutstanding := true, documentConfersNoRightAgainstClaimant := true } == 10
#guard baileeLiableToNegotiatee { baileeDeliveredAnyGoods := true, documentDulyNegotiatedToSomeone := true } == 1
#guard baileeLiableToNegotiatee { baileeDeliveredAnyGoods := true, documentDulyNegotiatedToSomeone := true, baileeCancelledOrIndicated := true } == 0
#guard baileeLiableToNegotiatee { documentDulyNegotiatedToSomeone := true } == 0
#guard baileeLiableToNegotiatee { baileeDeliveredAnyGoods := true } == 0
#guard baileeLiableToNegotiatee { baileeDeliveredAnyGoods := true, documentDulyNegotiatedToSomeone := true, documentConfersNoRightAgainstClaimant := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- entitled, nothing excused (P01): bailee shall deliver to person entitled; no excuse established
#guard (unitsBaileeMustDeliver {unitsClaimed := 10} == 10)

-- not entitled (P01): duty runs only to a person entitled under the document
#guard (unitsBaileeMustDeliver {claimantEntitledUnderDocument := false, unitsClaimed := 10} == 0)

-- partly excused (P01 P02 P08): excused only to the extent established: 10 - 3
#guard (unitsBaileeMustDeliver {unitsClaimed := 10, unitsExcused := 3} == 7)

-- excused one under all (P01 P03): 10 - 9 = 1
#guard (unitsBaileeMustDeliver {unitsClaimed := 10, unitsExcused := 9} == 1)

-- excused exactly all (P01 P04): 10 - 10 = 0
#guard (unitsBaileeMustDeliver {unitsClaimed := 10, unitsExcused := 10} == 0)

-- excused more than claimed (P01 P05): cannot go below 0
#guard (unitsBaileeMustDeliver {unitsClaimed := 10, unitsExcused := 11} == 0)

-- nothing claimed (P01): no goods claimed
#guard (unitsBaileeMustDeliver {unitsClaimed := 0} == 0)

-- lien requested, unpaid (P01 P09): must satisfy lien if bailee requests; (b) not complied with
#guard (unitsBaileeMustDeliver {unitsClaimed := 10, baileeRequestsLienSatisfied := true} == 0)

-- lien requested, paid (P01 P09): (b) complied with
#guard (unitsBaileeMustDeliver {unitsClaimed := 10, baileeRequestsLienSatisfied := true, lienSatisfied := true} == 10)

-- law prohibits until paid, unpaid (P01 P09): lien must be satisfied when bailee prohibited by law
#guard (unitsBaileeMustDeliver {unitsClaimed := 10, prohibitedUntilChargesPaid := true} == 0)

-- law prohibits until paid, paid (P01 P09): (b) complied with
#guard (unitsBaileeMustDeliver {unitsClaimed := 10, prohibitedUntilChargesPaid := true, lienSatisfied := true} == 10)

-- lien unpaid but not required (P01 P09): no request and no prohibition, so (b) imposes nothing
#guard (unitsBaileeMustDeliver {unitsClaimed := 10, lienSatisfied := false} == 10)

-- negotiable doc not surrendered (P01 P10 P11): must surrender outstanding negotiable document
#guard (unitsBaileeMustDeliver {unitsClaimed := 10, negotiableDocumentOutstanding := true} == 0)

-- negotiable doc surrendered (P01 P10 P11): (c)(1) complied with
#guard (unitsBaileeMustDeliver {unitsClaimed := 10, negotiableDocumentOutstanding := true, surrendered := true} == 10)

-- no negotiable doc outstanding (P01 P11): nothing to surrender
#guard (unitsBaileeMustDeliver {unitsClaimed := 10, negotiableDocumentOutstanding := false, surrendered := false} == 10)

-- 7503 person need not surrender (P01 P10 P11): (c) does not apply to a person against whom document confers no right
#guard (unitsBaileeMustDeliver {unitsClaimed := 10, negotiableDocumentOutstanding := true, documentConfersNoRightAgainstClaimant := true} == 10)

-- 7503 person still must pay lien (P09 P10): the 7503 exception is only in (c), not (b)
#guard (unitsBaileeMustDeliver {unitsClaimed := 10, documentConfersNoRightAgainstClaimant := true, baileeRequestsLienSatisfied := true} == 0)

-- all met, partly excused (P01 P03 P09 P11): both (b) and (c) complied with; 10 - 4 = 6
#guard (unitsBaileeMustDeliver {unitsClaimed := 10, baileeRequestsLienSatisfied := true, lienSatisfied := true, negotiableDocumentOutstanding := true, surrendered := true, unitsExcused := 4} == 6)

-- surrendered but lien unpaid (P09 P11): must comply with both (b) and (c)
#guard (unitsBaileeMustDeliver {unitsClaimed := 10, baileeRequestsLienSatisfied := true, negotiableDocumentOutstanding := true, surrendered := true} == 0)

-- delivered, not cancelled, negotiated (P12): failed to cancel or indicate; liable to person to whom duly negotiated
#guard (baileeLiableToNegotiatee {negotiableDocumentOutstanding := true, baileeDeliveredAnyGoods := true, documentDulyNegotiatedToSomeone := true} == 1)

-- delivered, cancelled, negotiated (P12): bailee did cancel or indicate
#guard (baileeLiableToNegotiatee {negotiableDocumentOutstanding := true, baileeDeliveredAnyGoods := true, baileeCancelledOrIndicated := true, documentDulyNegotiatedToSomeone := true} == 0)

-- delivered, not cancelled, not negotiated (P12): liability runs only to a person to whom document duly negotiated
#guard (baileeLiableToNegotiatee {negotiableDocumentOutstanding := true, baileeDeliveredAnyGoods := true, documentDulyNegotiatedToSomeone := false} == 0)

-- nothing delivered (P12): no delivery, so no duty to cancel or indicate arose
#guard (baileeLiableToNegotiatee {negotiableDocumentOutstanding := true, baileeDeliveredAnyGoods := false, documentDulyNegotiatedToSomeone := true} == 0)

end CaliforniaLaw.COM.S7403
