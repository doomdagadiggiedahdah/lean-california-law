/-!
# Code of Civil Procedure § 340.7

Status: **passed**

## The law

Stats. 2008, Ch. 179, Sec. 34 (SB 1498, 2007-08 session). In force from 2009-01-01.

**P01** (a) Notwithstanding Section 335.1, a civil action brought by, or on behalf of, a Dalkon Shield victim against the Dalkon Shield Claimants’ Trust, shall be brought in accordance with the procedures established by A.H.

**P02** Robins Company, Inc. Plan of Reorganization, and shall be brought within 15 years of the date on which the victim’s injury occurred, except that the statute shall be tolled from August 21, 1985, the date on which the A.H.

**P03** Robins Company filed for Chapter 11 Reorganization in Richmond, Virginia.

**P04** (b) This section applies regardless of when the action or claim shall have accrued or been filed and regardless of whether it might have lapsed or otherwise be barred by time under California law.

**P05** However, this section shall only apply to victims who, prior to January 1, 1990, filed a civil action, a timely claim, or a claim that is declared to be timely under the sixth Amended and Restated Disclosure Statement filed pursuant to Section 1125 of the Federal Bankruptcy Code in re:

**P06** A.H. Robins Company, Inc., dated March 28, 1988, U.S.

**P07** Bankruptcy Court, Eastern District of Virginia (case number 85-01307-R).
-/

/-!
## Choices made where the text is open

