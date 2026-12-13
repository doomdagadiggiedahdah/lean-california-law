/-!
# Business and Professions Code § 16760

Status: **passed**

## The law

Stats. 2001, Ch. 74, Sec. 1 (AB 260, 2001-02 session). In force from 2002-01-01.

**P01** (a) (1) The Attorney General may bring a civil action in the name of the people of the State of California, as parens patriae on behalf of natural persons residing in the state, in the superior court of any county which has jurisdiction of a defendant, to secure monetary relief as provided in this section for injury sustained by those natural persons to their property by reason of any violation of this chapter.

**P02** The court shall exclude from the amount of monetary relief awarded in the action any amount of monetary relief (A) which duplicates amounts which have been awarded for the same injury, or (B) which is properly allocable to (i) natural persons who have excluded their claims pursuant to paragraph (2) of subdivision (b), and (ii) any business entity.

**P03** (2) The court shall award the state as monetary relief three times the total damage sustained as described in paragraph (1), the interest on the total damages pursuant to Section 16761, and the costs of suit, including a reasonable attorney’s fee.

**P04** (3) The court may, in its discretion, award a reasonable attorney’s fee to a prevailing defendant upon a finding that the Attorney General or district attorney has acted in bad faith, vexatiously, wantonly, or for oppressive reasons.

**P05** (b) (1) In any action brought under this section, the Attorney General shall, at any time, in any manner, and with any content as the court may direct, cause notice thereof to be given by publication.

**P06** If the court finds that notice given solely by publication would deny due process of law to any person or persons, the court may direct further notice to the person or persons according to the circumstances of the case.

**P07** (2) Any person on whose behalf an action is brought under paragraph (1) of subdivision (a) may elect to exclude from adjudication the portion of the claim for monetary relief attributable to him or her by filing notice of that election with the court within the time as specified in the notice given pursuant to paragraph (1).

**P08** (3) The final judgment in an action under paragraph (1) of subdivision (a) shall be res judicata as to any claim under this section by any person on behalf of whom the action was brought and who fails to give notice within the period specified in the notice given pursuant to paragraph (1).

**P09** (c) An action under paragraph (1) of subdivision (a) shall not be dismissed or compromised without the approval of the court, and notice of any proposed dismissal or compromise shall be given in any manner as the court directs.

**P10** (d) In any action under this chapter, where there has been a determination that a defendant agreed to fix prices, damages may be proved and assessed in the aggregate by statistical or sampling methods, by the pro rata allocation of illegal overcharges or of excess profits, or by any other reasonable system of estimating aggregate damages as the court in its discretion may permit without the necessity of separately proving the individual claim of, or amount of damage to, persons on whose behalf the suit was brought.

**P11** (e) Monetary relief recovered by the Attorney General under this section shall be distributed as follows:

**P12** (1) In any manner as the superior court having jurisdiction over the action in its discretion may authorize to insure, to the extent possible, that each person be afforded a reasonable opportunity to secure his or her appropriate portion of the monetary relief.

**P13** In exercising its discretion, the court may employ cy pres or fluid recovery mechanisms as a way of providing value to persons injured as a result of a violation of this chapter.

**P14** (2) The Attorney General shall retain that portion of the monetary relief awarded by the court as costs of suit and attorney’s fee for deposit in the Attorney General Antitrust Account within the General Fund.

**P15** (3) To the extent that the monetary relief awarded by the court is not exhausted by distribution under paragraphs (1) and (2), the remaining funds shall be treated under the provisions of Article 3 (commencing with Section 1530) and Article 4 (commencing with Section 1540) of Chapter 7 of Title 10 of Part 3 of the Code of Civil Procedure as if it were unclaimed property, as defined in Section 1300 of the Code of Civil Procedure.

**P16** (f) The powers granted in this section are in addition to and not in derogation of the powers granted to the Attorney General by common law in respect to bringing actions parens patriae.

**P17** (g) The district attorney of any county may prosecute any action on behalf of the natural persons residing in the county which the Attorney General is authorized to bring pursuant to subdivision (a), whenever it appears that the activities giving rise to the prosecution or the effects of the activities occur primarily within that county.

**P18** Prior to bringing the action, a district attorney shall comply with the notice requirements provided in subdivision (g) of Section 16750.

