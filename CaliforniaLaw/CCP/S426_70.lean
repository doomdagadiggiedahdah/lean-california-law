/-!
# Code of Civil Procedure § 426.70

Status: **passed**

## The law

Stats. 1975, Ch. 1240. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** (a) Notwithstanding subdivision (a) of Section 426.60, this article applies to eminent domain proceedings.

**P02** (b) The related cause of action may be asserted by cross-complaint in an eminent domain proceeding whether or not the party asserting such cause of action has presented a claim in compliance with Part 3 (commencing with Section 900) of Division 3.6 of Title 1 of the Government Code to the plaintiff in the original eminent domain proceeding.
-/

/-!
## Choices made where the text is open

- For a proceeding that is not eminent domain, this section is silent; both functions return false. Confirm that "false" should mean "not covered by this section" rather than "barred".
- crossComplaintNotBarredByClaimRule for a proceeding that is not eminent domain: P02 speaks only of eminent domain proceedings and says nothing about others.
-/

/-!
## Points a checker marked as unclear or missing

- articleAppliesToProceeding returns false for proceedings other than eminent domain. That means only that this section adds nothing; it does not mean the article fails to apply. That is acceptable given the doc string.
- P02 is limited to a 'related' cause of action asserted 'by cross-complaint', and no field captures either. The function only answers the claim-presentation question, as its name says.
-/

namespace CaliforniaLaw.CCP.S426_70

/-- Facts about a proceeding, for CCP 426.70. -/
structure Case where
  /-- The proceeding is an eminent domain proceeding (P01). -/
  isEminentDomain : Bool := false
  /-- The party asserting the related cause of action presented a claim under Gov. Code Part 3 (900 et seq.) of Division 3.6 to the plaintiff in the original proceeding (P02). -/
  claimPresented : Bool := false
  deriving DecidableEq, Repr

/-- Whether the article on related cross-complaints applies to this proceeding despite 426.60(a) (P01): true for eminent domain proceedings. Does NOT cover other exceptions. -/
/- "(a) Notwithstanding subdivision (a) of Section 426.60, this article applies to eminent domain
proceedings." For other proceedings this section says nothing, so false here. -/
def articleAppliesToProceeding (c : Case) : Bool :=
  c.isEminentDomain

/-- Whether the related cause of action may be asserted by cross-complaint in this eminent domain proceeding as far as presentation of a government claim goes (P02): true regardless of claimPresented if it is an eminent domain proceeding. -/
/- "(b) The related cause of action may be asserted by cross-complaint in an eminent domain proceeding
whether or not the party asserting such cause of action has presented a claim ..." -/
def crossComplaintNotBarredByClaimRule (c : Case) : Bool :=
  c.isEminentDomain

#guard articleAppliesToProceeding { isEminentDomain := true } = true
#guard articleAppliesToProceeding {} = false
#guard articleAppliesToProceeding { claimPresented := true } = false
#guard articleAppliesToProceeding { isEminentDomain := true, claimPresented := true } = true
#guard crossComplaintNotBarredByClaimRule { isEminentDomain := true } = true
#guard crossComplaintNotBarredByClaimRule { isEminentDomain := true, claimPresented := true } = true
#guard crossComplaintNotBarredByClaimRule { isEminentDomain := true, claimPresented := false } = true
#guard crossComplaintNotBarredByClaimRule {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- eminent domain, no claim: article applies (P01): applies to eminent domain proceedings
#guard (articleAppliesToProceeding {isEminentDomain := true, claimPresented := false} == true)

-- eminent domain, claim presented: article applies (P01): applies to eminent domain proceedings
#guard (articleAppliesToProceeding {isEminentDomain := true, claimPresented := true} == true)

-- not eminent domain: no application under this section (P01): only eminent domain is brought in
#guard (articleAppliesToProceeding {isEminentDomain := false, claimPresented := false} == false)

-- not eminent domain, claim presented (P01): claim irrelevant to P01
#guard (articleAppliesToProceeding {isEminentDomain := false, claimPresented := true} == false)

-- defaults (P01): not eminent domain
#guard (articleAppliesToProceeding {} == false)

-- eminent domain, no claim presented: not barred (P02): whether or not claim presented
#guard (crossComplaintNotBarredByClaimRule {isEminentDomain := true, claimPresented := false} == true)

-- eminent domain, claim presented: not barred (P02): whether or not claim presented
#guard (crossComplaintNotBarredByClaimRule {isEminentDomain := true, claimPresented := true} == true)

-- eminent domain, both functions (P01 P02): article applies and no claim needed
#guard ((articleAppliesToProceeding {isEminentDomain := true} && crossComplaintNotBarredByClaimRule {isEminentDomain := true}) == true)

-- eminent domain with claim, both functions (P01 P02): both true
#guard ((articleAppliesToProceeding {isEminentDomain := true, claimPresented := true} && crossComplaintNotBarredByClaimRule {isEminentDomain := true, claimPresented := true}) == true)

-- eminent domain default claim field: not barred (P02): claim not required
#guard (crossComplaintNotBarredByClaimRule {isEminentDomain := true} == true)

-- eminent domain vs not: article (P01): true vs false
#guard ((articleAppliesToProceeding {isEminentDomain := true} != articleAppliesToProceeding {isEminentDomain := false}) == true)

-- not eminent domain, claim presented, article (P01): not eminent domain
#guard ((!articleAppliesToProceeding {isEminentDomain := false, claimPresented := true}) == true)

end CaliforniaLaw.CCP.S426_70
