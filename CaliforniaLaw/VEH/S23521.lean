/-!
# Vehicle Code § 23521

Status: **passed**

## The law

Stats. 2004, Ch. 551, Sec. 14 (SB 1697, 2003-04 session). In force from 2005-09-20.

**P01** (a) Any finding of a juvenile court judge, juvenile hearing officer, or referee of a juvenile court of a commission of an offense in any state, territory, possession of the United States, the District of Columbia, the Commonwealth of Puerto Rico, or the Dominion of Canada that, if committed in this state, would be a violation of Section 23152, is a conviction of a violation of Section 23152 for the purposes of
Sections 13352, 13352.3, 13352.4, and 13352.5, and the finding of a juvenile court judge, juvenile hearing officer, or referee of a juvenile court of a commission of an offense that, if committed in this state, would be a violation of Section 23153 is a conviction of a violation of Section 23153 for the purposes of Sections 13352 and 13352.3.

**P02** (b) This section shall become operative on September 20, 2005.
-/

/-!
## Choices made where the text is open

- The operative date (2005-09-20) is tested against the date the question is asked (asOf), as the header says. Does it instead depend on the date of the finding or of the offense?
- Whether the foreign offense "would be a violation of Section 23152 or 23153 if committed in this state" is taken as given in the Case.
- The Case has only one section number at a time; a finding can be a conviction for some listed sections and not others.
- A 23153-equivalent finding from a place outside the listed jurisdictions: the 23153 clause of P01 does not repeat the list of jurisdictions, so it may or may not be limited to them.
- Whether the operative date (P02) is measured by the date the question is asked or the date of the finding/offense; only asOf is tested.
-/

/-!
## Points a checker marked as unclear or missing

- The place list ('in any state, territory, ... Dominion of Canada') appears only in the 23152 clause. The code applies no place limit to 23153 findings. That follows the literal text; a reader could also carry the list over to the 23153 clause.
- The operative date (P02) is checked against the date the question is asked (asOf), not the date of the finding. The text does not say which date matters.
-/

namespace CaliforniaLaw.VEH.S23521

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2005
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Which Vehicle Code section the out-of-state offense would violate if committed in California. -/
inductive Offense where
  /-- Would violate Section 23152 (P01). -/
  | s23152
  /-- Would violate Section 23153 (P01). -/
  | s23153
  /-- Neither. -/
  | neither
  deriving DecidableEq, Repr

/-- A juvenile finding from another jurisdiction (VEH 23521). -/
structure Case where
  /-- The finding was made by a juvenile court judge, juvenile hearing officer or juvenile court referee (P01). -/
  byJuvenileOfficer : Bool := true
  /-- The offense was committed in a state, territory or possession of the US, DC, Puerto Rico, or the Dominion of Canada (P01). -/
  inListedJurisdiction : Bool := true
  /-- What the offense would be if committed in California (P01). -/
  offense : Offense := Offense.neither
  /-- The Vehicle Code section for whose purposes the question is asked, e.g. 13352, 13352.3, 13352.4, 13352.5 (P01). Use 13352.3 as 13352 followed by 3 only via `sectionTag`. -/
  sectionNumber : Nat := 13352
  /-- Decimal suffix of the section: 13352.3 has sectionNumber 13352 and sectionSuffix 3; 0 if none, and 13352.4 and 13352.5 likewise (P01). -/
  sectionSuffix : Nat := 0
  /-- The date on which the question is asked; the section is operative from 2005-09-20 (P02). -/
  asOf : Date := {}
  deriving DecidableEq, Repr

/-- Helper: date a is on or after date b. -/
def dateGE (a b : Date) : Bool :=
  a.year > b.year ||
  (a.year == b.year && (a.month > b.month || (a.month == b.month && a.day >= b.day)))

