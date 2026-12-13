/-!
# Business and Professions Code § 17204

Status: **passed with doubts**

## The law

Stats. 2021, Ch. 140, Sec. 1 (SB 461, 2021-22 session). In force from 2022-01-01.

**P01** Actions for Injunctions by Attorney General, District Attorney, County Counsel, and City Attorneys
Actions for relief pursuant to this chapter shall be prosecuted exclusively in a court of competent jurisdiction by the Attorney General or a district attorney or by a county counsel authorized by agreement with the district attorney in actions involving violation of a county ordinance, or by a city attorney of a city having a population in excess of 750,000, or by a county counsel of any county within which a city has a population in excess of 750,000, or by a city attorney in a city and county or, with the consent of the district attorney, by a city prosecutor in
a city having a full-time city prosecutor in the name of the people of the State of California upon their own complaint or upon the complaint of a board, officer, person, corporation, or association, or by a person who has suffered injury in fact and has lost money or property as a result of the unfair competition.
-/

/-!
## Doubts

- inNameOfPeople merges two separate conditions into one field: (1) the action is in a court of competent jurisdiction, which applies to every plaintiff, and (2) the action is brought in the name of the People, which applies only to the public prosecutors and not to the private person who lost money or property. For a private plaintiff the field has no clear value, and a court that lacks competent jurisdiction cannot be expressed apart from the People wording. For example: A consumer who lost money to an unfair practice sues in their own name in a competent superior court. One reader sets inNameOfPeople=false because the suit is not brought by the People. Another sets it true because the court is competent. If the rule checks the field, the qualifying private plaintiff is wrongly refused. Separately, a district attorney who sues in the People's name in a court without jurisdiction cannot be described.
-/

/-!
## Choices made where the text is open

- Does "in the name of the people of the State of California" apply to every plaintiff in the list (including the private person) or only to the public officials? The model applies it to public officials only, as the header indicates.
- Does the "in the name of the people" phrase attach only to the last-named public official (city prosecutor) or to all of them? The model applies it to all public officials.
- "Authorized by agreement with the district attorney" is attached only to the county counsel for county-ordinance actions; the other county counsel route (county containing a city over 750,000) needs no agreement.
- "A city attorney in a city and county" is read as having no population requirement.
- For a city attorney, the 750,000 population is that of the city the attorney serves.
- Whether "in the name of the people of the State of California" applies to every public plaintiff or only to the city prosecutor clause just before it; cases with `inNameOfThePeople := false` for a public plaintiff are left out.
-/

/-!
## Points a checker marked as unclear or missing

- The code requires every public plaintiff to sue 'in the name of the people of the State of California', even though the phrase appears after the city-prosecutor clause. Applying it to all public officials and not to private persons is a fair reading.
- 'in excess of 750,000' is read as strictly greater, so a city of exactly 750,000 does not qualify. That matches the words.
- cityPopulation is one field, used for the city attorney's own city. For a county counsel, the code uses a separate Bool, countyContainsCityOver750k. The two can contradict each other, but that does not change any answer.
-/

namespace CaliforniaLaw.BPC.S17204

/-- Who is bringing the action (P01). -/
inductive Plaintiff where
  /-- The Attorney General. -/
  | attorneyGeneral
  /-- A district attorney. -/
  | districtAttorney
  /-- A county counsel. -/
  | countyCounsel
  /-- A city attorney. -/
  | cityAttorney
  /-- A city prosecutor. -/
  | cityProsecutor
  /-- A private person (not a public official). -/
  | privatePerson
  deriving DecidableEq, Repr

