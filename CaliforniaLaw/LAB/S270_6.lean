/-!
# Labor Code § 270.6

Status: **passed**

## The law

Stats. 2006, Ch. 538, Sec. 481 (SB 1852, 2005-06 session). In force from 2007-01-01.

**P01** (a) No person, or agent or officer thereof, without a permanent and fixed place of business or residence in this state who uses or employs any person in the door-to-door selling of any merchandise, in any similar itinerant activity, or in any telephone solicitation, shall fail or neglect, before commencing work in any period for which any single payment of wages is made or for four calendar weeks, whichever is longer, to do any one of the following:

**P02** (1) Have on hand or on deposit with a bank or trust company in the county where the business is conducted, or if there is no bank or trust company in the county, then in the bank or trust company nearest these operations, cash or readily salable securities of a market value sufficient to pay the wages of every person employed in connection with these operations for that period described in this subdivision.

**P03** (2) Deposit with the Labor Commissioner the bond of a surety company authorized to do business within the state, acceptable to the Labor Commissioner, conditioned upon the payment of all wages found to be due and unpaid in connection with these operations under any provision of this code.

**P04** (3) Deposit with the Labor Commissioner a time certificate of deposit indicating that the person, agent, or officer subject to this section has deposited with a bank or trust company cash payable to the order of the Labor Commissioner sufficient to pay the wages of every person employed in connection with these operations for that period described in this subdivision.

**P05** (b) The cash and securities on deposit referred to in subdivision (a) shall not be commingled with other deposits, securities, or property of the employer and shall be held in trust and shall not be used for any other purpose than paying the wages due employees.

**P06** The moneys so held in trust are not subject to enforcement of a money judgment by any other creditor of the employer.

**P07** (c) Any person, or agent or officer thereof, who violates this section is guilty of a misdemeanor.
-/

/-!
## Choices made where the text is open

- "Have on hand or on deposit with a bank": the header has one bank flag, so cash "on hand" (not in a bank) cannot be told apart. The rule requires `depositInRequiredBank` for the cash option. Should cash held on hand count without a bank?
- "In any period for which any single payment of wages is made or for four calendar weeks, whichever is longer" is read as: the larger of the two wage figures is the amount needed.
- Commingling or misuse (subdivision (b)) is treated as a violation of the section, only for a person who is covered by (a). It is unclear whether (b) still binds someone with a permanent place in California.
- The bond option (P03) has no amount test, since the text says it covers all wages found due.
- The three options are read as alternatives ("any one"), and each must be in place before work begins.
- Sufficient cash "on hand" but not deposited in a bank in the county (depositInRequiredBank false): "have on hand or on deposit with a bank" can be read as allowing cash on hand without a bank.
- Commingled or misused deposited cash when the person also has an acceptable bond or certificate satisfying another option: unclear whether still a violation.
- Requirement of P02 to be in the county bank when the county has a bank but the deposit is at the nearest bank elsewhere — captured by one flag, not tested separately.
-/

/-!
## Points a checker marked as unclear or missing

- 'whichever is longer' compares lengths of time. The code takes the larger of the two wage totals. That is the same thing only when wages pile up over time, which is the natural reading.
- The P05 rules on commingling and misuse are counted as a violation of the section even when the person relied on a bond. If no cash is deposited, the commingledOrMisused flag should simply be false, so the outcome is the same.
- The 'longer' period is modeled as max(wagesForPayPeriod, wagesForFourWeeks). This equals the wages for the longer period whenever wages scale with time, which is a fair reading.
- Commingling/misuse (P05) is treated as a violation (P07 'violates this section'). That is a fair reading, since subdivision (b) is part of the section.
- P02 lets the cash/securities be either 'on hand' or 'on deposit with a bank or trust company in the county (or nearest)'. The facts cannot tell cash on hand from cash deposited in a bank outside the required county, so option1Met ignores depositInRequiredBank. Cash sitting in a wrong-county bank is therefore treated as compliant.
-/

namespace CaliforniaLaw.LAB.S270_6

