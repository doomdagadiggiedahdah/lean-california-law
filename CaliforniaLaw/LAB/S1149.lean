/-!
# Labor Code § 1149

Status: **passed**

## The law

Stats. 1978, Ch. 1072. In force from between 1978-01-01 and 1980-01-01 (exact day not in files).

**P01** There shall be a general counsel of the board who shall be appointed by the Governor, subject to confirmation by a majority of the Senate, for a term of four years.

**P02** The general counsel shall have the power to appoint such attorneys, administrative assistants, and other employees as necessary for the proper exercise of his duties.

**P03** The general counsel of the board shall exercise general supervision over all attorneys employed by the board (other than administrative law officers and legal assistants to board members), and over the officers and employees in the regional offices.

**P04** He shall have final authority, on behalf of the board, with respect to the investigation of charges and issuance of complaints under Chapter 6 (commencing with Section 1160) of this part, and with respect to the prosecution of such complaints before the board.

**P05** He shall have such other duties as the board may prescribe or as may be provided by law.

**P06** All employees appointed by the general counsel shall perform their duties in an objective and impartial manner without prejudice toward any party subject to the jurisdiction of the board.

**P07** In case of a vacancy in the office of the general counsel, the Governor is authorized to designate the officer or employee who shall act as general counsel during such vacancy, but no person or persons so designated shall so act either (1) for more than 40 days when the Legislature is in session unless a nomination to fill such vacancy shall have been submitted to the Senate, or (2) after the adjournment sine die of the session of the Senate in which such nomination was submitted.
-/

/-!
## Choices made where the text is open

- Limit (1): "more than 40 days" is read as barred once the count of in-session days acted exceeds 40 (41 or more); at exactly 40 the designee may still act.
- Limit (1) is applied whenever the in-session day count exceeds 40 with no nomination, even if the Legislature is not in session right now. The header fact legislatureInSession is therefore unused. Please confirm or say if the bar should only apply while in session.
- Limit (2) is read as applying only if a nomination was in fact submitted and that session has adjourned sine die. Adjournment without a nomination does not bar by itself.
- "Either (1) ... or (2)" is read as: either limit alone ends the designee's authority.
- The text does not say whether a nomination submitted after the 40th day lifts the bar again. I treat any submitted nomination as lifting limit (1).
- Senate session adjourned sine die with no nomination ever submitted (and 40 or fewer in-session days): clause (2) speaks only of the session "in which such nomination was submitted", so whether it bars acting is not settled.
-/

/-!
## Points a checker marked as unclear or missing

- legislatureInSession is ignored. The code counts in-session days and applies the 40-day bar even when the Legislature is now in recess (e.g. 41 in-session days, currently out of session, gives 0). Under another reading, the bar in (1) restricts only acting 'when the Legislature is in session', so acting during recess would not be barred by (1). The text supports either reading.
- P01-P06 (appointment, 4-year term, appointment power, supervision and its exclusions, final authority, impartiality) are not modeled. Only the vacancy rule is computed.
-/

namespace CaliforniaLaw.LAB.S1149

/-- Facts about an acting general counsel designated during a vacancy (P07). -/
structure Case where
  /-- The office of general counsel is vacant and the Governor designated an officer or employee to act (P07). -/
  designatedActingDuringVacancy : Bool := true
  /-- Number of days the designee has acted so far, counted in days when the Legislature is in session (P07). -/
  daysActedWhileLegislatureInSession : Nat := 0
  /-- A nomination to fill the vacancy has been submitted to the Senate (P07). -/
  nominationSubmittedToSenate : Bool := false
  /-- The session of the Senate in which the nomination was submitted has adjourned sine die (P07). -/
  senateSessionAdjournedSineDie : Bool := false
  /-- The Legislature is currently in session (P07). -/
  legislatureInSession : Bool := true
  deriving DecidableEq, Repr

