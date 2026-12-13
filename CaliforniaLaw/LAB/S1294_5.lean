/-!
# Labor Code § 1294.5

Status: **passed**

## The law

Stats. 1994, Ch. 1175, Sec. 12 (AB 1900, 1993-94 session). In force from 1995-01-01.

**P01** (a) Minors 16 and 17 years of age may work in gas service stations in the following activities:

**P02** (1) Dispensing gas or oil.

**P03** (2) Courtesy service.
(3) Car cleaning, washing, and polishing.

**P04** (4) Activities specified in Section 1294.3.

**P05** (b) No minor 16 or 17 years of age may perform work in gas service stations that involves the use of pits, racks, or lifting apparatus, or that involves the inflation of any tire mounted on a rim equipped with a removable retaining ring.

**P06** (c) Minors under the age of 16 years may be employed in gas service stations to perform only those activities specified in Section 1294.3.
-/

/-!
## Choices made where the text is open

- Section 1294.3 activities are treated as given. The text says nothing on whether a 1294.3 activity that involves pits or racks is allowed at 16-17. I follow the header: list both entries and the pits/racks one bars it.
- For ages 18 and over the section sets no limit, so I return true. This follows the header note.
- Age 16-17 doing an `other` activity (not listed, not barred by (b)): subdivision (a) says such minors "may work" in the listed activities but does not say "only", so whether unlisted work is barred is not forced by the words.
- An empty activity list: no work is described, so the result is a matter of convention.
-/

/-!
## Points a checker marked as unclear or missing

- Take an under-16 doing a 1294.3 activity that also involves pits, racks, or lifts, entered as both list items. The code disallows it, but P05 is worded only for 16/17-year-olds, and P06 permits any 1294.3 activity. The answer depends on what 1294.3 contains, which is outside this section.
-/

namespace CaliforniaLaw.LAB.S1294_5

/-- One kind of work a minor does at a gas service station. -/
inductive Activity where
  /-- P02: dispensing gas or oil. -/
  | dispensingGasOrOil
  /-- P03: courtesy service. -/
  | courtesyService
  /-- P03: car cleaning, washing, and polishing. -/
  | carCleaning
  /-- P04, P06: an activity specified in Section 1294.3 (a separate section; treated as given). -/
  | section1294_3Activity
  /-- P05: work involving the use of pits, racks, or lifting apparatus. -/
  | pitsRacksOrLifts
  /-- P05: work involving inflating any tire mounted on a rim with a removable retaining ring. -/
  | inflatingRingedTire
  /-- Any other work at the station not listed above. -/
  | other
  deriving DecidableEq, Repr

/-- A minor working at a gas service station. -/
structure Case where
  /-- P01, P06: the minor's age in whole years. -/
  age : Nat := 16
  /-- P01-P06: every activity the minor does or is asked to do at the station. An activity that is both a listed one and also involves pits/racks/lifts or ringed-tire inflation must list both entries. -/
  activities : List Activity := []
  deriving DecidableEq, Repr

/- "(a) Minors 16 and 17 years of age may work in gas service stations in the following
   activities: (1) Dispensing gas or oil. (2) Courtesy service. (3) Car cleaning, washing, and
   polishing. (4) Activities specified in Section 1294.3."
   "(b) No minor 16 or 17 ... may perform work ... that involves the use of pits, racks, or
   lifting apparatus, or ... inflation of any tire mounted on a rim equipped with a removable
   retaining ring." (pits/racks and ringed-tire are simply not in the allowed list) -/
def allowedAt16 : Activity → Bool
  | Activity.dispensingGasOrOil => true
  | Activity.courtesyService => true
  | Activity.carCleaning => true
  | Activity.section1294_3Activity => true
  | Activity.pitsRacksOrLifts => false
  | Activity.inflatingRingedTire => false
  | Activity.other => false

/-- True if all of the minor's work at the gas service station is allowed by this section. Age 16-17: only dispensing gas/oil, courtesy service, car cleaning, and Section 1294.3 activities, and never pits/racks/lifts or ringed-tire inflation; any `other` activity is not allowed. Under 16: only Section 1294.3 activities. Age 18 or more: the section sets no limit, so true. Does NOT cover hours, permits, or other sections' limits. -/
/- "(c) Minors under the age of 16 years may be employed in gas service stations to perform only
   those activities specified in Section 1294.3." -/
