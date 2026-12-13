/-!
# Business and Professions Code § 17510.9

Status: **passed**

## The law

Stats. 2023, Ch. 478, Sec. 2 (AB 1756, 2023-24 session). In force from 2024-01-01.

**P01** (a) A charity engaged in any solicitation or sales solicitation for charitable purposes, that collected more than 50 percent of its annual income and more than one million dollars ($1,000,000) in charitable contributions from donors in this state during the previous calendar year, and that spent more than 25 percent of its annual income on “nonprogram activities,” which is defined as the sum of the expenditures specified in subparagraphs (A), (B), (C), and (D) of paragraph (2) of subdivision (b), shall annually prepare and provide to the Attorney General’s Registry of Charities and Fundraisers three copies of a one-page document that provides the information required by subdivision (b).

**P02** If the charity
is subject to Article 7 (commencing with Section 12580) of Chapter 6 of Part 2 of Division 3 of Title 2 of the Government Code, the document shall be submitted together with the charity’s report required by Section 12586 of the Government Code, and shall provide information consistent with that provided to the registry pursuant to Article 7 (commencing with Section 12580) of Chapter 6 of Part 2 of Division 3 of Title 2 of the Government Code.

**P03** (b) The contents of the document required pursuant to subdivision (a) shall be established by the Attorney General in a manner consistent with the procedures set forth in this subdivision and in subdivisions (a) and (b) of Section 12586 of the Government Code, and shall include, at a minimum, all of the following:

**P04** (1) Total revenue and
contributions received of the charity.

**P05** (2) The dollar amount and the percentage of total revenue and charitable contributions allocated to funding each of the following administrative functions:

**P06** (A) Total salaries of all persons employed by the charity.

**P07** (B) Fundraising.
(C) Travel expenses.

**P08** (D) Overhead and other expenses related to managing and administering the charity.

**P09** (E) The salaries of the five highest compensated persons employed by the charity.

**P10** (3) The dollar
amount and percentage of total revenue and charitable contributions allocated to programs.

**P11** (c) Each charity subject to this section shall make available for distribution the document required pursuant to subdivision (a)
following a request made in person, by telephone, or by mail.

**P12** Each request shall be accompanied by a stamped, self-addressed envelope provided by the requester.

**P13** (d) The Attorney General shall make available for public review at the Registry of Charities and Fundraisers in Sacramento and in the San Francisco and Los Angeles offices of the Attorney General, the documents provided by charities pursuant to subdivision (a), and shall maintain these documents separately from other documents provided by charities pursuant to Article 7 (commencing with Section 12580) of Chapter 6 of Part 2 of Division 3 of Title 2 of the Government Code.
-/

/-!
## Choices made where the text is open

- P01: "collected more than 50 percent of its annual income and more than $1,000,000 in charitable contributions from donors in this state" is read as: California contributions are over 50% of annual income AND over $1,000,000. It could instead mean total contributions are over 50% of income. Please confirm.
- P01: "more than 25 percent" and "more than 50 percent" are strict. Exactly 25% or exactly 50% gives no duty. With zero annual income nothing is "more than", so no duty.
- P01: the income and contribution figures are for the previous calendar year. The header only has one set of figures, so I assume the caller supplies those.
- P02: the Case field subjectToGovCodeArticle7 does not change whether the duty exists or the copy count (3). The submission rule is not modelled.
- P01: the nonprogram sum uses items (A) to (D) as listed (salaries of all employees, fundraising, travel, overhead). Item (E) (top five salaries) is not in the sum, per the text.
- Whether "more than 50 percent of its annual income" compares California contributions with total annual income (as the header states) or with total contributions; cases where the readings would differ are left out.
- Annual income of zero: the percentage tests have no clear meaning.
-/

/-!
## Points a checker marked as unclear or missing

- P01 - 'spent more than 25 percent of its annual income' does not say which year. The code uses the same previous-year income as the contribution test. That is a fair reading.
- P02-P13 - the submission timing with the 12586 report, the document contents, distribution on request and the AG duties are not modeled.
-/

namespace CaliforniaLaw.BPC.S17510_9

