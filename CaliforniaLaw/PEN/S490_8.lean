/-!
# Penal Code § 490.8

Status: **passed**

## The law

Stats. 2024, Ch. 169, Sec. 2 (AB 3209, 2023-24 session). In force from 2025-01-01.

**P01** (a) A court sentencing a defendant for any violation described in subdivision (b) shall consider issuing an order restraining the defendant from entering the premises of the retail establishment, that may be valid for up to two years, as determined by the court.

**P02** (b) Subdivision (a) shall apply to a person convicted of any of the following offenses:

**P03** (1) Shoplifting in violation of Section 459.5.

**P04** (2) Any theft, including a violation of Section 487 or 488, from a retail establishment.

**P05** (3) Organized retail theft in violation of Section 490.4.

**P06** (4) Any vandalism of a retail establishment in violation of Section 594.

**P07** (5) Any assault or battery of an employee of a retail establishment while that person is working at the retail establishment, including a violation of Section 240, 242, or 245.

**P08** (c) (1) An order issued pursuant to subdivision (a) shall prohibit the restrained person from entering the retail establishment, or being present on the grounds of, or any parking lot adjacent to and used to service, the retail establishment.

**P09** (2) If the retail establishment is part of a chain or franchise, the court may include
other retail establishments in that chain or franchise within a specified geographic range in the order.

**P10** (d) In determining whether to impose a retail crime restraining
order pursuant to subdivision (a) or (e), the court shall consider whether the retail establishment is the only place that sells food, pharmaceuticals, or other basic life necessities within one mile of where the individual resides, or otherwise creates undue hardship for the individual.

**P11** (e) (1) A prosecuting attorney, city attorney, county counsel, or attorney representing a retail establishment may file a petition requesting a retail crime restraining order for an individual who has been arrested, including, but not limited to, the issuance of a citation in lieu of a custodial arrest pursuant to Section 853.6, two or more times for any of the offenses listed in subdivision (b) within the same retail establishment.

**P12** (2) An order issued
pursuant to this subdivision shall be issued after a hearing.

**P13** (3) The respondent shall be personally served with notice of the hearing and shall be entitled to representation by court-appointed counsel.

**P14** (4) The petitioner shall bear the burden of proving, by a preponderance of the evidence, that the respondent, on two or more separate occasions, committed an offense described in subdivision (b) within the retail establishment or on the grounds thereof.

**P15** (5) The court may issue an order restraining the respondent from entering the premises of the retail establishment for a period not to exceed two years if the court finds by a preponderance of the evidence that both of the following are true:

**P16** (A) The respondent, on two or more separate occasions, committed an offense described in subdivision (b) within the retail establishment or on the grounds thereof.

**P17** (B) There is a substantial likelihood that the individual will return to the retail establishment.

**P18** (6) (A) An order issued pursuant to this subdivision shall prohibit the restrained person from entering the retail establishment, or being present on the grounds of, or any parking lot adjacent to and used to service, the retail establishment.

**P19** (B) If the retail establishment is part of a chain or franchise, the court may include other retail establishments in that chain or franchise
within a specified geographic range in the order.

**P20** (f) A violation of an order issued pursuant to this section is punishable as a misdemeanor.

**P21** Declarative of existing law, prosecution under this section shall not preclude prosecution for any other offenses committed during a violation of this section.

**P22** (g) Notwithstanding Section 853.6, an officer arresting a person for a violation of this section is not required to release the person pursuant to a written notice to appear.

**P23** (h) Declarative of existing law, a court may offer an individual charged with a violation of this section an opportunity to participate in a diversion program for which they are eligible, including those described in Title 6 (commencing with Section 976) of Part
2.

**P24** (i) If a person subject to a retail crime restraining order issued pursuant to this section was not present in court at the time the order was issued or renewed, the retail crime restraining order shall be personally served on the restrained person by a law enforcement officer, or by a person as provided in Section 414.10 of the Code of Civil Procedure.

**P25** (j) The Judicial Council may prescribe the form of the petitions and orders and any other documents, and may promulgate any rules of court, necessary to implement this section.
-/

/-!
## Choices made where the text is open

