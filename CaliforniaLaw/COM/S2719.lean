/-!
# Commercial Code § 2719

Status: **passed**

## The law

Stats. 1967, Ch. 703. In force from between 1967-01-01 and 1969-01-01 (exact day not in files).

**P01** (1) Subject to the provisions of subdivisions (2) and (3) of this section and of the preceding section on liquidation and limitation of damages,

**P02** (a) The agreement may provide for remedies in addition to or in substitution for those provided in this division and may limit or alter the measure of damages recoverable under this division, as by limiting the buyer’s remedies to return of the goods and repayment of the price or to repair and replacement of nonconforming goods or parts; and

**P03** (b) Resort to a remedy as provided is optional unless the remedy is expressly agreed to be exclusive, in which case it is the sole remedy.

**P04** (2) Where circumstances cause an exclusive or limited remedy to fail of its essential purpose, remedy may be had as provided in this code.

**P05** (3) Consequential damages may be limited or excluded unless the limitation or exclusion is
unconscionable.

**P06** Limitation of consequential damages for injury to the person in the case of consumer goods is invalid unless it is proved that the limitation is not unconscionable.

**P07** Limitation of consequential damages where the loss is commercial is valid unless it is proved that the limitation is unconscionable.
-/

/-!
## Choices made where the text is open

- If a limitation is both personal injury to consumer goods and commercial loss, I apply the personal-injury rule (stricter). Please confirm.
- Where neither personal injury/consumer goods nor commercial loss applies, I use P05: valid unless unconscionable, and only proved-unconscionable counts as unconscionable. Unconscionability is for the court; the header's Showing field stands in for it.
- "Subject to ... the preceding section on liquidation and limitation of damages" (P01) is not modelled.
- If a limited remedy is not expressly exclusive, I treat code remedies as available (resort is optional).
- Whether a remedy "fails of its essential purpose" is for a court; taken from the header field.
- A consequential damages limitation that is neither personal-injury/consumer-goods nor commercial, with nothing proved: P05 says valid "unless unconscionable" but assigns no burden of proof.
- A limitation flagged both personal-injury/consumer-goods and commercial with nothing proved: P06 makes it invalid, P07 makes it valid.
- Whether code remedies are available when an expressly exclusive clause exists but the agreement provides no limited or substitute remedy.
-/

/-!
## Points a checker marked as unclear or missing

- when the personal-injury/consumer-goods and commercial-loss flags are both set, the code applies the stricter P06 rule; the section does not resolve the conflict.
- the subjection of subdivision (1) to Section 2718 (liquidation) is not modelled.
- P02 (the agreement may add, substitute or limit remedies) has no output beyond the hasLimitedRemedy flag.
-/

namespace CaliforniaLaw.COM.S2719

/-- What has been shown about unconscionability of a limitation (P05-P07). -/
inductive Showing where
  /-- Proved that the limitation is unconscionable. -/
  | provedUnconscionable
  /-- Proved that the limitation is not unconscionable. -/
  | provedNotUnconscionable
  /-- Nothing proved either way. -/
  | notProved
  deriving DecidableEq, Repr

/-- Facts about a contractual remedy limitation (COM 2719). -/
structure Case where
  /-- The agreement limits or excludes consequential damages (P05). -/
  limitsConsequential : Bool := false
  /-- The limitation concerns injury to the person in the case of consumer goods (P06). -/
  personalInjuryConsumerGoods : Bool := false
  /-- The loss is commercial (P07). -/
  commercialLoss : Bool := false
  /-- What has been proved about unconscionability of the consequential damages limitation (P06, P07). -/
  showing : Showing := Showing.notProved
  /-- The agreement provides a limited or substitute remedy (P02). -/
  hasLimitedRemedy : Bool := false
  /-- The agreement expressly says that remedy is exclusive (P03). -/
  expresslyExclusive : Bool := false
  /-- Circumstances cause the exclusive or limited remedy to fail of its essential purpose (P04). One yes/no. -/
  failsEssentialPurpose : Bool := false
  deriving DecidableEq, Repr

/-- True if the limitation or exclusion of consequential damages is valid (P05-P07): personal injury/consumer goods is invalid unless proved not unconscionable; commercial loss is valid unless proved unconscionable; otherwise valid unless unconscionable (proved unconscionable means invalid). False if the case has no such limitation. Does NOT cover other remedies. -/
-- "(3) Consequential damages may be limited or excluded unless the limitation or exclusion is
-- unconscionable. Limitation of consequential damages for injury to the person in the case of
-- consumer goods is invalid unless it is proved that the limitation is not unconscionable.
-- Limitation of consequential damages where the loss is commercial is valid unless it is proved
-- that the limitation is unconscionable."
-- If both flags are set, the stricter personal-injury rule is applied (unclear; see questions).
def consequentialLimitValid (c : Case) : Bool :=
  if !c.limitsConsequential then false
  else if c.personalInjuryConsumerGoods then c.showing == Showing.provedNotUnconscionable
  else c.showing != Showing.provedUnconscionable

