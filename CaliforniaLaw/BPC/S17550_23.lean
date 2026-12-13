/-!
# Business and Professions Code § 17550.23

Status: **passed**

## The law

Stats. 1999, Ch. 83, Sec. 14 (SB 966, 1999-00 session). In force from 2000-01-01.

**P01** (a) The Travel Consumer Restitution Corporation shall notify the office of the Attorney General whenever a seller of travel with its principal place of business in California, which does business with persons located in California, is in compliance with Article 2.7 (commencing with Section 17550.35).

**P02** (b) A registration application for a seller of travel who does not or intends not to comply with the requirements of Section 17550.15 because the seller of travel claims to
meet the requirements of subdivision (b) of Section 17550.16 shall be accompanied by evidence that the seller of travel is a participant in a Consumer Protection Deposit Plan that meets the criteria set forth in subdivision (b) of Section 17550.16.

**P03** (c) A registration application for a seller of travel who does not or intends not to comply with the requirements of Section 17550.15 because the seller of travel claims to meet the requirements of subdivision (c) of Section 17550.16 shall be accompanied by evidence that the seller of travel is a participant in a Consumer Protection Escrow Plan that meets the criteria set forth in subdivision (c) of Section 17550.16.
-/

/-!
## Choices made where the text is open

- If a seller claims both (b) and (c) of 17550.16, the section would seem to require both kinds of evidence, but the header returns only a deposit plan. Does it need a way to return both?
- "(a) ... is in compliance with Article 2.7": no timing or notice-already-given fact exists, so I model only the condition for the duty to notify.
-/

/-!
## Points a checker marked as unclear or missing

- P02/P03 'because the seller of travel claims' are coded as notComplying && claims. A claim made by a seller who still complies with 17550.15 triggers nothing. This is a fair reading of the causal 'because'.
- Evidence can hold only one value. If a seller not complying with 17550.15 claims both 17550.16(b) and (c), P02 and P03 together require evidence of both a Deposit Plan and an Escrow Plan. requiredEvidence returns only depositPlan, so the escrow-plan requirement is lost. No Bool expression can show this, because the type has no 'both' value.
-/

namespace CaliforniaLaw.BPC.S17550_23

/-- Evidence a registration application must carry. -/
inductive Evidence where
  /-- No such evidence is required by this section. -/
  | none
  /-- Evidence of participation in a qualifying Consumer Protection Deposit Plan. -/
  | depositPlan
  /-- Evidence of participation in a qualifying Consumer Protection Escrow Plan. -/
  | escrowPlan
  deriving DecidableEq, Repr

/-- A seller of travel, from BPC 17550.23. -/
structure Case where
  /-- P01: the seller's principal place of business is in California. -/
  principalPlaceInCA : Bool := false
  /-- P01: the seller does business with persons located in California. -/
  doesBusinessWithCAPersons : Bool := false
  /-- P01: the seller is in compliance with Article 2.7 (Section 17550.35 et seq.). -/
  compliesWithArticle27 : Bool := false
  /-- P02, P03: the seller does not or intends not to comply with Section 17550.15. -/
  notComplyingWith17550_15 : Bool := false
  /-- P02: the seller claims to meet subdivision (b) of Section 17550.16. -/
  claimsSubdivB : Bool := false
  /-- P03: the seller claims to meet subdivision (c) of Section 17550.16. -/
  claimsSubdivC : Bool := false
  deriving DecidableEq, Repr

/-- Evidence that must accompany the registration application (P02, P03). If both (b) and (c)
are claimed, deposit plan is returned. Does not cover whether the plan actually meets the criteria. -/
-- (b) "A registration application for a seller of travel who does not or intends not to comply
-- with the requirements of Section 17550.15 because the seller of travel claims to meet the
-- requirements of subdivision (b) of Section 17550.16 shall be accompanied by evidence that the
-- seller of travel is a participant in a Consumer Protection Deposit Plan ..."
-- (c) same, for subdivision (c) and a Consumer Protection Escrow Plan.
-- If both are claimed, the header says deposit plan is returned.
def requiredEvidence (c : Case) : Evidence :=
  if c.notComplyingWith17550_15 then
    if c.claimsSubdivB then Evidence.depositPlan
    else if c.claimsSubdivC then Evidence.escrowPlan
    else Evidence.none
  else Evidence.none