- Petition route: the rule requires both two or more arrests (P11, petition eligibility) and the court's finding of two or more offenses (P16). Whether the arrest count is still needed once the court has the findings is not stated.
- Petition route: court-appointed counsel (P13) is not a condition in the rule; only the hearing and personal service are.
- Sentencing route: the order is reported as possible up to 730 days for a listed offense; the hardship consideration in P10 is a factor the court weighs and is not modelled.
- P04 "any theft ... from a retail establishment": taken as the header's theftFromRetail offense; the sentencing route reads (b) as "convicted of" a listed offense.
- Header may lack a fact: whether the defendant was convicted at all for the sentencing route (the offense field is read as the offense of conviction).
- Petition route where the respondent was not personally served with notice of the hearing (P13): the section requires service but does not say whether an order issued without it is barred.
-/

/-!
## Points a checker marked as unclear or missing

- two years is modelled as 730 days. A two-year period that contains Feb 29 is 731 days, and the Case has no start date to tell which applies.
- the hardship consideration (P10), chain/franchise scope (P09/P19), service of the order (P24), and misdemeanor and arrest rules (P20-P23) are not modelled.
-/

namespace CaliforniaLaw.PEN.S490_8

/-- Which route could lead to a retail crime restraining order. -/
inductive Route where
  /-- Court sentencing a convicted defendant, subdivision (a) (P01). -/
  | sentencing
  /-- Petition and hearing for a person arrested two or more times, subdivision (e) (P11). -/
  | petition
  deriving DecidableEq, Repr

/-- Offenses listed in subdivision (b) (P03-P07), plus other. -/
inductive Offense where
  /-- Shoplifting, Section 459.5 (P03). -/
  | shoplifting
  /-- Any theft from a retail establishment, including Sections 487, 488 (P04). -/
  | theftFromRetail
  /-- Organized retail theft, Section 490.4 (P05). -/
  | organizedRetailTheft
  /-- Vandalism of a retail establishment, Section 594 (P06). -/
  | vandalismOfRetail
  /-- Assault or battery of a retail employee while working there, e.g. Sections 240, 242, 245 (P07). -/
  | assaultOrBatteryOfEmployee
  /-- Any other offense. -/
  | other
  deriving DecidableEq, Repr

/-- One person and one retail establishment (PEN 490.8). -/
structure Case where
  /-- Which route is being considered. -/
  route : Route := Route.sentencing
  /-- Sentencing route: the offense of conviction (P02-P07). -/
  convictionOffense : Offense := Offense.other
  /-- Petition route: number of times the person was arrested (including citation in lieu of arrest)
  for a listed offense within the same retail establishment (P11). -/
  arrestsForListedOffenseAtEstablishment : Nat := 0
  /-- Petition route: a hearing was held (P12). -/
  hearingHeld : Bool := false
  /-- Petition route: the respondent was personally served with notice of the hearing (P13). -/
  respondentPersonallyServed : Bool := false
  /-- Petition route: the court finds by a preponderance of the evidence that the respondent, on two
  or more separate occasions, committed a listed offense within the establishment or on its grounds (P16). -/
  courtFindsTwoOrMoreOffenses : Bool := false
  /-- Petition route: the court finds by a preponderance of the evidence a substantial likelihood the
  individual will return to the establishment (P17). -/
  courtFindsLikelyToReturn : Bool := false
  /-- The petitioner is a prosecuting attorney, city attorney, county counsel, or attorney representing
  the retail establishment (P11). -/
  petitionerAuthorized : Bool := false
  deriving DecidableEq, Repr

-- Helper: is the offense one listed in subdivision (b)?
-- P02: "(b) Subdivision (a) shall apply to a person convicted of any of the following offenses:" P03 shoplifting; P04 theft from a retail establishment; P05 organized retail theft; P06 vandalism of a retail establishment; P07 assault or battery of a retail employee.
def isListedOffense (o : Offense) : Bool :=
  match o with
  | Offense.other => false
  | _ => true

