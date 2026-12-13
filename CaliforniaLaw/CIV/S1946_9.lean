/-!
# Civil Code § 1946.9

Status: **passed**

## The law

Stats. 2024, Ch. 75, Sec. 4 (SB 1051, 2023-24 session). In force from 2025-01-01.

**P01** (a) For the purposes of tenant screening, a landlord or a landlord’s agent shall not make an adverse action based on any of the following:

**P02** (1) An allegation that the prospective tenant breached a lease or rental agreement if the alleged breach stemmed from an act of abuse or violence against a tenant, a tenant’s immediate family member, or a tenant’s household member, and the prospective tenant is not alleged to have committed the abuse or violence.

**P03** The landlord shall accept any form of documentation evidencing abuse or violence against the tenant, the tenant’s immediate family member, or the tenant’s household member, as provided by subdivision (d) of Section 1941.5, as sufficient for the purposes of this paragraph.

**P04** (2) The prospective tenant having previously requested to have their locks changed pursuant to Section 1941.5 or 1941.6, regardless of whether the request was granted.

**P05** (3) The prospective tenant, or an immediate family member or household member of the prospective tenant, having been a victim of abuse or violence.

**P06** A landlord or the landlord’s agent may request that a prospective tenant provide documentation described in subdivision (d) of Section 1941.5 to establish if a prospective tenant, or an immediate family member or household member of the prospective member, has been a victim of abuse or violence for the purposes of this paragraph.

**P07** If the prospective tenant provides documentation described in subdivision (d) of Section 1941.5, the landlord shall accept the documentation as sufficient to establish that a prospective tenant, or an immediate family member or household member of
the prospective member, has been a victim of abuse or violence for the purposes of this paragraph.

**P08** (4) The prospective tenant, or a guest of the prospective tenant, having previously summoned law enforcement assistance or emergency assistance, as, or on behalf of a victim of abuse, a victim of crime, or an individual in an emergency, as provided in Section 1946.8.

**P09** (b) A landlord or agent of a landlord who violates this section shall be liable to the prospective or current tenant in a civil action for both of the following:

**P10** (1) The actual damages sustained by the prospective or current tenant.

**P11** (2) Statutory damages of not less than one hundred dollars ($100) and not more than five thousand dollars ($5,000).

**P12** (c) The remedies provided by this section shall be in addition to any other remedy provided by law.

**P13** (d) For the purposes of this section, the following definitions apply:

**P14** (1) “Abuse or violence” has the same meaning as defined in paragraph (1) of subdivision (a) of Section 1161.3 of the Code of Civil Procedure.

**P15** (2) “Adverse action” means either of the following:

**P16** (A) Denial of a prospective tenant’s rental application.

**P17** (B) Approval of a prospective tenant’s rental application, subject to terms or conditions different and less favorable to the prospective tenant than those included in any written notice, statement, or advertisement
for the rental unit, including written communication sent directly from the landlord or landlord’s agent to a prospective tenant.

**P18** (3) “Household member” has the same meaning as defined in paragraph (1) of subdivision (h) of Section 1946.7.

**P19** (4) “Immediate family member” has the same meaning as defined in paragraph (3) of subdivision (h) of Section 1946.7.

**P20** (5) “Tenant” means tenant, subtenant, lessee, or sublessee.

**P21** (6) “Tenant screening” means any process used by a landlord or landlord’s agent to evaluate the fitness of a prospective tenant.
-/

/-!
## Choices made where the text is open

- "Based on": how much must the prohibited ground drive the adverse action (sole reason, a motivating factor)? Modelled as the header's boolean being true.
- Documentation under 1941.5(d) (P03, P07) must be accepted as sufficient. The header has no fact that this can change, so it does not alter the result. A person should decide whether refusing to accept it should be its own violation.
- Header fact possibly missing: whether the alleged breach/victim facts were established, or only alleged; the header treats them as given.
- Statutory damages are given as a range (min 10000 cents, max 500000 cents); the court sets the amount inside the range.
- Whether an adverse action based on victim status is a violation when the applicant provided no documentation (P06-P07 let the landlord request it); left out.
-/

/-!
## Points a checker marked as unclear or missing

- The documentation rules in P03, P06 and P07 (accepting section 1941.5(d) documentation as sufficient proof) concern proof and do not change the boolean outcome.
-/

namespace CaliforniaLaw.CIV.S1946_9