/-- Facts about one charity for one reporting year. All money in cents. -/
structure Case where
  /-- Charity is engaged in any solicitation or sales solicitation for charitable purposes (P01). -/
  engagedInSolicitation : Bool := false
  /-- Charity's annual income for the previous calendar year, in cents (P01). -/
  annualIncomeCents : Nat := 0
  /-- Charitable contributions collected from donors in California during the previous calendar year, in cents (P01). -/
  californiaContributionsCents : Nat := 0
  /-- Annual income spent on salaries of all persons employed, in cents; nonprogram item (A) (P06). -/
  salariesCents : Nat := 0
  /-- Annual income spent on fundraising, in cents; item (B) (P07). -/
  fundraisingCents : Nat := 0
  /-- Annual income spent on travel expenses, in cents; item (C) (P07). -/
  travelCents : Nat := 0
  /-- Annual income spent on overhead and other expenses of managing and administering the charity, in cents; item (D) (P08). -/
  overheadCents : Nat := 0
  /-- Charity is subject to Government Code Article 7 (commencing 12580) and must file the report under Government Code 12586 (P02). -/
  subjectToGovCodeArticle7 : Bool := false
  deriving DecidableEq, Repr

/-- True if the charity must annually prepare and provide the one-page document: soliciting, more than 50 percent of annual income AND more than $1,000,000 collected from California donors, and nonprogram activities (sum of A-D) over 25 percent of annual income (P01). Does NOT cover the document's contents or the Attorney General's duties. -/
-- "A charity engaged in any solicitation or sales solicitation for charitable purposes, that
-- collected more than 50 percent of its annual income and more than one million dollars
-- ($1,000,000) in charitable contributions from donors in this state during the previous
-- calendar year, and that spent more than 25 percent of its annual income on 'nonprogram
-- activities,' which is defined as the sum of the expenditures specified in (A), (B), (C), and (D)"
-- Reading: California contributions > 50% of income AND > $1,000,000 (100,000,000 cents);
-- nonprogram sum > 25% of income. All comparisons strict. (Listed in the open points above.)
def mustProvideDocument (c : Case) : Bool :=
  c.engagedInSolicitation
  && decide (c.annualIncomeCents < 2 * c.californiaContributionsCents)
  && decide (100000000 < c.californiaContributionsCents)
  && decide (c.annualIncomeCents < 4 * (c.salariesCents + c.fundraisingCents + c.travelCents + c.overheadCents))

/-- Number of copies the charity must give the Registry of Charities and Fundraisers when the duty applies; 0 if no duty (P01). -/
-- "shall annually prepare and provide to the Attorney General's Registry of Charities and
-- Fundraisers three copies of a one-page document"
def copiesRequired (c : Case) : Nat :=
  if mustProvideDocument c then 3 else 0

-- Tests
def testBase : Case :=
  { engagedInSolicitation := true
    annualIncomeCents := 300000000
    californiaContributionsCents := 150000001
    overheadCents := 75000001 }

#guard mustProvideDocument testBase == true
-- exactly 50 percent: not more than
#guard mustProvideDocument { testBase with californiaContributionsCents := 150000000 } == false
-- exactly $1,000,000 with income of $1,500,000 (over 50 percent)
#guard mustProvideDocument { testBase with annualIncomeCents := 150000000, californiaContributionsCents := 100000000, overheadCents := 40000000 } == false
-- one cent over $1,000,000 and over 50 percent
#guard mustProvideDocument { testBase with annualIncomeCents := 150000001, californiaContributionsCents := 100000001, overheadCents := 40000000 } == true
-- nonprogram exactly 25 percent
#guard mustProvideDocument { testBase with annualIncomeCents := 400000000, californiaContributionsCents := 300000000, overheadCents := 100000000 } == false
-- one cent over 25 percent
#guard mustProvideDocument { testBase with annualIncomeCents := 400000000, californiaContributionsCents := 300000000, overheadCents := 100000001 } == true
-- sum of A to D
#guard mustProvideDocument { testBase with annualIncomeCents := 400000000, californiaContributionsCents := 300000000, salariesCents := 40000000, fundraisingCents := 30000000, travelCents := 20000000, overheadCents := 10000001 } == true
-- not soliciting
#guard mustProvideDocument { testBase with engagedInSolicitation := false } == false
#guard copiesRequired testBase == 3
#guard copiesRequired { testBase with engagedInSolicitation := false } == 0
#guard mustProvideDocument {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all thresholds just over (P01): over 50%, over $1M, nonprogram over 25%
#guard (mustProvideDocument {engagedInSolicitation := true, annualIncomeCents := 300000000, californiaContributionsCents := 150000001, salariesCents := 75000001} == true)

