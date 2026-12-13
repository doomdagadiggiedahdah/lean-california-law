/-!
# Vehicle Code § 21115

Status: **passed**

## The law

Stats. 1999, Ch. 140, Sec. 4 (SB 186, 1999-00 session). In force from 2000-01-01.

**P01** (a) If a local authority finds that a highway under its jurisdiction is located adjacent to, or provides access to, a golf course and between the golf course and the place where golf carts are parked or stored or is within or bounded by a real estate development offering golf facilities and is designed and constructed, so as to safely permit the use of regular vehicular traffic and also the driving of golf carts on the highway, the local authority may, by resolution or ordinance, designate the highway or portion of the highway for combined use and prescribe rules and regulations that shall have the force of law.

**P02** No highway shall be so designated for a distance of more than one mile from the golf course if the highway is not located within a development or beyond the area of a development, provided, the finding of the local authority in this respect shall be conclusive.

**P03** Upon the designation becoming effective it shall be lawful to drive golf carts upon the highway in accordance with the prescribed rules and regulations.

**P04** The rules and regulations may establish crossing zones and speed limits and other operating standards but shall not require that the golf carts conform to any requirements of this code with respect to registration, licensing, or equipment, except that if operated during darkness the golf cart shall be subject to the provisions of Section 24001.5 regarding equipment.

**P05** The rules and regulations shall not be effective until appropriate signs giving notice thereof are posted along the highway affected.

**P06** A “real estate development offering golf facilities,” for purposes of this section, means an area of single-family or multiple-family residences, the owners or occupants of which are eligible for membership in, or the use of, one or more golf courses within the development by virtue of their ownership or occupancy of a residential dwelling unit in the development.

**P07** (b) For purposes of this section, a “golf cart” includes a low-speed vehicle.
-/

/-!
## Choices made where the text is open

- P01 mixes "and" and "or" without brackets. I read it as (adjacent or access, AND between course and cart parking) OR (within or bounded by a qualifying development), with the safe-design finding required either way. Is that the intended grouping?
- P03 makes driving lawful "upon the designation becoming effective", while P05 says the rules are not effective until signs are posted. I require both designation and signs for lawful driving. Is that right?
- P02 limits designation to one mile only "if the highway is not located within a development". I require the one-mile finding in all cases, since the header says it is true when the whole portion is in a development.
- The rule that the rules may not require registration, licensing or other equipment (P04) is not modelled beyond the darkness exception.
- lawfulToDriveGolfCarts when the designation is effective but signs are not posted: P03 makes driving lawful "upon the designation becoming effective", while P05 delays the rules until signs are posted.
- Highway within a qualifying development but findsWithinOneMileLimit false: P02's limit applies only outside a development.
-/

/-!
## Points a checker marked as unclear or missing

- P03 makes driving lawful 'upon the designation becoming effective ... in accordance with the prescribed rules', and P05 delays the rules until signs are posted. The code requires signs before driving is lawful, which is a fair way to read the two together.
- The code applies the safe-design finding to both location alternatives. P01 is long, and this is the sensible reading.
- The code requires findsWithinOneMileLimit even for a highway inside a development. The field is defined to be true in that case, so the outcome matches P02.
-/

namespace CaliforniaLaw.VEH.S21115

/-- Facts about a highway proposed for combined golf cart and vehicle use (P01-P07). Where P01/P02 turn on what the local authority "finds", the fields record the authority's finding, not an outside view. -/
structure Case where
  /-- The highway is under the local authority's jurisdiction (P01). Objective fact. -/
  underLocalJurisdiction : Bool := true
  /-- The authority finds the highway is adjacent to a golf course or provides access to one (P01). -/
  findsAdjacentToOrAccessToCourse : Bool := false
  /-- The authority finds the highway lies between the golf course and the place where golf carts are parked or stored (P01). -/
  findsBetweenCourseAndCartParking : Bool := false
  /-- The authority finds the highway is within or bounded by a development, which must satisfy the next two fields (P01, P06). -/
  findsWithinOrBoundedByDevelopment : Bool := false
  /-- The development is an area of single- or multiple-family residences (P06). Objective. -/
  developmentIsResidential : Bool := false
  /-- Owners or occupants of the development's residences are eligible for membership in or use of a golf course within the development by virtue of owning or occupying a dwelling unit (P06). Without this the development does not count. -/
  residentsEligibleForGolfCourseInDevelopment : Bool := false
  /-- The authority finds the highway is designed and constructed to safely permit regular vehicular traffic and also golf carts (P01). -/
  findsSafelyDesigned : Bool := false
  /-- The authority finds that the highway portion to be designated, where it is not within or beyond the area of a development, extends no more than one mile from the golf course (P02). This finding is conclusive; do not recompute from measurements. True also if the whole portion is within a development. -/
  findsWithinOneMileLimit : Bool := false
  /-- Appropriate signs giving notice of the rules are posted along the affected highway (P05). -/
  signsPosted : Bool := false
  /-- The designation (resolution or ordinance) has become effective (P03). -/
  designationEffective : Bool := false
  /-- The golf cart is operated during darkness (P04). -/
  operatedInDarkness : Bool := false
  deriving DecidableEq, Repr