/-- What the landlord did with the rental application (P15-P17). -/
inductive Action where
  /-- No adverse action: approved on terms no less favorable than those advertised or put in writing, or no decision yet. -/
  | none
  /-- Denial of the rental application (P16). -/
  | denial
  /-- Approval on terms or conditions different and less favorable than those in any written notice, statement, advertisement or written communication from the landlord or agent (P17). -/
  | lessFavorableApproval
  deriving DecidableEq, Repr

/-- Facts about one prospective tenant's application. -/
structure Case where
  /-- The landlord's step was part of a process used to evaluate the fitness of a prospective tenant (P21). -/
  isTenantScreening : Bool := true
  /-- The action the landlord or agent took (P15-P17). -/
  action : Action := Action.none
  /-- The action was based on an allegation that the prospective tenant breached a lease or rental agreement (P02). -/
  basedOnAllegedLeaseBreach : Bool := false
  /-- The alleged breach stemmed from an act of abuse or violence (as defined in CCP 1161.3(a)(1)) against a tenant, tenant's immediate family member, or household member (P02). -/
  breachStemmedFromAbuseOrViolence : Bool := false
  /-- The prospective tenant is alleged to have committed that abuse or violence (P02). -/
  prospectiveTenantAllegedPerpetrator : Bool := false
  /-- The action was based on the prospective tenant having previously requested a lock change under Section 1941.5 or 1941.6, whether or not granted (P04). -/
  basedOnLockChangeRequest : Bool := false
  /-- The action was based on the prospective tenant, or an immediate family member or household member, having been a victim of abuse or violence (P05). -/
  basedOnVictimStatus : Bool := false
  /-- The action was based on the prospective tenant or a guest having previously summoned law enforcement or emergency assistance as or for a victim of abuse, victim of crime, or person in an emergency, per Section 1946.8 (P08). -/
  basedOnSummoningAssistance : Bool := false
  /-- Whether the landlord is liable to the applicant for actual damages is separate; this field is true if the applicant provided documentation under 1941.5(d) (accepted as sufficient, P03, P07). -/
  providedDocumentation : Bool := false
  deriving DecidableEq, Repr

/-- Whether the landlord or agent violated this section (adverse action based on one of the four prohibited grounds in (a), P01-P08). Does NOT cover amount of damages or other remedies. -/
-- P01: "For the purposes of tenant screening, a landlord or a landlord's agent shall not make an
-- adverse action based on any of the following:"
-- P02: "(1) An allegation that the prospective tenant breached a lease ... if the alleged breach
-- stemmed from an act of abuse or violence ... and the prospective tenant is not alleged to have
-- committed the abuse or violence."
-- P04: "(2) ... previously requested to have their locks changed ..., regardless of whether the
-- request was granted."
-- P05: "(3) ... having been a victim of abuse or violence."
-- P08: "(4) ... having previously summoned law enforcement assistance or emergency assistance".
-- P15-P17: adverse action is a denial, or an approval on less favorable terms.
-- P21: tenant screening is any process to evaluate fitness of a prospective tenant.
-- Documentation (P03, P07) is accepted as sufficient proof; it does not change the result here.
def violatesSection (c : Case) : Bool :=
  c.isTenantScreening &&
    (match c.action with
     | Action.none => false
     | Action.denial => true
     | Action.lessFavorableApproval => true) &&
    ((c.basedOnAllegedLeaseBreach && c.breachStemmedFromAbuseOrViolence &&
        !c.prospectiveTenantAllegedPerpetrator) ||
      c.basedOnLockChangeRequest || c.basedOnVictimStatus || c.basedOnSummoningAssistance)

/-- Minimum statutory damages in cents the tenant can recover if there is a violation (P11); 0 if there is no violation. Does NOT include actual damages (P10). -/
-- P11: "Statutory damages of not less than one hundred dollars ($100)" = 10000 cents.
def minStatutoryDamagesCents (c : Case) : Nat :=
  if violatesSection c then 10000 else 0

/-- Maximum statutory damages in cents the tenant can recover if there is a violation (P11); 0 if there is no violation. Does NOT include actual damages (P10). -/
-- P11: "not more than five thousand dollars ($5,000)" = 500000 cents.
def maxStatutoryDamagesCents (c : Case) : Nat :=
  if violatesSection c then 500000 else 0