/-- True if the buyer may use remedies under the rest of the code rather than only the agreed remedy: the agreed remedy is exclusive-sole unless it fails of its essential purpose (P03, P04). Does NOT cover consequential damages. -/
-- "(b) Resort to a remedy as provided is optional unless the remedy is expressly agreed to be
-- exclusive, in which case it is the sole remedy. (2) Where circumstances cause an exclusive or
-- limited remedy to fail of its essential purpose, remedy may be had as provided in this code."
def codeRemediesAvailable (c : Case) : Bool :=
  !(c.hasLimitedRemedy && c.expresslyExclusive) || c.failsEssentialPurpose

#guard consequentialLimitValid { limitsConsequential := true, personalInjuryConsumerGoods := true, showing := Showing.provedNotUnconscionable } == true
#guard consequentialLimitValid { limitsConsequential := true, personalInjuryConsumerGoods := true, showing := Showing.notProved } == false
#guard consequentialLimitValid { limitsConsequential := true, personalInjuryConsumerGoods := true, showing := Showing.provedUnconscionable } == false
#guard consequentialLimitValid { limitsConsequential := true, commercialLoss := true, showing := Showing.notProved } == true
#guard consequentialLimitValid { limitsConsequential := true, commercialLoss := true, showing := Showing.provedUnconscionable } == false
#guard consequentialLimitValid { limitsConsequential := true, commercialLoss := true, showing := Showing.provedNotUnconscionable } == true
#guard consequentialLimitValid { limitsConsequential := true, showing := Showing.notProved } == true
#guard consequentialLimitValid { limitsConsequential := true, showing := Showing.provedUnconscionable } == false
#guard consequentialLimitValid { showing := Showing.notProved } == false
#guard codeRemediesAvailable { hasLimitedRemedy := true, expresslyExclusive := true } == false
#guard codeRemediesAvailable { hasLimitedRemedy := true, expresslyExclusive := true, failsEssentialPurpose := true } == true
#guard codeRemediesAvailable { hasLimitedRemedy := true } == true
#guard codeRemediesAvailable {} == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no limitation (P05): no limitation exists
#guard (consequentialLimitValid {limitsConsequential := false} == false)

-- personal injury consumer, proved not unconscionable (P06): invalid unless proved not unconscionable
#guard (consequentialLimitValid {limitsConsequential := true, personalInjuryConsumerGoods := true, showing := Showing.provedNotUnconscionable} == true)

-- personal injury consumer, nothing proved (P06): presumed invalid
#guard (consequentialLimitValid {limitsConsequential := true, personalInjuryConsumerGoods := true, showing := Showing.notProved} == false)

-- personal injury consumer, proved unconscionable (P05 P06): unconscionable
#guard (consequentialLimitValid {limitsConsequential := true, personalInjuryConsumerGoods := true, showing := Showing.provedUnconscionable} == false)

-- commercial, nothing proved (P07): valid unless proved unconscionable
#guard (consequentialLimitValid {limitsConsequential := true, commercialLoss := true, showing := Showing.notProved} == true)

-- commercial, proved unconscionable (P07): proved unconscionable
#guard (consequentialLimitValid {limitsConsequential := true, commercialLoss := true, showing := Showing.provedUnconscionable} == false)

-- commercial, proved not unconscionable (P07): valid
#guard (consequentialLimitValid {limitsConsequential := true, commercialLoss := true, showing := Showing.provedNotUnconscionable} == true)

-- other loss, proved unconscionable (P05): unconscionable limitation not allowed
#guard (consequentialLimitValid {limitsConsequential := true, showing := Showing.provedUnconscionable} == false)

-- other loss, proved not unconscionable (P05): may be limited
#guard (consequentialLimitValid {limitsConsequential := true, showing := Showing.provedNotUnconscionable} == true)

-- both flags, proved unconscionable (P06 P07): invalid under both rules
#guard (consequentialLimitValid {limitsConsequential := true, personalInjuryConsumerGoods := true, commercialLoss := true, showing := Showing.provedUnconscionable} == false)

-- both flags, proved not unconscionable (P06 P07): valid under both rules
#guard (consequentialLimitValid {limitsConsequential := true, personalInjuryConsumerGoods := true, commercialLoss := true, showing := Showing.provedNotUnconscionable} == true)

-- no limitation, proved not unconscionable (P05): no limitation in the case
#guard (consequentialLimitValid {limitsConsequential := false, commercialLoss := true, showing := Showing.provedNotUnconscionable} == false)

-- no agreed remedy (P02 P03): nothing displaces code remedies
#guard (codeRemediesAvailable {hasLimitedRemedy := false} == true)

-- limited remedy not exclusive (P03): resort to remedy is optional
#guard (codeRemediesAvailable {hasLimitedRemedy := true, expresslyExclusive := false} == true)

-- exclusive remedy (P03): sole remedy
#guard (codeRemediesAvailable {hasLimitedRemedy := true, expresslyExclusive := true} == false)

-- exclusive remedy fails essential purpose (P03 P04): remedy may be had as provided in code
#guard (codeRemediesAvailable {hasLimitedRemedy := true, expresslyExclusive := true, failsEssentialPurpose := true} == true)

-- non-exclusive remedy fails (P03 P04): optional and failed
#guard (codeRemediesAvailable {hasLimitedRemedy := true, expresslyExclusive := false, failsEssentialPurpose := true} == true)

end CaliforniaLaw.COM.S2719