/-- Helper: section is 13352, 13352.3, 13352.4 or 13352.5. -/
def isListed23152Section (c : Case) : Bool :=
  c.sectionNumber == 13352 && (c.sectionSuffix == 0 || c.sectionSuffix == 3 || c.sectionSuffix == 4 || c.sectionSuffix == 5)

/-- Helper: section is 13352 or 13352.3. -/
def isListed23153Section (c : Case) : Bool :=
  c.sectionNumber == 13352 && (c.sectionSuffix == 0 || c.sectionSuffix == 3)

/-- Whether the finding is treated as a conviction of 23152 or 23153 for the asked section: 23152 findings count for 13352, 13352.3, 13352.4, 13352.5; 23153 findings count for 13352 and 13352.3 only; only on or after 2005-09-20. Does NOT cover what consequences follow. -/
-- "(a) Any finding of a juvenile court judge, juvenile hearing officer, or referee of a juvenile court
--  of a commission of an offense in any state, territory, possession ... or the Dominion of Canada that, if
--  committed in this state, would be a violation of Section 23152, is a conviction ... for the purposes of
--  Sections 13352, 13352.3, 13352.4, and 13352.5, and ... 23153 ... for the purposes of Sections 13352 and 13352.3."
-- "(b) This section shall become operative on September 20, 2005."
def countsAsConviction (c : Case) : Bool :=
  dateGE c.asOf { year := 2005, month := 9, day := 20 } &&
  c.byJuvenileOfficer &&
  -- The place list appears only in the 23152 clause; the 23153 clause names no places,
  -- so no place limit is applied to it (see the open points above).
  (match c.offense with
   | Offense.s23152 => c.inListedJurisdiction && isListed23152Section c
   | Offense.s23153 => isListed23153Section c
   | Offense.neither => false)

#guard countsAsConviction { offense := Offense.s23152, asOf := { year := 2005, month := 9, day := 20 } } == true
#guard countsAsConviction { offense := Offense.s23152, asOf := { year := 2005, month := 9, day := 19 } } == false
#guard countsAsConviction { offense := Offense.s23152, asOf := { year := 2006, month := 1, day := 1 }, sectionSuffix := 5 } == true
#guard countsAsConviction { offense := Offense.s23153, asOf := { year := 2006, month := 1, day := 1 }, sectionSuffix := 4 } == false
#guard countsAsConviction { offense := Offense.s23153, asOf := { year := 2006, month := 1, day := 1 }, sectionSuffix := 3 } == true
#guard countsAsConviction { offense := Offense.neither, asOf := { year := 2006, month := 1, day := 1 } } == false
#guard countsAsConviction { offense := Offense.s23152, asOf := { year := 2005, month := 10, day := 1 }, byJuvenileOfficer := false } == false
#guard countsAsConviction { offense := Offense.s23152, asOf := { year := 2005, month := 10, day := 1 }, inListedJurisdiction := false } == false
#guard countsAsConviction { offense := Offense.s23152, asOf := { year := 2004, month := 12, day := 31 } } == false
#guard countsAsConviction { offense := Offense.s23153, inListedJurisdiction := false, asOf := { year := 2006 } } == true
#guard countsAsConviction { offense := Offense.s23152, asOf := { year := 2005, month := 10, day := 1 }, sectionSuffix := 2 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 23152 finding, sec 13352, on operative day (P01 P02): 23152 finding counts for 13352; operative 2005-09-20
#guard (countsAsConviction {offense := Offense.s23152, asOf := {year := 2005, month := 9, day := 20}} == true)

-- 23152 finding, day before operative (P01 P02): not yet operative
#guard (countsAsConviction {offense := Offense.s23152, asOf := {year := 2005, month := 9, day := 19}} == false)

-- 23152 finding, day after operative (P01 P02): operative
#guard (countsAsConviction {offense := Offense.s23152, asOf := {year := 2005, month := 9, day := 21}} == true)

-- 23152 finding, previous month (P02): before 2005-09-20
#guard (countsAsConviction {offense := Offense.s23152, asOf := {year := 2005, month := 8, day := 31}} == false)

