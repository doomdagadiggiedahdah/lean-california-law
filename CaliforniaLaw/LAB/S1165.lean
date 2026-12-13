/-!
# Labor Code § 1165

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** (a) Suits for violation of contracts between an agricultural employer and an agricultural labor organization representing agricultural employees, as defined in this part, or between any such labor organizations, may be brought in any superior court having jurisdiction of the parties, without respect to the amount in controversy.

**P02** (b) Any agricultural labor organization which represents agricultural employees and any agricultural employer shall be bound by the acts of its agents.

**P03** Any such labor organization may sue or be sued as an entity and in behalf of the employees whom it represents in the courts of this state.

**P04** Any money judgment against a labor organization in a superior court shall be enforceable only against the organization as an entity and against its assets, and shall not be enforceable against any individual member or his assets.
-/

/-!
## Choices made where the text is open

- P01 says "may be brought in any superior court having jurisdiction of the parties". Is this permissive only, leaving other courts open? I model only whether the superior court is available.
- P04 bars enforcement against individual members; I read the rule as applying only when there is a money judgment against the organization in a superior court. Without one, judgmentEnforceable is true because this section does not block it.
- "Agricultural employer", "agricultural labor organization" and "agricultural employees" are defined elsewhere in the part and are taken as given in suitOnQualifyingContract.
- judgmentEnforceable when there is no money judgment against an organization in a superior court: P04 does not speak to it; left out.
-/

/-!
## Points a checker marked as unclear or missing

- P02 (organizations and employers bound by their agents' acts) and P03 (capacity to sue or be sued as an entity and for the employees represented) are not modelled.
-/

namespace CaliforniaLaw.LAB.S1165

/-- One suit or judgment concerning an agricultural labor contract (P01-P04). -/
structure Case where
  /-- True if the suit is for violation of a contract between an agricultural employer and an agricultural labor organization representing agricultural employees, or between such labor organizations (P01). -/
  suitOnQualifyingContract : Bool := false
  /-- True if the superior court has jurisdiction of the parties (P01). -/
  superiorCourtHasJurisdictionOfParties : Bool := false
  /-- The amount in controversy, in cents (P01). -/
  amountInControversy : Nat := 0
  /-- True if there is a money judgment against an agricultural labor organization in a superior court (P04). -/
  moneyJudgmentAgainstOrgInSuperiorCourt : Bool := false
  /-- True if enforcement is sought against an individual member of the organization or that member's assets (P04). -/
  enforcementAgainstIndividualMember : Bool := false
  deriving DecidableEq, Repr

/- (a) "Suits for violation of contracts between an agricultural employer and an agricultural
   labor organization ... or between any such labor organizations, may be brought in any superior
   court having jurisdiction of the parties, without respect to the amount in controversy."
   The amount is deliberately ignored. -/
/-- True if the suit may be brought in the superior court under P01 (regardless of amount). Does not cover other courts. -/
def mayBringInSuperiorCourt (c : Case) : Bool :=
  c.suitOnQualifyingContract && c.superiorCourtHasJurisdictionOfParties

/- (b) "Any money judgment against a labor organization in a superior court shall be enforceable
   only against the organization as an entity and against its assets, and shall not be
   enforceable against any individual member or his assets."
   Reading: with no such judgment, this rule does not block enforcement. -/
/-- True if the money judgment may be enforced as sought under P04 (not against an individual member or the member's assets; only against the organization and its assets). -/
def judgmentEnforceable (c : Case) : Bool :=
  !(c.moneyJudgmentAgainstOrgInSuperiorCourt && c.enforcementAgainstIndividualMember)

-- Tests
#guard mayBringInSuperiorCourt {} = false
#guard mayBringInSuperiorCourt { suitOnQualifyingContract := true } = false
#guard mayBringInSuperiorCourt { superiorCourtHasJurisdictionOfParties := true } = false
#guard mayBringInSuperiorCourt { suitOnQualifyingContract := true, superiorCourtHasJurisdictionOfParties := true } = true
#guard mayBringInSuperiorCourt { suitOnQualifyingContract := true, superiorCourtHasJurisdictionOfParties := true,amountInControversy := 0 } = true
#guard mayBringInSuperiorCourt { suitOnQualifyingContract := true, superiorCourtHasJurisdictionOfParties := true,amountInControversy := 1 } = true
#guard mayBringInSuperiorCourt { suitOnQualifyingContract := true, superiorCourtHasJurisdictionOfParties := true,amountInControversy := 100000000000 } = true
#guard judgmentEnforceable {} = true
#guard judgmentEnforceable { moneyJudgmentAgainstOrgInSuperiorCourt := true } = true
#guard judgmentEnforceable { moneyJudgmentAgainstOrgInSuperiorCourt := true, enforcementAgainstIndividualMember := true } = false
#guard judgmentEnforceable { enforcementAgainstIndividualMember := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- qualifying suit, jurisdiction, amount 0 (P01): without respect to amount
#guard (mayBringInSuperiorCourt {suitOnQualifyingContract := true, superiorCourtHasJurisdictionOfParties := true} == true)

-- qualifying suit, jurisdiction, amount 1 cent (P01): amount irrelevant
#guard (mayBringInSuperiorCourt {suitOnQualifyingContract := true, superiorCourtHasJurisdictionOfParties := true, amountInControversy := 1} == true)

-- qualifying suit, jurisdiction, $1,000,000 (P01): amount irrelevant
#guard (mayBringInSuperiorCourt {suitOnQualifyingContract := true, superiorCourtHasJurisdictionOfParties := true, amountInControversy := 100000000} == true)

-- no jurisdiction of parties (P01): court must have jurisdiction of the parties
#guard (mayBringInSuperiorCourt {suitOnQualifyingContract := true, superiorCourtHasJurisdictionOfParties := false, amountInControversy := 500000} == false)

-- not a qualifying contract (P01): only suits on the described contracts
#guard (mayBringInSuperiorCourt {suitOnQualifyingContract := false, superiorCourtHasJurisdictionOfParties := true} == false)

-- neither (P01): no qualifying suit
#guard (mayBringInSuperiorCourt {} == false)

-- enforce against member (P04): not enforceable against members
#guard (judgmentEnforceable {moneyJudgmentAgainstOrgInSuperiorCourt := true, enforcementAgainstIndividualMember := true} == false)

-- enforce against organization (P04): enforceable against org and its assets
#guard (judgmentEnforceable {moneyJudgmentAgainstOrgInSuperiorCourt := true, enforcementAgainstIndividualMember := false} == true)

-- against member, large suit (P01 P04): member shielded regardless
#guard (judgmentEnforceable {suitOnQualifyingContract := true, superiorCourtHasJurisdictionOfParties := true, amountInControversy := 100000000, moneyJudgmentAgainstOrgInSuperiorCourt := true, enforcementAgainstIndividualMember := true} == false)

-- against org, suit facts set (P01 P04): org assets reachable
#guard (judgmentEnforceable {suitOnQualifyingContract := true, superiorCourtHasJurisdictionOfParties := true, moneyJudgmentAgainstOrgInSuperiorCourt := true} == true)

-- judgment facts don't affect venue (P01 P04): P01 conditions met
#guard (mayBringInSuperiorCourt {suitOnQualifyingContract := true, superiorCourtHasJurisdictionOfParties := true, moneyJudgmentAgainstOrgInSuperiorCourt := true, enforcementAgainstIndividualMember := true} == true)

-- no jurisdiction, amount 0 (P01): jurisdiction of parties required
#guard (mayBringInSuperiorCourt {suitOnQualifyingContract := true} == false)

end CaliforniaLaw.LAB.S1165
