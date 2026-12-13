/-!
# Commercial Code § 3309

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) A person not in possession of an instrument is entitled to enforce the instrument if (1) the person was in possession of the instrument and entitled to enforce it when loss of possession occurred, (2) the loss of possession was not the result of a transfer by the person or a lawful seizure, and (3) the person cannot reasonably obtain possession of the instrument because the instrument was destroyed, its whereabouts cannot be determined, or it is in the wrongful possession of an unknown person or a person that cannot be found or is not
amenable to service of process.

**P02** (b) A person seeking enforcement of an instrument under subdivision (a) shall prove the terms of the instrument and the person’s right to enforce the instrument.

**P03** If that proof is made, Section 3308 applies to the case as if the person seeking enforcement had produced the instrument.

**P04** The court may not enter judgment in favor of the person seeking enforcement unless it finds that the person required to pay the instrument is adequately protected against loss that might occur by reason of a claim by another person to enforce the instrument.

**P05** Adequate protection may be provided by any reasonable means.
-/

/-!
## Choices made where the text is open

- P01(3): the header has no fact for "cannot reasonably obtain possession". I assumed it follows from any one of the three listed causes (destroyed, whereabouts unknown, wrongful possession by an unreachable person). A person may need to decide whether that is always so.
- P01(2): "not the result of a transfer by the person or a lawful seizure" is read as neither a transfer nor a lawful seizure.
- P04/P05: whether protection is "adequate" is a court finding; I take the header's adequatelyProtected as that finding.
-/

/-!
## Points a checker marked as unclear or missing

- 'Cannot reasonably obtain possession' is assumed whenever one of the listed causes holds. There is no separate fact for it, so the code cannot catch a case where a cause holds but possession could still reasonably be obtained.
-/

namespace CaliforniaLaw.COM.S3309

/-- Facts about enforcing a lost, destroyed or stolen instrument (Com. Code 3309). -/
structure Case where
  /-- The claimant is not in possession of the instrument (P01). -/
  notInPossession : Bool := true
  /-- The claimant was in possession and entitled to enforce it when possession was lost (P01 (1)). -/
  wasEntitledWhenLost : Bool := false
  /-- The loss resulted from a transfer by the claimant (P01 (2)). -/
  lossByTransfer : Bool := false
  /-- The loss resulted from a lawful seizure (P01 (2)). -/
  lossByLawfulSeizure : Bool := false
  /-- The instrument was destroyed (P01 (3)). -/
  destroyed : Bool := false
  /-- Its whereabouts cannot be determined (P01 (3)). -/
  whereaboutsUnknown : Bool := false
  /-- It is in the wrongful possession of an unknown person or a person who cannot be found or is not amenable to service of process (P01 (3)). -/
  wrongfulPossessionUnreachable : Bool := false
  /-- The claimant proved the terms of the instrument and the right to enforce it (P02). -/
  provedTermsAndRight : Bool := false
  /-- The court finds the person required to pay is adequately protected against loss from another's claim, by any reasonable means (P04, P05). -/
  adequatelyProtected : Bool := false
  deriving DecidableEq, Repr

/-- Whether the claimant is entitled to enforce despite not possessing the instrument under subdivision (a) (P01). Does NOT cover the proof or protection requirements of (b). -/
-- "A person not in possession of an instrument is entitled to enforce the instrument if
-- (1) the person was in possession of the instrument and entitled to enforce it when loss of
-- possession occurred, (2) the loss of possession was not the result of a transfer by the
-- person or a lawful seizure, and (3) the person cannot reasonably obtain possession of the
-- instrument because the instrument was destroyed, its whereabouts cannot be determined, or
-- it is in the wrongful possession of an unknown person or a person that cannot be found or
-- is not amenable to service of process."
-- (2): "not the result of a transfer or a lawful seizure" = neither happened.
-- (3): any one of the three causes suffices; the "cannot reasonably obtain" part is taken as
-- implied by them (the header has no separate fact for it).
def entitledToEnforce (c : Case) : Bool :=
  c.notInPossession && c.wasEntitledWhenLost &&
  !c.lossByTransfer && !c.lossByLawfulSeizure &&
  (c.destroyed || c.whereaboutsUnknown || c.wrongfulPossessionUnreachable)

