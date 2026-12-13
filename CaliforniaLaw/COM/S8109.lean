/-!
# Commercial Code § 8109

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) A person who originates an entitlement order to a securities intermediary warrants all of the following to the securities intermediary:

**P02** (1) The entitlement order is made by an appropriate person, or if the entitlement order is by an agent, the agent has actual authority to act on behalf of the appropriate person.

**P03** (2) There is no adverse claim to the security entitlement.

**P04** (b) A person who delivers a security certificate to a securities intermediary for credit to a securities account or originates an instruction with respect to an uncertificated security directing that the uncertificated security be credited to a securities account makes to the securities intermediary the warranties specified in subdivision (a) or (b) of Section 8108.

**P05** (c) If a securities intermediary delivers a security certificate to its entitlement holder or causes its entitlement
holder to be registered as the owner of an uncertificated security, the securities intermediary makes to the entitlement holder the warranties specified in subdivision (a) or (b) of Section 8108.
-/

/-!
## Choices made where the text is open

- Subdivisions (b) and (c) incorporate "subdivision (a) or (b) of Section 8108". Which applies to which act, and whether both apply, is decided under Section 8108; I took the header's single fact as the answer.
- For entitlement orders I assumed the agent-authority warranty applies only when the order is by an agent, and that adverse claims and non-appropriate persons also breach.
- An entitlement order by an agent who has actual authority from a principal who is not an appropriate person: the header splits these into two flags, and P02 speaks of authority "on behalf of the appropriate person".
- An adverse claim in a P04/P05 act: whether it bears on breach depends on the content of Section 8108, which is not in this section.
-/

/-!
## Points a checker marked as unclear or missing

- the code does not record who receives each warranty (the intermediary in P01/P04, the entitlement holder in P05). This does not change whether a warranty is breached.
-/

namespace CaliforniaLaw.COM.S8109

/-- Which act the person did (P01, P04, P05). -/
inductive Act where
  /-- Originated an entitlement order to a securities intermediary (P01). -/
  | originatedEntitlementOrder
  /-- Delivered a security certificate to a securities intermediary for credit to a securities account, or originated an instruction directing that an uncertificated security be credited to a securities account (P04). -/
  | deliveredOrInstructedCredit
  /-- A securities intermediary delivered a certificate to its entitlement holder or caused the holder to be registered as owner of an uncertificated security (P05). -/
  | intermediaryDeliveredToHolder
  deriving DecidableEq, Repr

/-- Facts about one act and the warranties it carries. -/
structure Case where
  /-- The act done. -/
  act : Act := Act.originatedEntitlementOrder
  /-- Entitlement order case (P02): the order is by an agent rather than made directly by the appropriate person. -/
  orderByAgent : Bool := false
  /-- Entitlement order case (P02): the order is made by an appropriate person (when not by an agent), or the person the agent acts for is an appropriate person. -/
  madeByAppropriatePerson : Bool := true
  /-- Entitlement order case (P02): if by an agent, the agent has actual authority to act for the appropriate person. Ignored when not by an agent. -/
  agentHasActualAuthority : Bool := true
  /-- Entitlement order case (P03): there is an adverse claim to the security entitlement. -/
  adverseClaimExists : Bool := false
  /-- Other two acts (P04, P05): every warranty in subdivision (a) or (b) of Section 8108, which this section incorporates, is true. Decided under Section 8108, not here. -/
  section8108WarrantiesTrue : Bool := true
  deriving DecidableEq, Repr

/- "(1) The entitlement order is made by an appropriate person, or if the entitlement order is by
   an agent, the agent has actual authority to act on behalf of the appropriate person.
   (2) There is no adverse claim to the security entitlement."
   Warranty (1) fails if the person is not appropriate, or (agent case) the agent lacks authority. -/
def entitlementOrderBreached (c : Case) : Bool :=
  !c.madeByAppropriatePerson || (c.orderByAgent && !c.agentHasActualAuthority) || c.adverseClaimExists

/-- True if at least one warranty made by the act is untrue (so the warranty is breached). For an entitlement order: not made by an appropriate person, an agent without actual authority, or an adverse claim exists (P02, P03). For the other acts: a Section 8108 warranty is untrue (P04, P05). Does NOT cover remedies or damages. -/
/- "(a) A person who originates an entitlement order ... warrants all of the following ...
   (b) A person who delivers a security certificate ... makes to the securities intermediary the
   warranties specified in subdivision (a) or (b) of Section 8108.
   (c) If a securities intermediary delivers a security certificate to its entitlement holder ...
   the securities intermediary makes to the entitlement holder the warranties specified in
   subdivision (a) or (b) of Section 8108." -/
