/-!
# Business and Professions Code § 17206

Status: **passed**

## The law

Stats. 2021, Ch. 140, Sec. 2 (SB 461, 2021-22 session). In force from 2022-01-01.

**P01** Civil Penalty for Violation of Chapter

**P02** (a) Any person who engages, has engaged, or proposes to engage in unfair competition shall be liable for a civil penalty not to exceed two thousand five hundred dollars ($2,500) for each violation, which shall be assessed and recovered in a civil action brought in the name of the people of the State of California by the Attorney General, by any district attorney, by any county counsel authorized by agreement with the district attorney in actions involving violation of a county ordinance, by any city attorney of a city having a population in excess of 750,000, or by a county counsel of any county within which a city has a population in excess of 750,000,
by any city attorney of any city and county, or, with the consent of the district attorney, by a city prosecutor in any city having a full-time city prosecutor, in any court of competent jurisdiction.

**P03** (b) The court shall impose a civil penalty for each violation of this chapter.

**P04** In assessing the amount of the civil penalty, the court shall consider any one or more of the relevant circumstances presented by any of the parties to the case, including, but not limited to, the following: the nature and seriousness of the misconduct, the number of violations, the persistence of the misconduct, the length of time over which the misconduct occurred, the willfulness of the defendant’s misconduct, and the defendant’s assets, liabilities, and net worth.

**P05** (c) (1) If the action is brought by the Attorney General, one-half of the penalty collected shall be
paid to the treasurer of the county in which the judgment was entered, and one-half to the General Fund.

**P06** (2) If the action is brought by a district attorney or county counsel, the penalty collected shall be paid to the treasurer of the county in which the judgment was entered.

**P07** (3) (A) Except as provided in subparagraph (B) and subdivision (e), if the action is brought by a city attorney or city prosecutor, one-half of the penalty collected shall be paid to the treasurer of the city in which the judgment was entered, and one-half to the treasurer of the county in which the judgment was entered.

**P08** (B) If the action is brought by the City Attorney of San Diego, the penalty collected shall be paid to the treasurer of the City of San Diego.

**P09** (4) The aforementioned funds shall be for the exclusive use by the Attorney General, the district attorney, the county counsel, and the city attorney for the enforcement of consumer protection laws.

**P10** (d) The Unfair Competition Law Fund is hereby created as a special account within the General Fund in the State Treasury.

**P11** The portion of penalties that is payable to the General Fund or to the Treasurer recovered by the Attorney General from an action or settlement of a claim made by the Attorney General pursuant to this chapter or Chapter 1 (commencing with Section 17500) of Part 3 shall be deposited into this fund.

**P12** Moneys in this fund, upon appropriation by the Legislature, shall be used by the Attorney General to support investigations and prosecutions of California’s consumer protection laws, including implementation of judgments obtained from such prosecutions or investigations and other activities which are in furtherance of this
chapter or Chapter 1 (commencing with Section 17500) of Part 3.

**P13** Notwithstanding Section 13340 of the Government Code, any civil penalties deposited in the fund pursuant to the National Mortgage Settlement, as provided in Section 12531 of the Government Code, are continuously appropriated to the Department of Justice for the purpose of offsetting General Fund costs incurred by the Department of Justice.

**P14** (e) If the action is brought at the request of a board within the Department of Consumer Affairs or a local consumer affairs agency, the court shall determine the reasonable expenses incurred by the board or local agency in the investigation and prosecution of the action.

**P15** Before any penalty collected is paid out pursuant to subdivision (c), the amount of any reasonable expenses incurred by the board shall be paid to the Treasurer for deposit in the special fund of the board described in Section 205.

**P16** If
the board has no such special fund, the moneys shall be paid to the Treasurer.

**P17** The amount of any reasonable expenses incurred by a local consumer affairs agency shall be paid to the general fund of the municipality or county that funds the local agency.

**P18** (f) If the action is brought by a city attorney of a city and county, the entire amount of the penalty collected shall be paid to the treasurer of the city and county in which the judgment was entered for the exclusive use by the city attorney for the enforcement of consumer protection laws.