def workAllowed (c : Case) : Bool :=
  if c.age ≥ 18 then true
  else if c.age < 16 then c.activities.all (fun a => a == Activity.section1294_3Activity)
  else c.activities.all allowedAt16

#guard workAllowed { age := 16, activities := [Activity.dispensingGasOrOil, Activity.carCleaning] }
#guard workAllowed { age := 17, activities := [Activity.courtesyService, Activity.section1294_3Activity] }
#guard !workAllowed { age := 16, activities := [Activity.pitsRacksOrLifts] }
#guard !workAllowed { age := 17, activities := [Activity.dispensingGasOrOil, Activity.inflatingRingedTire] }
#guard !workAllowed { age := 16, activities := [Activity.other] }
#guard !workAllowed { age := 15, activities := [Activity.dispensingGasOrOil] }
#guard workAllowed { age := 15, activities := [Activity.section1294_3Activity] }
#guard workAllowed { age := 18, activities := [Activity.pitsRacksOrLifts, Activity.other] }
#guard workAllowed { age := 15, activities := [] }
#guard !workAllowed { age := 17, activities := [Activity.carCleaning, Activity.pitsRacksOrLifts] }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 16 dispensing gas (P01 P02): listed activity
#guard (workAllowed {age := 16, activities := [Activity.dispensingGasOrOil]} == true)

-- 17 courtesy and cleaning (P01 P03): listed activities
#guard (workAllowed {age := 17, activities := [Activity.courtesyService, Activity.carCleaning]} == true)

-- 17 1294.3 activity (P01 P04): listed activity
#guard (workAllowed {age := 17, activities := [Activity.section1294_3Activity]} == true)

-- 16 pits (P05): pits/racks/lifts barred
#guard (workAllowed {age := 16, activities := [Activity.pitsRacksOrLifts]} == false)

-- 17 dispensing plus pits (P02 P05): pits barred even with listed activity
#guard (workAllowed {age := 17, activities := [Activity.dispensingGasOrOil, Activity.pitsRacksOrLifts]} == false)

-- 16 ringed tire (P05): ringed tire inflation barred
#guard (workAllowed {age := 16, activities := [Activity.inflatingRingedTire]} == false)

-- 17 cleaning plus ringed tire (P03 P05): ringed tire barred
#guard (workAllowed {age := 17, activities := [Activity.carCleaning, Activity.inflatingRingedTire]} == false)

-- 15 1294.3 activity (P06): under 16 may do 1294.3 activities
#guard (workAllowed {age := 15, activities := [Activity.section1294_3Activity]} == true)

-- 15 dispensing gas (P06): under 16 only 1294.3 activities
#guard (workAllowed {age := 15, activities := [Activity.dispensingGasOrOil]} == false)

-- 15 courtesy (P06): only 1294.3
#guard (workAllowed {age := 15, activities := [Activity.courtesyService]} == false)

-- 14 1294.3 plus courtesy (P06): courtesy not a 1294.3 activity
#guard (workAllowed {age := 14, activities := [Activity.section1294_3Activity, Activity.courtesyService]} == false)

-- 15 pits (P06): only 1294.3
#guard (workAllowed {age := 15, activities := [Activity.pitsRacksOrLifts]} == false)

-- 15 other (P06): only 1294.3
#guard (workAllowed {age := 15, activities := [Activity.other]} == false)

-- 18 pits (P01 P05): section covers only 17 and under
#guard (workAllowed {age := 18, activities := [Activity.pitsRacksOrLifts]} == true)

-- 18 ringed tire (P05): no limit at 18
#guard (workAllowed {age := 18, activities := [Activity.inflatingRingedTire, Activity.other]} == true)

-- 17 all listed activities (P01 P02 P03 P04): all listed
#guard (workAllowed {age := 17, activities := [Activity.dispensingGasOrOil, Activity.courtesyService, Activity.carCleaning, Activity.section1294_3Activity]} == true)

end CaliforniaLaw.LAB.S1294_5
