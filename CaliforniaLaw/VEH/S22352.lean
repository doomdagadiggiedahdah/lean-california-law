/-!
# Vehicle Code § 22352

Status: **passed**

## The law

Stats. 2025, Ch. 555, Sec. 1 (AB 382, 2025-26 session). In force from 2026-01-01 until 2031-01-01.

**P01** The prima facie limits are as follows and shall be applicable unless changed as authorized in this code and, if so changed, only when signs have been erected giving notice thereof:

**P02** (a) Fifteen miles per hour:

**P03** (1) When traversing a railway grade crossing, if, during the last 100 feet of the approach to the crossing, the driver does not have a clear and unobstructed view of the crossing and of any traffic on the railway for a distance of 400 feet in both directions along the railway.

**P04** This paragraph does not apply in the case of any railway grade crossing where a human flagperson is on duty or a clearly visible electrical or mechanical railway
crossing signal device is installed but does not then indicate the immediate approach of a railway train or car.

**P05** (2) When traversing any intersection of highways, if, during the last 100 feet of the driver’s approach to the intersection, the driver does not have a clear and unobstructed view of the intersection and of any traffic upon all of the highways entering the intersection for a distance of 100 feet along all those highways, except at an intersection protected by stop signs or yield right-of-way signs or controlled by official traffic control signals.

**P06** (3) On any alley.
(b) Twenty-five miles per hour:

**P07** (1) On any highway in any business or residence district
unless a different speed is determined by local authority or the Department of Transportation under procedures set forth in this code.

**P08** (2) When approaching or passing a school building or the grounds thereof, contiguous to a highway and posted with a standard “SCHOOL” warning sign, while children are going to or leaving the school either during school hours or during the noon recess period.

**P09** The prima facie limit shall also apply when approaching or passing any school grounds which are not separated from the highway by a fence, gate, or other physical barrier while the grounds are in use by children and the highway is posted with a standard “SCHOOL” warning sign.

**P10** For purposes of this subparagraph, standard “SCHOOL” warning signs may be placed at any distance up to 500 feet away from school grounds.

**P11** (3) When passing a senior center or other facility primarily used by senior citizens, contiguous to a street other than a state highway and posted with a standard “SENIOR” warning sign.

**P12** A local authority may erect a sign pursuant to this paragraph when the local agency makes a determination that the proposed signing should be implemented.

**P13** A local authority may request grant funding from the Active Transportation Program pursuant to Chapter 8 (commencing with Section 2380) of Division 3 of the Streets and Highways Code, or any other grant funding available to it, and use that grant funding to pay for the erection of those signs, or may utilize any other funds available to it to pay for the erection of those signs, including, but not limited to, donations from private sources.

**P14** (c) This section shall remain in effect until January 1, 2031, and as of that date is repealed.
-/

/-!
## Choices made where the text is open

