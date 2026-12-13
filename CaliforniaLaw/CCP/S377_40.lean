/-!
# Code of Civil Procedure § 377.40

Status: **passed**

## The law

Stats. 1992, Ch. 178, Sec. 20 (SB 1496, 1991-92 session). In force from 1993-01-01.

**P01** Subject to Part 4 (commencing with Section 9000) of Division 7 of the Probate Code governing creditor claims, a cause of action against a decedent that survives may be asserted against the decedent’s personal representative or, to the extent provided by statute, against the decedent’s successor in interest.
-/

/-!
## Choices made where the text is open

- "Subject to Part 4 ... creditor claims" is read as a single yes/no gate that applies to both targets. Which claims Part 4 actually requires is not decided here.
- Whether a cause of action "survives" is taken as a given fact, since it is decided by other sections.
-/

/-!
## Points a checker marked as unclear or missing

- 'to the extent provided by statute' suggests partial extent, but the model reduces it to a single Bool. That is acceptable at a yes/no level.
-/

namespace CaliforniaLaw.CCP.S377_40

/-- Against whom the cause of action is asserted. -/
inductive Target where
  /-- The decedent's personal representative. P01 -/
  | personalRepresentative
  /-- The decedent's successor in interest. P01 -/
  | successorInInterest
  /-- Anyone else. P01 -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a cause of action against a decedent. -/
structure Case where
  /-- True if the cause of action against the decedent survives. P01 -/
  causeSurvives : Bool := false
  /-- Whom it is asserted against. P01 -/
  target : Target := Target.other
  /-- True if a statute provides for assertion against the successor in interest. P01 -/
  statuteAllowsAgainstSuccessor : Bool := false
  /-- True if the Probate Code Part 4 (Division 7) creditor claim rules are satisfied. A single yes/no left to that Part. P01 -/
  creditorClaimRulesSatisfied : Bool := true
  deriving DecidableEq, Repr

/-- Whether the cause of action may be asserted against the target (P01). Does NOT decide what the creditor claim rules require. -/
/- "Subject to Part 4 ... of the Probate Code governing creditor claims, a cause of action
   against a decedent that survives may be asserted against the decedent's personal
   representative or, to the extent provided by statute, against the decedent's successor in
   interest." -/
def mayBeAsserted (c : Case) : Bool :=
  c.causeSurvives && c.creditorClaimRulesSatisfied &&
    (match c.target with
     | Target.personalRepresentative => true
     | Target.successorInInterest => c.statuteAllowsAgainstSuccessor
     | Target.other => false)

#guard mayBeAsserted { causeSurvives := true, target := .personalRepresentative } == true
#guard mayBeAsserted { causeSurvives := false, target := .personalRepresentative } == false
#guard mayBeAsserted { causeSurvives := true, target := .personalRepresentative, creditorClaimRulesSatisfied := false } == false
#guard mayBeAsserted { causeSurvives := true, target := .successorInInterest } == false
#guard mayBeAsserted { causeSurvives := true, target := .successorInInterest, statuteAllowsAgainstSuccessor := true } == true
#guard mayBeAsserted { causeSurvives := true, target := .successorInInterest, statuteAllowsAgainstSuccessor := true, creditorClaimRulesSatisfied := false } == false
#guard mayBeAsserted { causeSurvives := true, target := .other, statuteAllowsAgainstSuccessor := true } == false
#guard mayBeAsserted { causeSurvives := false, target := .successorInInterest, statuteAllowsAgainstSuccessor := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- survives, personal representative (P01): may be asserted against PR
#guard (mayBeAsserted {causeSurvives := true, target := Target.personalRepresentative} == true)

-- does not survive, PR (P01): must survive
#guard (mayBeAsserted {causeSurvives := false, target := Target.personalRepresentative} == false)

-- survives, successor, statute (P01): to extent provided by statute
#guard (mayBeAsserted {causeSurvives := true, target := Target.successorInInterest, statuteAllowsAgainstSuccessor := true} == true)

-- survives, successor, no statute (P01): needs statute
#guard (mayBeAsserted {causeSurvives := true, target := Target.successorInInterest, statuteAllowsAgainstSuccessor := false} == false)

-- survives, other target (P01): not named
#guard (mayBeAsserted {causeSurvives := true, target := Target.other} == false)

-- PR, creditor rules not satisfied (P01): subject to creditor claim rules
#guard (mayBeAsserted {causeSurvives := true, target := Target.personalRepresentative, creditorClaimRulesSatisfied := false} == false)

-- successor with statute, creditor rules not satisfied (P01): subject to creditor claim rules
#guard (mayBeAsserted {causeSurvives := true, target := Target.successorInInterest, statuteAllowsAgainstSuccessor := true, creditorClaimRulesSatisfied := false} == false)

-- other target, statute flag true (P01): statute only for successor
#guard (mayBeAsserted {causeSurvives := true, target := Target.other, statuteAllowsAgainstSuccessor := true} == false)

-- not survive, successor, statute (P01): must survive
#guard (mayBeAsserted {causeSurvives := false, target := Target.successorInInterest, statuteAllowsAgainstSuccessor := true} == false)

-- PR, statute flag true (P01): PR needs no statute
#guard (mayBeAsserted {causeSurvives := true, target := Target.personalRepresentative, statuteAllowsAgainstSuccessor := true} == true)

-- not survive, other (P01): nothing
#guard (mayBeAsserted {causeSurvives := false, target := Target.other} == false)

-- not survive, PR, creditor rules not satisfied (P01): fails both
#guard (mayBeAsserted {causeSurvives := false, target := Target.personalRepresentative, creditorClaimRulesSatisfied := false} == false)

end CaliforniaLaw.CCP.S377_40
