/-!
# Vehicle Code § 21101.4

Status: **passed**

## The law

Stats. 2017, Ch. 34, Sec. 1 (AB 332, 2017-18 session). In force from 2018-01-01.

**P01** (a) A local authority may, by ordinance or resolution, adopt rules and regulations for temporarily closing to through traffic a highway under its jurisdiction when all of the following conditions are, after a public hearing, found to exist:

**P02** (1) The local authority finds and determines that, based upon the recommendation of the police department or, in the case of a highway in an unincorporated area, on the joint recommendation of the sheriff’s department and the Department of the California Highway Patrol, one of the following concerns exists along the portion of highway recommended for closure:

**P03** (A) Serious and continual criminal activity.

**P04** (B) Serious and continual illegal dumping.

**P05** (2) The highway is not designated as a through highway or arterial street, or, if the highway is so designated, the local authority, in conjunction with law enforcement and traffic engineers, has determined that a temporary closure may be accomplished without significant impact on the normal flow of traffic.

**P06** (3) Vehicular or pedestrian traffic on the highway contributes to the concern described in paragraph (1).

**P07** (4) The closure will not substantially adversely affect traffic flow, safety on the adjacent streets or in the surrounding neighborhoods, the operation of emergency vehicles, the performance of municipal or public utility services, or the delivery of freight by commercial vehicles in the area of the
highway proposed to be temporarily closed.

**P08** (b) A highway may be temporarily closed pursuant to subdivision (a) for not more than 18 months, except that this period may be extended for not more than eight additional consecutive periods of not more than 18 months each if, prior to each of those extensions, the local authority holds a public hearing and finds, by ordinance or resolution, that all of the following conditions exist:

**P09** (1) Continuation of the temporary closure will assist in preventing the occurrence or reoccurrence of the concern described in paragraph (1), found to exist when the immediately preceding temporary closure was authorized.

**P10** This finding and determination shall be based upon the recommendation of the police department or, in the case of a highway in an unincorporated area, on the joint recommendation of the sheriff’s department and the Department of the
California Highway Patrol.

**P11** (2) The highway is not designated as a through highway or arterial street, or, if the highway is so designated, the local authority, in conjunction with law enforcement and traffic engineers, has determined that the immediately preceding temporary closure has been accomplished without significant impact on the normal flow of traffic.

**P12** (3) Vehicular or pedestrian traffic on the highway contributes to the concern described in paragraph (1).

**P13** (4) The immediately preceding closure has not substantially adversely affected traffic flow, safety on the adjacent streets or in the surrounding neighborhoods, the operation of emergency vehicles, the performance of municipal or public utility services, or the delivery of freight by commercial vehicles in the area of the highway that was temporarily
closed.

**P14** (c) The local authority shall mail written notice of the public hearing required under subdivision (a) or (b) to all residents and owners, as shown on the last equalized assessment roll, of property adjacent to the portion of highway where a temporary closure or extension of temporary closure is proposed.
-/

/-!
## Choices made where the text is open

- In an unincorporated area, is a police recommendation also enough? Read as no: only the joint sheriff and CHP recommendation counts there (as the header describes).
- "Eight additional consecutive periods": read as at most eight extensions in total, so an extension is refused when eight have already been granted.
- For an extension, the (a) conditions are not required again; only the (b) conditions plus hearing, notice and recommendation.
- Does the (b)(1) recommendation requirement for an extension need the same recommender rules as (a)? Read as yes, using the same unincorporated/police rule.
- Whether the closure is "temporary" and what is "significant impact" or "substantially adversely affect" are the caller's yes/no facts.
- A requested period of 0 months is treated as within the limit.
- The public hearing and the notice (P14) are required together: a closure is not authorized without both hearingHeld and noticeMailed.
- A request of 0 months.
- Whether the number of extensions already granted matters for an initial closure (e.g., a new initial closure of a highway closed before).
- Whether a recommendation from both police and sheriff/CHP, or from the wrong body in addition to the right one, changes anything.
-/

