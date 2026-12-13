/-!
# Code of Civil Procedure § 376

Status: **passed**

## The law

Stats. 1992, Ch. 178, Sec. 18 (SB 1496, 1991-92 session). In force from 1993-01-01.

**P01** (a) The parents of a legitimate unmarried minor child, acting jointly, may maintain an action for injury to the child caused by the wrongful act or neglect of another.

**P02** If either parent fails on demand to join as plaintiff in the action or is dead or cannot be found, then the other parent may maintain the action.

**P03** The parent, if living, who does not join as plaintiff shall be joined as a defendant and, before trial or hearing of any question of fact, shall be served with summons either in the manner provided by law for the service of a
summons in a civil action or by sending a copy of the summons and complaint by registered mail with proper postage prepaid addressed to that parent’s last known address with request for a return receipt.

**P04** If service is made by registered mail, the production of a return receipt purporting to be signed by the addressee creates a rebuttable presumption that the summons and complaint have been duly served.

**P05** The presumption established by this section is a presumption affecting the burden of producing evidence.

**P06** The respective rights of the parents to any award shall be determined by the court.

**P07** (b) A parent may maintain an action for such an injury to his or her illegitimate unmarried minor child if a guardian has not been appointed.

**P08** Where a parent who does not have care, custody, or control of the child brings the action, the parent who has care, custody, or control of the child shall be served with the summons either in the manner provided by law
for the serving of a summons in a civil action or by sending a copy of the summons and complaint by registered mail, with proper postage prepaid, addressed to the last known address of that parent, with request for a return receipt.

**P09** If service is made by registered mail, the production of a return receipt purporting to be signed by the addressee creates a rebuttable presumption that the summons and complaint have been duly served.

**P10** The presumption established by this section is a presumption affecting the burden of producing evidence.

**P11** The respective rights of the parents to any award shall be determined by the court.

**P12** (c) The father of an illegitimate child who maintains an action under this section shall have acknowledged in writing prior to the child’s injury, in the presence of a competent witness, that he is the father of the child, or, prior to the child’s injury, have been judicially determined to be the father of the child.

**P13** (d) A parent of an illegitimate child who does not maintain an action under this section may be joined as a party thereto.

**P14** (e) A guardian may maintain an action for such an injury to his or her ward.

**P15** (f) An action under this section may be maintained against the person causing the injury.

**P16** If any other person is responsible for the wrongful act or neglect, the action may also be maintained against the other person.

**P17** The death of the child or ward does not abate the parents’ or guardian’s cause of action for the child’s injury as to damages accruing before the child’s death.

**P18** (g) In an action under this section, damages may be awarded that, under all of the circumstances of the case, may be just, except that:

**P19** (1) In an action maintained after the death of the child, the damages recoverable are as provided in Section 377.34.

**P20** (2) Where the person causing the injury is deceased, the damages recoverable in an action against the decedent’s personal representative are as provided in Section 377.42.

**P21** (h) If an action arising out of the same wrongful act or neglect may be maintained pursuant to Section 377.60 for wrongful death of a child described in this section, the action authorized by this section may be consolidated therewith for trial as provided in Section 1048.
-/

/-!
## Choices made where the text is open

- P14: must a ward be an unmarried minor for a guardian to sue? I required only the injury, as the header does for P14.
- P01 and P07 for an illegitimate child with both parents suing jointly: P01 covers only legitimate children and P07 says "a parent". I applied the P07 and P12 conditions (no guardian appointed and the father acknowledged or adjudicated) to joint claimants too. Header flag claimantIsFather is ambiguous when both sue.
- P12 applies to a father who "maintains an action"; I applied it to any claimant father of an illegitimate child, including when the mother is the other claimant.
- P02 "dead or cannot be found" is read as each alone letting the other parent sue. For an illegitimate child the P02 conditions are not required (P07 has its own rule).
- P17 child death does not abate the claim "as to damages accruing before the child's death", yet P19 limits damages after death to Section 377.34. I did not model the split.
- P18 "except that" is read as attaching to the damages rules in (1) and (2), which can both apply.
- Header gap: no fact says whether the claimant parent has care, custody or control (P08), only needed for service, which is not modelled.
- Guardian suing for a ward who is not an unmarried minor: P14 says "such an injury to his or her ward" and does not clearly carry over the unmarried-minor requirement.
- Both parents suing jointly for an illegitimate child: P07 speaks of "a parent"; whether a joint action is within it (and how P12 applies to the father in a joint action) is not stated.
- Guardian suing while `guardianAppointed` is false: the flag is defined for the illegitimate-child rule, so its effect on a guardian claimant is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- For a joint action by both parents of an illegitimate child, the father is necessarily one of the plaintiffs, so P12 should apply. The code applies the father requirement only when claimantIsFather is set, and that field is described for a single claimant. If it is left false, a joint action passes without the acknowledgment or judicial determination. Whether this is a defect depends on how that input is meant to be filled for joint claimants.
- Allowing a joint parental action for an illegitimate child at all (subdivision (b) speaks of 'a parent') is a fair reading.
- A guardian's action (P14) requires only an injury from a wrongful act or neglect; the code does not require the ward to be an unmarried minor. 'Such an injury' arguably refers only to the kind of injury.
- Service and joinder duties (P03, P08), the rebuttable presumptions (P04-P05, P09-P10), the court deciding how any award is divided (P06, P11), permissive joinder (P13), proper defendants (P15-P16), non-abatement (P17), and consolidation (P21) are not modeled.
-/

