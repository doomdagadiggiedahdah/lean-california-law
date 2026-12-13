/-!
# Civil Code § 1746.4

Status: **passed**

## The law

Stats. 2005, Ch. 638, Sec. 2 (AB 1179, 2005-06 session). In force from 2006-01-01.

**P01** A suspected violation of this title may be reported to a city attorney, county counsel, or district attorney by a parent, legal guardian, or other adult acting on behalf of a minor to whom a violent video game has been sold or rented.

**P02** A violation of this title may be prosecuted by any city attorney, county counsel, or district attorney.
-/

/-!
## Choices made where the text is open

- "May be prosecuted by any city attorney, county counsel, or district attorney" does not say whether other offices are barred. It is modelled as only these three.
- The header has no field for whether the game is actually a "violent video game" or whether a violation occurred; neither is checked.
-/

/-!
## Points a checker marked as unclear or missing

- P01's 'acting on behalf of a minor to whom a violent video game has been sold or rented' is applied by the code to parents and guardians too (gameSoldOrRentedToMinor is required for every reporter). This is a fair reading of the phrase.
- there is no separate adulthood fact. 'Other adult' is folded into the enum value otherAdultOnBehalfOfMinor, so a non-adult acting for the minor is expressible only as Reporter.other.
-/

namespace CaliforniaLaw.CIV.S1746_4

/-- The kind of person making a report (P01). -/
inductive Reporter where
  /-- A parent of the minor. -/
  | parent
  /-- A legal guardian of the minor. -/
  | legalGuardian
  /-- Another adult acting on behalf of the minor. -/
  | otherAdultOnBehalfOfMinor
  /-- Anyone else (e.g. an adult not acting on behalf of the minor). -/
  | other
  deriving DecidableEq, Repr

/-- The kind of public office involved (P01, P02). -/
inductive Office where
  | cityAttorney
  | countyCounsel
  | districtAttorney
  /-- Any other office or agency. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one report or prosecution under this title (violent video game law). -/
structure Case where
  /-- Who is reporting (P01). -/
  reporter : Reporter := Reporter.other
  /-- A violent video game was sold or rented to the minor on whose behalf the report is made (P01). -/
  gameSoldOrRentedToMinor : Bool := false
  /-- Office receiving the report (P01). -/
  reportedTo : Office := Office.other
  /-- Office that would prosecute the violation (P02). -/
  prosecutor : Office := Office.other
  deriving DecidableEq, Repr

/-- 1 if this section authorizes the report of a suspected violation: reporter is a parent, legal
guardian or other adult acting for the minor, a violent video game was sold or rented to that minor,
and it is reported to a city attorney, county counsel or district attorney; else 0. Does not cover
whether a violation actually occurred. -/
/- P01: "A suspected violation of this title may be reported to a city attorney, county counsel, or
district attorney by a parent, legal guardian, or other adult acting on behalf of a minor to whom a
violent video game has been sold or rented." -/
def reportAuthorized (c : Case) : Nat :=
  let reporterOk :=
    match c.reporter with
    | Reporter.parent => true
    | Reporter.legalGuardian => true
    | Reporter.otherAdultOnBehalfOfMinor => true
    | Reporter.other => false
  let officeOk :=
    match c.reportedTo with
    | Office.cityAttorney => true
    | Office.countyCounsel => true
    | Office.districtAttorney => true
    | Office.other => false
  if reporterOk && c.gameSoldOrRentedToMinor && officeOk then 1 else 0

/-- 1 if the `prosecutor` office is a city attorney, county counsel or district attorney (who may
prosecute a violation of this title); else 0. -/
/- P02: "A violation of this title may be prosecuted by any city attorney, county counsel, or district
attorney." -/
def mayProsecute (c : Case) : Nat :=
  match c.prosecutor with
  | Office.cityAttorney => 1
  | Office.countyCounsel => 1
  | Office.districtAttorney => 1
  | Office.other => 0

