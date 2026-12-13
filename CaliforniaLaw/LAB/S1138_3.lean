/-!
# Labor Code § 1138.3

Status: **passed**

## The law

Stats. 1999, Ch. 616, Sec. 1 (AB 1268, 1999-00 session). In force from 2000-01-01.

**P01** No restraining order or temporary or permanent injunction shall be granted in a case involving or growing out of a labor dispute, except on the basis of findings of fact made and filed by the court in the record of the case prior to the issuance of the restraining order or injunction; and every restraining order or injunction granted in a case involving or growing out of a labor dispute shall include only a prohibition of the specific act or acts as may be expressly complained of in the complaint or petition filed in such case and as shall be expressly included in findings of fact made and filed by the court.
-/

/-!
## Choices made where the text is open

- An order with no terms at all is treated as permitted if findings were filed (every term passes vacuously). Should an empty order count as permitted?
- Whether findings must be filed before issuance is taken from one yes/no fact; whether the findings are adequate is not decided here.
- An order with no terms at all (empty list) but findings filed: whether that is "permitted" is not addressed by the words.
-/

/-!
## Points a checker marked as unclear or missing

- an order with an empty term list is 'permitted' if findings were filed. P01 restricts content to specific prohibited acts, so an order with no terms is odd, but passing it vacuously is a fair reading.
- the section requires findings 'made and filed ... prior to the issuance'. The model's single flag findingsFiledBeforeIssuance merges 'made' and 'filed' and the timing into one fact. It cannot express findings that were made but never filed, though the flag being false gives the same result.
-/

namespace CaliforniaLaw.LAB.S1138_3

/-- One term of a proposed restraining order or injunction (P01). -/
structure Term where
  /-- The term is only a prohibition of a specific act (not a mandatory command or a general ban) (P01). -/
  isProhibitionOfSpecificAct : Bool := true
  /-- The act is expressly complained of in the complaint or petition filed in the case (P01). -/
  expresslyComplainedOf : Bool := true
  /-- The act is expressly included in findings of fact made and filed by the court (P01). -/
  expresslyInFindings : Bool := true
  deriving DecidableEq, Repr

/-- A request for a restraining order or injunction (LAB 1138.3). -/
structure Case where
  /-- The case involves or grows out of a labor dispute. Decided elsewhere; one yes/no (P01). -/
  involvesLaborDispute : Bool := true
  /-- Findings of fact were made and filed by the court in the record before the order or injunction is issued (P01). -/
  findingsFiledBeforeIssuance : Bool := false
  /-- Every term of the proposed order or injunction (P01). -/
  terms : List Term := []
  deriving DecidableEq, Repr

/-- Whether the section lets this order be issued. -/
inductive Outcome where
  /-- The case is not a labor dispute; this section does not decide it. -/
  | notCovered
  /-- Findings filed beforehand and every term is a prohibition of a specific act expressly complained of and in the findings. -/
  | permitted
  /-- Missing findings, or some term falls outside what is allowed. -/
  | notPermitted
  deriving DecidableEq, Repr

/-- Whether the order may be granted under this section. Does NOT cover other limits on injunctions or whether the findings are correct. -/
/- "No restraining order or temporary or permanent injunction shall be granted in a case
   involving or growing out of a labor dispute, except on the basis of findings of fact made
   and filed by the court in the record of the case prior to the issuance ... and every
   restraining order or injunction granted in a case involving or growing out of a labor
   dispute shall include only a prohibition of the specific act or acts as may be expressly
   complained of in the complaint or petition filed in such case and as shall be expressly
   included in findings of fact made and filed by the court."
   Reading: "and" joins the two requirements; each term must satisfy all three conditions.
   An order with no terms passes vacuously (see the open points above). -/
def orderOutcome (c : Case) : Outcome :=
  if !c.involvesLaborDispute then Outcome.notCovered
  else if c.findingsFiledBeforeIssuance &&
      c.terms.all (fun t => t.isProhibitionOfSpecificAct && t.expresslyComplainedOf && t.expresslyInFindings)
  then Outcome.permitted
  else Outcome.notPermitted