**P19** However, if the action is brought by a city attorney of a city and county for the purposes of civil enforcement pursuant to Section 17980 of the Health and Safety Code or Article 3 (commencing with Section 11570) of Chapter 10 of Division 10 of the Health and Safety Code, either the penalty collected shall be paid entirely to the treasurer of the city and county in which the judgment was entered or, upon the
request of the city attorney, the court may order that up to one-half of the penalty, under court supervision and approval, be paid for the purpose of restoring, maintaining, or enhancing the premises that were the subject of the action, and that the balance of the penalty be paid to the treasurer of the city and county.
-/

/-!
## Choices made where the text is open

- P15 says expenses are paid first for a board; P17 (local agency) does not say they come out before the (c) split. I deducted both before the split, as the header says. Is that right?
- Expenses apply only when the requester is a board or local agency, whoever the plaintiff is. Is that right?
- If expenses exceed the penalty collected, I net to zero and ignore the shortfall.
- Halves round down in the county's favour only for the county share (the other half is the remainder). Rounding is not stated in the law.
- (c)(3)(A) says "except as provided in ... subdivision (e)". I read that as the expense deduction coming first, and not as a different split.
- P19 (premises restoration for certain Health and Safety Code actions by a city and county attorney) is not modelled. The header has no field for the kind of action or the court's order.
- P02 lists who may bring the action, including a county counsel acting only by agreement with the district attorney, and a city prosecutor only with the district attorney's consent. The header has no field for these, so they are not checked.
- Local consumer affairs agency expenses (P17): P15 says only the board's expenses are paid "before any penalty collected is paid out pursuant to subdivision (c)"; P17 does not say whether the local agency's expenses are also deducted before the split.
- City attorney / city prosecutor action with an odd net amount: which of city or county receives the extra cent.
- Expenses greater than the penalty collected: the section does not say what happens.
- Nonzero reasonableExpensesCents with requester = none: inconsistent facts.
-/

/-!
## Points a checker marked as unclear or missing

- P15 says only the board's expenses are paid 'before any penalty collected is paid out pursuant to subdivision (c)'. P17 does not say when the local agency's expenses are paid. The code takes both off the top. That is a fair reading, and P07 points to subdivision (e) as a whole.
- Odd cents are split by rounding down (county gets floor(n/2)). The text does not say how to round.
- Who may bring the action (P02: city attorney only of a city over 750,000; county counsel only by agreement with the DA for a county ordinance, or in a county containing such a city; city prosecutor only with DA consent and a full-time city prosecutor) is not modeled. Every Plaintiff value is assumed to be a proper plaintiff.
- P03's mandatory penalty for each violation, P04's factors, and P19's option to put up to one-half toward the premises are not modeled. countyTreasurerShareCents excludes P19 by its own description, and the county share is 0 for a city and county either way.
-/

namespace CaliforniaLaw.BPC.S17206

/-- Who brought the civil action (P02, P05-P08, P18). -/
inductive Plaintiff where
  /-- Attorney General (P05). -/
  | attorneyGeneral
  /-- A district attorney (P06). -/
  | districtAttorney
  /-- A county counsel (P06). -/
  | countyCounsel
  /-- A city attorney or city prosecutor of an ordinary city, other than San Diego (P07). -/
  | cityAttorneyOrProsecutor
  /-- The City Attorney of San Diego (P08). -/
  | sanDiegoCityAttorney
  /-- A city attorney of a city and county (P18). -/
  | cityAndCountyAttorney
  deriving DecidableEq, Repr

/-- Who requested the action, for reimbursement of expenses (P14-P17). -/
inductive Requester where
  /-- Not brought at the request of a board or local consumer affairs agency. -/
  | none
  /-- A board within the Department of Consumer Affairs (P15). -/
  | board
  /-- A local consumer affairs agency (P17). -/
  | localAgency
  deriving DecidableEq, Repr

/-- Facts about one unfair competition civil action under BPC 17206. -/
structure Case where
  /-- P02: number of violations (each is penalized separately). -/
  violationCount : Nat := 0
  /-- P02: who brought the action. -/
  plaintiff : Plaintiff := Plaintiff.attorneyGeneral
  /-- P05-P08: total penalty actually collected, in cents. -/
  penaltyCollectedCents : Nat := 0
  /-- P14: who requested the action. -/
  requester : Requester := Requester.none
  /-- P14-P17: reasonable expenses of the board or local agency as determined by the court, in cents; paid out before the split in (c). Zero if none. -/
  reasonableExpensesCents : Nat := 0
  deriving DecidableEq, Repr