def warrantyBreached (c : Case) : Bool :=
  match c.act with
  | Act.originatedEntitlementOrder => entitlementOrderBreached c
  | Act.deliveredOrInstructedCredit => !c.section8108WarrantiesTrue
  | Act.intermediaryDeliveredToHolder => !c.section8108WarrantiesTrue

#guard warrantyBreached {} = false
#guard warrantyBreached { adverseClaimExists := true } = true
#guard warrantyBreached { madeByAppropriatePerson := false } = true
#guard warrantyBreached { orderByAgent := true } = false
#guard warrantyBreached { orderByAgent := true, agentHasActualAuthority := false } = true
#guard warrantyBreached { orderByAgent := false, agentHasActualAuthority := false } = false
#guard warrantyBreached { orderByAgent := true, madeByAppropriatePerson := false } = true
#guard warrantyBreached { act := Act.deliveredOrInstructedCredit } = false
#guard warrantyBreached { act := Act.deliveredOrInstructedCredit, section8108WarrantiesTrue := false } = true
#guard warrantyBreached { act := Act.intermediaryDeliveredToHolder, section8108WarrantiesTrue := false } = true
#guard warrantyBreached { act := Act.intermediaryDeliveredToHolder, adverseClaimExists := true } = false
#guard warrantyBreached { act := Act.deliveredOrInstructedCredit, adverseClaimExists := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- entitlement order, all good (P01 P02 P03): appropriate person, no adverse claim
#guard (warrantyBreached {act := Act.originatedEntitlementOrder} == false)

-- entitlement order, not appropriate person (P02): (a)(1) breached
#guard (warrantyBreached {act := Act.originatedEntitlementOrder, madeByAppropriatePerson := false} == true)

-- entitlement order, adverse claim (P03): (a)(2) breached
#guard (warrantyBreached {act := Act.originatedEntitlementOrder, adverseClaimExists := true} == true)

-- entitlement order by agent with authority (P02): agent has actual authority
#guard (warrantyBreached {act := Act.originatedEntitlementOrder, orderByAgent := true, agentHasActualAuthority := true} == false)

-- entitlement order by agent without authority (P02): agent lacks actual authority
#guard (warrantyBreached {act := Act.originatedEntitlementOrder, orderByAgent := true, agentHasActualAuthority := false} == true)

-- not by agent, authority flag false ignored (P02): authority only matters for agent orders
#guard (warrantyBreached {act := Act.originatedEntitlementOrder, orderByAgent := false, agentHasActualAuthority := false} == false)

-- agent with authority but adverse claim (P02 P03): adverse claim warranty breached
#guard (warrantyBreached {act := Act.originatedEntitlementOrder, orderByAgent := true, agentHasActualAuthority := true, adverseClaimExists := true} == true)

-- entitlement order, 8108 flag false irrelevant (P01): (a) warranties are only P02 and P03
#guard (warrantyBreached {act := Act.originatedEntitlementOrder, section8108WarrantiesTrue := false} == false)

-- delivered certificate, 8108 warranties true (P04): 8108 warranties hold
#guard (warrantyBreached {act := Act.deliveredOrInstructedCredit} == false)

-- delivered certificate, 8108 warranty untrue (P04): 8108 warranty breached
#guard (warrantyBreached {act := Act.deliveredOrInstructedCredit, section8108WarrantiesTrue := false} == true)

-- delivered certificate, not-appropriate flag irrelevant (P04): P02 applies only to entitlement orders
#guard (warrantyBreached {act := Act.deliveredOrInstructedCredit, madeByAppropriatePerson := false, section8108WarrantiesTrue := true} == false)

-- intermediary delivered, 8108 true (P05): 8108 warranties hold
#guard (warrantyBreached {act := Act.intermediaryDeliveredToHolder} == false)

-- intermediary delivered, 8108 untrue (P05): 8108 warranty breached
#guard (warrantyBreached {act := Act.intermediaryDeliveredToHolder, section8108WarrantiesTrue := false} == true)

-- intermediary delivered, agent flags irrelevant (P05): agent warranty only for entitlement orders
#guard (warrantyBreached {act := Act.intermediaryDeliveredToHolder, orderByAgent := true, agentHasActualAuthority := false} == false)

end CaliforniaLaw.COM.S8109