/-- Whether the designated person may still act as general counsel now: 1 if yes, 0 if no (P07).
Does not cover appointment, term (four years), or powers of the general counsel. -/
/- P07: "the Governor is authorized to designate the officer or employee who shall act as general counsel
during such vacancy, but no person or persons so designated shall so act either (1) for more than 40 days
when the Legislature is in session unless a nomination to fill such vacancy shall have been submitted to the
Senate, or (2) after the adjournment sine die of the session of the Senate in which such nomination was submitted."
Reading: barred if (1) more than 40 in-session days acted and no nomination submitted, or (2) a nomination
was submitted and that session has adjourned sine die. The count is already of in-session days, so
legislatureInSession is not used (see the open points above). -/
def mayStillActAsGeneralCounsel (c : Case) : Nat :=
  let bar1 : Bool := decide (40 < c.daysActedWhileLegislatureInSession) && !c.nominationSubmittedToSenate
  let bar2 : Bool := c.nominationSubmittedToSenate && c.senateSessionAdjournedSineDie
  if c.designatedActingDuringVacancy && !bar1 && !bar2 then 1 else 0

#guard mayStillActAsGeneralCounsel {} == 1
#guard mayStillActAsGeneralCounsel { daysActedWhileLegislatureInSession := 40 } == 1
#guard mayStillActAsGeneralCounsel { daysActedWhileLegislatureInSession := 41 } == 0
#guard mayStillActAsGeneralCounsel { daysActedWhileLegislatureInSession := 39 } == 1
#guard mayStillActAsGeneralCounsel { daysActedWhileLegislatureInSession := 100, nominationSubmittedToSenate := true } == 1
#guard mayStillActAsGeneralCounsel { nominationSubmittedToSenate := true, senateSessionAdjournedSineDie := true } == 0
#guard mayStillActAsGeneralCounsel { senateSessionAdjournedSineDie := true } == 1
#guard mayStillActAsGeneralCounsel { designatedActingDuringVacancy := false } == 0
#guard mayStillActAsGeneralCounsel { daysActedWhileLegislatureInSession := 41, legislatureInSession := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- day 0 (P07): just designated
#guard (mayStillActAsGeneralCounsel {} == 1)

-- 39 days, no nomination (P07): not more than 40
#guard (mayStillActAsGeneralCounsel {daysActedWhileLegislatureInSession := 39} == 1)

-- exactly 40 days, no nomination (P07): 40 is not more than 40
#guard (mayStillActAsGeneralCounsel {daysActedWhileLegislatureInSession := 40} == 1)

-- 41 days, no nomination (P07): more than 40 days without nomination
#guard (mayStillActAsGeneralCounsel {daysActedWhileLegislatureInSession := 41} == 0)

-- 41 days, nomination submitted (P07): nomination lifts the 40-day limit
#guard (mayStillActAsGeneralCounsel {daysActedWhileLegislatureInSession := 41, nominationSubmittedToSenate := true} == 1)

-- 100 days, nomination submitted (P07): nomination pending, no adjournment
#guard (mayStillActAsGeneralCounsel {daysActedWhileLegislatureInSession := 100, nominationSubmittedToSenate := true} == 1)

-- nomination, session adjourned sine die (P07): no acting after adjournment sine die of nominating session
#guard (mayStillActAsGeneralCounsel {daysActedWhileLegislatureInSession := 10, nominationSubmittedToSenate := true, senateSessionAdjournedSineDie := true} == 0)

-- 41 days, nomination, adjourned (P07): adjournment bar applies
#guard (mayStillActAsGeneralCounsel {daysActedWhileLegislatureInSession := 41, nominationSubmittedToSenate := true, senateSessionAdjournedSineDie := true} == 0)

-- not designated (P07): no designation
#guard (mayStillActAsGeneralCounsel {designatedActingDuringVacancy := false} == 0)

-- 41 in-session days, Legislature now out (P07): already over 40 in-session days without nomination
#guard (mayStillActAsGeneralCounsel {daysActedWhileLegislatureInSession := 41, legislatureInSession := false} == 0)

-- 40 in-session days, Legislature now out (P07): not more than 40 in-session days
#guard (mayStillActAsGeneralCounsel {daysActedWhileLegislatureInSession := 40, legislatureInSession := false} == 1)

-- 0 days, nomination (P07): nothing bars acting
#guard (mayStillActAsGeneralCounsel {nominationSubmittedToSenate := true} == 1)

end CaliforniaLaw.LAB.S1149
