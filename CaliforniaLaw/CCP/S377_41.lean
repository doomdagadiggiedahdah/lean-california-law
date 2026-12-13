/-!
# Code of Civil Procedure § 377.41

Status: **passed**

## The law

Stats. 1992, Ch. 178, Sec. 20 (SB 1496, 1991-92 session). In force from 1993-01-01.

**P01** On motion, the court shall allow a pending action or proceeding against the decedent that does not abate to be continued against the decedent’s personal representative or, to the extent provided by statute, against the decedent’s successor in interest, except that the court may not permit an action or proceeding to be continued against the personal representative unless proof of compliance with Part 4 (commencing with Section 9000) of Division 7 of the Probate Code governing creditor claims is first made.
-/

/-!
## Choices made where the text is open

- Does the creditor-claims proof requirement also apply to continuation against a successor in interest? The text attaches the "except" only to the personal representative, so I did not require it for successors.
- Whether an action "does not abate" is a legal question taken as given from the header.
- Whether a statute "provides" for continuation against a successor is taken as given.
-/

/-!
## Points a checker marked as unclear or missing

- The successor-in-interest route is a single Boolean 'statute provides'; 'to the extent provided by statute' may allow partial continuation, which the Boolean cannot express (GAP-like but does not change a yes/no answer for an all-or-nothing statute).
- False for a personal representative without proof combines 'need not allow' with 'may not permit'; the doc comment explains this.
-/

namespace CaliforniaLaw.CCP.S377_41

/-- Against whom continuation is sought (P01). -/
inductive Target where
  | personalRepresentative
  | successorInInterest
  deriving DecidableEq, Repr

/-- Facts about one motion to continue an action against a decedent. -/
structure Case where
  /-- A motion was made (P01). -/
  motionMade : Bool := true
  /-- The action or proceeding against the decedent is pending (P01). -/
  pending : Bool := true
  /-- The action or proceeding does not abate by the decedent's death (P01). -/
  doesNotAbate : Bool := true
  /-- Against whom continuation is sought (P01). -/
  target : Target := Target.personalRepresentative
  /-- A statute provides for continuation against the successor in interest (P01). -/
  statuteProvidesForSuccessor : Bool := false
  /-- Proof of compliance with Probate Code Division 7, Part 4 (Section 9000 ff.) creditor claims has been made (P01). -/
  creditorClaimsProofMade : Bool := false
  deriving DecidableEq, Repr

/-- Whether the court shall allow the action to be continued against the target: true when motion made, pending, not abated, and (for a personal representative) creditor claims proof made, or (for a successor) a statute so provides. False means this section does not require it, and for a personal representative without proof the court may not permit it. -/
-- "On motion, the court shall allow a pending action or proceeding against the decedent that does not abate to be continued against the decedent's personal representative or, to the extent provided by statute, against the decedent's successor in interest, except that the court may not permit an action or proceeding to be continued against the personal representative unless proof of compliance with Part 4 ... is first made."
-- The "except" attaches only to the personal representative; the statute limit attaches only to the successor.
def mustAllowContinuation (c : Case) : Bool :=
  c.motionMade && c.pending && c.doesNotAbate &&
    (match c.target with
     | Target.personalRepresentative => c.creditorClaimsProofMade
     | Target.successorInInterest => c.statuteProvidesForSuccessor)

#guard mustAllowContinuation {} == false
#guard mustAllowContinuation { creditorClaimsProofMade := true } == true
#guard mustAllowContinuation { creditorClaimsProofMade := true, motionMade := false } == false
#guard mustAllowContinuation { creditorClaimsProofMade := true, pending := false } == false
#guard mustAllowContinuation { creditorClaimsProofMade := true, doesNotAbate := false } == false
#guard mustAllowContinuation { target := Target.successorInInterest } == false
#guard mustAllowContinuation { target := Target.successorInInterest, statuteProvidesForSuccessor := true } == true
#guard mustAllowContinuation { target := Target.successorInInterest, creditorClaimsProofMade := true } == false
#guard mustAllowContinuation { target := Target.personalRepresentative, statuteProvidesForSuccessor := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- PR, no creditor-claims proof (P01): court may not permit continuation against PR without proof
#guard (mustAllowContinuation {} == false)

-- PR, proof made (P01): all conditions met
#guard (mustAllowContinuation {creditorClaimsProofMade := true} == true)

-- PR, proof made, no motion (P01): requires a motion
#guard (mustAllowContinuation {motionMade := false, creditorClaimsProofMade := true} == false)

-- PR, proof made, not pending (P01): action must be pending
#guard (mustAllowContinuation {pending := false, creditorClaimsProofMade := true} == false)

-- PR, proof made, action abates (P01): only actions that do not abate
#guard (mustAllowContinuation {doesNotAbate := false, creditorClaimsProofMade := true} == false)

-- PR, proof and statute (P01): PR with proof
#guard (mustAllowContinuation {statuteProvidesForSuccessor := true, creditorClaimsProofMade := true} == true)

-- PR, statute but no proof (P01): statute for successor does not excuse PR proof
#guard (mustAllowContinuation {statuteProvidesForSuccessor := true} == false)

-- Successor, statute provides (P01): to the extent provided by statute; no creditor proof needed for successor
#guard (mustAllowContinuation {target := Target.successorInInterest, statuteProvidesForSuccessor := true} == true)

-- Successor, no statute (P01): only to extent provided by statute
#guard (mustAllowContinuation {target := Target.successorInInterest} == false)

-- Successor, no statute, proof made (P01): proof does not substitute for statute
#guard (mustAllowContinuation {target := Target.successorInInterest, creditorClaimsProofMade := true} == false)

-- Successor, statute, not pending (P01): must be pending
#guard (mustAllowContinuation {target := Target.successorInInterest, statuteProvidesForSuccessor := true, pending := false} == false)

-- Successor, statute, abates (P01): abating action not continued
#guard (mustAllowContinuation {target := Target.successorInInterest, statuteProvidesForSuccessor := true, doesNotAbate := false} == false)

-- Successor, statute, no motion (P01): on motion
#guard (mustAllowContinuation {target := Target.successorInInterest, statuteProvidesForSuccessor := true, motionMade := false} == false)

-- Successor, statute and proof (P01): statute provides
#guard (mustAllowContinuation {target := Target.successorInInterest, statuteProvidesForSuccessor := true, creditorClaimsProofMade := true} == true)

end CaliforniaLaw.CCP.S377_41
