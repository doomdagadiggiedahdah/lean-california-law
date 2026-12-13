/-!
# Labor Code § 1138

Status: **passed**

## The law

Stats. 1999, Ch. 616, Sec. 1 (AB 1268, 1999-00 session). In force from 2000-01-01.

**P01** No officer or member of any association or organization, and no association or organization, participating or interested in a labor dispute, shall be held responsible or liable in any court of this state for the unlawful acts of individual officers, members, or agents, except upon clear proof of actual participation in, or actual authorization of those acts.
-/

/-!
## Choices made where the text is open

- "Clear proof" is a standard of proof for a court to apply. I take it from the header facts as already decided.
- "Actual participation in, or actual authorization of": I read "or" so that clear proof of either one lifts the bar.
- The section covers "unlawful acts". It does not say whether this means crimes, torts, or any unlawful act. I used the header fact as given.
- The bar applies to any "court of this state". I assume the header fact covers only California courts.
-/

/-!
## Points a checker marked as unclear or missing

- the bar is modeled only for acts of individual officers/members/agents; liability for the defendant's own acts is out of scope, which matches the text.
-/

namespace CaliforniaLaw.LAB.S1138

/-- Facts about a claim for unlawful acts in a labor dispute (Labor Code 1138). -/
structure Case where
  /-- The defendant is an association or organization, or an officer or member of one, participating or interested in a labor dispute (P01). -/
  defendantInvolvedInLaborDispute : Bool := false
  /-- The unlawful acts were committed by individual officers, members or agents rather than by the defendant itself (P01). -/
  actsByIndividualOfficersMembersOrAgents : Bool := false
  /-- There is clear proof that the defendant actually participated in the acts (P01). -/
  clearProofOfActualParticipation : Bool := false
  /-- There is clear proof that the defendant actually authorized the acts (P01). -/
  clearProofOfActualAuthorization : Bool := false
  deriving DecidableEq, Repr

/-- Whether this section bars holding the defendant responsible or liable in a California court for the acts. 1 = barred, 0 = not barred by this section. Does not cover liability for the defendant's own acts or any other law. -/
/- "No officer or member of any association or organization, and no association or organization,
   participating or interested in a labor dispute, shall be held responsible or liable in any court of this
   state for the unlawful acts of individual officers, members, or agents, except upon clear proof of actual
   participation in, or actual authorization of those acts."
   The "except" attaches to the bar: clear proof of either participation or authorization lifts it. -/
def liabilityBarred (c : Case) : Nat :=
  if c.defendantInvolvedInLaborDispute && c.actsByIndividualOfficersMembersOrAgents
      && !(c.clearProofOfActualParticipation || c.clearProofOfActualAuthorization)
  then 1 else 0

#guard liabilityBarred { defendantInvolvedInLaborDispute := true, actsByIndividualOfficersMembersOrAgents := true } == 1
#guard liabilityBarred { defendantInvolvedInLaborDispute := true, actsByIndividualOfficersMembersOrAgents := true, clearProofOfActualParticipation := true } == 0
#guard liabilityBarred { defendantInvolvedInLaborDispute := true, actsByIndividualOfficersMembersOrAgents := true, clearProofOfActualAuthorization := true } == 0
#guard liabilityBarred { defendantInvolvedInLaborDispute := true, actsByIndividualOfficersMembersOrAgents := true, clearProofOfActualParticipation := true, clearProofOfActualAuthorization := true } == 0
#guard liabilityBarred { actsByIndividualOfficersMembersOrAgents := true } == 0
#guard liabilityBarred { defendantInvolvedInLaborDispute := true } == 0
#guard liabilityBarred {} == 0
#guard liabilityBarred { actsByIndividualOfficersMembersOrAgents := true, clearProofOfActualAuthorization := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no proof, barred (P01): no clear proof of participation or authorization
#guard (liabilityBarred {defendantInvolvedInLaborDispute := true, actsByIndividualOfficersMembersOrAgents := true} == 1)

-- clear proof of participation (P01): except upon clear proof of actual participation
#guard (liabilityBarred {defendantInvolvedInLaborDispute := true, actsByIndividualOfficersMembersOrAgents := true, clearProofOfActualParticipation := true} == 0)

-- clear proof of authorization (P01): except upon clear proof of actual authorization
#guard (liabilityBarred {defendantInvolvedInLaborDispute := true, actsByIndividualOfficersMembersOrAgents := true, clearProofOfActualAuthorization := true} == 0)

-- both proofs (P01): either proof removes bar
#guard (liabilityBarred {defendantInvolvedInLaborDispute := true, actsByIndividualOfficersMembersOrAgents := true, clearProofOfActualParticipation := true, clearProofOfActualAuthorization := true} == 0)

-- not in labor dispute (P01): only parties in a labor dispute
#guard (liabilityBarred {defendantInvolvedInLaborDispute := false, actsByIndividualOfficersMembersOrAgents := true} == 0)

-- defendant's own acts (P01): covers only acts of individual officers, members, agents
#guard (liabilityBarred {defendantInvolvedInLaborDispute := true, actsByIndividualOfficersMembersOrAgents := false} == 0)

-- all false (P01): section not engaged
#guard (liabilityBarred {} == 0)

-- not in dispute, participation (P01): not engaged
#guard (liabilityBarred {defendantInvolvedInLaborDispute := false, actsByIndividualOfficersMembersOrAgents := true, clearProofOfActualParticipation := true} == 0)

-- own acts, participation (P01): not engaged
#guard (liabilityBarred {defendantInvolvedInLaborDispute := true, actsByIndividualOfficersMembersOrAgents := false, clearProofOfActualParticipation := true} == 0)

-- all true (P01): proof shown
#guard (liabilityBarred {defendantInvolvedInLaborDispute := true, actsByIndividualOfficersMembersOrAgents := true, clearProofOfActualParticipation := true, clearProofOfActualAuthorization := true} == 0)

-- not in dispute, own acts, authorization (P01): not engaged
#guard (liabilityBarred {clearProofOfActualAuthorization := true} == 0)

-- not in dispute, no proof (P01): defendant not in labor dispute
#guard (liabilityBarred {actsByIndividualOfficersMembersOrAgents := true} == 0)

end CaliforniaLaw.LAB.S1138