/-- Whether the Travel Consumer Restitution Corporation must notify the Attorney General's office
under (a) (P01). -/
-- (a) "shall notify the office of the Attorney General whenever a seller of travel with its
-- principal place of business in California, which does business with persons located in
-- California, is in compliance with Article 2.7 ..."
def mustNotifyAG (c : Case) : Bool :=
  c.principalPlaceInCA && c.doesBusinessWithCAPersons && c.compliesWithArticle27

#guard requiredEvidence {} == Evidence.none
#guard requiredEvidence { notComplyingWith17550_15 := true } == Evidence.none
#guard requiredEvidence { notComplyingWith17550_15 := true, claimsSubdivB := true } == Evidence.depositPlan
#guard requiredEvidence { notComplyingWith17550_15 := true, claimsSubdivC := true } == Evidence.escrowPlan
#guard requiredEvidence { notComplyingWith17550_15 := true, claimsSubdivB := true, claimsSubdivC := true } == Evidence.depositPlan
#guard requiredEvidence { claimsSubdivB := true } == Evidence.none
#guard requiredEvidence { claimsSubdivC := true } == Evidence.none
#guard mustNotifyAG { principalPlaceInCA := true, doesBusinessWithCAPersons := true, compliesWithArticle27 := true } == true
#guard mustNotifyAG { principalPlaceInCA := false, doesBusinessWithCAPersons := true, compliesWithArticle27 := true } == false
#guard mustNotifyAG { principalPlaceInCA := true, doesBusinessWithCAPersons := false, compliesWithArticle27 := true } == false
#guard mustNotifyAG { principalPlaceInCA := true, doesBusinessWithCAPersons := true, compliesWithArticle27 := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing claimed (P02 P03): no claim of non-compliance under (b) or (c)
#guard (requiredEvidence {} == Evidence.none)

-- not complying, claims (b) (P02): (b) requires evidence of a Consumer Protection Deposit Plan
#guard (requiredEvidence {notComplyingWith17550_15 := true, claimsSubdivB := true} == Evidence.depositPlan)

-- not complying, claims (c) (P03): (c) requires evidence of a Consumer Protection Escrow Plan
#guard (requiredEvidence {notComplyingWith17550_15 := true, claimsSubdivC := true} == Evidence.escrowPlan)

-- claims (b) but complies with 17550.15 (P02): (b) only applies to a seller who does not or intends not to comply with 17550.15
#guard (requiredEvidence {claimsSubdivB := true} == Evidence.none)

-- claims (c) but complies with 17550.15 (P03): (c) only applies to a seller who does not or intends not to comply with 17550.15
#guard (requiredEvidence {claimsSubdivC := true} == Evidence.none)

-- not complying, no claim (P02 P03): non-compliance must be because of a claim under 17550.16(b) or (c)
#guard (requiredEvidence {notComplyingWith17550_15 := true} == Evidence.none)

-- not complying, claims both (P02 P03): header rule: deposit plan when both claimed
#guard (requiredEvidence {notComplyingWith17550_15 := true, claimsSubdivB := true, claimsSubdivC := true} == Evidence.depositPlan)

-- CA seller in compliance (P01): all conditions of (a) met
#guard (mustNotifyAG {principalPlaceInCA := true, doesBusinessWithCAPersons := true, compliesWithArticle27 := true} == true)

-- principal place outside CA (P01): principal place of business must be in California
#guard (mustNotifyAG {doesBusinessWithCAPersons := true, compliesWithArticle27 := true} == false)

-- no business with CA persons (P01): must do business with persons located in California
#guard (mustNotifyAG {principalPlaceInCA := true, compliesWithArticle27 := true} == false)

-- not in compliance with Article 2.7 (P01): notice is whenever the seller is in compliance with Article 2.7
#guard (mustNotifyAG {principalPlaceInCA := true, doesBusinessWithCAPersons := true} == false)

-- default no notice (P01): no condition met
#guard (mustNotifyAG {} == false)

-- all facts true: notice and deposit plan (P01 P02): the two subdivisions apply independently
#guard (mustNotifyAG {principalPlaceInCA := true, doesBusinessWithCAPersons := true, compliesWithArticle27 := true, notComplyingWith17550_15 := true, claimsSubdivB := true} && requiredEvidence {principalPlaceInCA := true, doesBusinessWithCAPersons := true, compliesWithArticle27 := true, notComplyingWith17550_15 := true, claimsSubdivB := true} == Evidence.depositPlan)

end CaliforniaLaw.BPC.S17550_23
