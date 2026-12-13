/-!
# Vehicle Code § 21104

Status: **passed**

## The law

Stats. 2002, Ch. 177, Sec. 1 (SB 1729, 2001-02 session). In force from 2003-01-01.

**P01** No ordinance or resolution proposed to be enacted under Section 21101 or subdivision (d) of Section 21100 is effective as to any highway not under the exclusive jurisdiction of the local authority enacting the same, except that an ordinance or resolution which is submitted to the Department of Transportation by a local legislative body in complete draft form for approval prior to the enactment thereof is effective as to any state highway or part thereof specified in the written approval of the department.

**P02** This section does not preclude the application of an ordinance or resolution adopted under Section 21101 or subdivision (d) of Section 21100 to streets maintained by a community services district organized pursuant to Division 3 (commencing with Section 61000) of Title 6 of the Government Code.

**P03** An ordinance or resolution enacted by a local authority pursuant to subdivision (c) of Section 21101 may impose a fine or penalty of up to one hundred dollars ($100) for a violation of this code.
-/

/-!
## Choices made where the text is open

- P02: "does not preclude the application" is read as making the ordinance effective on community services district streets even when the street is not under the local authority's exclusive jurisdiction. It could instead mean only that P01 does not bar such streets, leaving other tests to decide. I took the first reading.
- P01: if the ordinance is not under Section 21101 or 21100(d), I return true, since this section places no limit on it. A person may want to confirm.
- P01: Caltrans approval is read as needing three facts together: state highway, draft submitted before enactment, and the approval naming that highway.
- P03: "up to $100" is read as a cap of 10000 cents, inclusive. The cap applies only to ordinances under 21101(c). For others the answer is none, meaning this section sets no cap.
- An ordinance not proposed under Section 21101 or 21100(d): the section does not say whether it is effective.
-/

/-!
## Points a checker marked as unclear or missing

- submittedDraftToCaltrans bundles several conditions into one Bool: submitted by a local legislative body, in complete draft form, and before enactment. The facts cannot express a partial failure, such as an incomplete draft, except by setting the whole Bool to false.
- For ordinances not under §21101 or §21100(d), the code returns true, meaning this section does not restrict them. That is a scope choice.
-/

namespace CaliforniaLaw.VEH.S21104

/-- Facts about a local ordinance or resolution. -/
structure Case where
  /-- True if the ordinance or resolution is proposed under Section 21101 or subdivision (d) of Section 21100. P01 -/
  underSection21101Or21100d : Bool := true
  /-- True if the highway is under the exclusive jurisdiction of the enacting local authority. P01 -/
  highwayExclusivelyLocal : Bool := false
  /-- True if the highway is a state highway or part of one. P01 -/
  isStateHighway : Bool := false
  /-- True if the local legislative body submitted the ordinance to the Department of Transportation in complete draft form before enactment. P01 -/
  submittedDraftToCaltrans : Bool := false
  /-- True if the department's written approval specifies this state highway or part. P01 -/
  caltransApprovalSpecifiesHighway : Bool := false
  /-- True if the street is maintained by a community services district organized under Division 3 of Title 6 of the Government Code. P02 -/
  streetMaintainedByCommunityServicesDistrict : Bool := false
  /-- True if the ordinance or resolution was enacted under subdivision (c) of Section 21101. P03 -/
  enactedUnder21101c : Bool := false
  deriving DecidableEq, Repr

/-- Whether the ordinance or resolution is effective as to the highway or street (P01, P02). Does NOT cover other limits on local authority. -/
/- P01: "No ordinance or resolution proposed to be enacted under Section 21101 or subdivision (d)
   of Section 21100 is effective as to any highway not under the exclusive jurisdiction of the
   local authority enacting the same, except that an ordinance or resolution which is submitted
   to the Department of Transportation ... in complete draft form for approval prior to the
   enactment thereof is effective as to any state highway or part thereof specified in the
   written approval of the department."
   P02: "This section does not preclude the application of an ordinance or resolution ... to
   streets maintained by a community services district ..."
   If the ordinance is not under 21101/21100(d), this section does not limit it (true). -/
