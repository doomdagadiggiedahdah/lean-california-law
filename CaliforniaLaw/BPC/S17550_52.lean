/-!
# Business and Professions Code § 17550.52

Status: **passed**

## The law

Stats. 2009, Ch. 500, Sec. 5 (AB 1059, 2009-10 session). In force from 2010-01-01.

**P01** The Attorney General or his or her delegate may determine that the Travel Consumer Restitution Corporation has failed or ceased to operate upon a finding that any one of the following has occurred with respect to the corporation:

**P02** (a) Was not created.
(b) Has been dissolved.

**P03** (c) Has ceased to operate.

**P04** (d) Is insolvent or been the subject of an order for relief in bankruptcy.

**P05** (e) Has failed to pay its operating costs.

**P06** (f) Has failed to pay any claim or judgment in a timely manner.

**P07** (g) Has violated its articles of incorporation or any law of this state.

**P08** (h) Has invested its funds in violation of this article.

**P09** (i) Has not levied assessments as required by this article.

**P10** (j) Has not diligently decided upon a claim made by a person aggrieved.

**P11** (k) Has violated any section of this article.
( l ) Has neglected or refused to submit its books, papers, and affairs to the inspection of the office of the Attorney General.
-/

/-!
## Choices made where the text is open

- Who makes the "finding" and by what process? The section only says the Attorney General may determine "upon a finding"; I treat each header field as an already-made finding.
- Is "failed to pay any claim or judgment in a timely manner" or "not diligently decided" judged by a court or by the Attorney General? Left to the facts supplied.
-/

namespace CaliforniaLaw.BPC.S17550_52

/-- Findings about the Travel Consumer Restitution Corporation. Each field is a separate finding. -/
structure Case where
  /-- The corporation was not created (P02 a). -/
  notCreated : Bool := false
  /-- The corporation has been dissolved (P02 b). -/
  dissolved : Bool := false
  /-- The corporation has ceased to operate (P03 c). -/
  ceasedToOperate : Bool := false
  /-- The corporation is insolvent (P04 d). -/
  insolvent : Bool := false
  /-- The corporation has been the subject of an order for relief in bankruptcy (P04 d). -/
  bankruptcyOrderForRelief : Bool := false
  /-- It has failed to pay its operating costs (P05 e). -/
  failedToPayOperatingCosts : Bool := false
  /-- It has failed to pay any claim or judgment in a timely manner (P06 f). -/
  failedToPayClaimTimely : Bool := false
  /-- It has violated its articles of incorporation or any law of this state (P07 g). -/
  violatedArticlesOrLaw : Bool := false
  /-- It has invested its funds in violation of this article (P08 h). -/
  investedInViolation : Bool := false
  /-- It has not levied assessments as required by this article (P09 i). -/
  notLeviedAssessments : Bool := false
  /-- It has not diligently decided upon a claim made by a person aggrieved (P10 j). -/
  notDiligentOnClaim : Bool := false
  /-- It has violated any section of this article (P11 k). -/
  violatedArticleSection : Bool := false
  /-- It has neglected or refused to submit its books, papers and affairs to inspection by the Attorney General's office (P11 l). -/
  refusedInspection : Bool := false
  deriving DecidableEq, Repr

/-- Whether the Attorney General or delegate may determine that the corporation has failed or ceased to operate: true if at least one finding holds. Does NOT say whether the Attorney General does so. -/
-- P01: "may determine that the Travel Consumer Restitution Corporation has failed or ceased to operate upon a finding that any one of the following has occurred"
-- (a) to (l) are alternatives; "insolvent or been the subject of an order for relief in bankruptcy" in (d) is also either one.
def mayDetermineFailed (c : Case) : Bool :=
  c.notCreated || c.dissolved || c.ceasedToOperate || c.insolvent || c.bankruptcyOrderForRelief
    || c.failedToPayOperatingCosts || c.failedToPayClaimTimely || c.violatedArticlesOrLaw
    || c.investedInViolation || c.notLeviedAssessments || c.notDiligentOnClaim
    || c.violatedArticleSection || c.refusedInspection

#guard !mayDetermineFailed {}
#guard mayDetermineFailed { notCreated := true }
#guard mayDetermineFailed { dissolved := true }
#guard mayDetermineFailed { ceasedToOperate := true }
#guard mayDetermineFailed { insolvent := true }
#guard mayDetermineFailed { bankruptcyOrderForRelief := true }
#guard mayDetermineFailed { failedToPayOperatingCosts := true }
#guard mayDetermineFailed { failedToPayClaimTimely := true }
#guard mayDetermineFailed { violatedArticlesOrLaw := true }
#guard mayDetermineFailed { investedInViolation := true }
#guard mayDetermineFailed { notLeviedAssessments := true }
#guard mayDetermineFailed { notDiligentOnClaim := true }
#guard mayDetermineFailed { violatedArticleSection := true }
#guard mayDetermineFailed { refusedInspection := true }
#guard mayDetermineFailed { notCreated := true, refusedInspection := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no findings (P01): needs at least one finding
#guard (mayDetermineFailed {} == false)

-- not created (P02): (a)
#guard (mayDetermineFailed {notCreated := true} == true)

-- dissolved (P02): (b)
#guard (mayDetermineFailed {dissolved := true} == true)

-- ceased to operate (P03): (c)
#guard (mayDetermineFailed {ceasedToOperate := true} == true)

-- insolvent (P04): (d)
#guard (mayDetermineFailed {insolvent := true} == true)

-- bankruptcy order for relief (P04): (d) or
#guard (mayDetermineFailed {bankruptcyOrderForRelief := true} == true)

-- operating costs (P05): (e)
#guard (mayDetermineFailed {failedToPayOperatingCosts := true} == true)

-- claim not paid timely (P06): (f)
#guard (mayDetermineFailed {failedToPayClaimTimely := true} == true)

-- violated articles or law (P07): (g)
#guard (mayDetermineFailed {violatedArticlesOrLaw := true} == true)

-- invested in violation (P08): (h)
#guard (mayDetermineFailed {investedInViolation := true} == true)

-- no assessments (P09): (i)
#guard (mayDetermineFailed {notLeviedAssessments := true} == true)

-- not diligent on claim (P10): (j)
#guard (mayDetermineFailed {notDiligentOnClaim := true} == true)

-- violated article section (P11): (k)
#guard (mayDetermineFailed {violatedArticleSection := true} == true)

-- refused inspection (P11): (l)
#guard (mayDetermineFailed {refusedInspection := true} == true)

-- several findings (P01 P04 P05): any one suffices
#guard (mayDetermineFailed {insolvent := true, failedToPayOperatingCosts := true, refusedInspection := true} == true)

end CaliforniaLaw.BPC.S17550_52
