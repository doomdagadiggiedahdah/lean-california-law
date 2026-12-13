/-!
# Code of Civil Procedure § 394

Status: **passed**

## The law

Stats. 2002, Ch. 927, Sec. 1 (AB 3032, 2001-02 session). In force from 2003-01-01.

**P01** (a) An action or proceeding against a county, or city and county, a city, or local agency, may be tried in the county, or city and county, or the county in which the city or local agency is situated, unless the action or proceeding is brought by a county, or city and county, a city, or local agency, in which case it may be tried in any county, or city and county, not a party thereto and in which the city or local agency is not situated.

**P02** Except for actions initiated by the local child support agency pursuant to Section 17400, 17402, 17404, or
17416 of the Family Code, any action or proceeding brought by a county, city and county, city, or local agency within a certain county, or city and county, against a resident of another county, city and county, or city, or a corporation doing business in the latter, shall be, on motion of either party, transferred for trial to a county, or city and county, other than the plaintiff, if the plaintiff is a county, or city and county, and other than that in which the plaintiff is situated, if the plaintiff is a city, or a local agency, and other than that in which the defendant resides, or is doing business, or is situated.

**P03** Whenever an action or proceeding is brought against a county, city and county, city, or local agency, in any county, or city and county, other than the defendant, if the defendant is a county, or city and county, or, if the defendant is a city, or local agency, other than that in which the defendant is situated, the action or proceeding must be, on motion of that defendant, transferred for
trial to a county, or city and county, other than that in which the plaintiff, or any of the plaintiffs, resides, or is doing business, or is situated, and other than the plaintiff county, or city and county, or county in which that plaintiff city or local agency is situated, and other than the defendant county, or city and county, or county in which the defendant city or local agency is situated; provided, however, that any action or proceeding against the city, county, city and county, or local agency for injury occurring within the city, county, or city and county, or within the county in which the local agency is situated, to person or property or person and property caused by the negligence or alleged negligence of the city, county, city and county, local agency, or its agents or employees, shall be tried in that county, or city and county, or if a city is a defendant, in the city or in the county in which the city is situated, or if a local agency is a defendant, in the county in which the local agency
is situated.

**P04** In that action or proceeding, the parties thereto may, by stipulation in writing, or made in open court, and entered in the minutes, agree upon any county, or city and county, for the place of trial thereof.

**P05** When the action or proceeding is one in which a jury is not of right, or in case a jury is waived, then in lieu of transferring the cause, the court in the original county may request the chairperson of the Judicial Council to assign a disinterested judge from a neutral county to hear that cause and all proceedings in connection therewith.

**P06** When the action or proceeding is transferred to another county for trial, a witness required to respond to a subpoena for a hearing within the original county shall be compelled to attend hearings in the county to which the cause is transferred.

**P07** If the demand for transfer is made by one party and the opposing party does not consent thereto, the additional costs of the nonconsenting party occasioned by the transfer of the cause, including living and
traveling expenses of the nonconsenting party and material witnesses, found by the court to be material, and called by the nonconsenting party, not to exceed five dollars ($5) per day each in excess of witness fees and mileage otherwise allowed by law, shall be assessed by the court hearing the cause against the party requesting the transfer.

**P08** To the extent of that excess, those costs shall be awarded to the nonconsenting party regardless of the outcome of the trial.

**P09** This section shall apply to actions or proceedings now pending or hereafter brought.

**P10** (b) For the purposes of this section, “local agency” shall mean any governmental district, board, or agency, or any other local governmental body or corporation, but shall not include the State of California or any of its agencies, departments, commissions, or boards.
-/

/-!
## Choices made where the text is open

- The $5 per day cap is read as applying to each person separately (the nonconsenting party and each material witness), not to the total.
- "Found by the court to be material" is read as applying to witnesses only (via the qualifies flag); whether it also applies to the party's own costs is unclear.
- Whether the rule applies to every transfer, or only to a transfer demanded by one party under the motion provisions, is unclear. I apply it whenever one party demanded and the other did not consent.
- Whether the $5 cap includes the party's own costs or only witness costs is unclear. I apply it to both.
-/

/-!
## Points a checker marked as unclear or missing

- '$5 per day each' could cap only the witnesses' costs, or the party's own costs as well. The code caps every qualifying person, including the party, which is a fair reading of 'each'.
- there are no functions for venue (P01), the transfer duties of P02 and P03, the child-support exception, the injury-by-negligence proviso, stipulation (P04), the neutral-judge alternative (P05), witnesses (P06), the definition of local agency (P10), or application to pending cases (P09). None of these answers can be computed.
-/

namespace CaliforniaLaw.CCP.S394

/-- One person's extra cost caused by the transfer. -/
structure CostItem where
  /-- True if this is a nonconsenting party's own cost (living/traveling), or a material witness
  called by the nonconsenting party whom the court found material (P07). -/
  qualifies : Bool := false
  /-- Number of days of the extra cost. -/
  days : Nat := 0
  /-- Extra cost per day for this person caused by the transfer, in cents, in excess of
  witness fees and mileage otherwise allowed by law (P07). -/
  excessCentsPerDay : Nat := 0
  deriving DecidableEq, Repr

/-- Facts about a transfer of trial to another county. -/
structure Case where
  /-- The case was actually transferred for trial to another county (P07). -/
  transferred : Bool := false
  /-- Transfer was demanded by one party (P07). -/
  demandedByOneParty : Bool := true
  /-- The opposing party did not consent to the transfer (P07). -/
  opposingNotConsent : Bool := true
  /-- Extra costs of the nonconsenting party and its witnesses (P07, P08). -/
  costs : List CostItem := []
  deriving DecidableEq, Repr