/-- Facts about an action for relief under this chapter (P01). -/
structure Case where
  /-- Who brings the action. -/
  plaintiff : Plaintiff := .privatePerson
  /-- The action is prosecuted in a court of competent jurisdiction (P01). -/
  inCourtOfCompetentJurisdiction : Bool := true
  /-- The action is brought in the name of the People of the State of California (P01). Not required to be judged for a private person's own action; set true for public plaintiffs who did so. -/
  inNameOfThePeople : Bool := true
  /-- The action involves violation of a county ordinance (P01). -/
  involvesCountyOrdinanceViolation : Bool := false
  /-- A county counsel is authorized by agreement with the district attorney (P01). -/
  countyCounselAuthorizedByDAAgreement : Bool := false
  /-- Population of the city whose attorney is the plaintiff, or the city involved; head count (P01). -/
  cityPopulation : Nat := 0
  /-- For a county counsel plaintiff: some city within that county has population over 750,000 (P01). -/
  countyContainsCityOver750k : Bool := false
  /-- For a city attorney plaintiff: the city is a city and county (P01). -/
  cityIsCityAndCounty : Bool := false
  /-- For a city prosecutor plaintiff: the city has a full-time city prosecutor (P01). -/
  cityHasFullTimeProsecutor : Bool := false
  /-- For a city prosecutor plaintiff: the district attorney consented (P01). -/
  districtAttorneyConsented : Bool := false
  /-- For a private plaintiff: they suffered injury in fact (P01). -/
  sufferedInjuryInFact : Bool := false
  /-- For a private plaintiff: they lost money or property (P01). -/
  lostMoneyOrProperty : Bool := false
  /-- For a private plaintiff: the loss resulted from the unfair competition (P01). -/
  lossResultedFromUnfairCompetition : Bool := false
  deriving DecidableEq, Repr

/-- True if the section permits this plaintiff to prosecute this action. Does NOT cover whether the claim succeeds on the merits or other procedural requirements. -/
/- "Actions for relief pursuant to this chapter shall be prosecuted exclusively in a court of competent jurisdiction by the Attorney General or a district attorney or by a county counsel authorized by agreement with the district attorney in actions involving violation of a county ordinance, or by a city attorney of a city having a population in excess of 750,000, or by a county counsel of any county within which a city has a population in excess of 750,000, or by a city attorney in a city and county or, with the consent of the district attorney, by a city prosecutor in a city having a full-time city prosecutor in the name of the people of the State of California ... or by a person who has suffered injury in fact and has lost money or property as a result of the unfair competition."
   Readings chosen: "in the name of the people" governs the public officials only (private person exempt, as the header says); "in excess of" means strictly greater than 750,000. -/
def mayProsecute (c : Case) : Bool :=
  c.inCourtOfCompetentJurisdiction &&
    (match c.plaintiff with
    | Plaintiff.privatePerson =>
        c.sufferedInjuryInFact && c.lostMoneyOrProperty && c.lossResultedFromUnfairCompetition
    | Plaintiff.attorneyGeneral => c.inNameOfThePeople
    | Plaintiff.districtAttorney => c.inNameOfThePeople
    | Plaintiff.countyCounsel =>
        c.inNameOfThePeople &&
          ((c.involvesCountyOrdinanceViolation && c.countyCounselAuthorizedByDAAgreement) ||
            c.countyContainsCityOver750k)
    | Plaintiff.cityAttorney =>
        c.inNameOfThePeople && (decide (c.cityPopulation > 750000) || c.cityIsCityAndCounty)
    | Plaintiff.cityProsecutor =>
        c.inNameOfThePeople && c.cityHasFullTimeProsecutor && c.districtAttorneyConsented)

#guard mayProsecute { plaintiff := .attorneyGeneral }
#guard mayProsecute { plaintiff := .districtAttorney }
#guard !mayProsecute { plaintiff := .attorneyGeneral, inCourtOfCompetentJurisdiction := false }
#guard !mayProsecute { plaintiff := .attorneyGeneral, inNameOfThePeople := false }
#guard mayProsecute { plaintiff := .cityAttorney, cityPopulation := 750001 }
#guard !mayProsecute { plaintiff := .cityAttorney, cityPopulation := 750000 }
#guard mayProsecute { plaintiff := .cityAttorney, cityPopulation := 10, cityIsCityAndCounty := true }
#guard mayProsecute { plaintiff := .countyCounsel, involvesCountyOrdinanceViolation := true, countyCounselAuthorizedByDAAgreement := true }
#guard !mayProsecute { plaintiff := .countyCounsel, involvesCountyOrdinanceViolation := false, countyCounselAuthorizedByDAAgreement := true }
#guard mayProsecute { plaintiff := .countyCounsel, countyContainsCityOver750k := true }
#guard !mayProsecute { plaintiff := .countyCounsel }
#guard mayProsecute { plaintiff := .cityProsecutor, cityHasFullTimeProsecutor := true, districtAttorneyConsented := true }
#guard !mayProsecute { plaintiff := .cityProsecutor, cityHasFullTimeProsecutor := true, districtAttorneyConsented := false }
#guard mayProsecute { sufferedInjuryInFact := true, lostMoneyOrProperty := true, lossResultedFromUnfairCompetition := true, inNameOfThePeople := false }
#guard !mayProsecute { sufferedInjuryInFact := true, lostMoneyOrProperty := true, lossResultedFromUnfairCompetition := false }
#guard !mayProsecute { sufferedInjuryInFact := true, lostMoneyOrProperty := false, lossResultedFromUnfairCompetition := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Attorney General (P01): AG listed
#guard (mayProsecute {plaintiff := Plaintiff.attorneyGeneral} == true)