/-- An itinerant or telephone-sales employer's wage security situation (LAB 270.6). -/
structure Case where
  /-- P01: person (or agent/officer) uses or employs anyone in door-to-door selling of any merchandise, similar itinerant activity, or telephone solicitation. -/
  employsInCoveredActivity : Bool := true
  /-- P01: person has a permanent and fixed place of business or residence in California. -/
  hasPermanentPlaceInCalifornia : Bool := false
  /-- P01: wages of everyone employed in the operations for one single wage payment period, in cents. -/
  wagesForPayPeriodCents : Nat := 0
  /-- P01: wages of everyone employed in the operations for four calendar weeks, in cents. The required period is the longer of the two. -/
  wagesForFourWeeksCents : Nat := 0
  /-- P02: market value of cash and readily salable securities on hand or on deposit, in cents. -/
  cashAndSecuritiesCents : Nat := 0
  /-- P02: the deposit is with a bank or trust company in the county where business is conducted, or the nearest one if the county has none. -/
  depositInRequiredBank : Bool := false
  /-- P03: a bond of an authorized surety company, acceptable to the Labor Commissioner, is deposited with the Labor Commissioner. -/
  acceptableBondDeposited : Bool := false
  /-- P04: a time certificate of deposit is deposited with the Labor Commissioner, showing cash at a bank or trust company payable to the Labor Commissioner. -/
  certificateOfDepositDeposited : Bool := false
  /-- P04: cash behind that certificate, in cents. -/
  certificateCashCents : Nat := 0
  /-- P01: the security was in place before work began in the period. -/
  securityInPlaceBeforeWork : Bool := false
  /-- P05: the deposited cash and securities were commingled with other property of the employer or used for a purpose other than paying wages. -/
  commingledOrMisused : Bool := false
  deriving DecidableEq, Repr

-- P01: the section reaches a person using people in covered activity who has no permanent
-- and fixed place of business or residence in this state.
def coveredEmployer (c : Case) : Bool :=
  c.employsInCoveredActivity && !c.hasPermanentPlaceInCalifornia

/-- Amount of security required, in cents (P01): the larger of the two wage figures, or 0 if not covered (no covered activity, or has a permanent fixed place in California). -/
-- "before commencing work in any period for which any single payment of wages is made or
-- for four calendar weeks, whichever is longer" -> the larger wage figure.
def requiredSecurityCents (c : Case) : Nat :=
  if coveredEmployer c then max c.wagesForPayPeriodCents c.wagesForFourWeeksCents else 0

-- P02: "Have on hand or on deposit with a bank or trust company in the county ... cash or
-- readily salable securities of a market value sufficient to pay the wages"
-- Cash "on hand" needs no bank, so the bank flag does not matter: only the amount does.
def option1Met (c : Case) : Bool :=
  decide (requiredSecurityCents c ≤ c.cashAndSecuritiesCents)

-- P04: "a time certificate of deposit ... cash ... sufficient to pay the wages"
def option3Met (c : Case) : Bool :=
  c.certificateOfDepositDeposited && decide (requiredSecurityCents c ≤ c.certificateCashCents)

/-- Whether the person violates this section and so commits a misdemeanor (P01-P05, P07). Covers failure to do any one of the three options before work, and commingling or misuse of deposited funds. -/
-- "shall [not] fail or neglect, before commencing work ..., to do any one of the
-- following: (1) ... (2) ... (3) ..." and "shall not be commingled ... and shall not be
-- used for any other purpose than paying the wages due employees" and "Any person ... who
-- violates this section is guilty of a misdemeanor."
-- Violation: covered AND (no option done in time, OR funds commingled or misused).
def violatesSection (c : Case) : Bool :=
  coveredEmployer c &&
    (!(c.securityInPlaceBeforeWork
        && (option1Met c || c.acceptableBondDeposited || option3Met c))
      || c.commingledOrMisused)

#guard requiredSecurityCents { wagesForPayPeriodCents := 100, wagesForFourWeeksCents := 300 } = 300
#guard requiredSecurityCents { wagesForPayPeriodCents := 500, wagesForFourWeeksCents := 300 } = 500
#guard requiredSecurityCents { wagesForPayPeriodCents := 300, wagesForFourWeeksCents := 300 } = 300
#guard requiredSecurityCents { hasPermanentPlaceInCalifornia := true, wagesForPayPeriodCents := 500 } = 0
#guard requiredSecurityCents { employsInCoveredActivity := false, wagesForPayPeriodCents := 500 } = 0
#guard violatesSection { wagesForFourWeeksCents := 300, cashAndSecuritiesCents := 300, depositInRequiredBank := true, securityInPlaceBeforeWork := true } = false
#guard violatesSection { wagesForFourWeeksCents := 300, cashAndSecuritiesCents := 299, depositInRequiredBank := true, securityInPlaceBeforeWork := true } = true
#guard violatesSection { wagesForFourWeeksCents := 300, cashAndSecuritiesCents := 301, depositInRequiredBank := true, securityInPlaceBeforeWork := true } = false
#guard violatesSection { wagesForFourWeeksCents := 300, cashAndSecuritiesCents := 300, depositInRequiredBank := true } = true
#guard violatesSection { wagesForFourWeeksCents := 300, acceptableBondDeposited := true, securityInPlaceBeforeWork := true } = false
#guard violatesSection { wagesForFourWeeksCents := 300, certificateOfDepositDeposited := true, certificateCashCents := 300, securityInPlaceBeforeWork := true } = false
#guard violatesSection { wagesForFourWeeksCents := 300, certificateOfDepositDeposited := true, certificateCashCents := 299, securityInPlaceBeforeWork := true } = true
#guard violatesSection { wagesForFourWeeksCents := 300, acceptableBondDeposited := true, securityInPlaceBeforeWork := true, commingledOrMisused := true } = true
#guard violatesSection { hasPermanentPlaceInCalifornia := true } = false
#guard violatesSection { wagesForPayPeriodCents := 500, wagesForFourWeeksCents := 300, cashAndSecuritiesCents := 300, depositInRequiredBank := true, securityInPlaceBeforeWork := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- four weeks longer (P01): whichever longer
#guard (requiredSecurityCents {wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 150000} == 150000)