def effectiveOnHighway (c : Case) : Bool :=
  !c.underSection21101Or21100d
    || c.highwayExclusivelyLocal
    || c.streetMaintainedByCommunityServicesDistrict
    || (c.isStateHighway && c.submittedDraftToCaltrans && c.caltransApprovalSpecifiesHighway)

/-- Maximum fine or penalty in cents the ordinance may impose for a violation of the Vehicle Code (P03): some 10000 if enacted under 21101(c); none if not under (c) (this section sets no cap then). -/
/- "An ordinance or resolution enacted by a local authority pursuant to subdivision (c) of
   Section 21101 may impose a fine or penalty of up to one hundred dollars ($100) for a
   violation of this code." -/
def maxFineCents (c : Case) : Option Nat :=
  if c.enactedUnder21101c then some 10000 else none

#guard effectiveOnHighway { highwayExclusivelyLocal := true } == true
#guard effectiveOnHighway {} == false
#guard effectiveOnHighway { isStateHighway := true } == false
#guard effectiveOnHighway { isStateHighway := true, submittedDraftToCaltrans := true } == false
#guard effectiveOnHighway { isStateHighway := true, submittedDraftToCaltrans := true, caltransApprovalSpecifiesHighway := true } == true
#guard effectiveOnHighway { isStateHighway := true, caltransApprovalSpecifiesHighway := true } == false
#guard effectiveOnHighway { streetMaintainedByCommunityServicesDistrict := true } == true
#guard effectiveOnHighway { underSection21101Or21100d := false } == true
#guard maxFineCents { enactedUnder21101c := true } == some 10000
#guard maxFineCents { enactedUnder21101c := false } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exclusively local highway (P01): within exclusive jurisdiction
#guard (effectiveOnHighway {highwayExclusivelyLocal := true} == true)

-- not exclusive, nothing else (P01): not effective
#guard (effectiveOnHighway {highwayExclusivelyLocal := false} == false)

-- state highway, submitted, approval specifies (P01): exception
#guard (effectiveOnHighway {isStateHighway := true, submittedDraftToCaltrans := true, caltransApprovalSpecifiesHighway := true} == true)

-- state highway, submitted, not specified (P01): approval must specify the highway
#guard (effectiveOnHighway {isStateHighway := true, submittedDraftToCaltrans := true, caltransApprovalSpecifiesHighway := false} == false)

-- state highway, not submitted, specified (P01): draft submission required
#guard (effectiveOnHighway {isStateHighway := true, submittedDraftToCaltrans := false, caltransApprovalSpecifiesHighway := true} == false)

-- state highway, nothing (P01): no approval
#guard (effectiveOnHighway {isStateHighway := true} == false)

-- community services district street (P01 P02): not precluded
#guard (effectiveOnHighway {streetMaintainedByCommunityServicesDistrict := true} == true)

-- non-state, non-exclusive highway with approval (P01): exception only for state highways
#guard (effectiveOnHighway {isStateHighway := false, submittedDraftToCaltrans := true, caltransApprovalSpecifiesHighway := true} == false)

-- fine cap under 21101(c) (P03): $100
#guard (maxFineCents {enactedUnder21101c := true} == some 10000)

-- no cap if not under (c) (P03): section sets no cap
#guard (maxFineCents {enactedUnder21101c := false} == (none : Option Nat))

-- fine cap, exclusive local highway (P03): $100
#guard (maxFineCents {enactedUnder21101c := true, highwayExclusivelyLocal := true} == some 10000)

-- state highway approved and fine under (c) (P01 P03): exception applies
#guard (effectiveOnHighway {isStateHighway := true, submittedDraftToCaltrans := true, caltransApprovalSpecifiesHighway := true, enactedUnder21101c := true} == true)

end CaliforniaLaw.VEH.S21104