- P14: I read "remain in effect until January 1, 2031, and as of that date is repealed" as in force through 2030-12-31 and not in force on 2031-01-01. Please confirm.
- P08: I read the sign-distance limit (P10, up to 500 feet) as applying to both the P08 and P09 school cases. P10 says "this subparagraph", which could be read as covering only one of them.
- P08: I read "contiguous to a highway and posted with a standard SCHOOL warning sign" as requiring both conditions. The header's `nearSchoolBuilding` fact is taken to cover contiguity.
- P11: The 500 feet sign limit is not applied to SENIOR signs, because P10 mentions only SCHOOL signs.
- P03/P05: I read "does not have a clear and unobstructed view ... for 400 feet" as view distance below 400 (or below 100 along the intersection highways). A view of exactly 400 or 100 feet counts as sufficient.
- P05: I read the exception "protected by stop signs or yield right-of-way signs or controlled by official traffic control signals" as a full exemption from the 15 mph intersection limit.
- P04: I read the exemption as: a flagperson is on duty, or a signal is installed and is not indicating an approaching train. If a signal is installed and does indicate a train, the 15 mph limit applies unless a flagperson is also on duty.
- P01/P07: Where two paragraphs both apply (for example an alley in a residence district), I return the lowest limit, as the header says. If the 25 mph district limit is changed and signed but the alley still applies, the result is 15.
- P12/P13: I did not model these. They concern who may put up signs and how to pay for them. Nothing in the list of facts says whether a sign was erected under a valid local determination, so `signsErected` is taken as given.
- P04: "where a human flagperson is on duty or a clearly visible ... signal device is installed but does not then indicate the immediate approach of a railway train" can be read with "but does not then indicate" applying only to the signal device, or to the whole phrase. So it is not clear whether a flagperson on duty while a train is approaching (or while an installed signal is indicating a train) removes the 15 mph limit.
- P09: unlike P08, P09 does not say the grounds must be "contiguous to" the highway, and P10 says "this subparagraph". It is not clear whether the 500-foot sign distance in P10 is a limit on where signs count for P09 as well as P08, or only permits placement. (The header settles this for `schoolSignDistanceFeet`, so the 501-foot case is tested only for P08.)
-/

/-!
## Points a checker marked as unclear or missing

- The value of a changed limit is not modelled. Once a paragraph is displaced (changed and signed), the code drops it and returns the next applicable limit from this section, or none. Example: an alley in a residence district whose alley limit was changed and signed gives 25 from P07. Whether that is right depends on the new speed and on how the changed limit interacts with P07, and the facts cannot express that.
- The Change flags are per paragraph and the doc says the change 'applies to the driver's location'. The model cannot express a change that covers only some of the conditions of a paragraph, e.g. only certain alleys or only certain hours.
- P03's view condition covers the crossing itself and railway traffic 400 ft in both directions. The code folds all of this into one number, crossingViewFeet, the minimum over both directions. So 'crossing itself obstructed but 400 ft of track visible' must be encoded as a value below 400 by convention. Correct answers depend on the facts being encoded that way.
-/

namespace CaliforniaLaw.VEH.S22352

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2026. -/
  year : Nat := 2026
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month, 1 to 31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Kind of place where the driver is traveling (P03, P05, P06). The kinds are exclusive.
    Being in a business or residence district is a SEPARATE fact (`Case.inDistrict`), so a crossing,
    intersection or alley may also lie in a district. -/
inductive Place where
  /-- A railway grade crossing (P03). -/
  | railwayCrossing
  /-- An intersection of highways (P05). -/
  | intersection
  /-- An alley (P06). -/
  | alley
  /-- Any other highway location. -/
  | other
  deriving DecidableEq, Repr

/-- Whether the limit of ONE paragraph has been changed under authority elsewhere in the code (P01). -/
structure Change where
  /-- A different speed for this kind of location has been determined or authorized (by local authority
      or the Department of Transportation, as authorized in the code) and applies to the driver's
      location. -/
  changed : Bool := false
  /-- Signs giving notice of that change have been erected. -/
  signsErected : Bool := false
  deriving DecidableEq, Repr

