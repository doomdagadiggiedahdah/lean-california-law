/-!
# Business and Professions Code § 17550.26

Status: **passed**

## The law

Stats. 2006, Ch. 628, Sec. 7 (SB 263, 2005-06 session). In force from 2007-01-01.

**P01** (a) For the purposes of this section, “travel business discount program” means a membership, benefit program, identification card, identifying number, or other arrangement that identifies the purchaser of the travel business discount program as engaged in the travel business or otherwise qualified to receive discounts or reduced prices made available to persons involved in the travel business for transportation or any travel services.

**P02** (b) A person may sell a travel business
discount program if the following conditions are satisfied:

**P03** (1) The represented discounts or reduced prices offered under the travel business discount program are not made generally available to the public.

**P04** (2) The benefits and limitations of the travel business discount program are clearly and conspicuously disclosed to the purchaser, in writing, before any consideration is paid by the purchaser.

**P05** (3) The sale is made only to a purchaser who is any of the following:

**P06** (A) A duly registered seller of travel.

**P07** (B) An owner or principal of a seller of travel listed on the seller of travel’s registration form.

**P08** (C) An employee of a
seller of travel who was paid at least five thousand dollars ($5,000) in compensation in the prior 12 months by that seller of travel.

**P09** (D) A person described in subdivision (g) of Section 17550.20 who is listed on a seller of travel’s registration form and who was paid at least five thousand dollars ($5,000) in compensation in the prior 12 months by that seller of travel.

**P10** (c) A seller of a travel business discount program shall maintain records in this state establishing that each purchaser satisfies one of the criteria described in paragraph (3) of subdivision (b) and shall produce those records for inspection and copying without charge at an office of the Attorney General within 10 calendar days of a written request by the Attorney General.

**P11** (d) A seller of a travel business discount program shall comply with the
requirements for discount buying services pursuant to Title 2.6 (commencing with Section 1812.100) of Part 4 of Division 3 of the Civil Code.
-/

/-!
## Choices made where the text is open

- If the arrangement is not a travel business discount program, I return true for both functions (the section imposes nothing). Please confirm.
- Does the $5,000 compensation floor in (C) and (D) apply to (B) owners and principals? I applied it only to (C) and (D), as the text places it.
- "At least $5,000 in compensation": I treated exactly $5,000 (500000 cents) as enough.
- "Within 10 calendar days of a written request": I treated day 10 as on time.
- Header gap: sellerDutiesMet cannot tell whether the records actually show each purchaser meets (b)(3); recordsMaintainedInState is taken to cover that.
- The arrangement is not a travel business discount program (isTravelBusinessProgram false): the section does not govern, so whether maySellProgram/sellerDutiesMet should be true or false is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- (b) is a permission ('may sell ... if'). The code reads its failure as 'may not sell' (false). That is a fair reading of the conditions.
- The model uses a single purchaser category. It cannot show the compensation coming from a different seller of travel than the one the purchaser is employed by or listed with. The field is defined as pay 'by that seller of travel'.
- For (c), 'without charge' and 'at an office of the Attorney General' are folded into daysToProduceRecords. The model also cannot express records that are never produced, except by using a large number.
-/

namespace CaliforniaLaw.BPC.S17550_26