**P19** In any action brought pursuant to this subdivision, the provisions of subdivisions (a) to (e), inclusive, shall be applicable, except that the portion of monetary relief awarded by the court as attorney’s fee and costs shall be retained by the district attorney for deposit in the appropriate account as provided by law.
-/

/-!
## Choices made where the text is open

- Can the duplicative, excluded-person and business-entity amounts overlap? I subtract all three and floor at zero; if they overlap, the caller must net them first.
- Is interest (Section 16761) added once and not trebled? I read P03 that way and take the interest as an input.
- Does a district attorney action also count as broughtParensPatriae for this award? I assume yes, as the header says.
- Exclusions whose sum exceeds the total injury, or that overlap one another (e.g. a duplicative amount also allocable to a business entity): the section does not say how to combine them.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says to exclude 'from the amount of monetary relief awarded' amounts of monetary relief that duplicate prior awards or are allocable to opted-out persons/business entities; the code subtracts these from damages before trebling (P03). Excluding them after trebling would give the same result if the excluded amounts are trebled too; subtracting an untrebled duplicate figure from the trebled award would be another possible reading.
- The three exclusion fields are subtracted independently. If the same cents fall into more than one category, they are subtracted twice; the code assumes the facts are given without overlap.
- Interest under 16761 and costs/fees are taken as inputs; whether a fee is 'reasonable' and the 16761 computation are not modeled.
- Fees for a prevailing defendant (P04), notice/opt-out timing (P05-P08), court approval of dismissal (P09), aggregate proof (P10), distribution (P11-P15), and DA venue/notice conditions (P17-P18) are not modeled; broughtParensPatriae folds in the DA case without checking that activities/effects are primarily within the county or that 16750(g) notice was given.
-/

namespace CaliforniaLaw.BPC.S16760

/-- Facts about a parens patriae antitrust action by the Attorney General (P01-P04). -/
structure Case where
  /-- The action was brought by the Attorney General (or a district attorney under P17) on behalf of natural persons residing in the state (P01). -/
  broughtParensPatriae : Bool := false
  /-- A violation of this chapter was established (P01). -/
  violationFound : Bool := false
  /-- Total injury to the property of natural persons, in cents, before exclusions (P01). -/
  totalInjuryCents : Nat := 0
  /-- Part of the injury, in cents, that duplicates amounts awarded for the same injury (P02 A). -/
  duplicativeCents : Nat := 0
  /-- Part of the injury, in cents, allocable to natural persons who excluded their claims (P02 B-i). -/
  excludedPersonsCents : Nat := 0
  /-- Part of the injury, in cents, allocable to any business entity (P02 B-ii). -/
  businessEntityCents : Nat := 0
  /-- Interest on the total damages in cents, as computed under Section 16761 (P03). -/
  interestCents : Nat := 0
  /-- Costs of suit in cents, including a reasonable attorney's fee (P03). -/
  costsAndFeesCents : Nat := 0
  deriving DecidableEq, Repr

/-- Total monetary relief in cents awarded to the state: three times the damages after the P02 exclusions, plus interest and costs including attorney's fee (P03). 0 if no violation or not a parens patriae action. Does not cover a fee awarded to a prevailing defendant (P04) or how the money is distributed. -/
-- P02: "The court shall exclude from the amount of monetary relief awarded in the action any amount of
-- monetary relief (A) which duplicates amounts which have been awarded for the same injury, or (B) which is
-- properly allocable to (i) natural persons who have excluded their claims ..., and (ii) any business entity."
-- P03: "The court shall award the state as monetary relief three times the total damage sustained as described
-- in paragraph (1), the interest on the total damages pursuant to Section 16761, and the costs of suit,
-- including a reasonable attorney's fee."
-- Reading: the three exclusions are simply subtracted (floored at zero); the trebling applies to what is left;
-- interest and costs are added as given and are not trebled.
def monetaryReliefCents (c : Case) : Nat :=
  if c.broughtParensPatriae && c.violationFound then
    3 * (c.totalInjuryCents - c.duplicativeCents - c.excludedPersonsCents - c.businessEntityCents)
      + c.interestCents + c.costsAndFeesCents
  else 0

