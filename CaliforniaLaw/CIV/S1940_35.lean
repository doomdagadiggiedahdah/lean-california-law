/-!
# Civil Code § 1940.35

Status: **passed**

## The law

Stats. 2017, Ch. 489, Sec. 5 (AB 291, 2017-18 session). In force from 2018-01-01.

**P01** (a) It is unlawful for a landlord to disclose to any immigration authority, law enforcement agency, or local, state, or federal agency information regarding or relating to the immigration or citizenship status of any tenant, occupant, or other person known to the landlord to be associated with a tenant or occupant, for the purpose of, or with the intent of, harassing or intimidating a tenant or occupant, retaliating against a tenant or occupant for the exercise of his or her
rights, influencing a tenant or occupant to vacate a dwelling, or recovering possession of the dwelling, irrespective of whether the tenant or occupant currently resides in the dwelling.

**P02** (b) If a court of applicable jurisdiction finds a violation of this section in a proceeding initiated by a party or upon a motion of the court, the court shall do all of the following:

**P03** (1) For each person whose status was so disclosed, order the landlord to pay statutory damages in an amount to be determined in the court’s discretion that is between 6 and 12 times the monthly rent charged for the dwelling in which the tenant or occupant resides or resided.

**P04** (2) Issue injunctive relief to prevent the landlord from engaging in similar conduct with respect to other tenants, occupants, and persons known to the landlord to be associated
with the tenants or occupants.

**P05** (3) Notify the district attorney of the county in which the real property for hire is located of a potential violation of Section 519 of the Penal Code.

**P06** (c) A landlord is not in violation of this section if he or she is complying with any legal obligation under federal law, or subpoena, warrant, or order issued by a court.

**P07** (d) In making findings in a proceeding under this section, a court may take judicial notice under subdivision (d) of Section 452 of the Evidence Code of the proceedings and records of any federal removal, inadmissibility, or deportation proceeding.

**P08** (e) A court shall award to the prevailing party in an action under this section attorney’s fees and costs.

**P09** (f) The remedies provided by this section shall be in addition to any other remedies provided by statutory or decisional law.

**P10** (g) Any waiver of a right under this section by a tenant, occupant, or person known to the landlord to be associated with a tenant or occupant shall be void as a matter of public policy.

**P11** (h) An action for injunctive relief pursuant to this section may be brought by a nonprofit organization exempt from federal income taxation under Section 501(c)(3) of the Internal Revenue Code, as amended.

**P12** That organization shall be considered a party for purposes of this section.
-/

/-!
## Choices made where the text is open

- P06 "any legal obligation under federal law, or subpoena, warrant, or order issued by a court": it is unclear whether "under federal law" also covers the subpoena/warrant/order (so state-court orders might not count) or whether they are separate items. I used a single yes/no input from the header and did not decide.
- Damages are "between 6 and 12 times" the monthly rent. I treated the bounds as inclusive (the plainest reading).
- Which monthly rent applies when persons disclosed lived in different dwellings is not addressed; the header gives one rent.
- The court "shall" order damages, an injunction and a notice to the district attorney once a violation is found. Only the damages bounds are modelled.
- Where the landlord discloses with a mix of lawful and unlawful purposes the text does not say; any listed unlawful purpose is treated as enough.
-/

/-!
## Points a checker marked as unclear or missing

- monthlyRentCents is one value for the whole case. If the persons disclosed are tied to different dwellings with different rents, P03 measures each person's damages by the rent of the relevant dwelling, and the single field cannot express that.
-/

namespace CaliforniaLaw.CIV.S1940_35

structure Case where
  /-- True if the landlord disclosed information about the immigration or citizenship status of a tenant, occupant, or person known to the landlord to be associated with one, to an immigration authority, law enforcement agency, or local, state or federal agency (P01). -/
  disclosed : Bool := false
  /-- True if the purpose or intent was to harass or intimidate a tenant or occupant (P01). -/
  purposeHarass : Bool := false
  /-- True if the purpose or intent was to retaliate against a tenant or occupant for exercising rights (P01). -/
  purposeRetaliate : Bool := false
  /-- True if the purpose or intent was to influence a tenant or occupant to vacate (P01). -/
  purposeInfluenceVacate : Bool := false
  /-- True if the purpose or intent was to recover possession of the dwelling (P01). -/
  purposeRecoverPossession : Bool := false
  /-- True if the landlord was complying with a legal obligation under federal law, or a subpoena, warrant or order issued by a court (P06). -/
  complyingWithLegalObligation : Bool := false
  /-- Number of persons whose status was so disclosed (P03). -/
  personsDisclosed : Nat := 0
  /-- Monthly rent charged for the dwelling where the tenant or occupant resides or resided, in cents (P03). -/
  monthlyRentCents : Nat := 0
  deriving DecidableEq, Repr

/-- True if the landlord's disclosure violates subdivision (a): a disclosure made for one of the four listed purposes and not excused by subdivision (c) (P01, P06). -/
-- (a) "It is unlawful for a landlord to disclose ... information regarding or relating to the
-- immigration or citizenship status of any tenant, occupant, or other person known to the landlord to
-- be associated with a tenant or occupant, for the purpose of, or with the intent of, harassing or
-- intimidating a tenant or occupant, retaliating ..., influencing a tenant or occupant to vacate a
-- dwelling, or recovering possession of the dwelling ..."
-- (c) "A landlord is not in violation of this section if he or she is complying with any legal
-- obligation under federal law, or subpoena, warrant, or order issued by a court."
-- Any one of the four purposes suffices (they are alternatives joined by "or").
def isViolation (c : Case) : Bool :=
  c.disclosed
    && (c.purposeHarass || c.purposeRetaliate || c.purposeInfluenceVacate || c.purposeRecoverPossession)
    && !c.complyingWithLegalObligation