/-- Who the purchaser is (P05-P09). -/
inductive Purchaser where
  /-- (b)(3)(A): a duly registered seller of travel. -/
  | registeredSeller
  /-- (b)(3)(B): an owner or principal listed on a seller of travel's registration form. -/
  | ownerOrPrincipalListed
  /-- (b)(3)(C): an employee of a seller of travel. -/
  | employee
  /-- (b)(3)(D): a person described in 17550.20(g) listed on a seller of travel's registration form. -/
  | person17550_20g
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one sale of a travel business discount program. -/
structure Case where
  /-- P01 (a): the arrangement identifies the purchaser as engaged in the travel business or qualified for discounts made available to persons in the travel business. If false, this section does not govern. -/
  isTravelBusinessProgram : Bool := true
  /-- P03 (b)(1): the represented discounts are not generally available to the public. -/
  discountsNotGenerallyAvailable : Bool := true
  /-- P04 (b)(2): benefits and limitations were clearly and conspicuously disclosed in writing before any consideration was paid. -/
  disclosedInWritingBeforePayment : Bool := true
  /-- P05-P09 (b)(3): who the purchaser is. -/
  purchaser : Purchaser := Purchaser.other
  /-- P08-P09 (b)(3)(C),(D): compensation paid to the purchaser by that seller of travel in the prior 12 months, in cents. -/
  compensationPrior12MonthsCents : Nat := 0
  /-- P10 (c): the seller maintains records in this state showing the purchaser meets a (b)(3) criterion. -/
  recordsMaintainedInState : Bool := true
  /-- P10 (c): the Attorney General made a written request for the records. -/
  recordsRequested : Bool := false
  /-- P10 (c): calendar days from the written request until the records were produced for inspection and copying without charge (only if requested). -/
  daysToProduceRecords : Nat := 0
  /-- P11 (d): the seller complies with the discount buying service requirements of Civil Code Title 2.6 (as one yes/no). -/
  complies1812_100 : Bool := true
  deriving DecidableEq, Repr

/-- True when the sale satisfies the conditions in subdivision (b) (P02-P09): discounts not public, written disclosure before payment, and qualifying purchaser (compensation at least 500000 cents for employee and (D) persons). Does NOT cover (c) or (d). -/
-- "A person may sell a travel business discount program if the following conditions are satisfied: (1) ... not made generally available to the public. (2) ... clearly and conspicuously disclosed ... in writing, before any consideration is paid ... (3) The sale is made only to a purchaser who is any of the following: (A) registered seller (B) owner or principal ... (C) An employee ... paid at least five thousand dollars ($5,000) ... (D) A person described in subdivision (g) of Section 17550.20 ... paid at least five thousand dollars".
-- All of (1), (2), (3) are needed; for (3) any one of (A)-(D). The $5,000 requirement attaches to (C) and (D) only.
-- If the arrangement is not a travel business discount program the section does not govern, so no condition is imposed (true).
def maySellProgram (c : Case) : Bool :=
  if c.isTravelBusinessProgram then
    let enoughPaid := decide (500000 ≤ c.compensationPrior12MonthsCents)
    let purchaserOk :=
      match c.purchaser with
      | Purchaser.registeredSeller => true
      | Purchaser.ownerOrPrincipalListed => true
      | Purchaser.employee => enoughPaid
      | Purchaser.person17550_20g => enoughPaid
      | Purchaser.other => false
    c.discountsNotGenerallyAvailable && c.disclosedInWritingBeforePayment && purchaserOk
  else true

/-- True when the seller meets the duties in (c) and (d): records maintained, produced within 10 calendar days of any request, and compliance with the Civil Code discount buying service rules (P10-P11). -/
-- (c) "shall maintain records in this state ... and shall produce those records ... within 10 calendar days of a written request by the Attorney General."
-- (d) "shall comply with the requirements for discount buying services pursuant to Title 2.6 ..."
-- Exactly 10 days is on time. If not a travel business discount program, no duty (true).
def sellerDutiesMet (c : Case) : Bool :=
  if c.isTravelBusinessProgram then
    c.recordsMaintainedInState
      && (!c.recordsRequested || decide (c.daysToProduceRecords ≤ 10))
      && c.complies1812_100
  else true

