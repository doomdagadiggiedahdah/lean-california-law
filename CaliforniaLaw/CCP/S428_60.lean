/-!
# Code of Civil Procedure § 428.60

Status: **passed**

## The law

Stats. 1974, Ch. 429. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** A cross-complaint shall be served on each of the parties in an action in the following manner:

**P02** (1) If a party has not appeared in the action, a summons upon the cross-complaint shall be issued and served upon him in the same manner as upon commencement of an original action.

**P03** (2) If a party has appeared in the action, the cross-complaint shall be served upon his attorney, or upon the party if he has appeared without an attorney, in the manner provided for service of summons or in the manner provided by Chapter 5 (commencing with Section 1010)
of Title 14 of Part 2 of this code.
-/

/-!
## Choices made where the text is open

- P03 allows service "in the manner provided for service of summons or ... Chapter 5": which one is used is not modelled; only the recipient (attorney or party) is.
- The header has no field for a party who has appeared through an attorney that is later substituted or withdrawn; the flags are taken as given.
- Section effective date is not exactly known (between 1974-01-01 and 1976-01-01); no date logic is used.
-/

/-!
## Points a checker marked as unclear or missing

- for appeared parties, the allowed manners (service-of-summons manner or Chapter 5 / Section 1010 et seq.) are not modeled, and neither is the requirement that a summons be issued and served as on an original action; the code only says whom to serve.
-/

namespace CaliforniaLaw.CCP.S428_60

/-- How a cross-complaint must be served on a party. -/
inductive ServiceMethod where
  /-- A summons on the cross-complaint is issued and served as on commencement of an original action (P02). -/
  | summons
  /-- Served on the party's attorney, by service of summons or by Chapter 5 (Sec. 1010) methods (P03). -/
  | onAttorney
  /-- Served on the party directly, by service of summons or by Chapter 5 methods (P03). -/
  | onPartyDirectly
  deriving DecidableEq, Repr

/-- One party in the action on whom a cross-complaint is to be served. -/
structure Case where
  /-- The party has appeared in the action (P02, P03). -/
  hasAppeared : Bool := false
  /-- The party appeared through an attorney (P03). -/
  appearedWithAttorney : Bool := false
  deriving DecidableEq, Repr

/-- Whom and how the cross-complaint is served on this party (P02, P03). Does NOT cover which of the allowed manners of service (summons or Chapter 5) is used. -/
-- P02: "If a party has not appeared in the action, a summons upon the cross-complaint shall be issued and served upon him"
-- P03: "If a party has appeared in the action, the cross-complaint shall be served upon his attorney, or upon the party if he has appeared without an attorney"
def serviceMethod (c : Case) : ServiceMethod :=
  if c.hasAppeared then
    if c.appearedWithAttorney then ServiceMethod.onAttorney else ServiceMethod.onPartyDirectly
  else ServiceMethod.summons

#guard serviceMethod {} == ServiceMethod.summons
#guard serviceMethod { hasAppeared := true } == ServiceMethod.onPartyDirectly
#guard serviceMethod { hasAppeared := true, appearedWithAttorney := true } == ServiceMethod.onAttorney
#guard serviceMethod { appearedWithAttorney := true } == ServiceMethod.summons
#guard serviceMethod { hasAppeared := false, appearedWithAttorney := false } == ServiceMethod.summons
#guard serviceMethod { hasAppeared := true, appearedWithAttorney := false } != ServiceMethod.onAttorney
#guard serviceMethod { hasAppeared := true, appearedWithAttorney := true } != ServiceMethod.summons
#guard serviceMethod { hasAppeared := true, appearedWithAttorney := true } != ServiceMethod.onPartyDirectly

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not appeared (P02): summons issued and served
#guard (serviceMethod {hasAppeared := false} == ServiceMethod.summons)

-- defaults (P02): not appeared
#guard (serviceMethod {} == ServiceMethod.summons)

-- not appeared, attorney flag set (P02): has not appeared
#guard (serviceMethod {hasAppeared := false, appearedWithAttorney := true} == ServiceMethod.summons)

-- appeared with attorney (P03): served on attorney
#guard (serviceMethod {hasAppeared := true, appearedWithAttorney := true} == ServiceMethod.onAttorney)

-- appeared without attorney (P03): served on party
#guard (serviceMethod {hasAppeared := true, appearedWithAttorney := false} == ServiceMethod.onPartyDirectly)

-- appeared only (P03): no attorney
#guard (serviceMethod {hasAppeared := true} == ServiceMethod.onPartyDirectly)

-- appeared with attorney not direct (P03): served on attorney, not party
#guard (serviceMethod {hasAppeared := true, appearedWithAttorney := true} != ServiceMethod.onPartyDirectly)

-- appeared with attorney not summons (P03): appeared
#guard (serviceMethod {hasAppeared := true, appearedWithAttorney := true} != ServiceMethod.summons)

-- appeared pro se not summons (P03): appeared
#guard (serviceMethod {hasAppeared := true, appearedWithAttorney := false} != ServiceMethod.summons)

-- not appeared not attorney (P02): not appeared
#guard (serviceMethod {hasAppeared := false, appearedWithAttorney := true} != ServiceMethod.onAttorney)

-- not appeared not direct (P02): not appeared
#guard (serviceMethod {hasAppeared := false} != ServiceMethod.onPartyDirectly)

-- decide form attorney (P03): served on attorney
#guard (decide (serviceMethod {hasAppeared := true, appearedWithAttorney := true} = ServiceMethod.onAttorney))

end CaliforniaLaw.CCP.S428_60
