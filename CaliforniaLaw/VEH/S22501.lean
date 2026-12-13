/-!
# Vehicle Code § 22501

Status: **passed**

## The law

Stats. 1980, Ch. 158, Sec. 1. In force from 1980-06-11.

**P01** No ordinance enacted by local authorities pursuant to subdivisions (e) and (k) of Section 22500 or Section 22507.2 shall become effective as to any state highway without prior submission to and approval by the Department of Transportation in the same manner as required by Section 21104.

**P02** Nothing contained in this section and Section 22500 shall be construed as authorizing local authorities to enact legislation which is contrary to the provisions of Sections 22512 and 25301.
-/

/-!
## Choices made where the text is open

- P01 says "subdivisions (e) and (k)"; I read it as either one (or). Please confirm.
- P01 requires "prior" submission and approval; the header has only one approval flag, so timing is not checked.
-/

/-!
## Points a checker marked as unclear or missing

- '(e) and (k)' is read as either subdivision triggering P01. That is the sensible reading.
- P02 (no authority for ordinances contrary to Sections 22512 and 25301) is not modelled. An approved ordinance that conflicts with those sections would still get 1, but the docstring openly excludes P02.
- the timing of the 'prior submission' is folded into approvedByCaltrans. Approval given only after the ordinance was enacted cannot be expressed.
-/

namespace CaliforniaLaw.VEH.S22501

/-- Authority under which a local ordinance was enacted (P01). -/
inductive Authority where
  /-- Section 22500 subdivision (e). -/
  | s22500e
  /-- Section 22500 subdivision (k). -/
  | s22500k
  /-- Section 22507.2. -/
  | s22507_2
  /-- Any other authority. -/
  | other
  deriving DecidableEq, Repr

/-- One local ordinance (VEH 22501). -/
structure Case where
  /-- Authority under which the ordinance was enacted (P01). -/
  authority : Authority := Authority.other
  /-- The ordinance applies to a state highway (P01). -/
  appliesToStateHighway : Bool := false
  /-- The ordinance was submitted to and approved by the Department of Transportation in the same
  manner as required by Section 21104 (P01). -/
  approvedByCaltrans : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the ordinance may become effective as to the state highway as far as this section is
concerned, 0 if this section blocks it. Does NOT cover the validity of the ordinance under Sections
22512 and 25301 (P02). -/
-- P01: "No ordinance enacted by local authorities pursuant to subdivisions (e) and (k) of Section
-- 22500 or Section 22507.2 shall become effective as to any state highway without prior submission
-- to and approval by the Department of Transportation in the same manner as required by Section 21104."
-- Reading: "(e) and (k)" is taken as "(e) or (k)" (either subdivision triggers it).
-- Prior submission timing is not modelled; approvedByCaltrans covers it.
def effectiveOnStateHighway (c : Case) : Nat :=
  let covered := c.authority == Authority.s22500e || c.authority == Authority.s22500k
    || c.authority == Authority.s22507_2
  if covered && c.appliesToStateHighway && !c.approvedByCaltrans then 0 else 1

#guard effectiveOnStateHighway { authority := Authority.s22500e, appliesToStateHighway := true } = 0
#guard effectiveOnStateHighway { authority := Authority.s22500k, appliesToStateHighway := true } = 0
#guard effectiveOnStateHighway { authority := Authority.s22507_2, appliesToStateHighway := true } = 0
#guard effectiveOnStateHighway { authority := Authority.s22500e, appliesToStateHighway := true, approvedByCaltrans := true } = 1
#guard effectiveOnStateHighway { authority := Authority.s22500e, appliesToStateHighway := false } = 1
#guard effectiveOnStateHighway { authority := Authority.other, appliesToStateHighway := true } = 1
#guard effectiveOnStateHighway { authority := Authority.s22507_2, appliesToStateHighway := false, approvedByCaltrans := true } = 1
#guard effectiveOnStateHighway {} = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 22500(e), state hwy, not approved (P01): needs Caltrans approval
#guard (effectiveOnStateHighway {authority := Authority.s22500e, appliesToStateHighway := true, approvedByCaltrans := false} == 0)

-- 22500(e), state hwy, approved (P01): approved
#guard (effectiveOnStateHighway {authority := Authority.s22500e, appliesToStateHighway := true, approvedByCaltrans := true} == 1)

-- 22500(k), state hwy, not approved (P01): needs approval
#guard (effectiveOnStateHighway {authority := Authority.s22500k, appliesToStateHighway := true, approvedByCaltrans := false} == 0)

-- 22500(k), state hwy, approved (P01): approved
#guard (effectiveOnStateHighway {authority := Authority.s22500k, appliesToStateHighway := true, approvedByCaltrans := true} == 1)

-- 22507.2, state hwy, not approved (P01): needs approval
#guard (effectiveOnStateHighway {authority := Authority.s22507_2, appliesToStateHighway := true, approvedByCaltrans := false} == 0)

-- 22507.2, state hwy, approved (P01): approved
#guard (effectiveOnStateHighway {authority := Authority.s22507_2, appliesToStateHighway := true, approvedByCaltrans := true} == 1)

-- other authority, state hwy, not approved (P01): this section does not cover other authorities
#guard (effectiveOnStateHighway {authority := Authority.other, appliesToStateHighway := true, approvedByCaltrans := false} == 1)

-- 22500(e), not state hwy (P01): only state highways
#guard (effectiveOnStateHighway {authority := Authority.s22500e, appliesToStateHighway := false, approvedByCaltrans := false} == 1)

-- 22507.2, not state hwy (P01): only state highways
#guard (effectiveOnStateHighway {authority := Authority.s22507_2, appliesToStateHighway := false} == 1)

-- 22500(k), not state hwy (P01): only state highways
#guard (effectiveOnStateHighway {authority := Authority.s22500k, appliesToStateHighway := false} == 1)

-- default (P01): other authority, not state highway
#guard (effectiveOnStateHighway {} == 1)

-- other authority, approved (P01): not blocked
#guard (effectiveOnStateHighway {authority := Authority.other, appliesToStateHighway := true, approvedByCaltrans := true} == 1)

end CaliforniaLaw.VEH.S22501
