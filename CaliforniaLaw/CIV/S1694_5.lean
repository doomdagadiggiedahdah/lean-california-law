/-!
# Civil Code § 1694.5

Status: **passed**

## The law

Stats. 1989, Ch. 138, Sec. 2 (AB 320, 1989-90 session). In force from 1990-01-01.

**P01** (a) As used in this chapter, a weight loss contract is a contract with any weight loss program or center that offers any of the following:

**P02** (1) Instruction, counseling, supervision, or assistance in weight reduction, body shaping, diet, and eating habits, by persons who are not licensed health care professionals.

**P03** (2) Use of facilities of a weight loss center for any of the purposes specified in paragraph (1).

**P04** (3) Membership in any group,
club, association, or organization formed for any of the purposes specified in paragraph (1).

**P05** (4) Prepackaged, or premeasured “diet foods” provided by the weight loss program or center.

**P06** (b) This chapter does not apply to any contract for health studio services as defined in Section 1812.81.
-/

/-!
## Choices made where the text is open

- P04, P05: "not licensed health care professionals" in P02 is read as limiting item (1) only, not (2)-(4).
- P03: "for any of the purposes specified in paragraph (1)" is read as using the same purposes, whoever provides them.
- P06: whether a contract is a health studio services contract under Section 1812.81 is one yes/no given in the header; that section is not in the files.
-/

/-!
## Points a checker marked as unclear or missing

- The 'not licensed health care professionals' limit is attached only to paragraph (1). Paragraphs (2) and (3) refer to the 'purposes specified in paragraph (1)', and the code reads that as subject matter only. This is a fair reading.
-/

namespace CaliforniaLaw.CIV.S1694_5

/-- Facts about a contract with a weight loss program or center. -/
structure Case where
  /-- The contract is with a weight loss program or center (P01). -/
  withWeightLossProgramOrCenter : Bool := true
  /-- It offers instruction, counseling, supervision, or assistance in weight reduction, body shaping, diet, or eating habits by persons who are not licensed health care professionals (P02). -/
  instructionByUnlicensedPersons : Bool := false
  /-- It offers use of the facilities of a weight loss center for any of those purposes (P03). -/
  facilityUseForThosePurposes : Bool := false
  /-- It offers membership in a group, club, association or organization formed for any of those purposes (P04). -/
  membershipInGroupFormedForThosePurposes : Bool := false
  /-- It offers prepackaged or premeasured "diet foods" provided by the program or center (P05). -/
  providesPrepackagedDietFoods : Bool := false
  /-- The contract is one for health studio services as defined in Civil Code Section 1812.81 (P06); a legal definition answered as one yes/no. -/
  isHealthStudioServicesContract : Bool := false
  deriving DecidableEq, Repr

/-- Whether this chapter applies to the contract: it is a weight loss contract under (a) and not a health studio services contract under (b) (P01-P06). Does NOT cover any rights or duties under the chapter. -/
/- "(a) As used in this chapter, a weight loss contract is a contract with any weight loss
   program or center that offers any of the following: (1) Instruction, counseling, supervision,
   or assistance ... by persons who are not licensed health care professionals. (2) Use of
   facilities ... (3) Membership in any group, club, association, or organization ...
   (4) Prepackaged, or premeasured "diet foods" ...
   (b) This chapter does not apply to any contract for health studio services as defined in
   Section 1812.81."
   "Any of" means at least one offering suffices; the "not licensed" limit attaches to (1) only. -/
def chapterApplies (c : Case) : Bool :=
  c.withWeightLossProgramOrCenter &&
  (c.instructionByUnlicensedPersons || c.facilityUseForThosePurposes ||
   c.membershipInGroupFormedForThosePurposes || c.providesPrepackagedDietFoods) &&
  !c.isHealthStudioServicesContract

#guard chapterApplies { instructionByUnlicensedPersons := true } == true
#guard chapterApplies { facilityUseForThosePurposes := true } == true
#guard chapterApplies { membershipInGroupFormedForThosePurposes := true } == true
#guard chapterApplies { providesPrepackagedDietFoods := true } == true
#guard chapterApplies {} == false
#guard chapterApplies { instructionByUnlicensedPersons := true, isHealthStudioServicesContract := true } == false
#guard chapterApplies { providesPrepackagedDietFoods := true, withWeightLossProgramOrCenter := false } == false
#guard chapterApplies { instructionByUnlicensedPersons := true, facilityUseForThosePurposes := true, membershipInGroupFormedForThosePurposes := true, providesPrepackagedDietFoods := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- instruction by unlicensed persons (P01 P02): (a)(1)
#guard (chapterApplies {instructionByUnlicensedPersons := true} == true)

-- facility use (P01 P03): (a)(2)
#guard (chapterApplies {facilityUseForThosePurposes := true} == true)

-- group membership (P01 P04): (a)(3)
#guard (chapterApplies {membershipInGroupFormedForThosePurposes := true} == true)

-- prepackaged diet foods (P01 P05): (a)(4)
#guard (chapterApplies {providesPrepackagedDietFoods := true} == true)

-- offers nothing listed (P01): must offer any of the listed items
#guard (chapterApplies {} == false)

-- not with weight loss program (P01): contract must be with a weight loss program or center
#guard (chapterApplies {withWeightLossProgramOrCenter := false, instructionByUnlicensedPersons := true} == false)

-- health studio contract with instruction (P02 P06): (b) exclusion
#guard (chapterApplies {instructionByUnlicensedPersons := true, isHealthStudioServicesContract := true} == false)

-- health studio with all offerings (P02 P03 P04 P05 P06): (b) overrides
#guard (chapterApplies {instructionByUnlicensedPersons := true, facilityUseForThosePurposes := true, membershipInGroupFormedForThosePurposes := true, providesPrepackagedDietFoods := true, isHealthStudioServicesContract := true} == false)

-- two offerings (P03 P05): any of the following
#guard (chapterApplies {facilityUseForThosePurposes := true, providesPrepackagedDietFoods := true} == true)

-- not program, all offerings (P01): not with a weight loss program or center
#guard (chapterApplies {withWeightLossProgramOrCenter := false, instructionByUnlicensedPersons := true, facilityUseForThosePurposes := true, membershipInGroupFormedForThosePurposes := true, providesPrepackagedDietFoods := true} == false)

-- health studio, no offerings (P06): neither weight loss contract nor outside (b)
#guard (chapterApplies {isHealthStudioServicesContract := true} == false)

-- diet foods with health studio (P05 P06): (b) exclusion
#guard (chapterApplies {providesPrepackagedDietFoods := true, isHealthStudioServicesContract := true} == false)

-- membership and facility (P03 P04): any of the following
#guard (chapterApplies {facilityUseForThosePurposes := true, membershipInGroupFormedForThosePurposes := true} == true)

end CaliforniaLaw.CIV.S1694_5
