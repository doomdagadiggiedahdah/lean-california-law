/-!
# Labor Code § 238.1

Status: **passed**

## The law

Stats. 2015, Ch. 803, Sec. 5 (SB 588, 2015-16 session). In force from 2016-01-01.

**P01** (a) Where an employer is conducting business in violation of Section 238, the Labor Commissioner may issue and serve on that employer a stop order prohibiting the use of employee labor by that employer until the employer’s compliance with Section 238, provided that the stop order would not compromise or imperil public safety or the life, health, and care of vulnerable individuals.

**P02** The stop order shall also prohibit the employer from continuing to provide services by conducting business using the labor of another business, contractor, or subcontractor.

**P03** The stop order shall become effective immediately upon the service of the order.

**P04** Any employee affected by the work stoppage shall be paid by the employer for such time lost, not exceeding 10 days, pending compliance by
the employer.

**P05** The employer may protest the stop order by making and filing with the Labor Commissioner a written request for a hearing within 20 days after service of the stop order.

**P06** The hearing shall be held within five days from the date of filing the request.

**P07** The Labor Commissioner shall notify the employer of the time and place of the hearing by mail.

**P08** At the conclusion of the hearing, the stop order shall be immediately affirmed or dismissed, and within 24 hours thereafter, the Labor Commissioner shall issue and serve on all parties to the hearing by registered or certified mail a written notice of findings, accompanied by written findings.

**P09** A writ of mandate may be taken from the findings to the appropriate superior court.

**P10** The writ shall be taken within 45 days after the mailing of the notice of findings accompanied by written findings.

**P11** The Labor Commissioner may file an action in superior court for injunctive and other appropriate relief to enforce the stop order and shall be entitled to recovery of
costs and attorney’s fees if any relief is obtained by the Labor Commissioner.

**P12** (b) Failure of an employer, owner, director, officer, or managing agent of the employer to observe a stop order issued and served upon him or her pursuant to this section is guilty of a misdemeanor punishable by imprisonment in county jail not exceeding 60 days or by a fine not exceeding ten thousand dollars ($10,000), or both.

**P13** For the purposes of this section, the term “managing agent” has the same meaning as in subdivision (b) of Section 3294 of the Civil Code.
-/

/-!
## Choices made where the text is open

- P04 "not exceeding 10 days": I read it as a cap of 10 on days lost (calendar vs working days is not stated).
- Deadlines "within 20 days after service" and "within 45 days after mailing" are treated as inclusive of day +20 and +45; weekends and holidays are not considered.
- P01 says the order may issue "until the employer's compliance"; I did not model compliance or the later affirm/dismiss result.
- P06 (hearing within five days of filing) is not modelled because the header has no hearing-filing fact.
- P12 penalty (60 days jail or $10,000 fine) is not modelled; header has failedToObserveOrder but no function for it.
-/

namespace CaliforniaLaw.LAB.S238_1

/-- Facts about one employer and one Labor Commissioner stop order (P01-P12). Days are counted as a running day number (any fixed day 0; only differences matter). -/
structure Case where
  /-- The employer is conducting business in violation of Section 238 (P01). -/
  violatesSection238 : Bool := false
  /-- Issuing the stop order would compromise or imperil public safety or the life, health, and care of vulnerable individuals (P01). -/
  orderWouldImperilSafetyOrVulnerable : Bool := false
  /-- Number of days of work an affected employee lost because of the work stoppage, pending the employer's compliance (P04). -/
  daysOfWorkLost : Nat := 0
  /-- Day number on which the stop order was served on the employer (P03, P05). -/
  serviceDay : Nat := 0
  /-- Day number on which the Labor Commissioner mailed the notice of findings with written findings (P10). -/
  findingsMailingDay : Nat := 0
  /-- Employer, owner, director, officer, or managing agent failed to observe a stop order issued and served on them (P12). -/
  failedToObserveOrder : Bool := false
  deriving DecidableEq, Repr