/-- Maximum length in days of a retail crime restraining order the court may issue to this person
under this section (730 = two years), or 0 if the court may not issue one. For the sentencing route,
the court need only be able to issue one up to 730 days; whether it chooses to is discretionary and not
answered. Does NOT cover chain/franchise scope, hardship (P10) or penalties for violation. -/
-- P01: "A court sentencing a defendant for any violation described in subdivision (b) shall consider issuing an order ... that may be valid for up to two years"
-- P11: "(e)(1) A prosecuting attorney, city attorney, county counsel, or attorney representing a retail establishment may file a petition ... for an individual who has been arrested ... two or more times for any of the offenses listed in subdivision (b) within the same retail establishment."
-- P12: "An order issued pursuant to this subdivision shall be issued after a hearing."
-- P13: "The respondent shall be personally served with notice of the hearing"
-- P15: "The court may issue an order ... for a period not to exceed two years if the court finds by a preponderance of the evidence that both of the following are true:" (A) two or more separate occasions (P16) and (B) substantial likelihood of return (P17). "Both" means AND.
def maxOrderDays (c : Case) : Nat :=
  match c.route with
  | Route.sentencing =>
      if isListedOffense c.convictionOffense then 730 else 0
  | Route.petition =>
      if c.petitionerAuthorized
          && decide (2 ≤ c.arrestsForListedOffenseAtEstablishment)
          && c.hearingHeld && c.respondentPersonallyServed
          && c.courtFindsTwoOrMoreOffenses && c.courtFindsLikelyToReturn then 730
      else 0

/-- 1 if the sentencing court must consider issuing a restraining order (sentencing route and the
conviction is a listed offense), else 0. -/
-- P01: "A court sentencing a defendant for any violation described in subdivision (b) shall consider issuing an order restraining the defendant"
def courtMustConsiderOrder (c : Case) : Nat :=
  match c.route with
  | Route.sentencing => if isListedOffense c.convictionOffense then 1 else 0
  | Route.petition => 0

#guard maxOrderDays { route := Route.sentencing, convictionOffense := Offense.shoplifting } == 730
#guard maxOrderDays { route := Route.sentencing, convictionOffense := Offense.assaultOrBatteryOfEmployee } == 730
#guard maxOrderDays { route := Route.sentencing, convictionOffense := Offense.other } == 0
#guard maxOrderDays { route := Route.petition, petitionerAuthorized := true, arrestsForListedOffenseAtEstablishment := 2, hearingHeld := true, respondentPersonallyServed := true, courtFindsTwoOrMoreOffenses := true, courtFindsLikelyToReturn := true } == 730
#guard maxOrderDays { route := Route.petition, petitionerAuthorized := true, arrestsForListedOffenseAtEstablishment := 1, hearingHeld := true, respondentPersonallyServed := true, courtFindsTwoOrMoreOffenses := true, courtFindsLikelyToReturn := true } == 0
#guard maxOrderDays { route := Route.petition, petitionerAuthorized := true, arrestsForListedOffenseAtEstablishment := 3, hearingHeld := false, respondentPersonallyServed := true, courtFindsTwoOrMoreOffenses := true, courtFindsLikelyToReturn := true } == 0
#guard maxOrderDays { route := Route.petition, petitionerAuthorized := true, arrestsForListedOffenseAtEstablishment := 3, hearingHeld := true, respondentPersonallyServed := false, courtFindsTwoOrMoreOffenses := true, courtFindsLikelyToReturn := true } == 0
#guard maxOrderDays { route := Route.petition, petitionerAuthorized := true, arrestsForListedOffenseAtEstablishment := 3, hearingHeld := true, respondentPersonallyServed := true, courtFindsTwoOrMoreOffenses := false, courtFindsLikelyToReturn := true } == 0
#guard maxOrderDays { route := Route.petition, petitionerAuthorized := true, arrestsForListedOffenseAtEstablishment := 3, hearingHeld := true, respondentPersonallyServed := true, courtFindsTwoOrMoreOffenses := true, courtFindsLikelyToReturn := false } == 0
#guard maxOrderDays { route := Route.petition, petitionerAuthorized := false, arrestsForListedOffenseAtEstablishment := 3, hearingHeld := true, respondentPersonallyServed := true, courtFindsTwoOrMoreOffenses := true, courtFindsLikelyToReturn := true } == 0
#guard courtMustConsiderOrder { route := Route.sentencing, convictionOffense := Offense.vandalismOfRetail } == 1
#guard courtMustConsiderOrder { route := Route.sentencing, convictionOffense := Offense.other } == 0
#guard courtMustConsiderOrder { route := Route.petition, convictionOffense := Offense.shoplifting } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- sentencing shoplifting (P01 P03): order may be valid for up to two years
#guard (maxOrderDays {route := Route.sentencing, convictionOffense := Offense.shoplifting} == 730)

