/-!
# Labor Code § 271

Status: **passed**

## The law

Stats. 1945, Ch. 628. In force from between 1945-01-01 and 1947-01-01 (exact day not in files).

**P01** No person, or agent or officer thereof, engaged in the business of promoting a theatrical enterprise where living individuals are used or employed in the presentation, except persons having a free and unencumbered title to the fee of the property on which the theatrical enterprise is produced, shall fail or neglect, before producing such enterprise in any period for which a single payment of wages is made, to have on hand or on deposit with a bank or trust company, in the county in which such enterprise is to be produced, or if there is no bank or trust company in the county, then in the bank or trust company nearest the place where such enterprise is produced, cash or readily salable securities of a market value sufficient to pay the wages of every individual used or employed in the production of such enterprise, or in connection therewith for such period.

**P02** The provisions of this section shall not apply to the use or employment of individuals by a radio or television broadcasting enterprise; provided, there is on hand or on deposit with a bank or trust company in this State cash or readily salable securities of a market value sufficient to pay the wages of every individual used or employed in such enterprise, or in connection therewith.

**P03** Theatrical enterprise as used in this section means the production of any circus, vaudeville, carnival, revues, variety shows, musical comedies, operettas, opera, drama, theatrical, endurance contest, walkathon, marathon, derby, or other entertainments, exhibitions, or performances.

**P04** Any person, or agent or officer thereof, who violates this section is guilty of a misdemeanor.
-/

/-!
## Choices made where the text is open

- The broadcaster proviso (P02) has no "before producing" timing requirement in its text; I did not require funds to be in place beforehand for it. Confirm.
- Whether on-hand cash and county-bank deposits may be added together to reach the wage total (P01 says "on hand or on deposit") is taken from the header's description; confirm.
- "Single payment of wages" period (P01) is taken as given in wagesForPeriodCents.
- Wages of zero with no funds and fundsInPlaceBeforeProduction false: zero funds are "sufficient" to pay zero wages, but the timing flag is false; whether that is a violation is not clear.
-/

/-!
## Points a checker marked as unclear or missing

- the code applies no 'before producing' timing to the P02 broadcaster proviso; the proviso's text has no timing words, so this is a fair reading.
- summing on-hand cash with county-bank deposits to reach the total is a fair reading of 'on hand or on deposit'.
- whether a county has a bank (and which is 'nearest') is pre-folded into countyBankDepositCents rather than expressed as facts.
-/

namespace CaliforniaLaw.LAB.S271

/-- A theatrical promoter's wage security situation (LAB 271). All money in cents. -/
structure Case where
  /-- P01/P03: person (or agent/officer) is in the business of promoting a theatrical enterprise (a circus, show, contest, exhibition, performance or other entertainment as listed in P03) in which living individuals are used or employed in the presentation. If false the section does not apply at all, broadcaster or not. -/
  promotesTheatricalEnterprise : Bool := true
  /-- P01: person has a free and unencumbered title to the fee of the property on which the enterprise is produced. -/
  hasFreeTitleToProductionProperty : Bool := false
  /-- P02: the enterprise is a radio or television broadcasting enterprise. -/
  isBroadcastingEnterprise : Bool := false
  /-- P01/P02: total wages, for the single pay period (the period for which one payment of wages is made) about to be worked, of every individual used or employed in the enterprise or in connection with it, in cents. -/
  wagesForPeriodCents : Nat := 0
  /-- P01/P02: market value of cash and readily salable securities that the person holds on hand (not deposited in any bank or trust company), in cents. -/
  onHandCents : Nat := 0
  /-- P01: market value of cash and readily salable securities on deposit with a bank or trust company in the county where the enterprise is to be produced (or, if that county has none, the nearest one), in cents. Funds in any other bank are not counted here. -/
  countyBankDepositCents : Nat := 0
  /-- P02: market value of cash and readily salable securities on deposit with any bank or trust company in California (including any in the county bank counted in countyBankDepositCents), in cents. -/
  californiaBankDepositCents : Nat := 0
  /-- P01: the funds were in place before producing the enterprise in the pay period. -/
  fundsInPlaceBeforeProduction : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person violates this section and so commits a misdemeanor (P01-P04). No violation unless promotesTheatricalEnterprise and not hasFreeTitleToProductionProperty. Ordinary rule (P01): onHandCents plus countyBankDepositCents must be at least wagesForPeriodCents and in place before production. A broadcasting enterprise is exempt from the ordinary rule only if onHandCents plus californiaBankDepositCents is at least wagesForPeriodCents (P02); if that proviso fails the ordinary rule applies. Does NOT cover other penalties. -/
/- P01: "No person ... engaged in the business of promoting a theatrical enterprise ..., except persons having a free and unencumbered title to the fee of the property ..., shall fail or neglect, before producing such enterprise ..., to have on hand or on deposit with a bank or trust company, in the county ..., cash or readily salable securities of a market value sufficient to pay the wages of every individual ..."
   P02: "The provisions of this section shall not apply to ... a radio or television broadcasting enterprise; provided, there is on hand or on deposit with a bank or trust company in this State cash or readily salable securities of a market value sufficient to pay the wages ..."
   P04: "Any person ... who violates this section is guilty of a misdemeanor."
   Reading: the broadcaster proviso has no "before producing" timing requirement, so none is applied to it. -/
