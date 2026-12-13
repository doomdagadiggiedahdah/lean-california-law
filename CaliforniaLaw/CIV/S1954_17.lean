/-!
# Civil Code § 1954.17

Status: **passed**

## The law

Stats. 2016, Ch. 714, Sec. 5 (SB 944, 2015-16 session). In force from 2017-01-01.

**P01** If, after hearing pursuant to this chapter, an order excluding the participant from the program site is issued, the program operator may, without further notice, take possession of the participant’s dwelling unit on the program site.

**P02** The program operator shall have the same rights to the dwelling unit as if it had been recovered after abandonment in accordance with Section 1951.3 and without objection of the participant.

**P03** If other participants, including the defendant participant’s
family members, reside in the dwelling unit, the abandonment shall be deemed only to affect the rights of the individual or individuals against whom the order was issued.
-/

/-!
## Choices made where the text is open

- P01: the header has no fact for whether the exclusion order is still in force or was stayed or appealed; the rule assumes an issued order is enough.
- P02: "the same rights ... as if recovered after abandonment under Section 1951.3" refers to another section and is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- operatorMayTakePossession is true even when other participants still live in the unit. P01 grants possession without qualification, but P03 limits the deemed abandonment to the excluded individual's rights. Whether the operator can physically take the unit while others still live there is not settled by the words.
-/

namespace CaliforniaLaw.CIV.S1954_17

/-- Facts about one hearing and its outcome. -/
structure Case where
  /-- P01: after a hearing under this chapter, an order excluding the participant from the program site was issued. -/
  exclusionOrderIssuedAfterHearing : Bool := false
  /-- P03: other participants (e.g. the defendant's family members) also reside in the dwelling unit. -/
  otherParticipantsReside : Bool := false
  deriving DecidableEq, Repr

/-- P01-P02: true if the program operator may take possession of the participant's dwelling unit on the program site without further notice. Does not cover removal of belongings (see other sections). -/
/- P01: "If, after hearing pursuant to this chapter, an order excluding the participant from the program site is issued, the program operator may, without further notice, take possession of the participant's dwelling unit on the program site." -/
def operatorMayTakePossession (c : Case) : Bool :=
  c.exclusionOrderIssuedAfterHearing

/-- P03: true if the deemed abandonment affects the rights of only the individuals against whom the order was issued (true when other participants reside there); false when nobody else resides there or no order exists. -/
/- P03: "If other participants, including the defendant participant's family members, reside in the dwelling unit, the abandonment shall be deemed only to affect the rights of the individual or individuals against whom the order was issued." -/
def abandonmentOnlyAffectsOrderedIndividuals (c : Case) : Bool :=
  c.exclusionOrderIssuedAfterHearing && c.otherParticipantsReside

#guard operatorMayTakePossession {} == false
#guard operatorMayTakePossession { exclusionOrderIssuedAfterHearing := true } == true
#guard operatorMayTakePossession { otherParticipantsReside := true } == false
#guard operatorMayTakePossession { exclusionOrderIssuedAfterHearing := true, otherParticipantsReside := true } == true
#guard abandonmentOnlyAffectsOrderedIndividuals {} == false
#guard abandonmentOnlyAffectsOrderedIndividuals { exclusionOrderIssuedAfterHearing := true } == false
#guard abandonmentOnlyAffectsOrderedIndividuals { otherParticipantsReside := true } == false
#guard abandonmentOnlyAffectsOrderedIndividuals { exclusionOrderIssuedAfterHearing := true, otherParticipantsReside := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- order issued, lives alone: possession (P01): order after hearing
#guard (operatorMayTakePossession {exclusionOrderIssuedAfterHearing := true} == true)

-- order issued, others reside: possession (P01 P03): others residing does not stop possession
#guard (operatorMayTakePossession {exclusionOrderIssuedAfterHearing := true, otherParticipantsReside := true} == true)

-- no order, lives alone: no possession (P01): needs an exclusion order
#guard (operatorMayTakePossession {exclusionOrderIssuedAfterHearing := false} == false)

-- no order, others reside: no possession (P01): needs an exclusion order
#guard (operatorMayTakePossession {otherParticipantsReside := true} == false)

-- order issued, others reside: limited abandonment (P03): only those named in the order affected
#guard (abandonmentOnlyAffectsOrderedIndividuals {exclusionOrderIssuedAfterHearing := true, otherParticipantsReside := true} == true)

-- order issued, lives alone (P03): header: false when nobody else resides
#guard (abandonmentOnlyAffectsOrderedIndividuals {exclusionOrderIssuedAfterHearing := true} == false)

-- no order, others reside (P03): no order, no abandonment
#guard (abandonmentOnlyAffectsOrderedIndividuals {otherParticipantsReside := true} == false)

-- no order, nobody else (P03): no order
#guard (abandonmentOnlyAffectsOrderedIndividuals {} == false)

-- both results with order and family (P01 P03): possession allowed, limited to ordered individual
#guard (operatorMayTakePossession {exclusionOrderIssuedAfterHearing := true, otherParticipantsReside := true} && abandonmentOnlyAffectsOrderedIndividuals {exclusionOrderIssuedAfterHearing := true, otherParticipantsReside := true})

-- order alone: possession but not limited (P01 P03): no others to protect
#guard (operatorMayTakePossession {exclusionOrderIssuedAfterHearing := true} && !abandonmentOnlyAffectsOrderedIndividuals {exclusionOrderIssuedAfterHearing := true})

-- nothing at all (P01 P03): no order
#guard (!operatorMayTakePossession {} && !abandonmentOnlyAffectsOrderedIndividuals {})

-- family alone gives nothing (P01 P03): no order
#guard (!operatorMayTakePossession {otherParticipantsReside := true} && !abandonmentOnlyAffectsOrderedIndividuals {otherParticipantsReside := true})

end CaliforniaLaw.CIV.S1954_17
