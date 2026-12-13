/-!
# Business and Professions Code § 16759

Status: **passed**

## The law

Stats. 2022, Ch. 698, Sec. 1 (AB 2766, 2021-22 session). In force from 2023-01-01.

**P01** (a) All those powers granted to the Attorney General as a head of a department under Article 2 (commencing with Section 11180) of Chapter 2 of Part 1 of Division 3 of Title 2 of the Government Code shall be granted to the district attorney of any county when that district attorney reasonably believes that there may have been a violation of Article 2 (commencing with Section 16720) or Article 3 (commencing with Section 16750) of this chapter, or a violation of Chapter 4 (commencing with Section 17000) of this part, or a violation of Chapter 5 (commencing with Section 17200) of this part, and shall be subject to the provisions of Chapter 20 (commencing with Section 7460) of Division 7 of Title 1 of the Government
Code.

**P02** (b) All those powers granted to the Attorney General as head of a department under Article 2 (commencing with Section 11180) of Chapter 2 of Part 1 of Division 3 of Title 2 of the Government Code shall be granted to the city attorney of any city having a population in excess of 750,000, to the county counsel of any county within which a city has a population in excess of 750,000, or to a city attorney of a city and county, when the city attorney or county counsel reasonably believes that there may have been a violation of Chapter 5 (commencing with Section 17200) of this part and shall be subject to the provisions of Chapter 20 (commencing with Section 7460) of Division 7 of Title 1 of the Government Code.

**P03** (c) Any investigation pursuant to these powers shall be conducted
in accordance with the procedures set forth in Article 2 (commencing with Section 11180) of Chapter 2 of Part 1 of Division 3 of Title 2 of the Government Code, including all applicable principles relating to immunity from self-incrimination.

**P04** However, Section 16758 shall not be construed as providing automatic immunity with respect to the subject of a subpoena issued in connection with that investigation.

**P05** Court orders sought pursuant to this section shall be sought in the superior court of the county in which the district attorney, authorized pursuant to subdivision (a), or the city attorney or county counsel, authorized pursuant to subdivision (b), seeking the order holds office.

**P06** (d) Should the recipient of such subpoena issued pursuant to the powers granted in subdivision (b)
object to the request in whole or in part, the recipient must serve objections and meet and confer with the issuer of the subpoena in an attempt to address those objections.

**P07** If after meeting and conferring, the issuer and recipient cannot reach agreement, the recipient may petition the superior court for an order quashing or modifying the subpoena in whole or in part.
-/

/-!
## Choices made where the text is open

- P02: does the 750,000 population test also apply to "a city attorney of a city and county"? I read it as applying only to the city attorney and county counsel, so a city and county attorney needs only a Chapter 5 belief.
- P02 "exceeds 750,000": strictly more than 750,000.
- For county counsel I use the header's cityPopulation (largest city in the county) as the test.
- P02 limits the "reasonably believes" language to the "city attorney or county counsel"; I apply the belief requirement to the city and county attorney too.
- P06 and P07: subdivision (d) only covers subpoenas issued under (b). A subpoena issued by a DA under (a) gives no right to petition under this section.
- P04 (Section 16758 gives no automatic immunity for the subject of a subpoena) is not modelled; it touches the BPC 16758 rules but is outside the header's functions.
-/

/-!
## Points a checker marked as unclear or missing

- for county counsel, cityPopulation is taken to be the largest city in the county. That is a fair encoding of 'within which a city has a population in excess of 750,000'.
- P03-P05 (investigation procedure, no automatic immunity under 16758, superior court venue) are not modeled.
-/

namespace CaliforniaLaw.BPC.S16759

/-- Kind of officer (P01, P02). -/
inductive Officer where
  /-- District attorney of a county (P01). -/
  | districtAttorney
  /-- City attorney of a city (not a city and county) (P02). -/
  | cityAttorney
  /-- County counsel (P02). -/
  | countyCounsel
  /-- City attorney of a city and county (P02). -/
  | cityAttorneyOfCityAndCounty
  /-- Any other officer. -/
  | other
  deriving DecidableEq, Repr

/-- Which kind of violation the officer reasonably believes may have occurred (P01, P02). -/
inductive Violation where
  /-- Article 2 (Section 16720 ff.) or Article 3 (Section 16750 ff.) of this chapter (P01). -/
  | article2Or3
  /-- Chapter 4 (Section 17000 ff.) of this part (P01). -/
  | chapter4
  /-- Chapter 5 (Section 17200 ff.) of this part (P01, P02). -/
  | chapter5
  /-- Any other violation. -/
  | other
  deriving DecidableEq, Repr