/-- Whether the court may enter judgment for the claimant: entitled under (a), proof made under (b), and adequate protection found (P02-P04). Does NOT cover Section 3308 defenses. -/
-- "A person seeking enforcement of an instrument under subdivision (a) shall prove the terms
-- of the instrument and the person's right to enforce the instrument." "The court may not
-- enter judgment in favor of the person seeking enforcement unless it finds that the person
-- required to pay the instrument is adequately protected against loss ..."
-- "Adequate protection may be provided by any reasonable means." (the fact is already a finding)
def judgmentAllowed (c : Case) : Bool :=
  entitledToEnforce c && c.provedTermsAndRight && c.adequatelyProtected

def okCase : Case :=
  { wasEntitledWhenLost := true, destroyed := true, provedTermsAndRight := true,
    adequatelyProtected := true }

#guard entitledToEnforce okCase == true
#guard judgmentAllowed okCase == true
#guard judgmentAllowed { okCase with adequatelyProtected := false } == false
#guard judgmentAllowed { okCase with provedTermsAndRight := false } == false
#guard entitledToEnforce { okCase with lossByTransfer := true } == false
#guard entitledToEnforce { okCase with lossByLawfulSeizure := true } == false
#guard entitledToEnforce { okCase with notInPossession := false } == false
#guard entitledToEnforce { okCase with wasEntitledWhenLost := false } == false
#guard entitledToEnforce { okCase with destroyed := false } == false
#guard entitledToEnforce { okCase with destroyed := false, whereaboutsUnknown := true } == true
#guard entitledToEnforce { okCase with destroyed := false, wrongfulPossessionUnreachable := true } == true
#guard judgmentAllowed { okCase with lossByTransfer := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- destroyed, was entitled (P01): all three conditions of (a) met via destruction
#guard (entitledToEnforce {wasEntitledWhenLost := true, destroyed := true} == true)

-- whereabouts unknown (P01): whereabouts cannot be determined
#guard (entitledToEnforce {wasEntitledWhenLost := true, whereaboutsUnknown := true} == true)

-- wrongful possession of unreachable person (P01): third alternative of (3)
#guard (entitledToEnforce {wasEntitledWhenLost := true, wrongfulPossessionUnreachable := true} == true)

-- no reason it cannot be obtained (P01): condition (3) not met
#guard (entitledToEnforce {wasEntitledWhenLost := true} == false)

-- not entitled when lost (P01): condition (1) not met
#guard (entitledToEnforce {wasEntitledWhenLost := false, destroyed := true} == false)

-- loss by transfer (P01): condition (2): loss was by transfer
#guard (entitledToEnforce {wasEntitledWhenLost := true, destroyed := true, lossByTransfer := true} == false)

-- loss by lawful seizure (P01): condition (2): loss was by lawful seizure
#guard (entitledToEnforce {wasEntitledWhenLost := true, whereaboutsUnknown := true, lossByLawfulSeizure := true} == false)

-- claimant is in possession (P01): (a) covers only a person not in possession
#guard (entitledToEnforce {notInPossession := false, wasEntitledWhenLost := true, destroyed := true} == false)

-- entitled without proof still entitled under (a) (P01 P02): (a) entitlement does not depend on (b) proof
#guard (entitledToEnforce {wasEntitledWhenLost := true, destroyed := true, provedTermsAndRight := false, adequatelyProtected := false} == true)

-- judgment: all met (P01 P02 P04): entitled, proof made, protection found
#guard (judgmentAllowed {wasEntitledWhenLost := true, destroyed := true, provedTermsAndRight := true, adequatelyProtected := true} == true)

-- judgment: no proof (P02): must prove terms and right
#guard (judgmentAllowed {wasEntitledWhenLost := true, destroyed := true, provedTermsAndRight := false, adequatelyProtected := true} == false)

-- judgment: no adequate protection (P04): court may not enter judgment without finding adequate protection
#guard (judgmentAllowed {wasEntitledWhenLost := true, destroyed := true, provedTermsAndRight := true, adequatelyProtected := false} == false)

-- judgment: proof and protection but loss by transfer (P01 P02 P04): not entitled under (a)
#guard (judgmentAllowed {wasEntitledWhenLost := true, destroyed := true, lossByTransfer := true, provedTermsAndRight := true, adequatelyProtected := true} == false)

-- judgment: not entitled when lost (P01 P04): condition (1) fails
#guard (judgmentAllowed {wasEntitledWhenLost := false, whereaboutsUnknown := true, provedTermsAndRight := true, adequatelyProtected := true} == false)

end CaliforniaLaw.COM.S3309
