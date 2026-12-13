/-!
# Commercial Code § 1308

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 26 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) A party that with explicit reservation of rights performs or promises performance or assents to performance in a manner demanded or offered by the other party does not thereby prejudice the rights reserved.

**P02** Such words as “without prejudice,” “under protest” or the like are sufficient.

**P03** (b) Subdivision (a) does not apply to an accord and satisfaction.
-/

/-!
## Choices made where the text is open

- Whether a given wording counts as an explicit reservation ("or the like") is for a person or court to decide; the model takes it as the boolean explicitReservation.
- When the conditions of (a) are not met, the function returns false meaning "not preserved by this section", not that rights are lost.
- "in a manner demanded or offered by the other party" is read as requiring that manner for all three of performs, promises, assents.
-/

/-!
## Points a checker marked as unclear or missing

- whether particular words ('without prejudice', 'under protest', 'or the like') are enough (P02) is pushed into the explicitReservation flag; the code cannot check the wording itself.
-/

namespace CaliforniaLaw.COM.S1308

/-- Facts about a performance made under reservation of rights (P01-P03). -/
structure Case where
  /-- The party performs, promises performance, or assents to performance (P01). -/
  performedOrPromisedOrAssented : Bool := false
  /-- The performance is in a manner demanded or offered by the other party (P01). -/
  mannerDemandedOrOffered : Bool := false
  /-- The party made an explicit reservation of rights, e.g. "without prejudice" or "under protest" (P01-P02). -/
  explicitReservation : Bool := false
  /-- The matter is an accord and satisfaction (P03). -/
  isAccordAndSatisfaction : Bool := false
  deriving DecidableEq, Repr

/-- Whether the party's reserved rights remain unprejudiced by the performance under this section (true = rights preserved by this section). -/
-- (a) "A party that with explicit reservation of rights performs or promises performance or
-- assents to performance in a manner demanded or offered by the other party does not thereby
-- prejudice the rights reserved."
-- "Such words as 'without prejudice,' 'under protest' or the like are sufficient." (explicitReservation)
-- (b) "Subdivision (a) does not apply to an accord and satisfaction."
def rightsPreserved (c : Case) : Bool :=
  c.performedOrPromisedOrAssented && c.mannerDemandedOrOffered && c.explicitReservation
    && !c.isAccordAndSatisfaction

#guard rightsPreserved { performedOrPromisedOrAssented := true, mannerDemandedOrOffered := true, explicitReservation := true } = true
#guard rightsPreserved { performedOrPromisedOrAssented := true, mannerDemandedOrOffered := true, explicitReservation := true, isAccordAndSatisfaction := true } = false
#guard rightsPreserved { performedOrPromisedOrAssented := true, mannerDemandedOrOffered := true, explicitReservation := false } = false
#guard rightsPreserved { performedOrPromisedOrAssented := true, mannerDemandedOrOffered := false, explicitReservation := true } = false
#guard rightsPreserved { performedOrPromisedOrAssented := false, mannerDemandedOrOffered := true, explicitReservation := true } = false
#guard rightsPreserved {} = false
#guard rightsPreserved { isAccordAndSatisfaction := true } = false
#guard rightsPreserved { performedOrPromisedOrAssented := true, mannerDemandedOrOffered := true, explicitReservation := true, isAccordAndSatisfaction := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- performs under protest (P01 P02): explicit reservation preserves rights
#guard (rightsPreserved {performedOrPromisedOrAssented := true, mannerDemandedOrOffered := true, explicitReservation := true} == true)

-- no reservation (P01): protection requires explicit reservation
#guard (rightsPreserved {performedOrPromisedOrAssented := true, mannerDemandedOrOffered := true, explicitReservation := false} == false)

-- accord and satisfaction with reservation (P01 P03): subdivision (a) does not apply to accord and satisfaction
#guard (rightsPreserved {performedOrPromisedOrAssented := true, mannerDemandedOrOffered := true, explicitReservation := true, isAccordAndSatisfaction := true} == false)

-- accord and satisfaction without reservation (P03): neither path gives protection
#guard (rightsPreserved {performedOrPromisedOrAssented := true, mannerDemandedOrOffered := true, explicitReservation := false, isAccordAndSatisfaction := true} == false)

-- no performance (P01): section concerns a party that performs, promises or assents
#guard (rightsPreserved {performedOrPromisedOrAssented := false, mannerDemandedOrOffered := true, explicitReservation := true} == false)

-- not in manner demanded or offered (P01): section covers performance in a manner demanded or offered by the other party
#guard (rightsPreserved {performedOrPromisedOrAssented := true, mannerDemandedOrOffered := false, explicitReservation := true} == false)

-- all defaults (P01): nothing performed or reserved
#guard (rightsPreserved {} == false)

-- explicit not accord (P01 P03): accord exclusion not triggered
#guard (rightsPreserved {performedOrPromisedOrAssented := true, mannerDemandedOrOffered := true, explicitReservation := true, isAccordAndSatisfaction := false} == true)

-- reservation only (P01): no performance in manner demanded
#guard (rightsPreserved {explicitReservation := true} == false)

-- no performance, accord (P01 P03): fails on two grounds
#guard (rightsPreserved {performedOrPromisedOrAssented := false, mannerDemandedOrOffered := true, explicitReservation := true, isAccordAndSatisfaction := true} == false)

-- manner not demanded, no reservation (P01): fails on two grounds
#guard (rightsPreserved {performedOrPromisedOrAssented := true, mannerDemandedOrOffered := false, explicitReservation := false} == false)

-- accord flag alone (P03): nothing to preserve and excluded
#guard (rightsPreserved {isAccordAndSatisfaction := true} == false)

end CaliforniaLaw.COM.S1308