structure Case where
  /-- Officer type (P01, P02). -/
  officer : Officer := Officer.other
  /-- The officer reasonably believes a violation may have occurred (P01, P02). -/
  reasonableBelief : Bool := false
  /-- Type of suspected violation (P01, P02). -/
  violation : Violation := Violation.other
  /-- Population of the relevant city (for a city attorney, that city; for county counsel, the largest city in the county), as a number of people (P02). -/
  cityPopulation : Nat := 0
  /-- For a subpoena issued under subdivision (b): the recipient served objections and met and conferred, and no agreement was reached (P06, P07). -/
  metAndConferredNoAgreement : Bool := false
  /-- For a subpoena issued under subdivision (b): the recipient objected and served objections (P06). -/
  recipientObjected : Bool := false
  /-- The subpoena was issued under the powers of subdivision (b) (city attorney or county counsel) (P06). -/
  issuedUnderSubdivisionB : Bool := false
  deriving DecidableEq, Repr

/-- Whether the officer holds the Attorney General's Government Code Article 2 (Section 11180 ff.) investigative powers: a DA for Article 2/3, Chapter 4 or Chapter 5 violations; a city attorney of a city over 750,000 population, county counsel of a county containing such a city, or a city attorney of a city and county, for Chapter 5 violations (P01, P02). Does NOT cover how the investigation is conducted. -/
-- "(a) All those powers granted to the Attorney General ... shall be granted to the district attorney of any county when
-- that district attorney reasonably believes that there may have been a violation of Article 2 ... or Article 3 ..., or
-- a violation of Chapter 4 ..., or a violation of Chapter 5 ..."
-- "(b) ... shall be granted to the city attorney of any city having a population in excess of 750,000, to the county
-- counsel of any county within which a city has a population in excess of 750,000, or to a city attorney of a city and
-- county, when the city attorney or county counsel reasonably believes that there may have been a violation of Chapter 5"
-- Reading: the population test attaches to the first two officers only; a city and county attorney needs no population.
def hasPowers (c : Case) : Bool :=
  c.reasonableBelief &&
    (match c.officer with
     | Officer.districtAttorney =>
         (c.violation == Violation.article2Or3 || c.violation == Violation.chapter4 || c.violation == Violation.chapter5)
     | Officer.cityAttorney =>
         (c.violation == Violation.chapter5 && decide (750000 < c.cityPopulation))
     | Officer.countyCounsel =>
         (c.violation == Violation.chapter5 && decide (750000 < c.cityPopulation))
     | Officer.cityAttorneyOfCityAndCounty =>
         c.violation == Violation.chapter5
     | Officer.other => false)

/-- Whether the subpoena recipient may petition the superior court to quash or modify the subpoena: true only for a subdivision (b) subpoena where the recipient objected, met and conferred, and no agreement was reached (P06, P07). -/
-- "(d) Should the recipient of such subpoena issued pursuant to the powers granted in subdivision (b) object ..., the
-- recipient must serve objections and meet and confer ... If after meeting and conferring, the issuer and recipient
-- cannot reach agreement, the recipient may petition the superior court for an order quashing or modifying the subpoena"
def mayPetitionToQuash (c : Case) : Bool :=
  c.issuedUnderSubdivisionB && c.recipientObjected && c.metAndConferredNoAgreement

#guard hasPowers { officer := Officer.districtAttorney, reasonableBelief := true, violation := Violation.article2Or3 } == true
#guard hasPowers { officer := Officer.districtAttorney, reasonableBelief := true, violation := Violation.chapter4 } == true
#guard hasPowers { officer := Officer.districtAttorney, reasonableBelief := true, violation := Violation.other } == false
#guard hasPowers { officer := Officer.districtAttorney, violation := Violation.chapter5 } == false
#guard hasPowers { officer := Officer.cityAttorney, reasonableBelief := true, violation := Violation.chapter5, cityPopulation := 750000 } == false
#guard hasPowers { officer := Officer.cityAttorney, reasonableBelief := true, violation := Violation.chapter5, cityPopulation := 750001 } == true
#guard hasPowers { officer := Officer.cityAttorney, reasonableBelief := true, violation := Violation.chapter4, cityPopulation := 900000 } == false
#guard hasPowers { officer := Officer.countyCounsel, reasonableBelief := true, violation := Violation.chapter5, cityPopulation := 750001 } == true
#guard hasPowers { officer := Officer.countyCounsel, reasonableBelief := true, violation := Violation.chapter5, cityPopulation := 100 } == false
#guard hasPowers { officer := Officer.cityAttorneyOfCityAndCounty, reasonableBelief := true, violation := Violation.chapter5 } == true
#guard hasPowers { officer := Officer.other, reasonableBelief := true, violation := Violation.chapter5, cityPopulation := 900000 } == false
#guard mayPetitionToQuash { issuedUnderSubdivisionB := true, recipientObjected := true, metAndConferredNoAgreement := true } == true
#guard mayPetitionToQuash { recipientObjected := true, metAndConferredNoAgreement := true } == false
#guard mayPetitionToQuash { issuedUnderSubdivisionB := true, metAndConferredNoAgreement := true } == false
#guard mayPetitionToQuash { issuedUnderSubdivisionB := true, recipientObjected := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- DA, article 2/3 (P01): DA powers for Article 2 or 3
#guard (hasPowers ({ officer := Officer.districtAttorney, reasonableBelief := true, violation := Violation.article2Or3 } : Case) == true)