-- pay period longer (P01): whichever longer
#guard (requiredSecurityCents {wagesForPayPeriodCents := 200000, wagesForFourWeeksCents := 150000} == 200000)

-- equal (P01): same
#guard (requiredSecurityCents {wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 100000} == 100000)

-- permanent place in CA (P01): not covered
#guard (requiredSecurityCents {hasPermanentPlaceInCalifornia := true, wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 150000} == 0)

-- no covered activity (P01): not covered
#guard (requiredSecurityCents {employsInCoveredActivity := false, wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 150000} == 0)

-- cash exactly enough (P01 P02 P07): sufficient cash in proper bank
#guard (violatesSection {wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 150000, cashAndSecuritiesCents := 150000, depositInRequiredBank := true, securityInPlaceBeforeWork := true} == false)

-- cash one cent short (P01 P02 P07): insufficient
#guard (violatesSection {wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 150000, cashAndSecuritiesCents := 149999, depositInRequiredBank := true, securityInPlaceBeforeWork := true} == true)

-- cash one cent over (P01 P02): sufficient
#guard (violatesSection {wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 150000, cashAndSecuritiesCents := 150001, depositInRequiredBank := true, securityInPlaceBeforeWork := true} == false)

-- cash covers only shorter pay period (P01 P02): must cover longer period
#guard (violatesSection {wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 150000, cashAndSecuritiesCents := 100000, depositInRequiredBank := true, securityInPlaceBeforeWork := true} == true)

-- bond deposited before work (P01 P03): option 2
#guard (violatesSection {wagesForFourWeeksCents := 150000, acceptableBondDeposited := true, securityInPlaceBeforeWork := true} == false)

-- bond not before work (P01 P03 P07): must be before commencing work
#guard (violatesSection {wagesForFourWeeksCents := 150000, acceptableBondDeposited := true, securityInPlaceBeforeWork := false} == true)

-- certificate exactly enough (P04): option 3
#guard (violatesSection {wagesForFourWeeksCents := 150000, certificateOfDepositDeposited := true, certificateCashCents := 150000, securityInPlaceBeforeWork := true} == false)

-- certificate one cent short (P04 P07): insufficient
#guard (violatesSection {wagesForFourWeeksCents := 150000, certificateOfDepositDeposited := true, certificateCashCents := 149999, securityInPlaceBeforeWork := true} == true)

-- no security at all (P01 P07): none of the options
#guard (violatesSection {wagesForPayPeriodCents := 50000, wagesForFourWeeksCents := 80000} == true)

-- permanent place, no security (P01): not covered
#guard (violatesSection {hasPermanentPlaceInCalifornia := true, wagesForFourWeeksCents := 80000} == false)

-- no covered activity, no security (P01): not covered
#guard (violatesSection {employsInCoveredActivity := false, wagesForFourWeeksCents := 80000} == false)

-- sufficient cash but commingled (P05 P07): must not be commingled or misused
#guard (violatesSection {wagesForFourWeeksCents := 150000, cashAndSecuritiesCents := 150000, depositInRequiredBank := true, securityInPlaceBeforeWork := true, commingledOrMisused := true} == true)

-- certificate over amount (P04): covers longer period (pay period here)
#guard (violatesSection {wagesForPayPeriodCents := 200000, wagesForFourWeeksCents := 150000, certificateOfDepositDeposited := true, certificateCashCents := 200001, securityInPlaceBeforeWork := true} == false)

-- audit 1 case 0 (whole section): Option (1) can be met with cash kept on hand; a bank deposit is only the alternative. The person had cash equal to the required 100 cents (the longer four-week figure) in place before work began, and none of it was commingled or misused. Not being in a qualifying bank therefore makes no difference, and there is no violation.
#guard (violatesSection { wagesForFourWeeksCents := 100, cashAndSecuritiesCents := 100, securityInPlaceBeforeWork := true } == false)

end CaliforniaLaw.LAB.S270_6
