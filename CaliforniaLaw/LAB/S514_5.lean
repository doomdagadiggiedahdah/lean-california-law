/-!
# Labor Code § 514.5

Status: **passed**

## The law

Stats. 2023, Ch. 866, Sec. 2 (SB 332, 2023-24 session). In force from 2023-10-13.

**P01** (a) Sections 510, 511, and 512 do not apply to a person who is covered by a contract to play baseball at the minor league level with a labor organization that has at least 10 years of experience representing baseball players and who is compensated pursuant to the terms of a valid collective bargaining agreement that expressly provides for the wages, hours of work,
working conditions of employees, payment for time worked during the off-season and spring training, and final and binding arbitration of disputes.

**P02** (b) (1) By three months after the effective date of this section, the Department of Industrial Relations shall amend and republish Wage Order No. 10-2001 to provide that Sections 3 to 7, inclusive, and Sections 9 to 12, inclusive, of the wage order do not apply to a person subject to this section.

**P03** (2) An amendment and republication pursuant to this section are exempt from the rulemaking provisions of the Administrative Procedure Act (Chapter 3.5 (commencing with Section 11340) of Part 1 of Division 3 of
Title 2 of the Government Code), and from the procedures described in Sections 1177, 1178.5, 1181, 1182, and 1182.1.
-/

/-!
## Choices made where the text is open

- P01: "with a labor organization that has at least 10 years of experience" is read as: the contracting organization has 10 or more years representing baseball players (exactly 10 qualifies). Confirm.
- P01: "valid collective bargaining agreement" and whether the CBA "expressly" provides each of the five subjects are taken as given facts; a court may need to decide them.
- P01: whether the contract and the CBA must be with the same labor organization is not stated; the header has no fact for this.
-/

/-!
## Points a checker marked as unclear or missing