-- DA, chapter 4 (P01): Chapter 4 listed
#guard (hasPowers ({ officer := Officer.districtAttorney, reasonableBelief := true, violation := Violation.chapter4 } : Case) == true)

-- DA, chapter 5 (P01): Chapter 5 listed
#guard (hasPowers ({ officer := Officer.districtAttorney, reasonableBelief := true, violation := Violation.chapter5 } : Case) == true)

-- DA, other violation (P01): not a listed violation
#guard (hasPowers ({ officer := Officer.districtAttorney, reasonableBelief := true, violation := Violation.other } : Case) == false)

-- DA, no reasonable belief (P01): requires reasonable belief
#guard (hasPowers ({ officer := Officer.districtAttorney, reasonableBelief := false, violation := Violation.article2Or3 } : Case) == false)

-- city attorney, 750,001 (P02): population in excess of 750,000
#guard (hasPowers ({ officer := Officer.cityAttorney, reasonableBelief := true, violation := Violation.chapter5, cityPopulation := 750001 } : Case) == true)

-- city attorney, exactly 750,000 (P02): not in excess
#guard (hasPowers ({ officer := Officer.cityAttorney, reasonableBelief := true, violation := Violation.chapter5, cityPopulation := 750000 } : Case) == false)

-- city attorney, 749,999 (P02): below
#guard (hasPowers ({ officer := Officer.cityAttorney, reasonableBelief := true, violation := Violation.chapter5, cityPopulation := 749999 } : Case) == false)

-- city attorney big city, chapter 4 (P02): subdivision (b) only Chapter 5
#guard (hasPowers ({ officer := Officer.cityAttorney, reasonableBelief := true, violation := Violation.chapter4, cityPopulation := 1000000 } : Case) == false)

-- city attorney big city, article 2/3 (P02): subdivision (b) only Chapter 5
#guard (hasPowers ({ officer := Officer.cityAttorney, reasonableBelief := true, violation := Violation.article2Or3, cityPopulation := 1000000 } : Case) == false)

-- city attorney big city, no belief (P02): requires reasonable belief
#guard (hasPowers ({ officer := Officer.cityAttorney, reasonableBelief := false, violation := Violation.chapter5, cityPopulation := 1000000 } : Case) == false)

-- county counsel, 750,001 (P02): county containing city over 750,000
#guard (hasPowers ({ officer := Officer.countyCounsel, reasonableBelief := true, violation := Violation.chapter5, cityPopulation := 750001 } : Case) == true)

-- county counsel, exactly 750,000 (P02): not in excess
#guard (hasPowers ({ officer := Officer.countyCounsel, reasonableBelief := true, violation := Violation.chapter5, cityPopulation := 750000 } : Case) == false)

-- city and county attorney, small population (P02): no population requirement for a city and county
#guard (hasPowers ({ officer := Officer.cityAttorneyOfCityAndCounty, reasonableBelief := true, violation := Violation.chapter5, cityPopulation := 0 } : Case) == true)

-- city and county attorney, chapter 4 (P02): only Chapter 5
#guard (hasPowers ({ officer := Officer.cityAttorneyOfCityAndCounty, reasonableBelief := true, violation := Violation.chapter4, cityPopulation := 1000000 } : Case) == false)

-- other officer (P01 P02): not a listed officer
#guard (hasPowers ({ officer := Officer.other, reasonableBelief := true, violation := Violation.chapter5, cityPopulation := 1000000 } : Case) == false)

-- DA chapter 5 regardless of population (P01): no population limit for DA
#guard (hasPowers ({ officer := Officer.districtAttorney, reasonableBelief := true, violation := Violation.chapter5, cityPopulation := 0 } : Case) == true)

-- petition: (b) subpoena, objected, no agreement (P06 P07): may petition after meeting and conferring without agreement
#guard (mayPetitionToQuash ({ issuedUnderSubdivisionB := true, recipientObjected := true, metAndConferredNoAgreement := true } : Case) == true)

-- petition: no meet and confer (P06 P07): must meet and confer first
#guard (mayPetitionToQuash ({ issuedUnderSubdivisionB := true, recipientObjected := true, metAndConferredNoAgreement := false } : Case) == false)

-- petition: no objection served (P06): must serve objections
#guard (mayPetitionToQuash ({ issuedUnderSubdivisionB := true, recipientObjected := false, metAndConferredNoAgreement := true } : Case) == false)

-- petition: not a (b) subpoena (P06 P07): procedure is for subdivision (b) subpoenas
#guard (mayPetitionToQuash ({ issuedUnderSubdivisionB := false, recipientObjected := true, metAndConferredNoAgreement := true } : Case) == false)

-- petition: defaults (P06 P07): nothing satisfied
#guard (mayPetitionToQuash ({} : Case) == false)

end CaliforniaLaw.BPC.S16759