/-- Maximum total civil penalty the court may impose, in cents (P02: $2,500 per violation). Does NOT cover the amount actually chosen or any other penalty. -/
-- "shall be liable for a civil penalty not to exceed two thousand five hundred dollars
-- ($2,500) for each violation"
def maxPenaltyCents (c : Case) : Nat := 250000 * c.violationCount

-- "Before any penalty collected is paid out pursuant to subdivision (c), the amount of any
-- reasonable expenses incurred by the board shall be paid ..." (P15-P17). Expenses count
-- only when the action was brought at the request of a board or local agency (P14).
-- Plainest reading: local agency expenses are also deducted before the split (as the header says).
def netPenaltyCents (c : Case) : Nat :=
  match c.requester with
  | Requester.none => c.penaltyCollectedCents
  | Requester.board => c.penaltyCollectedCents - c.reasonableExpensesCents
  | Requester.localAgency => c.penaltyCollectedCents - c.reasonableExpensesCents

/-- Amount, in cents, paid to the treasurer of the county in which judgment was entered, after reasonable expenses under (e) are deducted first (P05-P08, P14-P18). Halves round down. A city and county's own treasurer is not the county treasurer here (0). Does NOT cover the General Fund share, the expenses payout, or the premises-restoration option in P19. -/
-- (c)(1) "If the action is brought by the Attorney General, one-half of the penalty collected
-- shall be paid to the treasurer of the county ... and one-half to the General Fund."
-- (c)(2) "If the action is brought by a district attorney or county counsel, the penalty
-- collected shall be paid to the treasurer of the county ..."
-- (c)(3)(A) "if the action is brought by a city attorney or city prosecutor, one-half ... to the
-- treasurer of the city ..., and one-half to the treasurer of the county ..."
-- (c)(3)(B) "If the action is brought by the City Attorney of San Diego, the penalty collected
-- shall be paid to the treasurer of the City of San Diego."
-- (f) "the entire amount of the penalty collected shall be paid to the treasurer of the city
-- and county"
def countyTreasurerShareCents (c : Case) : Nat :=
  match c.plaintiff with
  | Plaintiff.attorneyGeneral => netPenaltyCents c / 2
  | Plaintiff.districtAttorney => netPenaltyCents c
  | Plaintiff.countyCounsel => netPenaltyCents c
  | Plaintiff.cityAttorneyOrProsecutor => netPenaltyCents c / 2
  | Plaintiff.sanDiegoCityAttorney => 0
  | Plaintiff.cityAndCountyAttorney => 0

#guard maxPenaltyCents {} == 0
#guard maxPenaltyCents { violationCount := 1 } == 250000
#guard maxPenaltyCents { violationCount := 3 } == 750000
#guard countyTreasurerShareCents { penaltyCollectedCents := 1000 } == 500
#guard countyTreasurerShareCents { penaltyCollectedCents := 1001 } == 500
#guard countyTreasurerShareCents { plaintiff := Plaintiff.districtAttorney, penaltyCollectedCents := 1000 } == 1000
#guard countyTreasurerShareCents { plaintiff := Plaintiff.countyCounsel, penaltyCollectedCents := 1000 } == 1000
#guard countyTreasurerShareCents { plaintiff := Plaintiff.cityAttorneyOrProsecutor, penaltyCollectedCents := 1001 } == 500
#guard countyTreasurerShareCents { plaintiff := Plaintiff.sanDiegoCityAttorney, penaltyCollectedCents := 1000 } == 0
#guard countyTreasurerShareCents { plaintiff := Plaintiff.cityAndCountyAttorney, penaltyCollectedCents := 1000 } == 0
#guard countyTreasurerShareCents { requester := Requester.board, penaltyCollectedCents := 1000, reasonableExpensesCents := 200 } == 400
#guard countyTreasurerShareCents { plaintiff := Plaintiff.districtAttorney, requester := Requester.localAgency, penaltyCollectedCents := 1000, reasonableExpensesCents := 1000 } == 0
#guard countyTreasurerShareCents { plaintiff := Plaintiff.districtAttorney, requester := Requester.board, penaltyCollectedCents := 1000, reasonableExpensesCents := 2000 } == 0
#guard countyTreasurerShareCents { penaltyCollectedCents := 1000, reasonableExpensesCents := 200 } == 500

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- max penalty one violation (P02): $2,500 per violation = 250000 cents
#guard (maxPenaltyCents {violationCount := 1} == 250000)