/-!
## Points a checker marked as unclear or missing

- for an extension, the code checks the (b) conditions and not a fresh (a)(1) concern finding, and treats 'concern' as the one found when the preceding closure was authorized (P09). That matches the text.
- noSubstantialAdverseEffect folds the five P07/P13 items into one Bool, and noticeMailed folds residents and owners into one Bool. These work only if the caller sets each Bool to false when any single part fails.
- P08 requires the extension periods to be consecutive, and the code does not model this, so a lapse between the closure and an extension cannot be expressed.
-/

namespace CaliforniaLaw.VEH.S21101_4

/-- Whether this is the first closure or an extension (P01, P08). -/
inductive Kind where
  /-- The initial temporary closure under (a). -/
  | initial
  /-- An extension under (b). -/
  | extension
  deriving DecidableEq, Repr

/-- The concern along the highway portion (P02-P04). -/
inductive Concern where
  /-- No qualifying concern. -/
  | none
  /-- Serious and continual criminal activity. -/
  | criminalActivity
  /-- Serious and continual illegal dumping. -/
  | illegalDumping
  deriving DecidableEq, Repr

/-- Facts about one proposed temporary closure or extension (VEH 21101.4). -/
structure Case where
  /-- Initial closure or extension (P01, P08). -/
  kind : Kind := .initial
  /-- The local authority held a public hearing before the finding (P01, P08). -/
  hearingHeld : Bool := false
  /-- Written notice of the hearing was mailed to all residents and owners (per the last equalized assessment roll) of adjacent property (P14). -/
  noticeMailed : Bool := false
  /-- The concern found along the portion of highway (for an extension, the concern found when the preceding closure was authorized) (P02-P04, P09). -/
  concern : Concern := .none
  /-- The highway is in an unincorporated area (P02, P10). -/
  unincorporated : Bool := false
  /-- The police department recommended the closure/extension (P02, P10). -/
  policeRecommended : Bool := false
  /-- The sheriff's department and the California Highway Patrol jointly recommended it (P02, P10). -/
  sheriffAndCHPRecommended : Bool := false
  /-- The highway is designated a through highway or arterial street (P05, P11). -/
  throughOrArterial : Bool := false
  /-- If so designated, the authority with law enforcement and traffic engineers determined the closure (for an extension: the preceding closure) has been or can be accomplished without significant impact on normal traffic flow (P05, P11). -/
  noSignificantImpactDetermined : Bool := false
  /-- Vehicular or pedestrian traffic on the highway contributes to the concern (P06, P12). -/
  trafficContributes : Bool := false
  /-- The closure will not (for an extension: the preceding closure has not) substantially adversely affect traffic flow, adjacent street safety, emergency vehicles, utility services or freight delivery (P07, P13). -/
  noSubstantialAdverseEffect : Bool := false
  /-- Extensions only: continuing the closure will assist in preventing occurrence or reoccurrence of the concern (P09). -/
  continuationAssists : Bool := false
  /-- Extensions only: number of extensions already granted (P08). -/
  extensionsAlreadyGranted : Nat := 0
  /-- Length of the closure or extension period requested, in months (P08). -/
  monthsRequested : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the local authority may adopt this temporary closure or extension (P01-P14): all conditions for the kind are met, the hearing and notice occurred, the recommendation came from police (or sheriff and CHP jointly if unincorporated), the through/arterial condition is satisfied, the period is at most 18 months, and for an extension fewer than eight extensions were already granted. -/
