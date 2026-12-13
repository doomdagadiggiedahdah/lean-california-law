/-!
# Labor Code § 270.5

Status: **passed**

## The law

Stats. 1982, Ch. 497, Sec. 131. In force from 1983-07-01.

**P01** (a) No person, agent or officer thereof, or logging contractor, or sawmill operations contractor, engaged in the business of logging or operating a sawmill for converting logs into lumber, except in the case of logging or sawmill operations of persons having a free and unencumbered title to the fee of real property in this state, of a market value sufficient to pay the wages of every person employed in connection with such operations in any period for which a single payment of wages is made, shall fail or neglect, before commencing work in any period for which such single payment of wages is made, or for four calendar weeks, whichever is the longer, to do one of the following:

**P02** (1) Have on hand or on deposit with a bank or trust company, in the county where such business is conducted, or if there is no bank or trust company in the county, then in the bank or trust company nearest such operations, cash or readily salable securities of a market value sufficient to pay the wages of every person employed in connection with such operations for such period.

**P03** (2) Deposit with the Labor Commissioner the bond of a surety company authorized to do business within the state, acceptable to the Labor Commissioner, conditioned upon the payment of all wages found by the Labor Commissioner to be due and unpaid in connection with such operations.

**P04** (b) The cash and securities on deposit referred to in subdivision (a) shall not be commingled with other deposits, securities or property of the employer and shall be held in trust and shall not be used for any other purpose than paying the wages due employees.

**P05** Such moneys so held in trust are not subject to the enforcement of a money judgment by any other creditor of the employer.

**P06** (c) Any person, agent or officer thereof, or logging contractor, or sawmill operations contractor, who violates this section is guilty of a misdemeanor.
-/

/-!
## Choices made where the text is open

- "Of a market value sufficient to pay the wages": I read it as property value at least equal to the pay-period wages (equal is enough), as the header says.
- Does the free-title exemption also excuse commingling or misuse under (b)? I made commingling a violation for anyone engaged in the business, exempt or not.
- If the bond route is used, does the commingling flag still matter? I kept it as a violation regardless.
- Must security be in place before work even when required wages are 0 and the person is not exempt? I required it.
- The text puts "before commencing work in any period ... or for four calendar weeks, whichever is the longer" on timing and amount; I used the longer wage figure for the amount, as the header directs.
- Whether commingling of deposited funds is a violation when the employer is exempt (free title) or has also deposited a sufficient bond.
- Whether an employer with zero wages owed and no security in place before work violates the section.
-/

/-!
## Points a checker marked as unclear or missing

- commingling (P04) is treated as a violation even for an exempt operator, or one who chose the bond option. P04 covers only 'the cash and securities on deposit referred to in subdivision (a)', so such operators arguably have no covered deposit. The code picked one reading and flags it.
- if wages are zero and the operator is not exempt, securityInPlaceBeforeWork=false still counts as a violation, although $0 of security is 'sufficient'.
- the field definition counts deposits only at a county bank (or the nearest one if the county has none). No field captures whether the county has a bank, so the input itself has to be correct on that point.
-/

namespace CaliforniaLaw.LAB.S270_5

/-- A logging or sawmill operator's wage security situation (LAB 270.5). All money in cents. -/
structure Case where
  /-- P01: person (or agent/officer, logging contractor, sawmill operations contractor) is engaged in the business of logging or operating a sawmill converting logs into lumber. -/
  engagedInLoggingOrSawmill : Bool := true
  /-- P01: person has a free and unencumbered fee title to real property in California. -/
  hasFreeTitleCaliforniaRealProperty : Bool := false
  /-- P01: market value of that property, in cents. -/
  propertyMarketValueCents : Nat := 0
  /-- P01: wages of everyone employed in the operations for the one period for which a single payment of wages is made, in cents. This alone (not the four-week figure) is the measure for the free-title exemption. -/
  wagesForPayPeriodCents : Nat := 0
  /-- P01: wages of everyone employed in the operations for four calendar weeks, in cents. The security period is the longer of the pay period and four weeks. -/
  wagesForFourWeeksCents : Nat := 0
  /-- P02: market value of cash and readily salable securities held on hand by the person (not deposited), in cents. -/
  onHandCents : Nat := 0
  /-- P02: market value of cash and readily salable securities on deposit with a bank or trust company in the county where the business is conducted (or, if that county has none, the nearest one), in cents. Deposits elsewhere are not counted. -/
  countyBankDepositCents : Nat := 0
  /-- P03: a bond of an authorized surety company, acceptable to the Labor Commissioner, is deposited with the Labor Commissioner. -/
  acceptableBondDeposited : Bool := false
  /-- P01: the cash/securities or bond was in place before work began in the period. -/
  securityInPlaceBeforeWork : Bool := false
  /-- P04: the deposited cash and securities were commingled with other property of the employer or used for a purpose other than paying wages. -/
  commingledOrMisused : Bool := false
  deriving DecidableEq, Repr