-- 23152 finding, earlier year (P02): before operative date
#guard (countsAsConviction {offense := Offense.s23152, asOf := {year := 2004, month := 12, day := 31}} == false)

-- 23152 finding, sec 13352.3 (P01): 13352.3 listed for 23152
#guard (countsAsConviction {offense := Offense.s23152, sectionNumber := 13352, sectionSuffix := 3, asOf := {year := 2010, month := 1, day := 1}} == true)

-- 23152 finding, sec 13352.4 (P01): 13352.4 listed for 23152
#guard (countsAsConviction {offense := Offense.s23152, sectionNumber := 13352, sectionSuffix := 4, asOf := {year := 2010, month := 1, day := 1}} == true)

-- 23152 finding, sec 13352.5 (P01): 13352.5 listed for 23152
#guard (countsAsConviction {offense := Offense.s23152, sectionNumber := 13352, sectionSuffix := 5, asOf := {year := 2010, month := 1, day := 1}} == true)

-- 23152 finding, sec 13352.6 (P01): 13352.6 not listed
#guard (countsAsConviction {offense := Offense.s23152, sectionNumber := 13352, sectionSuffix := 6, asOf := {year := 2010, month := 1, day := 1}} == false)

-- 23152 finding, sec 13353 (P01): 13353 not listed
#guard (countsAsConviction {offense := Offense.s23152, sectionNumber := 13353, sectionSuffix := 0, asOf := {year := 2010, month := 1, day := 1}} == false)

-- 23153 finding, sec 13352 (P01): 23153 counts for 13352
#guard (countsAsConviction {offense := Offense.s23153, asOf := {year := 2010, month := 1, day := 1}} == true)

-- 23153 finding, sec 13352.3 (P01): 23153 counts for 13352.3
#guard (countsAsConviction {offense := Offense.s23153, sectionNumber := 13352, sectionSuffix := 3, asOf := {year := 2010, month := 1, day := 1}} == true)

-- 23153 finding, sec 13352.4 (P01): 23153 only for 13352 and 13352.3
#guard (countsAsConviction {offense := Offense.s23153, sectionNumber := 13352, sectionSuffix := 4, asOf := {year := 2010, month := 1, day := 1}} == false)

-- 23153 finding, sec 13352.5 (P01): 23153 only for 13352 and 13352.3
#guard (countsAsConviction {offense := Offense.s23153, sectionNumber := 13352, sectionSuffix := 5, asOf := {year := 2010, month := 1, day := 1}} == false)

-- 23153 finding before operative (P01 P02): not yet operative
#guard (countsAsConviction {offense := Offense.s23153, asOf := {year := 2005, month := 9, day := 19}} == false)

-- neither offense (P01): only 23152/23153 equivalents covered
#guard (countsAsConviction {offense := Offense.neither, asOf := {year := 2010, month := 1, day := 1}} == false)

-- 23152 not by juvenile officer (P01): section covers only findings of juvenile judge, hearing officer or referee
#guard (countsAsConviction {byJuvenileOfficer := false, offense := Offense.s23152, asOf := {year := 2010, month := 1, day := 1}} == false)

-- 23152 outside listed jurisdictions (P01): 23152 clause limited to listed jurisdictions
#guard (countsAsConviction {inListedJurisdiction := false, offense := Offense.s23152, asOf := {year := 2010, month := 1, day := 1}} == false)

-- audit 1 case 0 (whole section): The other side would say the 23153 clause borrows the list of places from the 23152 clause. But the 23153 clause has no list of places at all, while the 23152 clause has one, so the words do not limit it by place. A finding by a juvenile officer, asked about for Section 13352 in 2006 (after the September 20, 2005 start date), counts as a conviction.
#guard (countsAsConviction { offense := Offense.s23153, inListedJurisdiction := false, asOf := { year := 2006 } } == true)

end CaliforniaLaw.VEH.S23521
