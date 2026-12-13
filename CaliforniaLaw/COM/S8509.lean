/-!
# Commercial Code § 8509

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) If the substance of a duty imposed upon a securities intermediary by Sections 8504 to 8508, inclusive, is the subject of a federal statute, regulation, or rule, compliance with that statute, regulation, or rule satisfies the duty.

**P02** (b) To the extent that specific standards for the performance of the duties of a securities intermediary or the exercise of the rights of an entitlement holder are not specified by other statute, regulation, or rule or by agreement between the securities intermediary and entitlement holder, the securities intermediary shall perform its duties and the entitlement holder shall exercise its rights in a commercially reasonable manner.

**P03** (c) The obligation of a securities intermediary to perform the duties imposed by Sections 8504 to 8508, inclusive, is subject to the following:

**P04** (1) Rights of the securities intermediary arising out of a security interest under
a security agreement with the entitlement holder or otherwise.

**P05** (2) Rights of the securities intermediary under other law, regulation, rule, or agreement to withhold performance of its duties as a result of unfulfilled obligations of the entitlement holder to the securities intermediary.

**P06** (d) Sections 8504 to 8508, inclusive, do not require a securities intermediary to take any action that is prohibited by other statute, regulation, or rule.
-/

/-!
## Choices made where the text is open

- P02 says "to the extent" standards are unspecified. I treated it as all-or-nothing for the aspect asked about (a yes/no fact). A person should confirm that partial specification doesn't need finer handling.
- P03 says the duty is "subject to" the P04 and P05 rights. I read that as excusing performance when those rights apply. A court could read it more narrowly (for example, only a partial excuse).
- P01 says "satisfies the duty". I treated a satisfied duty as no longer requiring performance.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says federal compliance 'satisfies the duty'. The code treats a satisfied duty as no longer needing to be performed (mustPerformDuty = 0). That is a fair reading, since a satisfied duty has no performance left. If the federal rule applies but was not complied with, the code still requires performance, which also fits the text.
- P02 'to the extent' is modeled per aspect of performance through specificStandardsSpecified. This is a fair way to handle partial specification.
- P03/P04/P05 make the obligation 'subject to' the intermediary's rights, which can limit performance only in part. securityInterestExcusesPerformance is defined as excusing performance 'in whole', and mustPerformDuty is all-or-nothing, so a partial excuse (e.g. it may withhold some of the assets) cannot be expressed.
- P02 sets a standard that binds both sides: the intermediary's performance and the entitlement holder's exercise of rights. One flag decides both, so the code cannot express standards that are specified for the holder's rights but not for the intermediary's duties, or the other way round.
-/

namespace CaliforniaLaw.COM.S8509

/-- A securities intermediary's duty under Sections 8504 to 8508 (P01-P06). Every fact is about the one particular duty being asked about, in the situation at hand. -/
structure Case where
  /-- True if the substance of the duty is the subject of a federal statute, regulation or rule (P01). -/
  dutyIsSubjectOfFederalRule : Bool := false
  /-- True if the intermediary complied with that federal statute, regulation or rule (P01). -/
  compliedWithFederalRule : Bool := false
  /-- True if specific standards are specified (by other statute, regulation or rule, or by agreement between intermediary and entitlement holder) for the particular aspect of performance being asked about (P02). Standards for other aspects do not count. -/
  specificStandardsSpecified : Bool := false
  /-- True if the intermediary has rights arising from a security interest (under a security agreement with the entitlement holder or otherwise) that actually entitle it not to perform this duty, in whole, in this situation (P04). Merely holding a security interest that does not conflict with this performance is false. -/
  securityInterestExcusesPerformance : Bool := false
  /-- True if the entitlement holder currently has unfulfilled obligations to the intermediary AND other law, regulation, rule or agreement gives the intermediary a right to withhold performance of this duty because of them (P05). -/
  mayWithholdForUnfulfilledObligations : Bool := false
  /-- True if the action the duty would require is prohibited by other statute, regulation or rule (P06). -/
  actionProhibitedByOtherLaw : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the duty is satisfied by federal compliance (dutyIsSubjectOfFederalRule and compliedWithFederalRule both true, P01), else 0. -/
-- "If the substance of a duty imposed upon a securities intermediary by Sections 8504 to 8508,
-- inclusive, is the subject of a federal statute, regulation, or rule, compliance with that
-- statute, regulation, or rule satisfies the duty."
def dutySatisfiedByFederalCompliance (c : Case) : Nat :=
  if c.dutyIsSubjectOfFederalRule && c.compliedWithFederalRule then 1 else 0