-- Helper. P01: "except in the case of logging or sawmill operations of persons having
--   a free and unencumbered title to the fee of real property in this state, of a market
--   value sufficient to pay the wages of every person employed ... in any period for
--   which a single payment of wages is made". "Sufficient to pay" read as value >= wages.
def isExempt (c : Case) : Bool :=
  c.hasFreeTitleCaliforniaRealProperty && decide (c.propertyMarketValueCents ≥ c.wagesForPayPeriodCents)

/-- Amount of cash or securities required under P01/P02, in cents: the larger of wagesForPayPeriodCents and wagesForFourWeeksCents; 0 if the person is not in the business, or is exempt because propertyMarketValueCents is at least wagesForPayPeriodCents with free title. Does NOT consider bonds. -/
-- P01: "in any period for which such single payment of wages is made, or for four
--   calendar weeks, whichever is the longer"; P02: "cash or readily salable securities
--   of a market value sufficient to pay the wages of every person employed ... for such period."
def requiredSecurityCents (c : Case) : Nat :=
  if !c.engagedInLoggingOrSawmill || isExempt c then 0
  else max c.wagesForPayPeriodCents c.wagesForFourWeeksCents

/-- Whether the person violates this section and so commits a misdemeanor (P01-P04, P06). Funds counted are onHandCents plus countyBankDepositCents; either that meets requiredSecurityCents, or an acceptable bond is deposited, and it must be in place before work; commingling or misuse of deposited funds is also a violation. -/
-- P01: "shall fail or neglect, before commencing work ... to do one of the following:
--   (1) Have on hand or on deposit ... cash or readily salable securities ...
--   (2) Deposit with the Labor Commissioner the bond of a surety company"
-- P04: "shall not be commingled ... and shall not be used for any other purpose than
--   paying the wages due employees."  P06: "who violates this section is guilty of a misdemeanor."
-- Choice: commingling is a violation for anyone engaged in the business, even if exempt;
--   otherwise the exempt are never in violation.
def violatesSection (c : Case) : Bool :=
  if !c.engagedInLoggingOrSawmill then false
  else if c.commingledOrMisused then true
  else if isExempt c then false
  else !(c.securityInPlaceBeforeWork
         && (decide (c.onHandCents + c.countyBankDepositCents ≥ requiredSecurityCents c)
             || c.acceptableBondDeposited))

-- Tests
def base : Case := { wagesForPayPeriodCents := 1000, wagesForFourWeeksCents := 2000 }

#guard requiredSecurityCents base == 2000
#guard requiredSecurityCents { base with wagesForPayPeriodCents := 3000 } == 3000
#guard requiredSecurityCents { base with wagesForPayPeriodCents := 2000 } == 2000
#guard requiredSecurityCents { base with engagedInLoggingOrSawmill := false } == 0
#guard requiredSecurityCents { base with hasFreeTitleCaliforniaRealProperty := true, propertyMarketValueCents := 1000 } == 0
#guard requiredSecurityCents { base with hasFreeTitleCaliforniaRealProperty := true, propertyMarketValueCents := 999 } == 2000
#guard violatesSection { base with onHandCents := 2000, securityInPlaceBeforeWork := true } == false
#guard violatesSection { base with onHandCents := 1999, securityInPlaceBeforeWork := true } == true
#guard violatesSection { base with onHandCents := 1000, countyBankDepositCents := 1000, securityInPlaceBeforeWork := true } == false
#guard violatesSection { base with onHandCents := 2000 } == true
#guard violatesSection { base with acceptableBondDeposited := true, securityInPlaceBeforeWork := true } == false
#guard violatesSection { base with acceptableBondDeposited := true } == true
#guard violatesSection { base with onHandCents := 2000, securityInPlaceBeforeWork := true, commingledOrMisused := true } == true
#guard violatesSection { base with hasFreeTitleCaliforniaRealProperty := true, propertyMarketValueCents := 1000 } == false
#guard violatesSection { base with engagedInLoggingOrSawmill := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- four weeks longer than pay period (P01 P02): the longer of pay period and four weeks
#guard (requiredSecurityCents {wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 200000} == 200000)