#guard maySellProgram { purchaser := Purchaser.registeredSeller } = true
#guard maySellProgram {} = false
#guard maySellProgram { purchaser := Purchaser.ownerOrPrincipalListed } = true
#guard maySellProgram { purchaser := Purchaser.employee, compensationPrior12MonthsCents := 500000 } = true
#guard maySellProgram { purchaser := Purchaser.employee, compensationPrior12MonthsCents := 499999 } = false
#guard maySellProgram { purchaser := Purchaser.person17550_20g, compensationPrior12MonthsCents := 500000 } = true
#guard maySellProgram { purchaser := Purchaser.person17550_20g, compensationPrior12MonthsCents := 499999 } = false
#guard maySellProgram { purchaser := Purchaser.registeredSeller, discountsNotGenerallyAvailable := false } = false
#guard maySellProgram { purchaser := Purchaser.registeredSeller, disclosedInWritingBeforePayment := false } = false
#guard maySellProgram { isTravelBusinessProgram := false } = true
#guard sellerDutiesMet {} = true
#guard sellerDutiesMet { recordsRequested := true, daysToProduceRecords := 10 } = true
#guard sellerDutiesMet { recordsRequested := true, daysToProduceRecords := 11 } = false
#guard sellerDutiesMet { recordsMaintainedInState := false } = false
#guard sellerDutiesMet { complies1812_100 := false } = false
#guard sellerDutiesMet { recordsRequested := true, daysToProduceRecords := 9 } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- registered seller (P03 P04 P06): (b)(3)(A)
#guard (maySellProgram {purchaser := Purchaser.registeredSeller} == true)

-- owner or principal (P07): (b)(3)(B)
#guard (maySellProgram {purchaser := Purchaser.ownerOrPrincipalListed} == true)

-- other purchaser (P05): not a qualifying purchaser
#guard (maySellProgram {purchaser := Purchaser.other} == false)

-- employee paid exactly $5,000 (P08): at least $5,000
#guard (maySellProgram {purchaser := Purchaser.employee, compensationPrior12MonthsCents := 500000} == true)

-- employee paid $4,999.99 (P08): under $5,000
#guard (maySellProgram {purchaser := Purchaser.employee, compensationPrior12MonthsCents := 499999} == false)

-- employee paid $5,000.01 (P08): over $5,000
#guard (maySellProgram {purchaser := Purchaser.employee, compensationPrior12MonthsCents := 500001} == true)

-- 17550.20(g) person paid $5,000 (P09): at least $5,000
#guard (maySellProgram {purchaser := Purchaser.person17550_20g, compensationPrior12MonthsCents := 500000} == true)

-- 17550.20(g) person paid $4,999.99 (P09): under $5,000
#guard (maySellProgram {purchaser := Purchaser.person17550_20g, compensationPrior12MonthsCents := 499999} == false)

-- employee paid nothing (P08): 0 < $5,000
#guard (maySellProgram {purchaser := Purchaser.employee} == false)

-- discounts generally available (P03): (b)(1) fails
#guard (maySellProgram {purchaser := Purchaser.registeredSeller, discountsNotGenerallyAvailable := false} == false)

-- no written disclosure before payment (P04): (b)(2) fails
#guard (maySellProgram {purchaser := Purchaser.registeredSeller, disclosedInWritingBeforePayment := false} == false)

-- employee $5,000 but no disclosure (P04 P08): (b)(2) fails
#guard (maySellProgram {purchaser := Purchaser.employee, compensationPrior12MonthsCents := 500000, disclosedInWritingBeforePayment := false} == false)

-- duties met, no request (P10 P11): records kept, complies
#guard (sellerDutiesMet {purchaser := Purchaser.registeredSeller} == true)

-- records produced day 10 (P10): within 10 calendar days
#guard (sellerDutiesMet {purchaser := Purchaser.registeredSeller, recordsRequested := true, daysToProduceRecords := 10} == true)

-- records produced day 11 (P10): beyond 10 days
#guard (sellerDutiesMet {purchaser := Purchaser.registeredSeller, recordsRequested := true, daysToProduceRecords := 11} == false)

-- records produced day 9 (P10): within 10 days
#guard (sellerDutiesMet {purchaser := Purchaser.registeredSeller, recordsRequested := true, daysToProduceRecords := 9} == true)

-- records not kept in state (P10): must maintain records in state
#guard (sellerDutiesMet {purchaser := Purchaser.registeredSeller, recordsMaintainedInState := false} == false)

-- not complying with Civil Code 1812.100 (P11): (d)
#guard (sellerDutiesMet {purchaser := Purchaser.registeredSeller, complies1812_100 := false} == false)

-- late production and noncompliance (P10 P11): both fail
#guard (sellerDutiesMet {purchaser := Purchaser.registeredSeller, recordsRequested := true, daysToProduceRecords := 20, complies1812_100 := false} == false)

end CaliforniaLaw.BPC.S17550_26