/-- Helper: one person's capped cost in cents, 0 if not qualifying. -/
-- "not to exceed five dollars ($5) per day each in excess of witness fees and mileage"
def itemAward (i : CostItem) : Nat :=
  if i.qualifies then i.days * min i.excessCentsPerDay 500 else 0

/-- Amount, in cents, that the court assesses against the party requesting transfer and awards
to the nonconsenting party regardless of trial outcome (P07-P08): each qualifying person's
extra cost capped at 500 cents per day. 0 if no transfer or the other party consented.
Does NOT cover where venue lies or ordinary witness fees. -/
-- P07: "If the demand for transfer is made by one party and the opposing party does not consent
-- thereto, the additional costs of the nonconsenting party occasioned by the transfer of the
-- cause, including living and traveling expenses of the nonconsenting party and material
-- witnesses, found by the court to be material, and called by the nonconsenting party, not to
-- exceed five dollars ($5) per day each in excess of witness fees and mileage otherwise allowed
-- by law, shall be assessed by the court hearing the cause against the party requesting the
-- transfer."
-- P08: "To the extent of that excess, those costs shall be awarded to the nonconsenting party
-- regardless of the outcome of the trial."
-- Reading: the cap is per person per day, summed over qualifying persons.
def transferCostAward (c : Case) : Nat :=
  if c.transferred && c.demandedByOneParty && c.opposingNotConsent then
    c.costs.foldl (fun acc i => acc + itemAward i) 0
  else 0

#guard transferCostAward {} = 0
#guard transferCostAward { transferred := true } = 0
#guard transferCostAward { transferred := true, costs := [{ qualifies := true, days := 2, excessCentsPerDay := 500 }] } = 1000
#guard transferCostAward { transferred := true, costs := [{ qualifies := true, days := 2, excessCentsPerDay := 501 }] } = 1000
#guard transferCostAward { transferred := true, costs := [{ qualifies := true, days := 2, excessCentsPerDay := 499 }] } = 998
#guard transferCostAward { transferred := true, costs := [{ qualifies := false, days := 2, excessCentsPerDay := 300 }] } = 0
#guard transferCostAward { transferred := false, costs := [{ qualifies := true, days := 2, excessCentsPerDay := 300 }] } = 0
#guard transferCostAward { transferred := true, opposingNotConsent := false, costs := [{ qualifies := true, days := 2, excessCentsPerDay := 300 }] } = 0
#guard transferCostAward { transferred := true, demandedByOneParty := false, costs := [{ qualifies := true, days := 2, excessCentsPerDay := 300 }] } = 0
#guard transferCostAward { transferred := true, costs := [{ qualifies := true, days := 1, excessCentsPerDay := 1000 }, { qualifies := true, days := 3, excessCentsPerDay := 100 }, { qualifies := false, days := 9, excessCentsPerDay := 100 }] } = 800

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no transfer (P07): nothing transferred
#guard (transferCostAward {} == 0)

-- under cap (P07 P08): 3 x 400
#guard (transferCostAward {transferred := true, costs := [{qualifies := true, days := 3, excessCentsPerDay := 400}]} == 1200)

-- exactly at cap (P07): 2 x 500
#guard (transferCostAward {transferred := true, costs := [{qualifies := true, days := 2, excessCentsPerDay := 500}]} == 1000)

-- one over cap (P07): capped at $5/day: 2 x 500
#guard (transferCostAward {transferred := true, costs := [{qualifies := true, days := 2, excessCentsPerDay := 501}]} == 1000)

-- one under cap (P07): 2 x 499
#guard (transferCostAward {transferred := true, costs := [{qualifies := true, days := 2, excessCentsPerDay := 499}]} == 998)

-- non-qualifying person (P07): not nonconsenting party or material witness
#guard (transferCostAward {transferred := true, costs := [{qualifies := false, days := 4, excessCentsPerDay := 300}]} == 0)

-- other party consented (P07): only if opposing party does not consent
#guard (transferCostAward {transferred := true, opposingNotConsent := false, costs := [{qualifies := true, days := 3, excessCentsPerDay := 400}]} == 0)

-- not demanded by one party (P07): demand by one party required
#guard (transferCostAward {transferred := true, demandedByOneParty := false, costs := [{qualifies := true, days := 3, excessCentsPerDay := 400}]} == 0)

-- costs but not transferred (P07): costs occasioned by transfer
#guard (transferCostAward {transferred := false, costs := [{qualifies := true, days := 3, excessCentsPerDay := 400}]} == 0)

-- two people, one capped (P07): 3x500 + 2x300 = 1500 + 600
#guard (transferCostAward {transferred := true, costs := [{qualifies := true, days := 3, excessCentsPerDay := 600}, {qualifies := true, days := 2, excessCentsPerDay := 300}]} == 2100)

-- mixed qualifying (P07): 1x500 + 0
#guard (transferCostAward {transferred := true, costs := [{qualifies := true, days := 1, excessCentsPerDay := 700}, {qualifies := false, days := 5, excessCentsPerDay := 100}]} == 500)

-- transferred no costs (P07): no costs
#guard (transferCostAward {transferred := true} == 0)

-- zero days (P07): 0 x 400
#guard (transferCostAward {transferred := true, costs := [{qualifies := true, days := 0, excessCentsPerDay := 400}]} == 0)

-- two people both over cap (P07): each capped: 4x500 + 1x500
#guard (transferCostAward {transferred := true, costs := [{qualifies := true, days := 4, excessCentsPerDay := 1000}, {qualifies := true, days := 1, excessCentsPerDay := 501}]} == 2500)

end CaliforniaLaw.CCP.S394