-- pay period longer than four weeks (P01 P02): the longer of the two
#guard (requiredSecurityCents {wagesForPayPeriodCents := 300000, wagesForFourWeeksCents := 200000} == 300000)

-- equal wage figures (P01 P02): same either way
#guard (requiredSecurityCents {wagesForPayPeriodCents := 150000, wagesForFourWeeksCents := 150000} == 150000)

-- free title worth exactly a pay period (P01): value sufficient to pay wages for a single pay period: exempt
#guard (requiredSecurityCents {hasFreeTitleCaliforniaRealProperty := true, propertyMarketValueCents := 100000, wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 200000} == 0)

-- free title worth one cent short (P01): property not sufficient, no exemption
#guard (requiredSecurityCents {hasFreeTitleCaliforniaRealProperty := true, propertyMarketValueCents := 99999, wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 200000} == 200000)

-- valuable property without free title (P01): exemption needs free and unencumbered title
#guard (requiredSecurityCents {hasFreeTitleCaliforniaRealProperty := false, propertyMarketValueCents := 10000000, wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 200000} == 200000)

-- not in logging or sawmill business (P01): section covers only that business
#guard (requiredSecurityCents {engagedInLoggingOrSawmill := false, wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 200000} == 0)

-- on hand plus county deposit exactly enough (P01 P02): sufficient cash in place before work
#guard (violatesSection {wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 200000, onHandCents := 100000, countyBankDepositCents := 100000, securityInPlaceBeforeWork := true} == false)

-- one cent short (P01 P02 P06): insufficient security
#guard (violatesSection {wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 200000, onHandCents := 100000, countyBankDepositCents := 99999, securityInPlaceBeforeWork := true} == true)

-- county deposit alone enough (P02): deposit with county bank suffices
#guard (violatesSection {wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 200000, countyBankDepositCents := 200000, securityInPlaceBeforeWork := true} == false)

-- bond deposited before work (P01 P03): bond is the alternative
#guard (violatesSection {wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 200000, acceptableBondDeposited := true, securityInPlaceBeforeWork := true} == false)

-- bond not in place before work (P01 P03 P06): must be done before commencing work
#guard (violatesSection {wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 200000, acceptableBondDeposited := true, securityInPlaceBeforeWork := false} == true)

-- cash enough but after work began (P01 P06): must be done before commencing work
#guard (violatesSection {wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 200000, onHandCents := 200000, securityInPlaceBeforeWork := false} == true)

-- no security at all (P01 P06): failed to do either
#guard (violatesSection {wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 200000} == true)

-- not in the business, nothing done (P01): section does not apply
#guard (violatesSection {engagedInLoggingOrSawmill := false, wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 200000} == false)

-- free title exempt, nothing done (P01): exempt owner
#guard (violatesSection {hasFreeTitleCaliforniaRealProperty := true, propertyMarketValueCents := 100000, wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 200000} == false)

-- free title short, nothing done (P01 P06): not exempt and no security
#guard (violatesSection {hasFreeTitleCaliforniaRealProperty := true, propertyMarketValueCents := 99999, wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 200000} == true)

-- enough deposited but commingled (P04 P06): deposit must not be commingled or misused
#guard (violatesSection {wagesForPayPeriodCents := 100000, wagesForFourWeeksCents := 200000, countyBankDepositCents := 200000, securityInPlaceBeforeWork := true, commingledOrMisused := true} == true)

-- pay period longer, four-week amount on hand not enough (P01 P02 P06): needs the longer period's wages, 300000
#guard (violatesSection {wagesForPayPeriodCents := 300000, wagesForFourWeeksCents := 200000, onHandCents := 200000, securityInPlaceBeforeWork := true} == true)

end CaliforniaLaw.LAB.S270_5