- off-season and spring training pay are combined into one Bool. That matches P01's single item ('payment for time worked during the off-season and spring training'), but a CBA covering only one of the two can only be entered as false, which matches the 'and'.
- P02 (DIR's duty to amend Wage Order 10-2001, Sections 3-7 and 9-12, within 3 months) and P03 (exemption from the APA and from Sections 1177, 1178.5, 1181, 1182, 1182.1) are not modeled. This does not change sectionsDoNotApply.
-/

namespace CaliforniaLaw.LAB.S514_5

/-- Facts about one person and the baseball contract they work under (P01). -/
structure Case where
  /-- Person is covered by a contract to play baseball at the minor league level (P01). -/
  minorLeagueContract : Bool := false
  /-- Years of experience the contracting labor organization has representing baseball players (P01: needs at least 10). -/
  unionYearsRepresentingPlayers : Nat := 0
  /-- The contract is with a labor organization (P01). -/
  contractIsWithLaborOrg : Bool := false
  /-- Person is paid under the terms of a valid collective bargaining agreement (P01). -/
  paidUnderValidCBA : Bool := false
  /-- The CBA expressly provides for wages (P01). -/
  cbaProvidesWages : Bool := false
  /-- The CBA expressly provides for hours of work (P01). -/
  cbaProvidesHours : Bool := false
  /-- The CBA expressly provides for working conditions of employees (P01). -/
  cbaProvidesWorkingConditions : Bool := false
  /-- The CBA expressly provides for payment for time worked during the off-season and spring training (P01). -/
  cbaProvidesOffSeasonSpringTrainingPay : Bool := false
  /-- The CBA expressly provides for final and binding arbitration of disputes (P01). -/
  cbaProvidesBindingArbitration : Bool := false
  deriving DecidableEq, Repr

/-- True if Labor Code sections 510, 511 and 512 do NOT apply to this person (P01).
Does not cover the Wage Order No. 10-2001 amendment (P02) or any other law. -/
/- "Sections 510, 511, and 512 do not apply to a person who is covered by a contract to play baseball at the minor league level with a labor organization that has at least 10 years of experience representing baseball players and who is compensated pursuant to the terms of a valid collective bargaining agreement that expressly provides for the wages, hours of work, working conditions of employees, payment for time worked during the off-season and spring training, and final and binding arbitration of disputes."
   All conditions must hold; the list of five CBA subjects is joined by "and", so every one is required. -/
def sectionsDoNotApply (c : Case) : Bool :=
  c.minorLeagueContract && c.contractIsWithLaborOrg
    && decide (c.unionYearsRepresentingPlayers ≥ 10)
    && c.paidUnderValidCBA
    && c.cbaProvidesWages && c.cbaProvidesHours && c.cbaProvidesWorkingConditions
    && c.cbaProvidesOffSeasonSpringTrainingPay && c.cbaProvidesBindingArbitration

/-- Helper for tests: a person meeting every condition. -/
def fullCase : Case :=
  { minorLeagueContract := true, unionYearsRepresentingPlayers := 10,
    contractIsWithLaborOrg := true, paidUnderValidCBA := true,
    cbaProvidesWages := true, cbaProvidesHours := true,
    cbaProvidesWorkingConditions := true, cbaProvidesOffSeasonSpringTrainingPay := true,
    cbaProvidesBindingArbitration := true }

#guard sectionsDoNotApply fullCase == true
#guard sectionsDoNotApply { fullCase with unionYearsRepresentingPlayers := 9 } == false
#guard sectionsDoNotApply { fullCase with unionYearsRepresentingPlayers := 11 } == true
#guard sectionsDoNotApply {} == false
#guard sectionsDoNotApply { fullCase with minorLeagueContract := false } == false
#guard sectionsDoNotApply { fullCase with contractIsWithLaborOrg := false } == false
#guard sectionsDoNotApply { fullCase with paidUnderValidCBA := false } == false
#guard sectionsDoNotApply { fullCase with cbaProvidesWages := false } == false
#guard sectionsDoNotApply { fullCase with cbaProvidesHours := false } == false
#guard sectionsDoNotApply { fullCase with cbaProvidesWorkingConditions := false } == false
#guard sectionsDoNotApply { fullCase with cbaProvidesOffSeasonSpringTrainingPay := false } == false
#guard sectionsDoNotApply { fullCase with cbaProvidesBindingArbitration := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met, union 10 years (P01): at least 10 years
#guard (sectionsDoNotApply {minorLeagueContract := true, unionYearsRepresentingPlayers := 10, contractIsWithLaborOrg := true, paidUnderValidCBA := true, cbaProvidesWages := true, cbaProvidesHours := true, cbaProvidesWorkingConditions := true, cbaProvidesOffSeasonSpringTrainingPay := true, cbaProvidesBindingArbitration := true} == true)

-- union 9 years (P01): under 10 years
#guard (sectionsDoNotApply {minorLeagueContract := true, unionYearsRepresentingPlayers := 9, contractIsWithLaborOrg := true, paidUnderValidCBA := true, cbaProvidesWages := true, cbaProvidesHours := true, cbaProvidesWorkingConditions := true, cbaProvidesOffSeasonSpringTrainingPay := true, cbaProvidesBindingArbitration := true} == false)

-- union 11 years (P01): over 10
#guard (sectionsDoNotApply {minorLeagueContract := true, unionYearsRepresentingPlayers := 11, contractIsWithLaborOrg := true, paidUnderValidCBA := true, cbaProvidesWages := true, cbaProvidesHours := true, cbaProvidesWorkingConditions := true, cbaProvidesOffSeasonSpringTrainingPay := true, cbaProvidesBindingArbitration := true} == true)

-- not minor league (P01): minor league contract required
#guard (sectionsDoNotApply {minorLeagueContract := false, unionYearsRepresentingPlayers := 10, contractIsWithLaborOrg := true, paidUnderValidCBA := true, cbaProvidesWages := true, cbaProvidesHours := true, cbaProvidesWorkingConditions := true, cbaProvidesOffSeasonSpringTrainingPay := true, cbaProvidesBindingArbitration := true} == false)

-- not with labor org (P01): labor organization required
#guard (sectionsDoNotApply {minorLeagueContract := true, unionYearsRepresentingPlayers := 10, contractIsWithLaborOrg := false, paidUnderValidCBA := true, cbaProvidesWages := true, cbaProvidesHours := true, cbaProvidesWorkingConditions := true, cbaProvidesOffSeasonSpringTrainingPay := true, cbaProvidesBindingArbitration := true} == false)

-- not paid under valid CBA (P01): valid CBA required
#guard (sectionsDoNotApply {minorLeagueContract := true, unionYearsRepresentingPlayers := 10, contractIsWithLaborOrg := true, paidUnderValidCBA := false, cbaProvidesWages := true, cbaProvidesHours := true, cbaProvidesWorkingConditions := true, cbaProvidesOffSeasonSpringTrainingPay := true, cbaProvidesBindingArbitration := true} == false)

-- CBA lacks wages (P01): must expressly provide wages
#guard (sectionsDoNotApply {minorLeagueContract := true, unionYearsRepresentingPlayers := 10, contractIsWithLaborOrg := true, paidUnderValidCBA := true, cbaProvidesWages := false, cbaProvidesHours := true, cbaProvidesWorkingConditions := true, cbaProvidesOffSeasonSpringTrainingPay := true, cbaProvidesBindingArbitration := true} == false)

-- CBA lacks hours (P01): must provide hours
#guard (sectionsDoNotApply {minorLeagueContract := true, unionYearsRepresentingPlayers := 10, contractIsWithLaborOrg := true, paidUnderValidCBA := true, cbaProvidesWages := true, cbaProvidesHours := false, cbaProvidesWorkingConditions := true, cbaProvidesOffSeasonSpringTrainingPay := true, cbaProvidesBindingArbitration := true} == false)

-- CBA lacks working conditions (P01): must provide working conditions
#guard (sectionsDoNotApply {minorLeagueContract := true, unionYearsRepresentingPlayers := 10, contractIsWithLaborOrg := true, paidUnderValidCBA := true, cbaProvidesWages := true, cbaProvidesHours := true, cbaProvidesWorkingConditions := false, cbaProvidesOffSeasonSpringTrainingPay := true, cbaProvidesBindingArbitration := true} == false)

-- CBA lacks off-season pay (P01): must provide off-season/spring training pay
#guard (sectionsDoNotApply {minorLeagueContract := true, unionYearsRepresentingPlayers := 10, contractIsWithLaborOrg := true, paidUnderValidCBA := true, cbaProvidesWages := true, cbaProvidesHours := true, cbaProvidesWorkingConditions := true, cbaProvidesOffSeasonSpringTrainingPay := false, cbaProvidesBindingArbitration := true} == false)

-- CBA lacks arbitration (P01): must provide binding arbitration
#guard (sectionsDoNotApply {minorLeagueContract := true, unionYearsRepresentingPlayers := 10, contractIsWithLaborOrg := true, paidUnderValidCBA := true, cbaProvidesWages := true, cbaProvidesHours := true, cbaProvidesWorkingConditions := true, cbaProvidesOffSeasonSpringTrainingPay := true, cbaProvidesBindingArbitration := false} == false)

-- all met but union 0 years (P01): under 10 years
#guard (sectionsDoNotApply {minorLeagueContract := true, unionYearsRepresentingPlayers := 0, contractIsWithLaborOrg := true, paidUnderValidCBA := true, cbaProvidesWages := true, cbaProvidesHours := true, cbaProvidesWorkingConditions := true, cbaProvidesOffSeasonSpringTrainingPay := true, cbaProvidesBindingArbitration := true} == false)

-- defaults (P01): nothing met
#guard (sectionsDoNotApply {} == false)

end CaliforniaLaw.LAB.S514_5
