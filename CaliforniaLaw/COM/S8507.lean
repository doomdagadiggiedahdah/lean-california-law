/-!
# Commercial Code § 8507

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) A securities intermediary shall comply with an entitlement order if the entitlement order is originated by the appropriate person, the securities intermediary has had reasonable opportunity to assure itself that the entitlement order is genuine and authorized, and the securities intermediary has had reasonable opportunity to comply with the entitlement order.

**P02** A securities intermediary satisfies the duty if it does either of the following:

**P03** (1) The securities intermediary acts with respect to the duty as agreed upon by the entitlement holder and the securities intermediary.

**P04** (2) In the absence of agreement, the securities intermediary exercises due care in accordance with reasonable commercial standards to comply with the entitlement order.

**P05** (b) If a securities intermediary transfers a financial asset pursuant to an ineffective entitlement order, the securities intermediary shall
reestablish a security entitlement in favor of the person entitled to it, and pay or credit any payments or distributions that the person did not receive as a result of the wrongful transfer.

**P06** If the securities intermediary does not reestablish a security entitlement, the securities intermediary is liable to the entitlement holder for damages.
-/

/-!
## Choices made where the text is open

- "Reasonable opportunity", "appropriate person" and "due care in accordance with reasonable commercial standards" are judgments for a court; the header reduces them to yes/no facts.
- If there is an agreement but the intermediary did not act as agreed, I treat the duty as unmet even if it used due care (P04 applies only "in the absence of agreement"). Please confirm.
- The duty in P05 to pay or credit missed payments and distributions is not modelled; only liability for failing to reestablish the entitlement is.
- Whether dutySatisfied should depend on the P01 conditions (header says "meaningful only when mustComply is true"); answers above set all P01 conditions true.
-/

/-!
## Points a checker marked as unclear or missing

- dutySatisfied does not consult mustComply; when no duty arises it can return false, though nothing then needs satisfying. Documented as meaningful only when mustComply holds.
- P05's duty to pay or credit missed payments/distributions is not modelled; only reestablishment and P06 liability are.
- whether a P05 transfer was 'pursuant to an ineffective entitlement order' is a single input; the duty owed to 'the person entitled to it' versus liability to 'the entitlement holder' is not distinguished.
-/

namespace CaliforniaLaw.COM.S8507

/-- Facts about one entitlement order handled by a securities intermediary. -/
structure Case where
  /-- The entitlement order was originated by the appropriate person (P01). -/
  originatedByAppropriatePerson : Bool := false
  /-- The intermediary has had reasonable opportunity to assure itself the order is genuine and authorized (P01). -/
  hadOpportunityToVerifyGenuine : Bool := false
  /-- The intermediary has had reasonable opportunity to comply with the order (P01). -/
  hadOpportunityToComply : Bool := false
  /-- The entitlement holder and intermediary have an agreement covering how the intermediary acts on the duty (P03, P04). -/
  hasAgreement : Bool := false
  /-- The intermediary acted as that agreement provides (P03). -/
  actedAsAgreed : Bool := false
  /-- The intermediary exercised due care in accordance with reasonable commercial standards to comply (P04). -/
  exercisedDueCare : Bool := false
  /-- The intermediary transferred a financial asset pursuant to an entitlement order that was ineffective (P05). -/
  transferredOnIneffectiveOrder : Bool := false
  /-- The intermediary reestablished a security entitlement in favor of the person entitled to it (P05, P06). -/
  reestablishedEntitlement : Bool := false
  deriving DecidableEq, Repr

/-- Whether the intermediary is obliged to comply with the entitlement order under P01 (all three P01 conditions hold). -/
/- "A securities intermediary shall comply with an entitlement order if the entitlement order is originated by the appropriate person, the securities intermediary has had reasonable opportunity to assure itself that the entitlement order is genuine and authorized, and the securities intermediary has had reasonable opportunity to comply with the entitlement order."
   The three conditions are joined by "and", so all must hold. -/
def mustComply (c : Case) : Bool :=
  c.originatedByAppropriatePerson && c.hadOpportunityToVerifyGenuine && c.hadOpportunityToComply

/-- Whether the intermediary has satisfied its duty to comply (P02-P04): it acted as agreed if there is an agreement, or, absent agreement, exercised due care. Meaningful only when `mustComply` is true. -/
/- "(1) The securities intermediary acts with respect to the duty as agreed upon by the entitlement holder and the securities intermediary.
   (2) In the absence of agreement, the securities intermediary exercises due care in accordance with reasonable commercial standards to comply with the entitlement order."
   Plainest reading: if there is an agreement, only (1) can satisfy the duty; due care counts only absent agreement. -/
def dutySatisfied (c : Case) : Bool :=
  if c.hasAgreement then c.actedAsAgreed else c.exercisedDueCare