-- CA share exactly 50 percent (P01): not more than 50 percent
#guard (mustProvideDocument {engagedInSolicitation := true, annualIncomeCents := 300000000, californiaContributionsCents := 150000000, salariesCents := 75000001} == false)

-- CA share under 50 percent (P01): under 50 percent
#guard (mustProvideDocument {engagedInSolicitation := true, annualIncomeCents := 300000000, californiaContributionsCents := 149999999, salariesCents := 75000001} == false)

-- nonprogram exactly 25 percent (P01): not more than 25 percent
#guard (mustProvideDocument {engagedInSolicitation := true, annualIncomeCents := 300000000, californiaContributionsCents := 150000001, salariesCents := 75000000} == false)

-- nonprogram under 25 percent (P01): under 25 percent
#guard (mustProvideDocument {engagedInSolicitation := true, annualIncomeCents := 300000000, californiaContributionsCents := 150000001, salariesCents := 74999999} == false)

-- nonprogram summed across A-D (P01 P06 P07 P08): sum 75000001 over 25 percent
#guard (mustProvideDocument {engagedInSolicitation := true, annualIncomeCents := 300000000, californiaContributionsCents := 150000001, salariesCents := 20000000, fundraisingCents := 20000000, travelCents := 10000000, overheadCents := 25000001} == true)

-- nonprogram sum exactly 25 percent (P01 P06 P07 P08): sum 75000000 equals 25 percent
#guard (mustProvideDocument {engagedInSolicitation := true, annualIncomeCents := 300000000, californiaContributionsCents := 150000001, salariesCents := 20000000, fundraisingCents := 20000000, travelCents := 10000000, overheadCents := 25000000} == false)

-- contributions exactly $1M (P01): not more than $1,000,000
#guard (mustProvideDocument {engagedInSolicitation := true, annualIncomeCents := 199999998, californiaContributionsCents := 100000000, salariesCents := 60000000} == false)

-- contributions $1M plus a cent (P01): over $1M and over 50 percent and nonprogram over 25 percent
#guard (mustProvideDocument {engagedInSolicitation := true, annualIncomeCents := 200000000, californiaContributionsCents := 100000001, salariesCents := 50000001} == true)

-- not soliciting (P01): must be engaged in solicitation
#guard (mustProvideDocument {engagedInSolicitation := false, annualIncomeCents := 300000000, californiaContributionsCents := 150000001, salariesCents := 75000001} == false)

-- small charity high share (P01): under $1M
#guard (mustProvideDocument {engagedInSolicitation := true, annualIncomeCents := 100000000, californiaContributionsCents := 90000000, salariesCents := 50000000} == false)

-- copies when required (P01): three copies
#guard (copiesRequired {engagedInSolicitation := true, annualIncomeCents := 300000000, californiaContributionsCents := 150000001, salariesCents := 75000001} == 3)

-- copies when required with Article 7 (P01 P02): three copies, filed with report
#guard (copiesRequired {engagedInSolicitation := true, annualIncomeCents := 300000000, californiaContributionsCents := 150000001, fundraisingCents := 75000001, subjectToGovCodeArticle7 := true} == 3)

-- copies not required (P01): no duty
#guard (copiesRequired {engagedInSolicitation := true, annualIncomeCents := 300000000, californiaContributionsCents := 150000000, salariesCents := 75000001} == 0)

-- copies not soliciting (P01): no duty
#guard (copiesRequired {engagedInSolicitation := false, annualIncomeCents := 300000000, californiaContributionsCents := 150000001, salariesCents := 75000001} == 0)

end CaliforniaLaw.BPC.S17510_9
