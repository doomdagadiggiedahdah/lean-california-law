/-!
# Vehicle Code § 22512

Status: **passed**

## The law

Stats. 1996, Ch. 124, Sec. 128 (AB 3470, 1995-96 session). In force from 1997-01-01.

**P01** Except as otherwise indicated in subdivision (b), none of the following provisions shall apply to the driver or owner of any service vehicle owned or operated by or for or operated under contract with a utility or public utility, whether privately, municipally, or publicly owned, used in the construction, operation, removal, or repair of utility or public utility property or facilities, if warning devices are displayed and when the vehicle is stopped, standing, or parked at the site of work involving the construction, operation, removal, or repair of the utility
or public utility property or facilities upon, in, over, under, or adjacent to a highway, bicycle lane, bikeway, or bicycle path or trail, or of a vehicle, whether privately, municipally, or publicly owned, if warning devices are displayed and when the vehicle is engaged in authorized work on the highway, bicycle lane, bikeway, or bicycle path or trail:

**P02** (a) Sections 21112, 21211, 21707, 21708, 22507.6, 24605, 25253, 25300, 27700, and 27907.

**P03** (b) This chapter, except Sections 22507, 22509, 22515, and 22517.

**P04** (c) Chapter 10 (commencing with Section 22650).
-/

/-!
## Choices made where the text is open