namespace CaliforniaLaw.CCP.S376

/-- Who is bringing the action (CCP 376). -/
inductive Claimant where
  /-- Both parents together, as joint plaintiffs (P01). -/
  | bothParentsJointly
  /-- One parent alone (P02, P07). -/
  | oneParent
  /-- The child's guardian (P14). -/
  | guardian
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Which damages rule governs the action (P18-P20). -/
inductive DamagesRule where
  /-- Damages that are just under all circumstances (P18). -/
  | justDamages
  /-- Damages as provided in Section 377.34, because the action is maintained after the child's death (P19). -/
  | section37734
  /-- Damages as provided in Section 377.42, because the person causing injury is dead and the action is against the personal representative (P20). -/
  | section37742
  /-- Both P19 and P20 apply: Sections 377.34 and 377.42. -/
  | both37734And37742
  deriving DecidableEq, Repr

/-- Facts for an action for injury to a minor child or ward. -/
structure Case where
  /-- P01, P14: the child (or ward) was injured by the wrongful act or neglect of another. -/
  injuryFromWrongfulActOrNeglect : Bool := false
  /-- P01, P07: the child is an unmarried minor. -/
  childUnmarriedMinor : Bool := false
  /-- P01, P07: the child is legitimate (true) or illegitimate (false). -/
  childLegitimate : Bool := true
  /-- Who brings the action. -/
  claimant : Claimant := Claimant.other
  /-- P02: the other parent, on demand, failed to join as plaintiff. -/
  otherParentFailedToJoinOnDemand : Bool := false
  /-- P02: the other parent is dead. -/
  otherParentDead : Bool := false
  /-- P02: the other parent cannot be found. -/
  otherParentCannotBeFound : Bool := false
  /-- P07: a guardian has been appointed for the illegitimate child. -/
  guardianAppointed : Bool := false
  /-- P12: the claimant is the father of an illegitimate child (false if the claimant is the mother). -/
  claimantIsFather : Bool := false
  /-- P12: before the injury, the father acknowledged in writing, in the presence of a competent witness, that he is the child's father. -/
  fatherAcknowledgedInWritingBeforeInjury : Bool := false
  /-- P12: before the injury, the father was judicially determined to be the child's father. -/
  fatherJudiciallyDeterminedBeforeInjury : Bool := false
  /-- P19: the action is maintained after the death of the child. -/
  childDeadWhenActionMaintained : Bool := false
  /-- P20: the person who caused the injury is deceased and the action is against that person's personal representative. -/
  injurerDeceasedActionAgainstRepresentative : Bool := false
  deriving DecidableEq, Repr

/-- Whether the claimant may maintain the action under this section (P01, P02, P07, P12, P14). True means yes. Does NOT cover service on the other parent, joinder as defendant, the split of any award between parents (the court decides, P06, P11), or consolidation (P21). -/
-- P01: "The parents of a legitimate unmarried minor child, acting jointly, may maintain an action for injury..."
-- P02: "If either parent fails on demand to join as plaintiff in the action or is dead or cannot be found,
-- then the other parent may maintain the action."
-- P07: "A parent may maintain an action for such an injury to his or her illegitimate unmarried minor child if
-- a guardian has not been appointed."
-- P12: "The father of an illegitimate child who maintains an action ... shall have acknowledged in writing
-- prior to the child's injury, in the presence of a competent witness ... or ... judicially determined".
-- P14: "A guardian may maintain an action for such an injury to his or her ward." (ward need not be shown
-- to be an unmarried minor; see the open points above)
-- P17: the child's death does not abate the cause of action, so childDeadWhenActionMaintained is ignored here.
def mayMaintain (c : Case) : Bool :=
  let fatherOk := !c.claimantIsFather || c.fatherAcknowledgedInWritingBeforeInjury
    || c.fatherJudiciallyDeterminedBeforeInjury
  match c.claimant with
  | Claimant.bothParentsJointly =>
    c.injuryFromWrongfulActOrNeglect && c.childUnmarriedMinor &&
      (if c.childLegitimate then true else (!c.guardianAppointed && fatherOk))
  | Claimant.oneParent =>
    c.injuryFromWrongfulActOrNeglect && c.childUnmarriedMinor &&
      (if c.childLegitimate then
        (c.otherParentFailedToJoinOnDemand || c.otherParentDead || c.otherParentCannotBeFound)
       else (!c.guardianAppointed && fatherOk))
  | Claimant.guardian => c.injuryFromWrongfulActOrNeglect
  | Claimant.other => false