/-- Whether the Labor Commissioner may issue and serve a stop order (P01): the employer violates Section 238 and the order would not imperil public safety or vulnerable individuals. Does NOT cover whether the order is later affirmed or dismissed. -/
-- "Where an employer is conducting business in violation of Section 238, the Labor Commissioner
-- may issue and serve on that employer a stop order ... provided that the stop order would not
-- compromise or imperil public safety or the life, health, and care of vulnerable individuals."
def stopOrderMayIssue (c : Case) : Bool :=
  c.violatesSection238 && !c.orderWouldImperilSafetyOrVulnerable

/-- Number of days of lost work time for which the employer must pay an affected employee (P04): days lost, capped at 10. Unit: days. Does NOT cover the pay rate or whether an order was lawfully issued. -/
-- "Any employee affected by the work stoppage shall be paid by the employer for such time lost,
-- not exceeding 10 days, pending compliance by the employer."
def paidDaysLost (c : Case) : Nat :=
  if c.daysOfWorkLost < 10 then c.daysOfWorkLost else 10

/-- Last day number on which the employer may file a written request for a hearing protesting the order: 20 days after service (P05). Unit: day number. -/
-- "within 20 days after service of the stop order."
def protestDeadlineDay (c : Case) : Nat :=
  c.serviceDay + 20

/-- Last day number on which a writ of mandate may be taken from the findings: 45 days after mailing of the notice of findings (P10). Unit: day number. -/
-- "The writ shall be taken within 45 days after the mailing of the notice of findings"
def writDeadlineDay (c : Case) : Nat :=
  c.findingsMailingDay + 45

#guard stopOrderMayIssue { violatesSection238 := true } = true
#guard stopOrderMayIssue {} = false
#guard stopOrderMayIssue { violatesSection238 := true, orderWouldImperilSafetyOrVulnerable := true } = false
#guard paidDaysLost { daysOfWorkLost := 0 } = 0
#guard paidDaysLost { daysOfWorkLost := 9 } = 9
#guard paidDaysLost { daysOfWorkLost := 10 } = 10
#guard paidDaysLost { daysOfWorkLost := 11 } = 10
#guard protestDeadlineDay { serviceDay := 5 } = 25
#guard protestDeadlineDay {} = 20
#guard writDeadlineDay { findingsMailingDay := 100 } = 145

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violation, safe (P01): violation of 238 and no safety risk
#guard (stopOrderMayIssue {violatesSection238 := true} == true)

-- no violation (P01): requires violation of 238
#guard (stopOrderMayIssue {} == false)

-- violation but imperils safety (P01): proviso: must not imperil public safety
#guard (stopOrderMayIssue {violatesSection238 := true, orderWouldImperilSafetyOrVulnerable := true} == false)

-- no violation and imperil (P01): neither condition met
#guard (stopOrderMayIssue {orderWouldImperilSafetyOrVulnerable := true} == false)

-- 9 days lost (P04): under 10-day cap
#guard (paidDaysLost {daysOfWorkLost := 9} == 9)

-- 10 days lost (P04): at cap
#guard (paidDaysLost {daysOfWorkLost := 10} == 10)

-- 11 days lost (P04): not exceeding 10 days
#guard (paidDaysLost {daysOfWorkLost := 11} == 10)

-- 0 days lost (P04): nothing lost
#guard (paidDaysLost {} == 0)

-- protest deadline (P05): 100 + 20
#guard (protestDeadlineDay {serviceDay := 100} == 120)

-- protest deadline from day 0 (P05): 0 + 20
#guard (protestDeadlineDay {} == 20)

-- writ deadline (P10): 50 + 45
#guard (writDeadlineDay {findingsMailingDay := 50} == 95)

-- writ deadline ignores service day (P10): counted from mailing: 30 + 45
#guard (writDeadlineDay {serviceDay := 10, findingsMailingDay := 30} == 75)

end CaliforniaLaw.LAB.S238_1