-- P06: a qualifying "real estate development offering golf facilities".
def qualifyingDevelopment (c : Case) : Bool :=
  c.findsWithinOrBoundedByDevelopment && c.developmentIsResidential
    && c.residentsEligibleForGolfCourseInDevelopment

/-- True if the local authority may designate the highway (or portion) for combined use (P01, P02): jurisdiction, safe-design finding, a location finding (adjacent/access and between, or within a qualifying development), and the one-mile finding. Does NOT cover the content of the rules. -/
-- "If a local authority finds that a highway under its jurisdiction is located adjacent to,
-- or provides access to, a golf course and between the golf course and the place where golf
-- carts are parked or stored or is within or bounded by a real estate development offering
-- golf facilities and is designed and constructed, so as to safely permit the use of regular
-- vehicular traffic and also the driving of golf carts on the highway, the local authority
-- may ... designate" / "No highway shall be so designated for a distance of more than one
-- mile from the golf course if the highway is not located within a development ..."
-- Reading: (adjacent-or-access AND between) OR (qualifying development); the safe-design
-- finding applies to both alternatives.
def mayDesignate (c : Case) : Bool :=
  c.underLocalJurisdiction
    && c.findsSafelyDesigned
    && ((c.findsAdjacentToOrAccessToCourse && c.findsBetweenCourseAndCartParking)
        || qualifyingDevelopment c)
    && c.findsWithinOneMileLimit

/-- True if the rules and regulations are in effect (P05): designation effective and signs posted. -/
-- "The rules and regulations shall not be effective until appropriate signs giving notice
-- thereof are posted along the highway affected."
def rulesInEffect (c : Case) : Bool := c.designationEffective && c.signsPosted

/-- True if it is lawful to drive golf carts (including low-speed vehicles, P07) on the highway under the rules (P03): designation effective and signs posted. Does NOT cover compliance with the rules themselves. -/
-- "Upon the designation becoming effective it shall be lawful to drive golf carts upon the
-- highway in accordance with the prescribed rules and regulations."
-- Reading: the rules (and so the lawfulness) wait on signs (P05), as the header says.
def lawfulToDriveGolfCarts (c : Case) : Bool := rulesInEffect c

/-- True if the golf cart is subject to Section 24001.5 equipment requirements (P04): operated during darkness. The rules may not impose other code registration, licensing or equipment requirements. -/
-- "except that if operated during darkness the golf cart shall be subject to the provisions
-- of Section 24001.5 regarding equipment."
def subjectToSection24001_5 (c : Case) : Bool := c.operatedInDarkness

#guard mayDesignate {} == false
#guard mayDesignate { findsSafelyDesigned := true, findsWithinOneMileLimit := true, findsAdjacentToOrAccessToCourse := true, findsBetweenCourseAndCartParking := true } == true
#guard mayDesignate { findsSafelyDesigned := true, findsWithinOneMileLimit := true, findsAdjacentToOrAccessToCourse := true } == false
#guard mayDesignate { findsSafelyDesigned := true, findsWithinOneMileLimit := true, findsBetweenCourseAndCartParking := true } == false
#guard mayDesignate { findsSafelyDesigned := true, findsWithinOneMileLimit := true, findsWithinOrBoundedByDevelopment := true, developmentIsResidential := true, residentsEligibleForGolfCourseInDevelopment := true } == true
#guard mayDesignate { findsSafelyDesigned := true, findsWithinOneMileLimit := true, findsWithinOrBoundedByDevelopment := true, developmentIsResidential := true } == false
#guard mayDesignate { findsSafelyDesigned := true, findsAdjacentToOrAccessToCourse := true, findsBetweenCourseAndCartParking := true } == false
#guard mayDesignate { findsWithinOneMileLimit := true, findsAdjacentToOrAccessToCourse := true, findsBetweenCourseAndCartParking := true } == false
#guard mayDesignate { underLocalJurisdiction := false, findsSafelyDesigned := true, findsWithinOneMileLimit := true, findsAdjacentToOrAccessToCourse := true, findsBetweenCourseAndCartParking := true } == false
#guard rulesInEffect { designationEffective := true, signsPosted := true } == true
#guard rulesInEffect { designationEffective := true } == false
#guard rulesInEffect { signsPosted := true } == false
#guard lawfulToDriveGolfCarts { designationEffective := true, signsPosted := true } == true
#guard lawfulToDriveGolfCarts { designationEffective := true } == false
#guard subjectToSection24001_5 { operatedInDarkness := true } == true
#guard subjectToSection24001_5 {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- adjacent and between, safe, within mile (P01 P02): all findings made
#guard (mayDesignate {findsAdjacentToOrAccessToCourse := true, findsBetweenCourseAndCartParking := true, findsSafelyDesigned := true, findsWithinOneMileLimit := true} == true)