def violatesSection (c : Case) : Bool :=
  let ordinaryOk := c.fundsInPlaceBeforeProduction &&
    decide (c.onHandCents + c.countyBankDepositCents ≥ c.wagesForPeriodCents)
  let broadcastOk := c.isBroadcastingEnterprise &&
    decide (c.onHandCents + c.californiaBankDepositCents ≥ c.wagesForPeriodCents)
  c.promotesTheatricalEnterprise && !c.hasFreeTitleToProductionProperty && !broadcastOk && !ordinaryOk

#guard violatesSection { wagesForPeriodCents := 1000, onHandCents := 1000, fundsInPlaceBeforeProduction := true } == false
#guard violatesSection { wagesForPeriodCents := 1000, onHandCents := 999, fundsInPlaceBeforeProduction := true } == true
#guard violatesSection { wagesForPeriodCents := 1000, onHandCents := 500, countyBankDepositCents := 500, fundsInPlaceBeforeProduction := true } == false
#guard violatesSection { wagesForPeriodCents := 1000, onHandCents := 1000, fundsInPlaceBeforeProduction := false } == true
#guard violatesSection { wagesForPeriodCents := 1000, californiaBankDepositCents := 1000, fundsInPlaceBeforeProduction := true } == true
#guard violatesSection { promotesTheatricalEnterprise := false, wagesForPeriodCents := 1000 } == false
#guard violatesSection { hasFreeTitleToProductionProperty := true, wagesForPeriodCents := 1000 } == false
#guard violatesSection { isBroadcastingEnterprise := true, wagesForPeriodCents := 1000, californiaBankDepositCents := 1000 } == false
#guard violatesSection { isBroadcastingEnterprise := true, wagesForPeriodCents := 1000, californiaBankDepositCents := 999 } == true
#guard violatesSection { isBroadcastingEnterprise := true, wagesForPeriodCents := 1000, onHandCents := 1000, californiaBankDepositCents := 0 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not a theatrical promoter (P01 P03): section applies only to theatrical promoters
#guard (violatesSection ({promotesTheatricalEnterprise := false, wagesForPeriodCents := 100000} : Case) == false)

-- free title holder with no funds (P01): free and unencumbered title holders excepted
#guard (violatesSection ({hasFreeTitleToProductionProperty := true, wagesForPeriodCents := 100000} : Case) == false)

-- no funds at all (P01 P04): no cash or deposit to pay wages
#guard (violatesSection ({wagesForPeriodCents := 100000, fundsInPlaceBeforeProduction := true} : Case) == true)

-- county deposit exactly equals wages (P01): sufficient to pay
#guard (violatesSection ({wagesForPeriodCents := 100000, countyBankDepositCents := 100000, californiaBankDepositCents := 100000, fundsInPlaceBeforeProduction := true} : Case) == false)

-- county deposit one cent short (P01 P04): not sufficient
#guard (violatesSection ({wagesForPeriodCents := 100000, countyBankDepositCents := 99999, californiaBankDepositCents := 99999, fundsInPlaceBeforeProduction := true} : Case) == true)

-- county deposit one cent over (P01): sufficient
#guard (violatesSection ({wagesForPeriodCents := 100000, countyBankDepositCents := 100001, californiaBankDepositCents := 100001, fundsInPlaceBeforeProduction := true} : Case) == false)

-- on hand plus county exactly (P01): on hand or on deposit, combined 100000
#guard (violatesSection ({wagesForPeriodCents := 100000, onHandCents := 50000, countyBankDepositCents := 50000, californiaBankDepositCents := 50000, fundsInPlaceBeforeProduction := true} : Case) == false)

-- on hand plus county one short (P01 P04): combined 99999
#guard (violatesSection ({wagesForPeriodCents := 100000, onHandCents := 50000, countyBankDepositCents := 49999, californiaBankDepositCents := 49999, fundsInPlaceBeforeProduction := true} : Case) == true)

-- enough funds but not in place before production (P01 P04): must be on hand before producing
#guard (violatesSection ({wagesForPeriodCents := 100000, countyBankDepositCents := 200000, californiaBankDepositCents := 200000, fundsInPlaceBeforeProduction := false} : Case) == true)

-- non-broadcaster with funds only in another California bank (P01 P04): ordinary rule needs the county bank
#guard (violatesSection ({wagesForPeriodCents := 100000, californiaBankDepositCents := 200000, fundsInPlaceBeforeProduction := true} : Case) == true)

-- broadcaster with California deposit exactly equal (P02): proviso met, exempt
#guard (violatesSection ({isBroadcastingEnterprise := true, wagesForPeriodCents := 100000, californiaBankDepositCents := 100000} : Case) == false)

-- broadcaster with California deposit one short, nothing else (P01 P02 P04): proviso fails, ordinary rule fails
#guard (violatesSection ({isBroadcastingEnterprise := true, wagesForPeriodCents := 100000, californiaBankDepositCents := 99999, fundsInPlaceBeforeProduction := true} : Case) == true)

-- broadcaster on hand plus California deposit (P02): 30000 + 70000 = wages
#guard (violatesSection ({isBroadcastingEnterprise := true, wagesForPeriodCents := 100000, onHandCents := 30000, californiaBankDepositCents := 70000} : Case) == false)

-- broadcaster, proviso met, funds not in place before production (P02): exemption does not depend on the P01 timing
#guard (violatesSection ({isBroadcastingEnterprise := true, wagesForPeriodCents := 100000, californiaBankDepositCents := 150000, fundsInPlaceBeforeProduction := false} : Case) == false)

-- broadcaster with free title (P01 P02): free title exception
#guard (violatesSection ({isBroadcastingEnterprise := true, hasFreeTitleToProductionProperty := true, wagesForPeriodCents := 100000} : Case) == false)

end CaliforniaLaw.LAB.S271