/-- Which damages rule applies to the action (P18-P20). Does NOT compute the amount. -/
-- P18: "damages may be awarded that, under all of the circumstances of the case, may be just, except that:"
-- P19: after the child's death, Section 377.34. P20: injurer deceased and action against the personal
-- representative, Section 377.42. Both can apply together.
def damagesRule (c : Case) : DamagesRule :=
  if c.childDeadWhenActionMaintained && c.injurerDeceasedActionAgainstRepresentative then
    DamagesRule.both37734And37742
  else if c.childDeadWhenActionMaintained then DamagesRule.section37734
  else if c.injurerDeceasedActionAgainstRepresentative then DamagesRule.section37742
  else DamagesRule.justDamages

def base : Case :=
  { injuryFromWrongfulActOrNeglect := true, childUnmarriedMinor := true }

#guard mayMaintain { base with claimant := Claimant.bothParentsJointly } = true
#guard mayMaintain { base with claimant := Claimant.oneParent } = false
#guard mayMaintain { base with claimant := Claimant.oneParent, otherParentDead := true } = true
#guard mayMaintain { base with claimant := Claimant.oneParent, otherParentFailedToJoinOnDemand := true } = true
#guard mayMaintain { base with claimant := Claimant.oneParent, otherParentCannotBeFound := true } = true
#guard mayMaintain { base with claimant := Claimant.oneParent, childLegitimate := false } = true
#guard mayMaintain { base with claimant := Claimant.oneParent, childLegitimate := false, guardianAppointed := true } = false
#guard mayMaintain { base with claimant := Claimant.oneParent, childLegitimate := false, claimantIsFather := true } = false
#guard mayMaintain { base with claimant := Claimant.oneParent, childLegitimate := false, claimantIsFather := true, fatherAcknowledgedInWritingBeforeInjury := true } = true
#guard mayMaintain { base with claimant := Claimant.oneParent, childLegitimate := false, claimantIsFather := true, fatherJudiciallyDeterminedBeforeInjury := true } = true
#guard mayMaintain { base with claimant := Claimant.guardian } = true
#guard mayMaintain { claimant := Claimant.guardian } = false
#guard mayMaintain { base with claimant := Claimant.bothParentsJointly, childUnmarriedMinor := false } = false
#guard mayMaintain { base with claimant := Claimant.other } = false
#guard damagesRule {} = DamagesRule.justDamages
#guard damagesRule { childDeadWhenActionMaintained := true } = DamagesRule.section37734
#guard damagesRule { injurerDeceasedActionAgainstRepresentative := true } = DamagesRule.section37742
#guard damagesRule { childDeadWhenActionMaintained := true, injurerDeceasedActionAgainstRepresentative := true } = DamagesRule.both37734And37742

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- both parents jointly, legitimate minor (P01): parents acting jointly may maintain
#guard (mayMaintain {injuryFromWrongfulActOrNeglect := true, childUnmarriedMinor := true, childLegitimate := true, claimant := Claimant.bothParentsJointly} == true)

-- one parent alone, legitimate, no excuse (P01 P02): one parent only if other fails to join, is dead, or cannot be found
#guard (mayMaintain {injuryFromWrongfulActOrNeglect := true, childUnmarriedMinor := true, childLegitimate := true, claimant := Claimant.oneParent} == false)

-- one parent, other refused to join (P02): other parent fails on demand to join
#guard (mayMaintain {injuryFromWrongfulActOrNeglect := true, childUnmarriedMinor := true, childLegitimate := true, claimant := Claimant.oneParent, otherParentFailedToJoinOnDemand := true} == true)

-- one parent, other dead (P02): other parent dead
#guard (mayMaintain {injuryFromWrongfulActOrNeglect := true, childUnmarriedMinor := true, childLegitimate := true, claimant := Claimant.oneParent, otherParentDead := true} == true)