/-- 1 if the intermediary is still obliged to perform the duty now: not satisfied under P01, no security-interest right excusing it (P04), no applicable right to withhold (P05), and not prohibited (P06); else 0. -/
-- "The obligation ... to perform the duties imposed by Sections 8504 to 8508 is subject to ...
-- (1) Rights of the securities intermediary arising out of a security interest ... (2) Rights
-- ... to withhold performance ... Sections 8504 to 8508 do not require a securities
-- intermediary to take any action that is prohibited by other statute, regulation, or rule."
def mustPerformDuty (c : Case) : Nat :=
  if dutySatisfiedByFederalCompliance c == 0
      && !c.securityInterestExcusesPerformance
      && !c.mayWithholdForUnfulfilledObligations
      && !c.actionProhibitedByOtherLaw then 1 else 0

/-- 1 if the intermediary and entitlement holder must perform this aspect of their duties and exercise rights in a commercially reasonable manner (specificStandardsSpecified is false, P02), else 0. Whether conduct was in fact commercially reasonable is not covered. -/
-- "To the extent that specific standards ... are not specified by other statute, regulation, or
-- rule or by agreement ..., the securities intermediary shall perform its duties and the
-- entitlement holder shall exercise its rights in a commercially reasonable manner."
def commerciallyReasonableStandardApplies (c : Case) : Nat :=
  if c.specificStandardsSpecified then 0 else 1

#guard dutySatisfiedByFederalCompliance { dutyIsSubjectOfFederalRule := true, compliedWithFederalRule := true } == 1
#guard dutySatisfiedByFederalCompliance { dutyIsSubjectOfFederalRule := true } == 0
#guard dutySatisfiedByFederalCompliance { compliedWithFederalRule := true } == 0
#guard dutySatisfiedByFederalCompliance {} == 0
#guard mustPerformDuty {} == 1
#guard mustPerformDuty { dutyIsSubjectOfFederalRule := true, compliedWithFederalRule := true } == 0
#guard mustPerformDuty { dutyIsSubjectOfFederalRule := true } == 1
#guard mustPerformDuty { securityInterestExcusesPerformance := true } == 0
#guard mustPerformDuty { mayWithholdForUnfulfilledObligations := true } == 0
#guard mustPerformDuty { actionProhibitedByOtherLaw := true } == 0
#guard commerciallyReasonableStandardApplies {} == 1
#guard commerciallyReasonableStandardApplies { specificStandardsSpecified := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- federal rule and complied: satisfied (P01): compliance satisfies the duty
#guard (dutySatisfiedByFederalCompliance {dutyIsSubjectOfFederalRule := true, compliedWithFederalRule := true} == 1)

-- federal rule, not complied: not satisfied (P01): no compliance
#guard (dutySatisfiedByFederalCompliance {dutyIsSubjectOfFederalRule := true} == 0)

-- no federal rule, complied flag: not satisfied (P01): duty not subject of federal rule
#guard (dutySatisfiedByFederalCompliance {compliedWithFederalRule := true} == 0)

-- nothing: must perform (P03): no exception applies
#guard (mustPerformDuty {} == 1)

-- satisfied by federal compliance: need not perform (P01): duty satisfied
#guard (mustPerformDuty {dutyIsSubjectOfFederalRule := true, compliedWithFederalRule := true} == 0)

-- federal rule not complied: must perform (P01): P01 needs compliance
#guard (mustPerformDuty {dutyIsSubjectOfFederalRule := true} == 1)

-- security interest excuses: need not perform (P04): subject to security interest rights
#guard (mustPerformDuty {securityInterestExcusesPerformance := true} == 0)

-- right to withhold for unfulfilled obligations (P05): P05
#guard (mustPerformDuty {mayWithholdForUnfulfilledObligations := true} == 0)

-- action prohibited by other law (P06): not required to take prohibited action
#guard (mustPerformDuty {actionProhibitedByOtherLaw := true} == 0)

-- all exceptions together (P01 P04 P05 P06): any exception suffices
#guard (mustPerformDuty {dutyIsSubjectOfFederalRule := true, compliedWithFederalRule := true, securityInterestExcusesPerformance := true, mayWithholdForUnfulfilledObligations := true, actionProhibitedByOtherLaw := true} == 0)

-- complied flag without federal rule: still must perform (P01): no P01 relief; standards irrelevant to obligation
#guard (mustPerformDuty {compliedWithFederalRule := true, specificStandardsSpecified := true} == 1)

-- no specific standards: commercially reasonable (P02): P02 default
#guard (commerciallyReasonableStandardApplies {} == 1)

-- specific standards specified: not applicable (P02): specified standards govern
#guard (commerciallyReasonableStandardApplies {specificStandardsSpecified := true} == 0)

-- no standards, other facts set (P02): only specificStandardsSpecified matters
#guard (commerciallyReasonableStandardApplies {dutyIsSubjectOfFederalRule := true, compliedWithFederalRule := true, actionProhibitedByOtherLaw := true} == 1)

-- satisfaction unaffected by other exceptions (P01 P06): P01 depends only on rule and compliance
#guard (dutySatisfiedByFederalCompliance {dutyIsSubjectOfFederalRule := true, compliedWithFederalRule := true, actionProhibitedByOtherLaw := true} == 1)

end CaliforniaLaw.COM.S8509
