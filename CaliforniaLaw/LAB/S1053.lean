/-!
# Labor Code § 1053

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** Nothing in this chapter shall prevent an employer or an agent, employee, superintendent or manager thereof from furnishing, upon special request therefor, a truthful statement concerning the reason for the discharge of an employee or why an employee voluntarily left the service of the employer.

**P02** If such statement furnishes any mark, sign, or other means conveying information different from that expressed by words therein, such fact, or the fact that such statement or other means of furnishing information was given without a special request therefor is prima facie evidence of a violation of sections 1050 to 1053.
-/

/-!
## Choices made where the text is open

- Should an untruthful statement given on special request also count as prima facie evidence? The text of P02 does not say so; I ignored `truthful`.
- P02 says "any mark, sign, or other means conveying information different from that expressed by words": I read the two triggers (mark, or no special request) as alternatives.
-/

/-!
## Points a checker marked as unclear or missing

- Truthfulness is ignored in the P02 trigger. P02 lists only the mark/sign fact and the no-special-request fact, so leaving it out is a fair reading. An untruthful statement given on request falls outside the P01 safe harbor, but P02 does not make it prima facie evidence.
- The Case does not record whether the statement concerns a discharge or a voluntary leaving. The structure assumes it does.
-/

namespace CaliforniaLaw.LAB.S1053

/-- Facts about one statement an employer (or its agent, employee, superintendent or manager) gave about why an employee was discharged or voluntarily left. -/
structure Case where
  /-- The statement was given upon a special request for it (P01, P02). -/
  givenOnSpecialRequest : Bool := false
  /-- The statement is truthful (P01). -/
  truthful : Bool := true
  /-- The statement contains a mark, sign, or other means conveying information different from what its words express (P02). -/
  hasMarkConveyingDifferentInfo : Bool := false
  deriving DecidableEq, Repr

/-- Whether the statement is prima facie evidence of a violation of sections 1050 to 1053 under P02: true when it carries a mark/sign conveying different information, or was given without a special request. Does NOT cover whether a violation is finally established, or penalties; false means this rule does not make it prima facie evidence. -/
/- P01: "Nothing in this chapter shall prevent an employer ... from furnishing, upon special request therefor, a truthful statement ..."
   P02: "If such statement furnishes any mark, sign, or other means conveying information different from that expressed by words therein, such fact, or the fact that such statement or other means of furnishing information was given without a special request therefor is prima facie evidence of a violation of sections 1050 to 1053."
   Plainest reading: the two facts are alternatives ("or"). Truthfulness is not part of the P02 trigger, so it is not used (see the open points above). -/
def primaFacieViolation (c : Case) : Bool :=
  c.hasMarkConveyingDifferentInfo || !c.givenOnSpecialRequest

#guard primaFacieViolation {} == true
#guard primaFacieViolation { givenOnSpecialRequest := true } == false
#guard primaFacieViolation { givenOnSpecialRequest := true, hasMarkConveyingDifferentInfo := true } == true
#guard primaFacieViolation { hasMarkConveyingDifferentInfo := true } == true
#guard primaFacieViolation { givenOnSpecialRequest := true, truthful := false } == false
#guard primaFacieViolation { truthful := false } == true
#guard primaFacieViolation { givenOnSpecialRequest := true, truthful := true, hasMarkConveyingDifferentInfo := false } == false
#guard primaFacieViolation { givenOnSpecialRequest := true, truthful := false, hasMarkConveyingDifferentInfo := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no request, no mark (defaults) (P02): given without a special request is prima facie evidence
#guard (primaFacieViolation {} == true)

-- on request, truthful, no mark (P01 P02): neither P02 fact present
#guard (primaFacieViolation {givenOnSpecialRequest := true} == false)

-- on request, with mark (P02): mark conveying different information
#guard (primaFacieViolation {givenOnSpecialRequest := true, hasMarkConveyingDifferentInfo := true} == true)

-- no request, with mark (P02): both P02 facts present
#guard (primaFacieViolation {givenOnSpecialRequest := false, hasMarkConveyingDifferentInfo := true} == true)

-- on request, untruthful, no mark (P02): untruthfulness is not one of the P02 facts
#guard (primaFacieViolation {givenOnSpecialRequest := true, truthful := false} == false)

-- no request, untruthful (P02): no special request
#guard (primaFacieViolation {givenOnSpecialRequest := false, truthful := false} == true)

-- on request, untruthful, mark (P02): mark present
#guard (primaFacieViolation {givenOnSpecialRequest := true, truthful := false, hasMarkConveyingDifferentInfo := true} == true)

-- no request, untruthful, mark (P02): both P02 facts
#guard (primaFacieViolation {givenOnSpecialRequest := false, truthful := false, hasMarkConveyingDifferentInfo := true} == true)

-- explicit no request, truthful, no mark (P02): given without special request
#guard (decide (primaFacieViolation {givenOnSpecialRequest := false, truthful := true, hasMarkConveyingDifferentInfo := false} = true))

-- explicit on request, truthful, no mark (P01 P02): truthful statement on request is permitted, no P02 fact
#guard (decide (primaFacieViolation {givenOnSpecialRequest := true, truthful := true, hasMarkConveyingDifferentInfo := false} = false))

-- mark alone with truthful words on request (P02): mark conveying different info even though words truthful
#guard (decide (primaFacieViolation {givenOnSpecialRequest := true, truthful := true, hasMarkConveyingDifferentInfo := true} = true))

-- no request with mark, truthful words (P02): either fact suffices
#guard (decide (primaFacieViolation {givenOnSpecialRequest := false, truthful := true, hasMarkConveyingDifferentInfo := true} = true))

end CaliforniaLaw.LAB.S1053