-- (a) "when all of the following conditions are, after a public hearing, found to exist":
-- (1) a recommended concern: serious and continual criminal activity or illegal dumping, on the
-- recommendation of the police, or in an unincorporated area the joint recommendation of sheriff
-- and CHP; (2) "not designated as a through highway or arterial street, or, if ... so designated,
-- ... a temporary closure may be accomplished without significant impact"; (3) traffic
-- contributes; (4) no substantial adverse effect.
-- (b) "not more than 18 months, except that this period may be extended for not more than eight
-- additional consecutive periods of not more than 18 months each if, prior to each ..., the local
-- authority holds a public hearing and finds ... all of the following": (1) continuation will
-- assist (on the same recommendation), (2)-(4) as above about the preceding closure.
-- (c) "shall mail written notice of the public hearing ..."
-- For extensions only the (b) conditions are required, not a fresh (a) finding.
def closureAuthorized (c : Case) : Bool :=
  let recommended := if c.unincorporated then c.sheriffAndCHPRecommended else c.policeRecommended
  let concernFound := (match c.concern with | Concern.none => false | _ => true)
  let throughOk := !c.throughOrArterial || c.noSignificantImpactDetermined
  let kindOk := (match c.kind with
    | Kind.initial => true
    | Kind.extension => c.continuationAssists && decide (c.extensionsAlreadyGranted < 8))
  c.hearingHeld && c.noticeMailed && concernFound && recommended && throughOk
    && c.trafficContributes && c.noSubstantialAdverseEffect && kindOk
    && decide (c.monthsRequested ≤ 18)

/-- Maximum months allowed for the period requested (P08): 18 if closureAuthorized ignoring the length limit would hold, else 0. Total over initial period and eight extensions is at most 162 months. -/
-- P08: "not more than 18 months" for the closure and for each extension.
def maxMonthsAllowed (c : Case) : Nat :=
  if closureAuthorized { c with monthsRequested := 0 } then 18 else 0

#guard closureAuthorized { hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 18 }
#guard !closureAuthorized { hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 19 }
#guard closureAuthorized { hearingHeld := true, noticeMailed := true, concern := .illegalDumping, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 17 }
#guard !closureAuthorized { hearingHeld := true, noticeMailed := true, concern := .none, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 6 }
#guard !closureAuthorized { hearingHeld := true, noticeMailed := false, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 6 }
#guard !closureAuthorized { hearingHeld := false, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 6 }
#guard !closureAuthorized { hearingHeld := true, noticeMailed := true, concern := .criminalActivity, unincorporated := true, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 6 }
#guard closureAuthorized { hearingHeld := true, noticeMailed := true, concern := .criminalActivity, unincorporated := true, sheriffAndCHPRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 6 }
#guard !closureAuthorized { hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, throughOrArterial := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 6 }
#guard closureAuthorized { hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, throughOrArterial := true, noSignificantImpactDetermined := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 6 }
#guard closureAuthorized { kind := .extension, continuationAssists := true, extensionsAlreadyGranted := 7, hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 18 }
#guard !closureAuthorized { kind := .extension, continuationAssists := true, extensionsAlreadyGranted := 8, hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 18 }
#guard !closureAuthorized { kind := .extension, extensionsAlreadyGranted := 1, hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 18 }
#guard maxMonthsAllowed { hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 24 } == 18
#guard maxMonthsAllowed { hearingHeld := true, noticeMailed := true, concern := .none, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 6 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- initial closure, all met, 18 months (P01 P02 P03 P05 P06 P07 P08 P14): all conditions; 18 months is the limit
#guard (closureAuthorized {hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 18} == true && maxMonthsAllowed {hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 18} == 18)

-- initial 19 months (P08): not more than 18 months; max still 18
#guard (closureAuthorized {hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 19} == false && maxMonthsAllowed {hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 19} == 18)

-- initial 17 months (P08): under 18
#guard (closureAuthorized {hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 17} == true)

-- no hearing (P01): findings must be after a public hearing
#guard (closureAuthorized {noticeMailed := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 18} == false && maxMonthsAllowed {noticeMailed := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 18} == 0)

-- no mailed notice (P14): notice must be mailed to adjacent residents and owners
#guard (closureAuthorized {hearingHeld := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 18} == false)

-- no concern (P02): one of the listed concerns must exist
#guard (closureAuthorized {hearingHeld := true, noticeMailed := true, concern := .none, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 18} == false)

-- illegal dumping (P02 P04): illegal dumping qualifies
#guard (closureAuthorized {hearingHeld := true, noticeMailed := true, concern := .illegalDumping, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 18} == true)

