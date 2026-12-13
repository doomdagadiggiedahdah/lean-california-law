/-!
# Code of Civil Procedure § 405.6

Status: **passed**

## The law

Stats. 1992, Ch. 883, Sec. 2 (AB 3620, 1991-92 session). In force from 1993-01-01.

**P01** In an action by a public agency in eminent domain pursuant to Title 7 (commencing with Section 1230.010) of Part 3, the issuance, service, and recordation of a notice of pendency of action shall be governed by Section 1250.150 and shall not be subject to Chapter 2 (commencing with Section 405.20).
-/

/-!
## Points a checker marked as unclear or missing

- Issuance, service and recordation are not modeled separately; the one output covers all three, as P01 does.
-/

namespace CaliforniaLaw.CCP.S405_6

/-- Facts about a notice of pendency of action (P01). -/
structure Case where
  /-- Whether the action is brought by a public agency (P01). -/
  byPublicAgency : Bool := false
  /-- Whether the action is in eminent domain under Title 7 (commencing with Section 1230.010) of Part 3 (P01). -/
  isEminentDomainAction : Bool := false
  deriving DecidableEq, Repr

/-- Whether issuance, service and recordation of the notice of pendency is governed by Section 1250.150 and not subject to Chapter 2 (Section 405.20 ff.). True means Section 1250.150 governs and Chapter 2 does not apply; false means this section does not so provide. Does not say what Section 1250.150 requires. -/
-- "In an action by a public agency in eminent domain pursuant to Title 7 ... the issuance,
-- service, and recordation of a notice of pendency of action shall be governed by Section
-- 1250.150 and shall not be subject to Chapter 2 (commencing with Section 405.20)."
def governedBy1250_150 (c : Case) : Bool :=
  c.byPublicAgency && c.isEminentDomainAction

#guard governedBy1250_150 { byPublicAgency := true, isEminentDomainAction := true } = true
#guard governedBy1250_150 { byPublicAgency := true, isEminentDomainAction := false } = false
#guard governedBy1250_150 { byPublicAgency := false, isEminentDomainAction := true } = false
#guard governedBy1250_150 { } = false
#guard governedBy1250_150 { byPublicAgency := false, isEminentDomainAction := false } = false
#guard governedBy1250_150 { isEminentDomainAction := true, byPublicAgency := true } = true
#guard (!governedBy1250_150 { byPublicAgency := true }) = true
#guard (!governedBy1250_150 { isEminentDomainAction := true }) = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- public agency eminent domain (P01): Section 1250.150 governs, not Chapter 2
#guard (governedBy1250_150 {byPublicAgency := true, isEminentDomainAction := true} == true)

-- public agency, not eminent domain (P01): only eminent domain actions
#guard (governedBy1250_150 {byPublicAgency := true, isEminentDomainAction := false} == false)

-- private party eminent domain (P01): only actions by a public agency
#guard (governedBy1250_150 {byPublicAgency := false, isEminentDomainAction := true} == false)

-- neither (P01): neither condition
#guard (governedBy1250_150 {byPublicAgency := false, isEminentDomainAction := false} == false)

-- defaults (P01): defaults are both false
#guard (governedBy1250_150 {} == false)

-- only agency set (P01): not eminent domain
#guard (governedBy1250_150 {byPublicAgency := true} == false)

-- only eminent domain set (P01): not a public agency
#guard (governedBy1250_150 {isEminentDomainAction := true} == false)

-- both via decide (P01): both conditions met
#guard (decide (governedBy1250_150 {byPublicAgency := true, isEminentDomainAction := true} = true))

-- agency only via decide (P01): eminent domain required
#guard (decide (governedBy1250_150 {byPublicAgency := true, isEminentDomainAction := false} = false))

-- private eminent domain via decide (P01): public agency required
#guard (decide (governedBy1250_150 {byPublicAgency := false, isEminentDomainAction := true} = false))

-- both differs from agency only (P01): eminent domain flag matters
#guard (governedBy1250_150 {byPublicAgency := true, isEminentDomainAction := true} != governedBy1250_150 {byPublicAgency := true})

-- both differs from eminent domain only (P01): public agency flag matters
#guard (governedBy1250_150 {byPublicAgency := true, isEminentDomainAction := true} != governedBy1250_150 {isEminentDomainAction := true})

end CaliforniaLaw.CCP.S405_6