-- max penalty zero violations (P02): no violations, nothing per violation
#guard (maxPenaltyCents {violationCount := 0} == 0)

-- max penalty four violations (P02): 4 x 250000 = 1000000
#guard (maxPenaltyCents {violationCount := 4} == 1000000)

-- max penalty independent of plaintiff (P02): 2 x 250000 regardless of who sues
#guard (maxPenaltyCents {violationCount := 2, plaintiff := Plaintiff.cityAndCountyAttorney} == 500000)

-- AG action half to county (P05): one-half to county treasurer
#guard (countyTreasurerShareCents {plaintiff := Plaintiff.attorneyGeneral, penaltyCollectedCents := 1000000} == 500000)

-- AG action odd amount rounds down (P05): half of 1000001 rounded down
#guard (countyTreasurerShareCents {plaintiff := Plaintiff.attorneyGeneral, penaltyCollectedCents := 1000001} == 500000)

-- district attorney all to county (P06): DA action: penalty paid to county treasurer
#guard (countyTreasurerShareCents {plaintiff := Plaintiff.districtAttorney, penaltyCollectedCents := 1000000} == 1000000)

-- county counsel all to county (P06): county counsel action: penalty paid to county treasurer
#guard (countyTreasurerShareCents {plaintiff := Plaintiff.countyCounsel, penaltyCollectedCents := 600000} == 600000)

-- city attorney half to county (P07): half city, half county
#guard (countyTreasurerShareCents {plaintiff := Plaintiff.cityAttorneyOrProsecutor, penaltyCollectedCents := 1000000} == 500000)

-- San Diego nothing to county (P07 P08): all to City of San Diego
#guard (countyTreasurerShareCents {plaintiff := Plaintiff.sanDiegoCityAttorney, penaltyCollectedCents := 1000000} == 0)

-- city and county nothing to county treasurer (P18): entire amount to city and county treasurer, which is not the county treasurer here
#guard (countyTreasurerShareCents {plaintiff := Plaintiff.cityAndCountyAttorney, penaltyCollectedCents := 1000000} == 0)

-- AG with board expenses (P05 P14 P15): board expenses paid first: (1000000-200000)/2 = 400000
#guard (countyTreasurerShareCents {plaintiff := Plaintiff.attorneyGeneral, penaltyCollectedCents := 1000000, requester := Requester.board, reasonableExpensesCents := 200000} == 400000)

-- DA with board expenses (P06 P14 P15): 1000000-200000 all to county
#guard (countyTreasurerShareCents {plaintiff := Plaintiff.districtAttorney, penaltyCollectedCents := 1000000, requester := Requester.board, reasonableExpensesCents := 200000} == 800000)

-- city attorney with board expenses (P07 P14 P15): (1000000-200000)/2 = 400000
#guard (countyTreasurerShareCents {plaintiff := Plaintiff.cityAttorneyOrProsecutor, penaltyCollectedCents := 1000000, requester := Requester.board, reasonableExpensesCents := 200000} == 400000)

-- San Diego with board expenses (P08 P15): rest goes to City of San Diego, none to county
#guard (countyTreasurerShareCents {plaintiff := Plaintiff.sanDiegoCityAttorney, penaltyCollectedCents := 1000000, requester := Requester.board, reasonableExpensesCents := 200000} == 0)

-- board expenses equal penalty (P05 P15): expenses consume whole penalty, nothing left to split
#guard (countyTreasurerShareCents {plaintiff := Plaintiff.attorneyGeneral, penaltyCollectedCents := 300000, requester := Requester.board, reasonableExpensesCents := 300000} == 0)

-- DA board expenses one under penalty (P06 P15): 300000-299999 = 1 to county
#guard (countyTreasurerShareCents {plaintiff := Plaintiff.districtAttorney, penaltyCollectedCents := 300000, requester := Requester.board, reasonableExpensesCents := 299999} == 1)

-- zero collected (P06): nothing collected
#guard (countyTreasurerShareCents {plaintiff := Plaintiff.districtAttorney, penaltyCollectedCents := 0} == 0)

end CaliforniaLaw.BPC.S17206