-- sentencing shoplifting must consider (P01 P03): court shall consider issuing an order
#guard (courtMustConsiderOrder {route := Route.sentencing, convictionOffense := Offense.shoplifting} == 1)

-- sentencing other offense (P02): not a listed offense
#guard (maxOrderDays {route := Route.sentencing, convictionOffense := Offense.other} == 0)

-- sentencing other offense no duty (P02): not a listed offense
#guard (courtMustConsiderOrder {route := Route.sentencing, convictionOffense := Offense.other} == 0)

-- sentencing assault on employee (P07): listed offense
#guard (maxOrderDays {route := Route.sentencing, convictionOffense := Offense.assaultOrBatteryOfEmployee} == 730)

-- sentencing vandalism must consider (P06): listed offense
#guard (courtMustConsiderOrder {route := Route.sentencing, convictionOffense := Offense.vandalismOfRetail} == 1)

-- sentencing organized retail theft (P05): listed offense
#guard (maxOrderDays {route := Route.sentencing, convictionOffense := Offense.organizedRetailTheft} == 730)

-- sentencing theft from retail must consider (P04): listed offense
#guard (courtMustConsiderOrder {route := Route.sentencing, convictionOffense := Offense.theftFromRetail} == 1)

-- petition route no sentencing duty (P01 P11): duty to consider is for a sentencing court
#guard (courtMustConsiderOrder {route := Route.petition, convictionOffense := Offense.shoplifting} == 0)

-- petition all met, 2 arrests (P11 P12 P13 P15 P16 P17): period not to exceed two years
#guard (maxOrderDays {route := Route.petition, arrestsForListedOffenseAtEstablishment := 2, hearingHeld := true, respondentPersonallyServed := true, courtFindsTwoOrMoreOffenses := true, courtFindsLikelyToReturn := true, petitionerAuthorized := true} == 730)

-- petition 1 arrest (P11): petition requires two or more arrests
#guard (maxOrderDays {route := Route.petition, arrestsForListedOffenseAtEstablishment := 1, hearingHeld := true, respondentPersonallyServed := true, courtFindsTwoOrMoreOffenses := true, courtFindsLikelyToReturn := true, petitionerAuthorized := true} == 0)

-- petition 3 arrests (P11): two or more arrests
#guard (maxOrderDays {route := Route.petition, arrestsForListedOffenseAtEstablishment := 3, hearingHeld := true, respondentPersonallyServed := true, courtFindsTwoOrMoreOffenses := true, courtFindsLikelyToReturn := true, petitionerAuthorized := true} == 730)

-- petition no hearing (P12): order shall be issued after a hearing
#guard (maxOrderDays {route := Route.petition, arrestsForListedOffenseAtEstablishment := 2, hearingHeld := false, respondentPersonallyServed := true, courtFindsTwoOrMoreOffenses := true, courtFindsLikelyToReturn := true, petitionerAuthorized := true} == 0)

-- petition no likelihood of return (P15 P17): both findings required
#guard (maxOrderDays {route := Route.petition, arrestsForListedOffenseAtEstablishment := 2, hearingHeld := true, respondentPersonallyServed := true, courtFindsTwoOrMoreOffenses := true, courtFindsLikelyToReturn := false, petitionerAuthorized := true} == 0)

-- petition no two-offense finding (P15 P16): both findings required
#guard (maxOrderDays {route := Route.petition, arrestsForListedOffenseAtEstablishment := 2, hearingHeld := true, respondentPersonallyServed := true, courtFindsTwoOrMoreOffenses := false, courtFindsLikelyToReturn := true, petitionerAuthorized := true} == 0)

-- petition by unauthorized petitioner (P11): only listed attorneys may file
#guard (maxOrderDays {route := Route.petition, arrestsForListedOffenseAtEstablishment := 2, hearingHeld := true, respondentPersonallyServed := true, courtFindsTwoOrMoreOffenses := true, courtFindsLikelyToReturn := true, petitionerAuthorized := false} == 0)

-- petition with conviction field other (P11 P15): petition route does not require a conviction
#guard (maxOrderDays {route := Route.petition, convictionOffense := Offense.other, arrestsForListedOffenseAtEstablishment := 4, hearingHeld := true, respondentPersonallyServed := true, courtFindsTwoOrMoreOffenses := true, courtFindsLikelyToReturn := true, petitionerAuthorized := true} == 730)

end CaliforniaLaw.PEN.S490_8