-- adjacent but not between (P01): must also be between course and cart parking
#guard (mayDesignate {findsAdjacentToOrAccessToCourse := true, findsSafelyDesigned := true, findsWithinOneMileLimit := true} == false)

-- between but not adjacent (P01): must be adjacent to or provide access to course
#guard (mayDesignate {findsBetweenCourseAndCartParking := true, findsSafelyDesigned := true, findsWithinOneMileLimit := true} == false)

-- qualifying development (P01 P06): within real estate development offering golf facilities
#guard (mayDesignate {findsWithinOrBoundedByDevelopment := true, developmentIsResidential := true, residentsEligibleForGolfCourseInDevelopment := true, findsSafelyDesigned := true, findsWithinOneMileLimit := true} == true)

-- development not residential (P06): definition requires residences
#guard (mayDesignate {findsWithinOrBoundedByDevelopment := true, developmentIsResidential := false, residentsEligibleForGolfCourseInDevelopment := true, findsSafelyDesigned := true, findsWithinOneMileLimit := true} == false)

-- residents not eligible (P06): definition requires eligibility by virtue of ownership/occupancy
#guard (mayDesignate {findsWithinOrBoundedByDevelopment := true, developmentIsResidential := true, residentsEligibleForGolfCourseInDevelopment := false, findsSafelyDesigned := true, findsWithinOneMileLimit := true} == false)

-- not safely designed (P01): safe design finding required
#guard (mayDesignate {findsAdjacentToOrAccessToCourse := true, findsBetweenCourseAndCartParking := true, findsSafelyDesigned := false, findsWithinOneMileLimit := true} == false)

-- beyond one mile (P02): no designation more than one mile from course
#guard (mayDesignate {findsAdjacentToOrAccessToCourse := true, findsBetweenCourseAndCartParking := true, findsSafelyDesigned := true, findsWithinOneMileLimit := false} == false)

-- not under jurisdiction (P01): highway must be under its jurisdiction
#guard (mayDesignate {underLocalJurisdiction := false, findsAdjacentToOrAccessToCourse := true, findsBetweenCourseAndCartParking := true, findsSafelyDesigned := true, findsWithinOneMileLimit := true} == false)

-- rules effective with signs (P05): designation effective and signs posted
#guard (rulesInEffect {designationEffective := true, signsPosted := true} == true)

-- rules not effective without signs (P05): not effective until signs posted
#guard (rulesInEffect {designationEffective := true, signsPosted := false} == false)

-- signs but no designation (P03 P05): no effective designation
#guard (rulesInEffect {designationEffective := false, signsPosted := true} == false)

-- lawful to drive (P03 P05): designation effective and rules in effect
#guard (lawfulToDriveGolfCarts {designationEffective := true, signsPosted := true} == true)

-- not lawful without designation (P03): lawful only upon designation becoming effective
#guard (lawfulToDriveGolfCarts {designationEffective := false, signsPosted := true} == false)

-- not lawful with nothing (P03): no designation, no signs
#guard (lawfulToDriveGolfCarts {} == false)

-- darkness equipment (P04): during darkness subject to 24001.5
#guard (subjectToSection24001_5 {operatedInDarkness := true} == true)

-- daylight (P04): rules may not impose equipment requirements otherwise
#guard (subjectToSection24001_5 {operatedInDarkness := false} == false)

end CaliforniaLaw.VEH.S21115