/-- Minimum total statutory damages in cents a court must order on finding a violation (P03): 6 times monthly rent for each person disclosed; 0 if no violation. Excludes attorney's fees, injunctive relief and other remedies. -/
-- (b)(1) "For each person whose status was so disclosed, order the landlord to pay statutory damages
-- in an amount to be determined in the court's discretion that is between 6 and 12 times the monthly
-- rent charged for the dwelling ..."
def minDamagesCents (c : Case) : Nat :=
  if isViolation c then 6 * c.monthlyRentCents * c.personsDisclosed else 0

/-- Maximum total statutory damages in cents the court may order on finding a violation (P03): 12 times monthly rent for each person disclosed; 0 if no violation. The court picks the amount in between at its discretion. -/
-- Same quote as above; upper bound is 12 times the monthly rent per person.
def maxDamagesCents (c : Case) : Nat :=
  if isViolation c then 12 * c.monthlyRentCents * c.personsDisclosed else 0

#guard isViolation { } = false
#guard isViolation { disclosed := true } = false
#guard isViolation { disclosed := true, purposeHarass := true } = true
#guard isViolation { disclosed := true, purposeRetaliate := true } = true
#guard isViolation { disclosed := true, purposeInfluenceVacate := true } = true
#guard isViolation { disclosed := true, purposeRecoverPossession := true } = true
#guard isViolation { purposeHarass := true } = false
#guard isViolation { disclosed := true, purposeHarass := true, complyingWithLegalObligation := true } = false
#guard minDamagesCents { disclosed := true, purposeHarass := true, personsDisclosed := 2, monthlyRentCents := 100000 } = 1200000
#guard maxDamagesCents { disclosed := true, purposeHarass := true, personsDisclosed := 2, monthlyRentCents := 100000 } = 2400000
#guard minDamagesCents { disclosed := true, purposeHarass := true, personsDisclosed := 1, monthlyRentCents := 1 } = 6
#guard maxDamagesCents { disclosed := true, purposeHarass := true, personsDisclosed := 1, monthlyRentCents := 1 } = 12
#guard minDamagesCents { disclosed := true, purposeHarass := true, personsDisclosed := 0, monthlyRentCents := 100000 } = 0
#guard minDamagesCents { disclosed := true, personsDisclosed := 2, monthlyRentCents := 100000 } = 0
#guard maxDamagesCents { disclosed := true, purposeHarass := true, complyingWithLegalObligation := true, personsDisclosed := 2, monthlyRentCents := 100000 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no disclosure (P01): no disclosure
#guard (isViolation {disclosed := false, purposeHarass := true} == false)

-- disclosure, no listed purpose (P01): needs one of the four purposes
#guard (isViolation {disclosed := true} == false)

-- harass (P01): harassing or intimidating
#guard (isViolation {disclosed := true, purposeHarass := true} == true)

-- retaliate (P01): retaliation
#guard (isViolation {disclosed := true, purposeRetaliate := true} == true)

-- influence vacate (P01): influence to vacate
#guard (isViolation {disclosed := true, purposeInfluenceVacate := true} == true)

-- recover possession (P01): recovering possession
#guard (isViolation {disclosed := true, purposeRecoverPossession := true} == true)

-- complying with legal obligation (P06): not in violation if complying with federal law, subpoena, warrant or court order
#guard (isViolation {disclosed := true, purposeHarass := true, complyingWithLegalObligation := true} == false)

-- min damages, 1 person (P03): 6 x 200000
#guard (minDamagesCents {disclosed := true, purposeHarass := true, personsDisclosed := 1, monthlyRentCents := 200000} == 1200000)

-- max damages, 1 person (P03): 12 x 200000
#guard (maxDamagesCents {disclosed := true, purposeHarass := true, personsDisclosed := 1, monthlyRentCents := 200000} == 2400000)

-- min damages, 3 persons (P03): 3 x 6 x 150000
#guard (minDamagesCents {disclosed := true, purposeRetaliate := true, personsDisclosed := 3, monthlyRentCents := 150000} == 2700000)

-- max damages, 3 persons (P03): 3 x 12 x 150000
#guard (maxDamagesCents {disclosed := true, purposeRetaliate := true, personsDisclosed := 3, monthlyRentCents := 150000} == 5400000)

-- no violation min 0 (P02 P03): no listed purpose, no violation
#guard (minDamagesCents {disclosed := true, personsDisclosed := 2, monthlyRentCents := 100000} == 0)

-- no violation max 0 (P02 P03): no violation
#guard (maxDamagesCents {disclosed := true, personsDisclosed := 2, monthlyRentCents := 100000} == 0)

-- excused, max 0 (P06): excused by (c)
#guard (maxDamagesCents {disclosed := true, purposeInfluenceVacate := true, complyingWithLegalObligation := true, personsDisclosed := 2, monthlyRentCents := 100000} == 0)

-- excused, min 0 (P06): excused by (c)
#guard (minDamagesCents {disclosed := true, purposeRecoverPossession := true, complyingWithLegalObligation := true, personsDisclosed := 1, monthlyRentCents := 100000} == 0)

-- 2 persons odd rent (P03): 2 x 6 x 123457 = 12 x 123457
#guard (minDamagesCents {disclosed := true, purposeRecoverPossession := true, personsDisclosed := 2, monthlyRentCents := 123457} == 1481484)

-- 2 persons odd rent max (P03): 24 x 123457
#guard (maxDamagesCents {disclosed := true, purposeRecoverPossession := true, personsDisclosed := 2, monthlyRentCents := 123457} == 2962968)

end CaliforniaLaw.CIV.S1940_35