#guard (violatesSection { action := Action.denial, basedOnVictimStatus := true }) == true
#guard (violatesSection { action := Action.lessFavorableApproval, basedOnLockChangeRequest := true }) == true
#guard (violatesSection { action := Action.none, basedOnVictimStatus := true }) == false
#guard (violatesSection { action := Action.denial }) == false
#guard (violatesSection { action := Action.denial, basedOnSummoningAssistance := true, isTenantScreening := false }) == false
#guard (violatesSection { action := Action.denial, basedOnAllegedLeaseBreach := true, breachStemmedFromAbuseOrViolence := true }) == true
#guard (violatesSection { action := Action.denial, basedOnAllegedLeaseBreach := true, breachStemmedFromAbuseOrViolence := true, prospectiveTenantAllegedPerpetrator := true }) == false
#guard (violatesSection { action := Action.denial, basedOnAllegedLeaseBreach := true }) == false
#guard (minStatutoryDamagesCents { action := Action.denial, basedOnVictimStatus := true }) == 10000
#guard (maxStatutoryDamagesCents { action := Action.denial, basedOnVictimStatus := true }) == 500000
#guard (maxStatutoryDamagesCents {}) == 0
#guard (minStatutoryDamagesCents {}) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- denial for lock change request (P01 P04 P16): prohibited ground, denial
#guard (violatesSection {action := Action.denial, basedOnLockChangeRequest := true} == true)

-- less favorable approval for lock change (P04 P17): less favorable approval is adverse action
#guard (violatesSection {action := Action.lessFavorableApproval, basedOnLockChangeRequest := true} == true)

-- no adverse action (P01 P15): no adverse action
#guard (violatesSection {action := Action.none, basedOnLockChangeRequest := true} == false)

-- denial for victim status (P05 P07): victim of abuse or violence
#guard (violatesSection {action := Action.denial, basedOnVictimStatus := true, providedDocumentation := true} == true)

-- denial for summoning assistance (P08): previously summoned assistance
#guard (violatesSection {action := Action.denial, basedOnSummoningAssistance := true} == true)

-- denial for breach stemming from abuse (P02): breach stemmed from abuse against tenant
#guard (violatesSection {action := Action.denial, basedOnAllegedLeaseBreach := true, breachStemmedFromAbuseOrViolence := true, prospectiveTenantAllegedPerpetrator := false} == true)

-- breach where applicant alleged perpetrator (P02): applicant alleged to have committed the abuse
#guard (violatesSection {action := Action.denial, basedOnAllegedLeaseBreach := true, breachStemmedFromAbuseOrViolence := true, prospectiveTenantAllegedPerpetrator := true} == false)

-- ordinary breach (P02): breach not from abuse
#guard (violatesSection {action := Action.denial, basedOnAllegedLeaseBreach := true, breachStemmedFromAbuseOrViolence := false} == false)

-- denial on no prohibited ground (P01): no prohibited basis
#guard (violatesSection {action := Action.denial} == false)

-- not tenant screening (P01 P21): applies for purposes of tenant screening
#guard (violatesSection {isTenantScreening := false, action := Action.denial, basedOnLockChangeRequest := true} == false)

-- less favorable approval for summoning by guest (P08 P17): prohibited ground with adverse action
#guard (violatesSection {action := Action.lessFavorableApproval, basedOnSummoningAssistance := true} == true)

-- min damages on violation (P11): not less than $100
#guard (minStatutoryDamagesCents {action := Action.denial, basedOnLockChangeRequest := true} == 10000)

-- max damages on violation (P11): not more than $5,000
#guard (maxStatutoryDamagesCents {action := Action.denial, basedOnLockChangeRequest := true} == 500000)

-- min damages no violation (P09 P11): no violation
#guard (minStatutoryDamagesCents {action := Action.none, basedOnLockChangeRequest := true} == 0)

-- max damages no violation (P09 P11): no violation
#guard (maxStatutoryDamagesCents {action := Action.denial} == 0)

-- damages for less favorable approval (P11 P17): violation range $100-$5,000
#guard (minStatutoryDamagesCents {action := Action.lessFavorableApproval, basedOnVictimStatus := true, providedDocumentation := true} == 10000 && maxStatutoryDamagesCents {action := Action.lessFavorableApproval, basedOnVictimStatus := true, providedDocumentation := true} == 500000)

end CaliforniaLaw.CIV.S1946_9