- The section says the statute "shall be tolled from August 21, 1985" but gives no end date for the tolling. As the header directs, I treated tolling as never ending: only time from the injury up to 1985-08-21 counts toward the 15 years. Should tolling end at some date (for example the plan's effective date)?
- "within 15 years of the date on which the victim's injury occurred": I treated exactly 15 years (same month and day) as still within.
- "brought in accordance with the procedures established by" the Plan is taken as the boolean followsPlanProcedures; whether a particular action meets the Plan is for a person to decide.
- The section names no end date for tolling; whether tolling ever stops (e.g., at plan confirmation) is not stated.
- Whether "within 15 years" includes the anniversary day itself (answers follow the header's "at most 15 years").
-/

/-!
## Points a checker marked as unclear or missing

- P02-P03 tolling 'from August 21, 1985' has no stated end; code treats it as never ending, so only time from injury to 1985-08-21 counts and post-1985-08-21 injuries are always timely. This matches the literal text.
-/

namespace CaliforniaLaw.CCP.S340_7

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a Dalkon Shield civil action under CCP 340.7. -/
structure Case where
  /-- The plaintiff is, or sues on behalf of, a Dalkon Shield victim (P01). -/
  plaintiffIsDalkonShieldVictim : Bool := false
  /-- The action is against the Dalkon Shield Claimants' Trust (P01). -/
  againstClaimantsTrust : Bool := false
  /-- The action is brought in accordance with the procedures in the A.H. Robins Plan of Reorganization (P01). -/
  followsPlanProcedures : Bool := false
  /-- Before 1990-01-01 the victim filed a civil action, a timely claim, or a claim declared timely under the Sixth Amended and Restated Disclosure Statement in the A.H. Robins bankruptcy (P05). -/
  filedQualifyingClaimBefore1990 : Bool := false
  /-- Date on which the victim's injury occurred (P02). -/
  injuryDate : Date := {}
  /-- Date on which the civil action is brought (P02). -/
  actionDate : Date := {}
  deriving DecidableEq, Repr

/-- a is on or before b. -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year)
  || (a.year == b.year
      && (decide (a.month < b.month) || (a.month == b.month && decide (a.day ≤ b.day))))

/-- The tolling date, 1985-08-21. -/
def tollDate : Date := { year := 1985, month := 8, day := 21 }

/-- Whether this section lets the action proceed as timely: all of the conditions above hold (victim, against the Trust, plan procedures, qualifying pre-1990 filing) and the action is brought within 15 years of the injury date, where the section tolls from 1985-08-21 (the A.H. Robins Chapter 11 filing) and gives no end to tolling. Treat tolling as never ending: only time from the injury date up to the earlier of the action date and 1985-08-21 counts toward the 15 years (zero if injury is on or after 1985-08-21), and the action is timely if that counted time is at most 15 years. Applies regardless of when the claim accrued or whether it was otherwise time-barred (P04). It does NOT decide the merits. -/
/- "a civil action brought by, or on behalf of, a Dalkon Shield victim against the Dalkon Shield Claimants' Trust, shall be brought in accordance with the procedures established by A.H. Robins Company, Inc. Plan of Reorganization, and shall be brought within 15 years of the date on which the victim's injury occurred, except that the statute shall be tolled from August 21, 1985" "this section shall only apply to victims who, prior to January 1, 1990, filed a civil action, a timely claim, or a claim that is declared to be timely ..." "regardless of whether it might have lapsed or otherwise be barred by time" -/
def actionTimely (c : Case) : Bool :=
  c.plaintiffIsDalkonShieldVictim && c.againstClaimantsTrust && c.followsPlanProcedures
  && c.filedQualifyingClaimBefore1990
  && (dateLe tollDate c.injuryDate
      || (let e := if dateLe c.actionDate tollDate then c.actionDate else tollDate
          dateLe e { year := c.injuryDate.year + 15, month := c.injuryDate.month, day := c.injuryDate.day }))

#guard actionTimely { plaintiffIsDalkonShieldVictim := true, againstClaimantsTrust := true, followsPlanProcedures := true, filedQualifyingClaimBefore1990 := true, injuryDate := { year := 1970, month := 8, day := 21 }, actionDate := { year := 1996, month := 1, day := 1 } } == true
#guard actionTimely { plaintiffIsDalkonShieldVictim := true, againstClaimantsTrust := true, followsPlanProcedures := true, filedQualifyingClaimBefore1990 := true, injuryDate := { year := 1970, month := 8, day := 20 }, actionDate := { year := 1996, month := 1, day := 1 } } == false
#guard actionTimely { plaintiffIsDalkonShieldVictim := true, againstClaimantsTrust := true, followsPlanProcedures := true, filedQualifyingClaimBefore1990 := true, injuryDate := { year := 1970, month := 8, day := 22 }, actionDate := { year := 1996, month := 1, day := 1 } } == true
#guard actionTimely { plaintiffIsDalkonShieldVictim := true, againstClaimantsTrust := true, followsPlanProcedures := true, filedQualifyingClaimBefore1990 := true, injuryDate := { year := 1985, month := 8, day := 21 }, actionDate := { year := 2000, month := 1, day := 1 } } == true
#guard actionTimely { plaintiffIsDalkonShieldVictim := true, againstClaimantsTrust := true, followsPlanProcedures := true, filedQualifyingClaimBefore1990 := true, injuryDate := { year := 1986, month := 1, day := 1 }, actionDate := { year := 2020, month := 1, day := 1 } } == true
#guard actionTimely { plaintiffIsDalkonShieldVictim := true, againstClaimantsTrust := true, followsPlanProcedures := true, filedQualifyingClaimBefore1990 := true, injuryDate := { year := 1960, month := 1, day := 1 }, actionDate := { year := 1975, month := 1, day := 1 } } == true
#guard actionTimely { plaintiffIsDalkonShieldVictim := true, againstClaimantsTrust := true, followsPlanProcedures := true, filedQualifyingClaimBefore1990 := true, injuryDate := { year := 1960, month := 1, day := 1 }, actionDate := { year := 1975, month := 1, day := 2 } } == false
#guard actionTimely { plaintiffIsDalkonShieldVictim := true, againstClaimantsTrust := true, followsPlanProcedures := true, filedQualifyingClaimBefore1990 := true, injuryDate := { year := 1960, month := 1, day := 1 }, actionDate := { year := 1974, month := 12, day := 31 } } == true
#guard actionTimely { againstClaimantsTrust := true, followsPlanProcedures := true, filedQualifyingClaimBefore1990 := true, injuryDate := { year := 1980, month := 1, day := 1 }, actionDate := { year := 1981, month := 1, day := 1 } } == false
#guard actionTimely { plaintiffIsDalkonShieldVictim := true, againstClaimantsTrust := true, followsPlanProcedures := true, injuryDate := { year := 1980, month := 1, day := 1 }, actionDate := { year := 1981, month := 1, day := 1 } } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- injury 1980, all conditions met (P01 P02 P05): about 5 years counted before tolling
#guard (actionTimely {plaintiffIsDalkonShieldVictim := true, againstClaimantsTrust := true, followsPlanProcedures := true, filedQualifyingClaimBefore1990 := true, injuryDate := {year := 1980, month := 6, day := 1}, actionDate := {year := 2000, month := 1, day := 1}} == true)

-- injury exactly 15 years before tolling (P02): counted time exactly 15 years
#guard (actionTimely {plaintiffIsDalkonShieldVictim := true, againstClaimantsTrust := true, followsPlanProcedures := true, filedQualifyingClaimBefore1990 := true, injuryDate := {year := 1970, month := 8, day := 21}, actionDate := {year := 2000, month := 1, day := 1}} == true)

-- injury 15 years and 1 day before tolling (P02): counted time over 15 years
#guard (actionTimely {plaintiffIsDalkonShieldVictim := true, againstClaimantsTrust := true, followsPlanProcedures := true, filedQualifyingClaimBefore1990 := true, injuryDate := {year := 1970, month := 8, day := 20}, actionDate := {year := 2000, month := 1, day := 1}} == false)

-- injury one day inside 15 years (P02): under 15 years
#guard (actionTimely {plaintiffIsDalkonShieldVictim := true, againstClaimantsTrust := true, followsPlanProcedures := true, filedQualifyingClaimBefore1990 := true, injuryDate := {year := 1970, month := 8, day := 22}, actionDate := {year := 2000, month := 1, day := 1}} == true)

-- action before tolling, exactly 15 years (P02): within 15 years of injury
#guard (actionTimely {plaintiffIsDalkonShieldVictim := true, againstClaimantsTrust := true, followsPlanProcedures := true, filedQualifyingClaimBefore1990 := true, injuryDate := {year := 1960, month := 1, day := 1}, actionDate := {year := 1975, month := 1, day := 1}} == true)

-- action before tolling, 15 years 1 day (P02): past 15 years
#guard (actionTimely {plaintiffIsDalkonShieldVictim := true, againstClaimantsTrust := true, followsPlanProcedures := true, filedQualifyingClaimBefore1990 := true, injuryDate := {year := 1960, month := 1, day := 1}, actionDate := {year := 1975, month := 1, day := 2}} == false)

-- action before tolling, 14 years (P02): within 15 years
#guard (actionTimely {plaintiffIsDalkonShieldVictim := true, againstClaimantsTrust := true, followsPlanProcedures := true, filedQualifyingClaimBefore1990 := true, injuryDate := {year := 1960, month := 1, day := 1}, actionDate := {year := 1974, month := 12, day := 31}} == true)

-- injury long before tolling (P02): 35 years counted before tolling
#guard (actionTimely {plaintiffIsDalkonShieldVictim := true, againstClaimantsTrust := true, followsPlanProcedures := true, filedQualifyingClaimBefore1990 := true, injuryDate := {year := 1950, month := 3, day := 15}, actionDate := {year := 2000, month := 1, day := 1}} == false)

-- injury on tolling date (P02): zero time counted
#guard (actionTimely {plaintiffIsDalkonShieldVictim := true, againstClaimantsTrust := true, followsPlanProcedures := true, filedQualifyingClaimBefore1990 := true, injuryDate := {year := 1985, month := 8, day := 21}, actionDate := {year := 2010, month := 1, day := 1}} == true)

-- injury after tolling date (P02): statute tolled
#guard (actionTimely {plaintiffIsDalkonShieldVictim := true, againstClaimantsTrust := true, followsPlanProcedures := true, filedQualifyingClaimBefore1990 := true, injuryDate := {year := 1986, month := 1, day := 1}, actionDate := {year := 2020, month := 1, day := 1}} == true)

-- not a victim (P01): section covers Dalkon Shield victims
#guard (actionTimely {plaintiffIsDalkonShieldVictim := false, againstClaimantsTrust := true, followsPlanProcedures := true, filedQualifyingClaimBefore1990 := true, injuryDate := {year := 1980, month := 6, day := 1}, actionDate := {year := 2000, month := 1, day := 1}} == false)

-- not against the Trust (P01): only actions against the Trust
#guard (actionTimely {plaintiffIsDalkonShieldVictim := true, againstClaimantsTrust := false, followsPlanProcedures := true, filedQualifyingClaimBefore1990 := true, injuryDate := {year := 1980, month := 6, day := 1}, actionDate := {year := 2000, month := 1, day := 1}} == false)

-- not following plan procedures (P01 P02): must follow plan procedures
#guard (actionTimely {plaintiffIsDalkonShieldVictim := true, againstClaimantsTrust := true, followsPlanProcedures := false, filedQualifyingClaimBefore1990 := true, injuryDate := {year := 1980, month := 6, day := 1}, actionDate := {year := 2000, month := 1, day := 1}} == false)

-- no qualifying pre-1990 filing (P05): section only applies to such victims
#guard (actionTimely {plaintiffIsDalkonShieldVictim := true, againstClaimantsTrust := true, followsPlanProcedures := true, filedQualifyingClaimBefore1990 := false, injuryDate := {year := 1980, month := 6, day := 1}, actionDate := {year := 2000, month := 1, day := 1}} == false)

end CaliforniaLaw.CCP.S340_7