-- one parent, other cannot be found (P02): other parent cannot be found
#guard (mayMaintain {injuryFromWrongfulActOrNeglect := true, childUnmarriedMinor := true, childLegitimate := true, claimant := Claimant.oneParent, otherParentCannotBeFound := true} == true)

-- legitimate, father alone without acknowledgment, other dead (P02 P12): acknowledgment rule applies only to illegitimate child
#guard (mayMaintain {injuryFromWrongfulActOrNeglect := true, childUnmarriedMinor := true, childLegitimate := true, claimant := Claimant.oneParent, otherParentDead := true, claimantIsFather := true} == true)

-- legitimate child not an unmarried minor (P01): section covers unmarried minor child
#guard (mayMaintain {injuryFromWrongfulActOrNeglect := true, childUnmarriedMinor := false, childLegitimate := true, claimant := Claimant.bothParentsJointly} == false)

-- no wrongful act or neglect (P01): injury must be caused by wrongful act or neglect
#guard (mayMaintain {injuryFromWrongfulActOrNeglect := false, childUnmarriedMinor := true, childLegitimate := true, claimant := Claimant.bothParentsJointly} == false)

-- illegitimate, mother alone, no guardian (P07): a parent may maintain if no guardian appointed
#guard (mayMaintain {injuryFromWrongfulActOrNeglect := true, childUnmarriedMinor := true, childLegitimate := false, claimant := Claimant.oneParent, claimantIsFather := false} == true)

-- illegitimate, mother alone, guardian appointed (P07): only if a guardian has not been appointed
#guard (mayMaintain {injuryFromWrongfulActOrNeglect := true, childUnmarriedMinor := true, childLegitimate := false, claimant := Claimant.oneParent, guardianAppointed := true} == false)

-- illegitimate, father, no acknowledgment or determination (P07 P12): father must have acknowledged or been judicially determined before injury
#guard (mayMaintain {injuryFromWrongfulActOrNeglect := true, childUnmarriedMinor := true, childLegitimate := false, claimant := Claimant.oneParent, claimantIsFather := true} == false)

-- illegitimate, father acknowledged in writing (P07 P12): acknowledged before injury before witness
#guard (mayMaintain {injuryFromWrongfulActOrNeglect := true, childUnmarriedMinor := true, childLegitimate := false, claimant := Claimant.oneParent, claimantIsFather := true, fatherAcknowledgedInWritingBeforeInjury := true} == true)

-- illegitimate, father judicially determined (P07 P12): judicially determined before injury
#guard (mayMaintain {injuryFromWrongfulActOrNeglect := true, childUnmarriedMinor := true, childLegitimate := false, claimant := Claimant.oneParent, claimantIsFather := true, fatherJudiciallyDeterminedBeforeInjury := true} == true)

-- illegitimate, acknowledged father, guardian appointed (P07 P12): guardian appointed bars parent
#guard (mayMaintain {injuryFromWrongfulActOrNeglect := true, childUnmarriedMinor := true, childLegitimate := false, claimant := Claimant.oneParent, claimantIsFather := true, fatherAcknowledgedInWritingBeforeInjury := true, guardianAppointed := true} == false)

-- illegitimate child not a minor, mother (P07): unmarried minor child required
#guard (mayMaintain {injuryFromWrongfulActOrNeglect := true, childUnmarriedMinor := false, childLegitimate := false, claimant := Claimant.oneParent} == false)

-- guardian of minor ward (P14): guardian may maintain for injury to ward
#guard (mayMaintain {injuryFromWrongfulActOrNeglect := true, childUnmarriedMinor := true, claimant := Claimant.guardian, guardianAppointed := true} == true)

-- someone else (P01 P07 P14): only parents or guardian
#guard (mayMaintain {injuryFromWrongfulActOrNeglect := true, childUnmarriedMinor := true, childLegitimate := true, claimant := Claimant.other} == false)

-- damages: ordinary case (P18): damages that are just
#guard (damagesRule {} == DamagesRule.justDamages)

-- damages: child dead (P19): action after child's death
#guard (damagesRule {childDeadWhenActionMaintained := true} == DamagesRule.section37734)

-- damages: injurer dead (P20): against decedent's personal representative
#guard (damagesRule {injurerDeceasedActionAgainstRepresentative := true} == DamagesRule.section37742)

-- damages: both dead (P19 P20): both exceptions apply
#guard (damagesRule {childDeadWhenActionMaintained := true, injurerDeceasedActionAgainstRepresentative := true} == DamagesRule.both37734And37742)

-- damages: guardian action, ordinary (P18): no exception
#guard (damagesRule {injuryFromWrongfulActOrNeglect := true, childUnmarriedMinor := true, claimant := Claimant.guardian} == DamagesRule.justDamages)

end CaliforniaLaw.CCP.S376