/-- Whether the intermediary is liable to the entitlement holder for damages under P06: it transferred on an ineffective order and did not reestablish the entitlement. Does not cover the amount of damages. -/
/- "If a securities intermediary transfers a financial asset pursuant to an ineffective entitlement order, the securities intermediary shall reestablish a security entitlement ... If the securities intermediary does not reestablish a security entitlement, the securities intermediary is liable to the entitlement holder for damages."
   The duty to pay or credit missed payments is not modelled separately. -/
def liableForDamages (c : Case) : Bool :=
  c.transferredOnIneffectiveOrder && !c.reestablishedEntitlement

#guard mustComply { originatedByAppropriatePerson := true, hadOpportunityToVerifyGenuine := true, hadOpportunityToComply := true } = true
#guard mustComply { hadOpportunityToVerifyGenuine := true, hadOpportunityToComply := true } = false
#guard mustComply { originatedByAppropriatePerson := true, hadOpportunityToComply := true } = false
#guard mustComply { originatedByAppropriatePerson := true, hadOpportunityToVerifyGenuine := true } = false
#guard dutySatisfied { hasAgreement := true, actedAsAgreed := true } = true
#guard dutySatisfied { hasAgreement := true, exercisedDueCare := true } = false
#guard dutySatisfied { exercisedDueCare := true } = true
#guard dutySatisfied { actedAsAgreed := true } = false
#guard liableForDamages { transferredOnIneffectiveOrder := true } = true
#guard liableForDamages { transferredOnIneffectiveOrder := true, reestablishedEntitlement := true } = false
#guard liableForDamages { reestablishedEntitlement := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all three conditions (P01): P01 met
#guard (mustComply {originatedByAppropriatePerson := true, hadOpportunityToVerifyGenuine := true, hadOpportunityToComply := true} == true)

-- not appropriate person (P01): missing condition
#guard (mustComply {hadOpportunityToVerifyGenuine := true, hadOpportunityToComply := true} == false)

-- no opportunity to verify (P01): missing condition
#guard (mustComply {originatedByAppropriatePerson := true, hadOpportunityToComply := true} == false)

-- no opportunity to comply (P01): missing condition
#guard (mustComply {originatedByAppropriatePerson := true, hadOpportunityToVerifyGenuine := true} == false)

-- nothing (P01): no conditions
#guard (mustComply {} == false)

-- agreement, acted as agreed (P02 P03): P03
#guard (dutySatisfied {originatedByAppropriatePerson := true, hadOpportunityToVerifyGenuine := true, hadOpportunityToComply := true, hasAgreement := true, actedAsAgreed := true} == true)

-- agreement, not followed, due care (P03 P04): P04 only in absence of agreement
#guard (dutySatisfied {originatedByAppropriatePerson := true, hadOpportunityToVerifyGenuine := true, hadOpportunityToComply := true, hasAgreement := true, exercisedDueCare := true} == false)

-- agreement, nothing done (P03): neither
#guard (dutySatisfied {originatedByAppropriatePerson := true, hadOpportunityToVerifyGenuine := true, hadOpportunityToComply := true, hasAgreement := true} == false)

-- no agreement, due care (P04): P04
#guard (dutySatisfied {originatedByAppropriatePerson := true, hadOpportunityToVerifyGenuine := true, hadOpportunityToComply := true, exercisedDueCare := true} == true)

-- no agreement, no due care (P04): neither
#guard (dutySatisfied {originatedByAppropriatePerson := true, hadOpportunityToVerifyGenuine := true, hadOpportunityToComply := true} == false)

-- no agreement, actedAsAgreed flag only (P03 P04): no agreement to act on; no due care
#guard (dutySatisfied {originatedByAppropriatePerson := true, hadOpportunityToVerifyGenuine := true, hadOpportunityToComply := true, actedAsAgreed := true} == false)

-- agreement, acted and due care (P03): P03
#guard (dutySatisfied {originatedByAppropriatePerson := true, hadOpportunityToVerifyGenuine := true, hadOpportunityToComply := true, hasAgreement := true, actedAsAgreed := true, exercisedDueCare := true} == true)

-- ineffective transfer, not reestablished (P05 P06): P06
#guard (liableForDamages {transferredOnIneffectiveOrder := true} == true)

-- ineffective transfer, reestablished (P05 P06): reestablished
#guard (liableForDamages {transferredOnIneffectiveOrder := true, reestablishedEntitlement := true} == false)

-- no ineffective transfer (P05): no wrongful transfer
#guard (liableForDamages {} == false)

-- no ineffective transfer, other facts (P05): no wrongful transfer
#guard (liableForDamages {originatedByAppropriatePerson := true, hadOpportunityToVerifyGenuine := true, hadOpportunityToComply := true, hasAgreement := true} == false)

end CaliforniaLaw.COM.S8507