#guard reportAuthorized { reporter := Reporter.parent, gameSoldOrRentedToMinor := true, reportedTo := Office.cityAttorney } == 1
#guard reportAuthorized { reporter := Reporter.legalGuardian, gameSoldOrRentedToMinor := true, reportedTo := Office.countyCounsel } == 1
#guard reportAuthorized { reporter := Reporter.otherAdultOnBehalfOfMinor, gameSoldOrRentedToMinor := true, reportedTo := Office.districtAttorney } == 1
#guard reportAuthorized { reporter := Reporter.other, gameSoldOrRentedToMinor := true, reportedTo := Office.cityAttorney } == 0
#guard reportAuthorized { reporter := Reporter.parent, gameSoldOrRentedToMinor := false, reportedTo := Office.cityAttorney } == 0
#guard reportAuthorized { reporter := Reporter.parent, gameSoldOrRentedToMinor := true, reportedTo := Office.other } == 0
#guard reportAuthorized {} == 0
#guard mayProsecute { prosecutor := Office.cityAttorney } == 1
#guard mayProsecute { prosecutor := Office.countyCounsel } == 1
#guard mayProsecute { prosecutor := Office.districtAttorney } == 1
#guard mayProsecute { prosecutor := Office.other } == 0
#guard mayProsecute {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- parent to district attorney (P01): parent, game sold/rented to minor, listed office
#guard (reportAuthorized ({reporter := Reporter.parent, gameSoldOrRentedToMinor := true, reportedTo := Office.districtAttorney} : Case) == 1)

-- guardian to city attorney (P01): legal guardian, listed office
#guard (reportAuthorized ({reporter := Reporter.legalGuardian, gameSoldOrRentedToMinor := true, reportedTo := Office.cityAttorney} : Case) == 1)

-- other adult for minor to county counsel (P01): other adult acting on behalf of minor, listed office
#guard (reportAuthorized ({reporter := Reporter.otherAdultOnBehalfOfMinor, gameSoldOrRentedToMinor := true, reportedTo := Office.countyCounsel} : Case) == 1)

-- unrelated person (P01): reporter not in the listed class
#guard (reportAuthorized ({reporter := Reporter.other, gameSoldOrRentedToMinor := true, reportedTo := Office.districtAttorney} : Case) == 0)

-- no game sold or rented (P01): must be a minor to whom a violent video game was sold or rented
#guard (reportAuthorized ({reporter := Reporter.parent, gameSoldOrRentedToMinor := false, reportedTo := Office.districtAttorney} : Case) == 0)

-- reported to other office (P01): only city attorney, county counsel, district attorney
#guard (reportAuthorized ({reporter := Reporter.parent, gameSoldOrRentedToMinor := true, reportedTo := Office.other} : Case) == 0)

-- guardian, no sale, other office (P01): two conditions missing
#guard (reportAuthorized ({reporter := Reporter.legalGuardian, gameSoldOrRentedToMinor := false, reportedTo := Office.other} : Case) == 0)

-- default report (P01): nothing met
#guard (reportAuthorized ({} : Case) == 0)

-- report ignores prosecutor field (P01): reporting does not depend on who prosecutes
#guard (reportAuthorized ({reporter := Reporter.parent, gameSoldOrRentedToMinor := true, reportedTo := Office.cityAttorney, prosecutor := Office.other} : Case) == 1)

-- city attorney prosecutes (P02): listed prosecutor
#guard (mayProsecute ({prosecutor := Office.cityAttorney} : Case) == 1)

-- county counsel prosecutes (P02): listed prosecutor
#guard (mayProsecute ({prosecutor := Office.countyCounsel} : Case) == 1)

-- district attorney prosecutes (P02): listed prosecutor
#guard (mayProsecute ({prosecutor := Office.districtAttorney} : Case) == 1)

-- other office prosecutes (P02): not listed
#guard (mayProsecute ({prosecutor := Office.other} : Case) == 0)

-- prosecution needs no report (P02): P02 has no condition about who reported
#guard (mayProsecute ({reporter := Reporter.other, gameSoldOrRentedToMinor := false, reportedTo := Office.other, prosecutor := Office.districtAttorney} : Case) == 1)

-- other office prosecutes even with good report (P01 P02): prosecutor must be one of the listed offices
#guard (mayProsecute ({reporter := Reporter.parent, gameSoldOrRentedToMinor := true, reportedTo := Office.districtAttorney, prosecutor := Office.other} : Case) == 0)

end CaliforniaLaw.CIV.S1746_4