-- District attorney (P01): DA listed
#guard (mayProsecute {plaintiff := Plaintiff.districtAttorney} == true)

-- AG in incompetent court (P01): exclusively in a court of competent jurisdiction
#guard (mayProsecute {plaintiff := Plaintiff.attorneyGeneral, inCourtOfCompetentJurisdiction := false} == false)

-- county counsel, ordinance, DA agreement (P01): authorized by agreement in county ordinance action
#guard (mayProsecute {plaintiff := Plaintiff.countyCounsel, involvesCountyOrdinanceViolation := true, countyCounselAuthorizedByDAAgreement := true} == true)

-- county counsel, ordinance, no agreement (P01): needs DA agreement
#guard (mayProsecute {plaintiff := Plaintiff.countyCounsel, involvesCountyOrdinanceViolation := true} == false)

-- county counsel, agreement, no ordinance (P01): agreement route only for county ordinance violations
#guard (mayProsecute {plaintiff := Plaintiff.countyCounsel, countyCounselAuthorizedByDAAgreement := true} == false)

-- county counsel, county with big city (P01): county containing a city over 750,000
#guard (mayProsecute {plaintiff := Plaintiff.countyCounsel, countyContainsCityOver750k := true} == true)

-- city attorney, exactly 750,000 (P01): must be in excess of 750,000
#guard (mayProsecute {plaintiff := Plaintiff.cityAttorney, cityPopulation := 750000} == false)

-- city attorney, 750,001 (P01): in excess of 750,000
#guard (mayProsecute {plaintiff := Plaintiff.cityAttorney, cityPopulation := 750001} == true)

-- city attorney, 749,999 (P01): below threshold
#guard (mayProsecute {plaintiff := Plaintiff.cityAttorney, cityPopulation := 749999} == false)

-- city attorney, city and county, small (P01): city attorney in a city and county
#guard (mayProsecute {plaintiff := Plaintiff.cityAttorney, cityIsCityAndCounty := true, cityPopulation := 100} == true)

-- city prosecutor, full-time, DA consent (P01): both conditions met
#guard (mayProsecute {plaintiff := Plaintiff.cityProsecutor, cityHasFullTimeProsecutor := true, districtAttorneyConsented := true} == true)

-- city prosecutor, no consent (P01): needs DA consent
#guard (mayProsecute {plaintiff := Plaintiff.cityProsecutor, cityHasFullTimeProsecutor := true} == false)

-- city prosecutor, consent, not full-time (P01): needs full-time city prosecutor
#guard (mayProsecute {plaintiff := Plaintiff.cityProsecutor, districtAttorneyConsented := true} == false)

-- private person, injury, loss, caused (P01): standing met
#guard (mayProsecute {plaintiff := Plaintiff.privatePerson, sufferedInjuryInFact := true, lostMoneyOrProperty := true, lossResultedFromUnfairCompetition := true} == true)

-- private person, loss not caused by unfair competition (P01): loss must result from the unfair competition
#guard (mayProsecute {plaintiff := Plaintiff.privatePerson, sufferedInjuryInFact := true, lostMoneyOrProperty := true} == false)

-- private person, no injury in fact (P01): injury in fact required
#guard (mayProsecute {plaintiff := Plaintiff.privatePerson, lostMoneyOrProperty := true, lossResultedFromUnfairCompetition := true} == false)

-- private person, no money or property lost (P01): must have lost money or property
#guard (mayProsecute {plaintiff := Plaintiff.privatePerson, sufferedInjuryInFact := true, lossResultedFromUnfairCompetition := true} == false)

-- private person, incompetent court (P01): court of competent jurisdiction required
#guard (mayProsecute {plaintiff := Plaintiff.privatePerson, inCourtOfCompetentJurisdiction := false, sufferedInjuryInFact := true, lostMoneyOrProperty := true, lossResultedFromUnfairCompetition := true} == false)

-- county counsel nothing (P01): no county counsel route met
#guard (mayProsecute {plaintiff := Plaintiff.countyCounsel} == false)

end CaliforniaLaw.BPC.S17204