#guard orderOutcome ({ involvesLaborDispute := false } : Case) == Outcome.notCovered
#guard orderOutcome ({ involvesLaborDispute := false, findingsFiledBeforeIssuance := true, terms := [{}] } : Case) == Outcome.notCovered
#guard orderOutcome ({ terms := [{}] } : Case) == Outcome.notPermitted
#guard orderOutcome ({ findingsFiledBeforeIssuance := true, terms := [{}] } : Case) == Outcome.permitted
#guard orderOutcome ({ findingsFiledBeforeIssuance := true, terms := [{ isProhibitionOfSpecificAct := false }] } : Case) == Outcome.notPermitted
#guard orderOutcome ({ findingsFiledBeforeIssuance := true, terms := [{ expresslyComplainedOf := false }] } : Case) == Outcome.notPermitted
#guard orderOutcome ({ findingsFiledBeforeIssuance := true, terms := [{ expresslyInFindings := false }] } : Case) == Outcome.notPermitted
#guard orderOutcome ({ findingsFiledBeforeIssuance := true, terms := [{}, { expresslyInFindings := false }] } : Case) == Outcome.notPermitted
#guard orderOutcome ({ findingsFiledBeforeIssuance := true, terms := [{}, {}] } : Case) == Outcome.permitted
#guard orderOutcome ({ findingsFiledBeforeIssuance := true, terms := [] } : Case) == Outcome.permitted

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not a labor dispute (P01): section only covers labor dispute cases
#guard (orderOutcome {involvesLaborDispute := false, findingsFiledBeforeIssuance := true, terms := [{}]} == Outcome.notCovered)

-- not a labor dispute, no findings (P01): section does not decide it
#guard (orderOutcome {involvesLaborDispute := false, findingsFiledBeforeIssuance := false, terms := [{isProhibitionOfSpecificAct := false}]} == Outcome.notCovered)

-- findings filed, good term (P01): all requirements met
#guard (orderOutcome {findingsFiledBeforeIssuance := true, terms := [{}]} == Outcome.permitted)

-- no findings filed (P01): findings must be made and filed before issuance
#guard (orderOutcome {findingsFiledBeforeIssuance := false, terms := [{}]} == Outcome.notPermitted)

-- term not a specific prohibition (P01): only prohibition of specific acts
#guard (orderOutcome {findingsFiledBeforeIssuance := true, terms := [{isProhibitionOfSpecificAct := false}]} == Outcome.notPermitted)

-- term not in complaint (P01): must be expressly complained of
#guard (orderOutcome {findingsFiledBeforeIssuance := true, terms := [{expresslyComplainedOf := false}]} == Outcome.notPermitted)

-- term not in findings (P01): must be expressly in findings
#guard (orderOutcome {findingsFiledBeforeIssuance := true, terms := [{expresslyInFindings := false}]} == Outcome.notPermitted)

-- two good terms (P01): every term ok
#guard (orderOutcome {findingsFiledBeforeIssuance := true, terms := [{}, {}]} == Outcome.permitted)

-- one bad term among good (P01): every order shall include only such prohibitions
#guard (orderOutcome {findingsFiledBeforeIssuance := true, terms := [{}, {expresslyInFindings := false}, {}]} == Outcome.notPermitted)

-- bad first term (P01): every term must comply
#guard (orderOutcome {findingsFiledBeforeIssuance := true, terms := [{expresslyComplainedOf := false}, {}]} == Outcome.notPermitted)

-- no findings and bad term (P01): both defects
#guard (orderOutcome {findingsFiledBeforeIssuance := false, terms := [{isProhibitionOfSpecificAct := false}]} == Outcome.notPermitted)

-- term failing all three (P01): outside what is allowed
#guard (orderOutcome {findingsFiledBeforeIssuance := true, terms := [{isProhibitionOfSpecificAct := false, expresslyComplainedOf := false, expresslyInFindings := false}]} == Outcome.notPermitted)

end CaliforniaLaw.LAB.S1138_3