#guard monetaryReliefCents ({ broughtParensPatriae := true, violationFound := true, totalInjuryCents := 1000 } : Case) == 3000
#guard monetaryReliefCents ({ broughtParensPatriae := true, violationFound := true, totalInjuryCents := 1000, duplicativeCents := 100, excludedPersonsCents := 200, businessEntityCents := 300 } : Case) == 1200
#guard monetaryReliefCents ({ broughtParensPatriae := true, violationFound := true, totalInjuryCents := 1000, interestCents := 50, costsAndFeesCents := 70 } : Case) == 3120
#guard monetaryReliefCents ({ broughtParensPatriae := false, violationFound := true, totalInjuryCents := 1000 } : Case) == 0
#guard monetaryReliefCents ({ broughtParensPatriae := true, violationFound := false, totalInjuryCents := 1000 } : Case) == 0
#guard monetaryReliefCents ({ broughtParensPatriae := true, violationFound := true, totalInjuryCents := 1000, duplicativeCents := 1000 } : Case) == 0
#guard monetaryReliefCents ({ broughtParensPatriae := true, violationFound := true, totalInjuryCents := 1000, duplicativeCents := 999 } : Case) == 3
#guard monetaryReliefCents ({ broughtParensPatriae := true, violationFound := true, totalInjuryCents := 1000, businessEntityCents := 1001 } : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing (P01 P03): no action, no violation
#guard (monetaryReliefCents ({} : Case) == 0)

-- plain treble (P01 P03): 3 x 10000
#guard (monetaryReliefCents {broughtParensPatriae := true, violationFound := true, totalInjuryCents := 10000} == 30000)

-- one cent injury (P03): 3 x 1
#guard (monetaryReliefCents {broughtParensPatriae := true, violationFound := true, totalInjuryCents := 1} == 3)

-- duplicative excluded (P02 P03): 3 x (10000-1000) = 27000
#guard (monetaryReliefCents {broughtParensPatriae := true, violationFound := true, totalInjuryCents := 10000, duplicativeCents := 1000} == 27000)

-- duplicative and opted-out excluded (P02 P03): 3 x (10000-1000-2000) = 3 x 7000
#guard (monetaryReliefCents {broughtParensPatriae := true, violationFound := true, totalInjuryCents := 10000, duplicativeCents := 1000, excludedPersonsCents := 2000} == 21000)

-- business entity excluded (P02 P03): 3 x 7000
#guard (monetaryReliefCents {broughtParensPatriae := true, violationFound := true, totalInjuryCents := 10000, businessEntityCents := 3000} == 21000)

-- all exclusions plus interest and costs (P02 P03): 3 x 4000 + 500 + 2500 = 15000
#guard (monetaryReliefCents {broughtParensPatriae := true, violationFound := true, totalInjuryCents := 10000, duplicativeCents := 1000, excludedPersonsCents := 2000, businessEntityCents := 3000, interestCents := 500, costsAndFeesCents := 2500} == 15000)

-- interest added, not trebled (P03): 30000 + 700
#guard (monetaryReliefCents {broughtParensPatriae := true, violationFound := true, totalInjuryCents := 10000, interestCents := 700} == 30700)

-- costs added, not trebled (P03): 30000 + 5000
#guard (monetaryReliefCents {broughtParensPatriae := true, violationFound := true, totalInjuryCents := 10000, costsAndFeesCents := 5000} == 35000)

-- exclusions equal total (P02 P03): damages 0, costs 100
#guard (monetaryReliefCents {broughtParensPatriae := true, violationFound := true, totalInjuryCents := 5000, duplicativeCents := 5000, costsAndFeesCents := 100} == 100)

-- zero injury, interest and costs (P03): 0 + 100 + 200
#guard (monetaryReliefCents {broughtParensPatriae := true, violationFound := true, interestCents := 100, costsAndFeesCents := 200} == 300)

-- not parens patriae (P01): header: 0 if not a parens patriae action
#guard (monetaryReliefCents {violationFound := true, totalInjuryCents := 10000, costsAndFeesCents := 500} == 0)

-- no violation (P01): injury must be by reason of a violation
#guard (monetaryReliefCents {broughtParensPatriae := true, totalInjuryCents := 10000, interestCents := 100} == 0)

end CaliforniaLaw.BPC.S16760