- The (b) exceptions name Sections 22507, 22509, 22515, 22517. I treat only those exact numbers as excluded; a section like 22507.5 in this chapter stays exempt. Please confirm.
- The opening "Except as otherwise indicated in subdivision (b)" is read as only the exceptions inside (b); I did not find anything else it could point to.
- Warning devices are required for both the utility-vehicle class and the authorized-work class (the sentence's "if warning devices are displayed" repeats for the second class).
- "Authorized work", "service vehicle", "at the site of work" are taken as given facts.
- Sections like 22507.5 in this chapter: whether "except Section 22507" also reaches decimal sections numbered under 22507.
-/

/-!
## Points a checker marked as unclear or missing

- the (b) exceptions match whole section numbers only (22507.5 is not 'Section 22507'). This is a reasonable reading.
- membership in 'this chapter' and in Chapter 10 depends on outside facts and is supplied by the inThisChapter/inChapter10 flags. If those flags are set wrongly, the answers change.
-/

namespace CaliforniaLaw.VEH.S22512

/-- Facts about one vehicle and one Vehicle Code provision (VEH 22512). -/
structure Case where
  /-- The vehicle is a service vehicle owned or operated by, for, or under contract with a utility or public utility (private, municipal or public), used in construction, operation, removal or repair of utility property or facilities (P01). -/
  isUtilityServiceVehicle : Bool := false
  /-- The vehicle is stopped, standing or parked at the site of work on utility property or facilities upon, in, over, under or adjacent to a highway, bicycle lane, bikeway, or bicycle path or trail (P01, first class). -/
  atUtilityWorkSite : Bool := false
  /-- The vehicle (any vehicle, utility service vehicles included, private, municipal or public) is engaged in authorized work on the highway, bicycle lane, bikeway, or bicycle path or trail (P01, second class). Independent of `atUtilityWorkSite`. -/
  engagedInAuthorizedWork : Bool := false
  /-- Warning devices are displayed (P01). -/
  warningDevicesDisplayed : Bool := false
  /-- Whole part of the section number of the provision in question, e.g. 22507 for 22507.6 (P02-P04). -/
  sectionNumber : Nat := 0
  /-- Digits after the decimal point of the section number as a Nat (6 for 22507.6, 5 for 22507.5); 0 if the section has no decimal part (P02). -/
  sectionDecimal : Nat := 0
  /-- The provision is in the chapter containing Section 22512 ("this chapter" in P03). -/
  inThisChapter : Bool := false
  /-- The provision is in Chapter 10 commencing with Section 22650 (P04). -/
  inChapter10 : Bool := false
  deriving DecidableEq, Repr

/-- Whether the provision does NOT apply to the driver or owner of the vehicle because of this section (P01-P04). Does NOT cover whether the provision would otherwise apply. -/
/- "none of the following provisions shall apply to the driver or owner of any service vehicle ... used in
   the construction, operation, removal, or repair of utility ... property or facilities, if warning devices
   are displayed and when the vehicle is stopped, standing, or parked at the site of work ... or of a
   vehicle ... if warning devices are displayed and when the vehicle is engaged in authorized work on the
   highway ...: (a) Sections 21112, 21211, 21707, 21708, 22507.6, 24605, 25253, 25300, 27700, and 27907.
   (b) This chapter, except Sections 22507, 22509, 22515, and 22517. (c) Chapter 10 (commencing with
   Section 22650)."
   Warning devices are needed for both classes. The exception list in (b) is matched on whole section
   numbers only (decimal part 0); so 22507.5 is not "Section 22507". -/
def provisionExempt (c : Case) : Bool :=
  let qualifies :=
    c.warningDevicesDisplayed &&
    ((c.isUtilityServiceVehicle && c.atUtilityWorkSite) || c.engagedInAuthorizedWork)
  let inA :=
    (c.sectionDecimal == 0 &&
      [21112, 21211, 21707, 21708, 24605, 25253, 25300, 27700, 27907].contains c.sectionNumber) ||
    (c.sectionNumber == 22507 && c.sectionDecimal == 6)
  let inB :=
    c.inThisChapter &&
    !(c.sectionDecimal == 0 && [22507, 22509, 22515, 22517].contains c.sectionNumber)
  let inC := c.inChapter10
  qualifies && (inA || inB || inC)

#guard provisionExempt { isUtilityServiceVehicle := true, atUtilityWorkSite := true, warningDevicesDisplayed := true, sectionNumber := 21112 } == true
#guard provisionExempt { isUtilityServiceVehicle := true, atUtilityWorkSite := true, warningDevicesDisplayed := true, sectionNumber := 22507, sectionDecimal := 6 } == true
#guard provisionExempt { isUtilityServiceVehicle := true, atUtilityWorkSite := true, warningDevicesDisplayed := true, sectionNumber := 22507, sectionDecimal := 5 } == false
#guard provisionExempt { isUtilityServiceVehicle := true, atUtilityWorkSite := true, warningDevicesDisplayed := false, sectionNumber := 21112 } == false
#guard provisionExempt { isUtilityServiceVehicle := true, atUtilityWorkSite := false, warningDevicesDisplayed := true, sectionNumber := 21112 } == false
#guard provisionExempt { engagedInAuthorizedWork := true, warningDevicesDisplayed := true, sectionNumber := 27907 } == true
#guard provisionExempt { engagedInAuthorizedWork := true, warningDevicesDisplayed := true, sectionNumber := 22510, inThisChapter := true } == true
#guard provisionExempt { engagedInAuthorizedWork := true, warningDevicesDisplayed := true, sectionNumber := 22507, inThisChapter := true } == false
#guard provisionExempt { engagedInAuthorizedWork := true, warningDevicesDisplayed := true, sectionNumber := 22517, inThisChapter := true } == false
#guard provisionExempt { engagedInAuthorizedWork := true, warningDevicesDisplayed := true, sectionNumber := 22650, inChapter10 := true } == true
#guard provisionExempt { engagedInAuthorizedWork := true, warningDevicesDisplayed := true, sectionNumber := 99999 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- utility at site, 21211 (P01 P02): listed in (a)
#guard (provisionExempt {isUtilityServiceVehicle := true, atUtilityWorkSite := true, warningDevicesDisplayed := true, sectionNumber := 21211} == true)

-- utility at site, 27907 (P01 P02): listed in (a)
#guard (provisionExempt {isUtilityServiceVehicle := true, atUtilityWorkSite := true, warningDevicesDisplayed := true, sectionNumber := 27907} == true)

-- utility at site, 22507.6 not in chapter flag (P01 P02): 22507.6 listed in (a)
#guard (provisionExempt {isUtilityServiceVehicle := true, atUtilityWorkSite := true, warningDevicesDisplayed := true, sectionNumber := 22507, sectionDecimal := 6} == true)

-- 22507.6 in this chapter (P02 P03): (a) lists 22507.6 expressly
#guard (provisionExempt {isUtilityServiceVehicle := true, atUtilityWorkSite := true, warningDevicesDisplayed := true, sectionNumber := 22507, sectionDecimal := 6, inThisChapter := true} == true)

-- 22507 in this chapter (P03): 22507 excepted from (b)
#guard (provisionExempt {isUtilityServiceVehicle := true, atUtilityWorkSite := true, warningDevicesDisplayed := true, sectionNumber := 22507, inThisChapter := true} == false)

-- 22509 in this chapter (P03): excepted from (b)
#guard (provisionExempt {isUtilityServiceVehicle := true, atUtilityWorkSite := true, warningDevicesDisplayed := true, sectionNumber := 22509, inThisChapter := true} == false)

-- 22515 in this chapter (P03): excepted from (b)
#guard (provisionExempt {engagedInAuthorizedWork := true, warningDevicesDisplayed := true, sectionNumber := 22515, inThisChapter := true} == false)

-- 22517 in this chapter (P03): excepted from (b)
#guard (provisionExempt {engagedInAuthorizedWork := true, warningDevicesDisplayed := true, sectionNumber := 22517, inThisChapter := true} == false)

-- 22500 in this chapter (P03): rest of chapter covered by (b)
#guard (provisionExempt {isUtilityServiceVehicle := true, atUtilityWorkSite := true, warningDevicesDisplayed := true, sectionNumber := 22500, inThisChapter := true} == true)

-- 22516 in this chapter (P03): between excepted sections, still in chapter
#guard (provisionExempt {isUtilityServiceVehicle := true, atUtilityWorkSite := true, warningDevicesDisplayed := true, sectionNumber := 22516, inThisChapter := true} == true)

-- chapter 10 (P04): (c)
#guard (provisionExempt {isUtilityServiceVehicle := true, atUtilityWorkSite := true, warningDevicesDisplayed := true, sectionNumber := 22651, inChapter10 := true} == true)

-- unlisted provision (P01): not in (a), (b), (c)
#guard (provisionExempt {isUtilityServiceVehicle := true, atUtilityWorkSite := true, warningDevicesDisplayed := true, sectionNumber := 21460} == false)

-- 21211.5 not listed (P02): 21211.5 is not 21211
#guard (provisionExempt {isUtilityServiceVehicle := true, atUtilityWorkSite := true, warningDevicesDisplayed := true, sectionNumber := 21211, sectionDecimal := 5} == false)

-- no warning devices (P01): warning devices required
#guard (provisionExempt {isUtilityServiceVehicle := true, atUtilityWorkSite := true, warningDevicesDisplayed := false, sectionNumber := 21211} == false)

-- authorized work, no warning devices (P01): warning devices required for second class too
#guard (provisionExempt {engagedInAuthorizedWork := true, warningDevicesDisplayed := false, sectionNumber := 21211} == false)

-- utility vehicle not at site (P01): must be at work site or engaged in authorized work
#guard (provisionExempt {isUtilityServiceVehicle := true, warningDevicesDisplayed := true, sectionNumber := 21211} == false)

-- non-utility at site (P01): first class needs utility service vehicle
#guard (provisionExempt {atUtilityWorkSite := true, warningDevicesDisplayed := true, sectionNumber := 21211} == false)

-- any vehicle in authorized work (P01 P02): second class, any vehicle
#guard (provisionExempt {engagedInAuthorizedWork := true, warningDevicesDisplayed := true, sectionNumber := 25300} == true)

-- authorized work, chapter 10 (P01 P04): (c)
#guard (provisionExempt {engagedInAuthorizedWork := true, warningDevicesDisplayed := true, sectionNumber := 22660, inChapter10 := true} == true)

-- defaults (P01): nothing met
#guard (provisionExempt {} == false)

end CaliforniaLaw.VEH.S22512