-- unincorporated, police only (P02): unincorporated area needs joint sheriff and CHP recommendation
#guard (closureAuthorized {hearingHeld := true, noticeMailed := true, concern := .criminalActivity, unincorporated := true, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 18} == false)

-- unincorporated, sheriff and CHP (P02): joint recommendation given
#guard (closureAuthorized {hearingHeld := true, noticeMailed := true, concern := .criminalActivity, unincorporated := true, sheriffAndCHPRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 18} == true)

-- incorporated, sheriff and CHP only (P02): incorporated area needs police recommendation
#guard (closureAuthorized {hearingHeld := true, noticeMailed := true, concern := .criminalActivity, sheriffAndCHPRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 18} == false)

-- arterial without determination (P05): designated arterial needs no-significant-impact determination
#guard (closureAuthorized {hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, throughOrArterial := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 18} == false)

-- arterial with determination (P05): determination made
#guard (closureAuthorized {hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, throughOrArterial := true, noSignificantImpactDetermined := true, trafficContributes := true, noSubstantialAdverseEffect := true, monthsRequested := 18} == true)

-- traffic does not contribute (P06): traffic must contribute to concern
#guard (closureAuthorized {hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, noSubstantialAdverseEffect := true, monthsRequested := 18} == false)

-- substantial adverse effect (P07): closure must not substantially adversely affect listed matters
#guard (closureAuthorized {hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, monthsRequested := 18} == false)

-- extension, 7 already granted (P08 P09 P10 P11 P12 P13): eighth extension still allowed
#guard (closureAuthorized {kind := .extension, hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, continuationAssists := true, extensionsAlreadyGranted := 7, monthsRequested := 18} == true)

-- extension, 8 already granted (P08): not more than eight extensions
#guard (closureAuthorized {kind := .extension, hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, continuationAssists := true, extensionsAlreadyGranted := 8, monthsRequested := 18} == false && maxMonthsAllowed {kind := .extension, hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, continuationAssists := true, extensionsAlreadyGranted := 8, monthsRequested := 18} == 0)

-- extension, continuation would not assist (P09): extension requires finding continuation assists
#guard (closureAuthorized {kind := .extension, hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, extensionsAlreadyGranted := 0, monthsRequested := 18} == false)

-- first extension 18 months (P08): within limits
#guard (closureAuthorized {kind := .extension, hearingHeld := true, noticeMailed := true, concern := .illegalDumping, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, continuationAssists := true, monthsRequested := 18} == true)

-- extension 19 months (P08): each extension not more than 18 months
#guard (closureAuthorized {kind := .extension, hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, continuationAssists := true, extensionsAlreadyGranted := 3, monthsRequested := 19} == false && maxMonthsAllowed {kind := .extension, hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, continuationAssists := true, extensionsAlreadyGranted := 3, monthsRequested := 19} == 18)

-- extension without hearing (P08): hearing required before each extension
#guard (closureAuthorized {kind := .extension, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, continuationAssists := true, monthsRequested := 18} == false)

-- extension, unincorporated, police only (P10): joint sheriff/CHP recommendation needed
#guard (closureAuthorized {kind := .extension, hearingHeld := true, noticeMailed := true, concern := .criminalActivity, unincorporated := true, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, continuationAssists := true, monthsRequested := 18} == false)

-- extension, arterial without determination (P11): arterial needs determination
#guard (closureAuthorized {kind := .extension, hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, throughOrArterial := true, trafficContributes := true, noSubstantialAdverseEffect := true, continuationAssists := true, monthsRequested := 18} == false)

-- initial, unaffected by continuationAssists (P01): continuation finding applies only to extensions
#guard (closureAuthorized {hearingHeld := true, noticeMailed := true, concern := .criminalActivity, policeRecommended := true, trafficContributes := true, noSubstantialAdverseEffect := true, continuationAssists := false, monthsRequested := 12} == true)

end CaliforniaLaw.VEH.S21101_4
