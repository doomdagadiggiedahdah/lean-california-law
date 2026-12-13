/-!
# Code of Civil Procedure § 389.5

Status: **passed**

## The law

Stats. 1957, Ch. 1498. In force from between 1957-01-01 and 1959-01-01 (exact day not in files).

**P01** When, in an action for the recovery of real or personal property, or to determine conflicting claims thereto, a person not a party to the action but having an interest in the subject thereof makes application to the court to be made a party, it may order him to be brought in by the proper amendment.
-/

/-!
## Choices made where the text is open

- "Having an interest in the subject" is left to the court; modelled as the applicantHasInterest flag.
- Whether "recovery of real or personal property" includes every action touching property is a court question; modelled by the ActionKind flag.
-/

namespace CaliforniaLaw.CCP.S389_5

/-- Kind of action (P01). -/
inductive ActionKind where
  /-- Action for the recovery of real property. -/
  | recoverRealProperty
  /-- Action for the recovery of personal property. -/
  | recoverPersonalProperty
  /-- Action to determine conflicting claims to property. -/
  | conflictingClaims
  /-- Any other action. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a non-party's application to join an action (CCP 389.5). -/
structure Case where
  /-- Kind of the pending action (P01). -/
  action : ActionKind := ActionKind.other
  /-- The applicant is already a party to the action (P01). -/
  applicantIsParty : Bool := false
  /-- The applicant has an interest in the subject of the action (P01). -/
  applicantHasInterest : Bool := false
  /-- The applicant applied to the court to be made a party (P01). -/
  appliedToCourt : Bool := false
  deriving DecidableEq, Repr

/-- True if the court has power under this section to order the applicant brought in by amendment (P01). The section says "may", so true means permitted, not required. -/
-- P01: "When, in an action for the recovery of real or personal property, or to determine
-- conflicting claims thereto, a person not a party to the action but having an interest in the
-- subject thereof makes application to the court to be made a party, it may order him to be
-- brought in by the proper amendment."
def courtMayBringIn (c : Case) : Bool :=
  (c.action == ActionKind.recoverRealProperty
    || c.action == ActionKind.recoverPersonalProperty
    || c.action == ActionKind.conflictingClaims)
  && !c.applicantIsParty && c.applicantHasInterest && c.appliedToCourt

#guard courtMayBringIn ({ action := ActionKind.recoverRealProperty, applicantHasInterest := true, appliedToCourt := true } : Case) == true
#guard courtMayBringIn ({ action := ActionKind.recoverPersonalProperty, applicantHasInterest := true, appliedToCourt := true } : Case) == true
#guard courtMayBringIn ({ action := ActionKind.conflictingClaims, applicantHasInterest := true, appliedToCourt := true } : Case) == true
#guard courtMayBringIn ({ action := ActionKind.other, applicantHasInterest := true, appliedToCourt := true } : Case) == false
#guard courtMayBringIn ({ action := ActionKind.conflictingClaims, applicantIsParty := true, applicantHasInterest := true, appliedToCourt := true } : Case) == false
#guard courtMayBringIn ({ action := ActionKind.conflictingClaims, appliedToCourt := true } : Case) == false
#guard courtMayBringIn ({ action := ActionKind.conflictingClaims, applicantHasInterest := true } : Case) == false
#guard courtMayBringIn ({} : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- real property, all met (P01): non-party with interest applied
#guard (courtMayBringIn {action := .recoverRealProperty, applicantHasInterest := true, appliedToCourt := true} == true)

-- personal property, all met (P01): personal property action covered
#guard (courtMayBringIn {action := .recoverPersonalProperty, applicantHasInterest := true, appliedToCourt := true} == true)

-- conflicting claims, all met (P01): conflicting claims action covered
#guard (courtMayBringIn {action := .conflictingClaims, applicantHasInterest := true, appliedToCourt := true} == true)

-- other action (P01): action kind not covered
#guard (courtMayBringIn {action := .other, applicantHasInterest := true, appliedToCourt := true} == false)

-- real property, already party (P01): must be a person not a party
#guard (courtMayBringIn {action := .recoverRealProperty, applicantIsParty := true, applicantHasInterest := true, appliedToCourt := true} == false)

-- real property, no interest (P01): must have an interest
#guard (courtMayBringIn {action := .recoverRealProperty, applicantHasInterest := false, appliedToCourt := true} == false)

-- real property, no application (P01): must apply to the court
#guard (courtMayBringIn {action := .recoverRealProperty, applicantHasInterest := true, appliedToCourt := false} == false)

-- defaults (P01): nothing met
#guard (courtMayBringIn {} == false)

-- personal property, already party (P01): already a party
#guard (courtMayBringIn {action := .recoverPersonalProperty, applicantIsParty := true, applicantHasInterest := true, appliedToCourt := true} == false)

-- conflicting claims, no interest (P01): no interest
#guard (courtMayBringIn {action := .conflictingClaims, applicantHasInterest := false, appliedToCourt := true} == false)

-- conflicting claims, no application (P01): did not apply
#guard (courtMayBringIn {action := .conflictingClaims, applicantHasInterest := true, appliedToCourt := false} == false)

-- other action, party (P01): neither condition
#guard (courtMayBringIn {action := .other, applicantIsParty := true, applicantHasInterest := true, appliedToCourt := true} == false)

end CaliforniaLaw.CCP.S389_5