/-- Facts about one driver at one moment. Distances are in feet, speeds in miles per hour. -/
structure Case where
  /-- Date of the travel (section in force 2026-01-01 until 2031-01-01; see header and P14). -/
  date : Date := {}
  /-- Kind of place where the driver is traveling (P03, P05, P06). -/
  place : Place := .other
  /-- The place is on a highway in a business or residence district (P07). Independent of `place`. -/
  inDistrict : Bool := false

  /-- Per-paragraph changes (P01). A paragraph's limit is displaced only if its `changed` is true AND
      its `signsErected` is true; a changed but unsigned limit leaves this section's limit in force.
      Other paragraphs are unaffected. Change to the 15 mph railway-crossing limit (P03). -/
  crossingChange : Change := {}
  /-- Change to the 15 mph intersection limit (P05). -/
  intersectionChange : Change := {}
  /-- Change to the 15 mph alley limit (P06). -/
  alleyChange : Change := {}
  /-- Change to the 25 mph business/residence district limit (P07: "a different speed is determined by
      local authority or the Department of Transportation"). Same rule: displaced only when signs
      have been erected. -/
  districtChange : Change := {}
  /-- Change to the 25 mph school limit (P08, P09). -/
  schoolChange : Change := {}
  /-- Change to the 25 mph senior facility limit (P11). -/
  seniorChange : Change := {}

  /-- Railway crossing (P03): the smallest distance in feet, over both directions along the railway,
      of clear and unobstructed view of the crossing and of any traffic on the railway that the driver
      has throughout the last 100 feet of the approach. Used when place is railwayCrossing. -/
  crossingViewFeet : Nat := 400
  /-- Railway crossing (P04): a human flagperson is on duty at the crossing. -/
  crossingFlagperson : Bool := false
  /-- Railway crossing (P04): a clearly visible electrical or mechanical railway crossing signal device
      is installed at the crossing. -/
  crossingSignalInstalled : Bool := false
  /-- Railway crossing (P04): the installed signal device currently indicates the immediate approach of
      a railway train or car. Only matters if `crossingSignalInstalled` is true. -/
  crossingSignalIndicatesTrain : Bool := false

  /-- Intersection (P05): during the last 100 feet of approach, the driver has a clear and unobstructed
      view of the intersection itself. -/
  intersectionClearView : Bool := true
  /-- Intersection (P05): the smallest distance in feet along any of the highways entering the
      intersection of clear and unobstructed view of traffic, during the last 100 feet of approach. -/
  intersectionViewAlongFeet : Nat := 100
  /-- Intersection (P05): the intersection is protected by stop signs or yield right-of-way signs. -/
  intersectionStopOrYieldSigns : Bool := false
  /-- Intersection (P05): the intersection is controlled by official traffic control signals. -/
  intersectionSignals : Bool := false

  /-- School (P08): the driver is approaching or passing a school building or its grounds contiguous to
      the highway. -/
  nearSchoolBuilding : Bool := false
  /-- School (P08): children are going to or leaving the school, either during school hours or during
      the noon recess period. -/
  childrenGoingOrLeavingInSchoolTime : Bool := false
  /-- School (P09): the driver is approaching or passing school grounds not separated from the highway
      by a fence, gate, or other physical barrier. -/
  nearUnfencedSchoolGrounds : Bool := false
  /-- School (P09): the unfenced grounds are in use by children. -/
  unfencedGroundsInUseByChildren : Bool := false
  /-- School (P08, P09): a standard "SCHOOL" warning sign exists for this highway. Whether it counts as
      posted also depends on `schoolSignDistanceFeet`: the sign counts only if it is at most 500 feet
      from the school grounds (P10); a sign farther away does NOT count. -/
  schoolSignPosted : Bool := false
  /-- School (P10): distance in feet from the school grounds to that "SCHOOL" sign. -/
  schoolSignDistanceFeet : Nat := 0

  /-- Senior (P11): the driver is passing a senior center or other facility primarily used by senior
      citizens, contiguous to the street. -/
  passingSeniorFacility : Bool := false
  /-- Senior (P11): the street is a state highway. -/
  streetIsStateHighway : Bool := false
  /-- Senior (P11): the street is posted with a standard "SENIOR" warning sign. -/
  seniorSignPosted : Bool := false
  deriving DecidableEq, Repr

/-- P14: "This section shall remain in effect until January 1, 2031, and as of that date is repealed."
    Plainest reading: in force from 2026-01-01 (header) up to and including 2030-12-31. -/
def inForce (c : Case) : Bool :=
  decide (2026 ≤ c.date.year) && decide (c.date.year < 2031)

/-- P01: "shall be applicable unless changed as authorized in this code and, if so changed, only when
    signs have been erected giving notice thereof". A limit is displaced only if changed AND signed. -/
def displaced (ch : Change) : Bool := ch.changed && ch.signsErected

/-- P04: "This paragraph does not apply in the case of any railway grade crossing where a human
    flagperson is on duty or a clearly visible electrical or mechanical railway crossing signal device
    is installed but does not then indicate the immediate approach of a railway train or car." -/
def crossingExempt (c : Case) : Bool :=
  c.crossingFlagperson || (c.crossingSignalInstalled && !c.crossingSignalIndicatesTrain)

/-- P03: "When traversing a railway grade crossing, if, during the last 100 feet of the approach to the
    crossing, the driver does not have a clear and unobstructed view of the crossing and of any traffic
    on the railway for a distance of 400 feet in both directions along the railway." -/
def crossingApplies (c : Case) : Bool :=
  decide (c.place = Place.railwayCrossing) && decide (c.crossingViewFeet < 400) && !crossingExempt c

/-- P05: "When traversing any intersection of highways, if, during the last 100 feet of the driver's
    approach ... the driver does not have a clear and unobstructed view of the intersection and of any
    traffic upon all of the highways entering the intersection for a distance of 100 feet along all those
    highways, except at an intersection protected by stop signs or yield right-of-way signs or
    controlled by official traffic control signals." -/
def intersectionApplies (c : Case) : Bool :=
  decide (c.place = Place.intersection)
    && (!c.intersectionClearView || decide (c.intersectionViewAlongFeet < 100))
    && !(c.intersectionStopOrYieldSigns || c.intersectionSignals)

/-- P06: "On any alley." -/
def alleyApplies (c : Case) : Bool := decide (c.place = Place.alley)

/-- P07: "On any highway in any business or residence district unless a different speed is determined
    by local authority or the Department of Transportation under procedures set forth in this code."
    The "unless" is handled by `displaced` (P01) in `prima_facie_limit`. -/
def districtApplies (c : Case) : Bool := c.inDistrict

/-- P10: "standard SCHOOL warning signs may be placed at any distance up to 500 feet away from school
    grounds." A sign counts if posted and at most 500 feet away. Read as applying to P08 and P09. -/
def signCounts (c : Case) : Bool :=
  c.schoolSignPosted && decide (c.schoolSignDistanceFeet ≤ 500)

/-- P08: "When approaching or passing a school building or the grounds thereof, contiguous to a highway
    and posted with a standard SCHOOL warning sign, while children are going to or leaving the school
    either during school hours or during the noon recess period." -/
def schoolBuildingApplies (c : Case) : Bool :=
  c.nearSchoolBuilding && c.childrenGoingOrLeavingInSchoolTime && signCounts c

/-- P09: "The prima facie limit shall also apply when approaching or passing any school grounds which
    are not separated from the highway by a fence, gate, or other physical barrier while the grounds
    are in use by children and the highway is posted with a standard SCHOOL warning sign." -/
def schoolGroundsApplies (c : Case) : Bool :=
  c.nearUnfencedSchoolGrounds && c.unfencedGroundsInUseByChildren && signCounts c

/-- P11: "When passing a senior center or other facility primarily used by senior citizens, contiguous
    to a street other than a state highway and posted with a standard SENIOR warning sign." -/
def seniorApplies (c : Case) : Bool :=
  c.passingSeniorFacility && !c.streetIsStateHighway && c.seniorSignPosted

/-- Lowest of a list of limits, or none. -/
def lowest (l : List Nat) : Option Nat :=
  match l with
  | [] => none
  | x :: xs => some (xs.foldl Nat.min x)

/-- The prima facie speed limit in miles per hour under this section (15 under (a), 25 under (b)).
    Each paragraph is considered separately: it contributes its limit if its conditions hold and its own
    `Change` is not both changed and signed. If several paragraphs contribute, the answer is the lowest.
    The answer is `none` if the section is not in force on the case date or no paragraph contributes.
    It does NOT give any changed limit (not stated in this section), and does NOT cover whether the driver
    was speeding, reasonableness of speed, or any limit from another section. -/
def prima_facie_limit (c : Case) : Option Nat :=
  if inForce c then
    lowest
      ((if crossingApplies c && !displaced c.crossingChange then [15] else []) ++
       (if intersectionApplies c && !displaced c.intersectionChange then [15] else []) ++
       (if alleyApplies c && !displaced c.alleyChange then [15] else []) ++
       (if districtApplies c && !displaced c.districtChange then [25] else []) ++
       (if (schoolBuildingApplies c || schoolGroundsApplies c) && !displaced c.schoolChange
          then [25] else []) ++
       (if seniorApplies c && !displaced c.seniorChange then [25] else []))
  else none

-- Tests
#guard prima_facie_limit { place := .alley } = some 15
#guard prima_facie_limit { place := .alley, date := { year := 2031 } } = none
#guard prima_facie_limit { place := .alley, date := { year := 2030, month := 12, day := 31 } } = some 15
#guard prima_facie_limit { place := .alley, date := { year := 2025, month := 12, day := 31 } } = none
#guard prima_facie_limit { place := .railwayCrossing, crossingViewFeet := 399 } = some 15
#guard prima_facie_limit { place := .railwayCrossing, crossingViewFeet := 400 } = none
#guard prima_facie_limit { place := .railwayCrossing, crossingViewFeet := 100, crossingFlagperson := true } = none
#guard prima_facie_limit { place := .railwayCrossing, crossingViewFeet := 100, crossingSignalInstalled := true, crossingSignalIndicatesTrain := true } = some 15
#guard prima_facie_limit { place := .intersection, intersectionViewAlongFeet := 99 } = some 15
#guard prima_facie_limit { place := .intersection, intersectionViewAlongFeet := 100 } = none
#guard prima_facie_limit { place := .intersection, intersectionViewAlongFeet := 50, intersectionSignals := true } = none
#guard prima_facie_limit { inDistrict := true } = some 25
#guard prima_facie_limit { inDistrict := true, districtChange := { changed := true, signsErected := false } } = some 25
#guard prima_facie_limit { inDistrict := true, districtChange := { changed := true, signsErected := true } } = none
#guard prima_facie_limit { place := .alley, inDistrict := true } = some 15
#guard prima_facie_limit { nearSchoolBuilding := true, childrenGoingOrLeavingInSchoolTime := true, schoolSignPosted := true, schoolSignDistanceFeet := 500 } = some 25
#guard prima_facie_limit { nearSchoolBuilding := true, childrenGoingOrLeavingInSchoolTime := true, schoolSignPosted := true, schoolSignDistanceFeet := 501 } = none
#guard prima_facie_limit { passingSeniorFacility := true, seniorSignPosted := true } = some 25
#guard prima_facie_limit { passingSeniorFacility := true, seniorSignPosted := true, streetIsStateHighway := true } = none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- alley (P02 P06): 15 mph on any alley
#guard (prima_facie_limit {place := .alley} == some 15)

-- alley, change signed (P01 P06): changed limit with signs displaces this section's limit
#guard (prima_facie_limit {place := .alley, alleyChange := {changed := true, signsErected := true}} == (none : Option Nat))

-- alley, change without signs (P01 P06): changed limit applies only when signs have been erected
#guard (prima_facie_limit {place := .alley, alleyChange := {changed := true, signsErected := false}} == some 15)

-- crossing view 399 ft (P03): view less than 400 feet
#guard (prima_facie_limit {place := .railwayCrossing, crossingViewFeet := 399} == some 15)

-- crossing view exactly 400 ft (P03): driver has view for 400 feet
#guard (prima_facie_limit {place := .railwayCrossing, crossingViewFeet := 400} == (none : Option Nat))

-- crossing view 401 ft (P03): view over 400 feet
#guard (prima_facie_limit {place := .railwayCrossing, crossingViewFeet := 401} == (none : Option Nat))

-- crossing, signal installed not indicating train (P03 P04): P04 exception: device installed but does not indicate approach
#guard (prima_facie_limit {place := .railwayCrossing, crossingViewFeet := 100, crossingSignalInstalled := true, crossingSignalIndicatesTrain := false} == (none : Option Nat))

-- crossing, signal indicating train (P03 P04): exception only when device does not then indicate approach
#guard (prima_facie_limit {place := .railwayCrossing, crossingViewFeet := 100, crossingSignalInstalled := true, crossingSignalIndicatesTrain := true} == some 15)

-- intersection view along 99 ft (P05): view less than 100 feet along highways
#guard (prima_facie_limit {place := .intersection, intersectionViewAlongFeet := 99} == some 15)

-- intersection view along exactly 100 ft (P05): full 100 foot view
#guard (prima_facie_limit {place := .intersection, intersectionViewAlongFeet := 100} == (none : Option Nat))

-- intersection view along 101 ft (P05): view over 100 feet
#guard (prima_facie_limit {place := .intersection, intersectionViewAlongFeet := 101} == (none : Option Nat))

-- intersection itself not visible (P05): no clear view of the intersection
#guard (prima_facie_limit {place := .intersection, intersectionClearView := false, intersectionViewAlongFeet := 200} == some 15)

-- obstructed intersection with stop signs (P05): except at intersection protected by stop or yield signs
#guard (prima_facie_limit {place := .intersection, intersectionViewAlongFeet := 50, intersectionStopOrYieldSigns := true} == (none : Option Nat))

-- business/residence district (P07): 25 mph in district
#guard (prima_facie_limit {inDistrict := true} == some 25)

-- district, different speed signed (P01 P07): different speed determined and signed
#guard (prima_facie_limit {inDistrict := true, districtChange := {changed := true, signsErected := true}} == (none : Option Nat))

-- alley in district (P06 P07): lowest of 15 and 25
#guard (prima_facie_limit {place := .alley, inDistrict := true} == some 15)

-- alley in district, alley change signed (P01 P06 P07): only alley limit displaced; district 25 remains
#guard (prima_facie_limit {place := .alley, inDistrict := true, alleyChange := {changed := true, signsErected := true}} == some 25)

-- school building, sign at 500 ft (P08 P10): sign up to 500 feet counts
#guard (prima_facie_limit {nearSchoolBuilding := true, childrenGoingOrLeavingInSchoolTime := true, schoolSignPosted := true, schoolSignDistanceFeet := 500} == some 25)

-- school building, sign at 501 ft (P08 P10): sign beyond 500 feet does not count
#guard (prima_facie_limit {nearSchoolBuilding := true, childrenGoingOrLeavingInSchoolTime := true, schoolSignPosted := true, schoolSignDistanceFeet := 501} == (none : Option Nat))

-- unfenced grounds in use, signed (P09): P09 applies
#guard (prima_facie_limit {nearUnfencedSchoolGrounds := true, unfencedGroundsInUseByChildren := true, schoolSignPosted := true, schoolSignDistanceFeet := 0} == some 25)

-- senior facility, not state highway, signed (P11): P11 applies
#guard (prima_facie_limit {passingSeniorFacility := true, streetIsStateHighway := false, seniorSignPosted := true} == some 25)

-- senior facility on state highway (P11): street other than a state highway
#guard (prima_facie_limit {passingSeniorFacility := true, streetIsStateHighway := true, seniorSignPosted := true} == (none : Option Nat))

-- last day in force (P06 P14): in force until 2031-01-01
#guard (prima_facie_limit {place := .alley, date := {year := 2030, month := 12, day := 31}} == some 15)

-- repeal date (P06 P14): repealed as of January 1, 2031
#guard (prima_facie_limit {place := .alley, date := {year := 2031, month := 1, day := 1}} == (none : Option Nat))

end CaliforniaLaw.VEH.S22352
