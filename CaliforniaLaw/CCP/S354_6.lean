/-!
# Code of Civil Procedure § 354.6

Status: **passed**

## The law

Stats. 1999, Ch. 216, Sec. 4 (SB 1245, 1999-00 session). In force from 1999-07-28.

**P01** (a) As used in this section:

**P02** (1) “Second World War slave labor victim” means any person taken from a concentration camp or ghetto or diverted from transportation to a concentration camp or from a ghetto to perform labor without pay for any period of time between 1929 and 1945, by the Nazi regime, its allies and sympathizers, or enterprises transacting business in any of the areas occupied by or under control of the Nazi regime or its allies and sympathizers.

**P03** (2) ‛Second World War forced labor victim” means any person who was a member of the civilian population conquered by the Nazi regime, its allies or sympathizers, or prisoner-of-war of the Nazi regime, its allies or sympathizers, forced to perform labor without pay for any period of time between 1929 and 1945, by the Nazi regime, its allies and sympathizers, or enterprises transacting business in any of the areas occupied by or under control of the Nazi regime or its allies and sympathizers.

**P04** (3) “Compensation” means the present value of wages and benefits that individuals should have been paid and damages for injuries sustained in connection with the labor performed.

**P05** Present value shall be calculated on the basis of the market value of the services at the time they were performed, plus interest from the time the services were performed, compounded annually to date of full payment
without diminution for wartime or postwar currency devaluation.

**P06** (b) Any Second World War slave labor victim, or heir of a Second World War slave labor victim, Second World War forced labor victim, or heir of a Second World War forced labor victim, may bring an action to recover compensation for labor performed as a Second World War slave labor victim or Second World War forced labor victim from any entity or successor in interest thereof, for whom that labor was performed, either directly or through a subsidiary or affiliate.

**P07** That action may be brought in a superior court of this state, which court shall have jurisdiction over that action until its completion or resolution.

**P08** (c) Any action brought under this section shall not be dismissed for failure to comply with the applicable statute of limitation, if the action is commenced on or before December 31, 2010.
-/

/-!
## Choices made where the text is open

- P07 says the action "may be brought in a superior court of this state". Is that a limit on the forum, or only a grant of jurisdiction that does not bar other courts? I required a California superior court, as the header says.
- Does P08 protect only actions that qualify under this section (I required mayBringAction), or any action commenced by anyone on or before 2010-12-31? I required that the action be one brought under this section.
- "Taken ... to perform labor" (P02): the header gives labor without pay, 1929-1945 and forced by the regime as separate facts. Whether "between 1929 and 1945" means the whole labor period or any part is unclear; I treat it as one yes/no.
- "Heir of a victim": I did not check that the plaintiff's victim fits one definition when the plaintiff is an heir; the victim facts are about the victim in both cases.
- A person could fit both definitions; I accept either one.
- P06 "from any entity or successor in interest thereof, for whom that labor was performed, either directly or through a subsidiary or affiliate" is the single fact defendantIsBeneficiaryOrSuccessor.
- Is the December 31, 2010 date inclusive? I read "on or before" as inclusive.
- Action not filed in a California superior court: P07 says the action "may be brought" there, which is permissive and does not clearly bar other courts.
- Whether P08 protection applies to an action that does not qualify under P06 ("any action brought under this section").
-/

/-!
## Points a checker marked as unclear or missing

- P07 'may be brought in a superior court of this state' is permissive; the code requires filing in a California superior court for mayBringAction, and P08 protection is tied to that. Reading P07 as the designated forum is fair.
- 'between 1929 and 1945' treated as a single input flag; inclusiveness of the end years is left to the input.
- compensation (P04-P05 present value, annual compounding, no devaluation discount) is not computed; no function returns an amount.
-/

namespace CaliforniaLaw.CCP.S354_6

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- How the plaintiff relates to the labor victim (P06). -/
inductive Plaintiff where
  /-- The victim personally. -/
  | victim
  /-- An heir of the victim. -/
  | heir
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a World War II forced or slave labor compensation suit. -/
structure Case where
  /-- P06: who the plaintiff is. -/
  plaintiff : Plaintiff := Plaintiff.other
  /-- P02: the victim was taken from a concentration camp or ghetto, or diverted from transport to a camp or from a ghetto. -/
  takenFromCampOrGhetto : Bool := false
  /-- P03: the victim was a member of the civilian population conquered by the Nazi regime, its allies or sympathizers, or a prisoner of war of them. -/
  conqueredCivilianOrPow : Bool := false
  /-- P02/P03: the victim performed labor without pay (for any length of time). -/
  laborWithoutPay : Bool := false
  /-- P02/P03: the labor was in the period 1929 to 1945. -/
  laborBetween1929And1945 : Bool := false
  /-- P02/P03: the labor was forced by the Nazi regime, its allies/sympathizers, or enterprises transacting business in areas they occupied or controlled. -/
  forcedByNaziRegimeOrEnterprise : Bool := false
  /-- P06: the defendant is the entity for whom the labor was performed (directly or through a subsidiary or affiliate), or its successor in interest. -/
  defendantIsBeneficiaryOrSuccessor : Bool := false
  /-- P07: the action is brought in a superior court of this state. -/
  filedInCaliforniaSuperiorCourt : Bool := false
  /-- P08: date the action was commenced. -/
  commencedOn : Date := {}
  deriving DecidableEq, Repr

-- Helpers (not part of the header).
/-- Sortable number for a date. -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/- P02: "'Second World War slave labor victim' means any person taken from a concentration camp or ghetto
   or diverted from transportation to a concentration camp or from a ghetto to perform labor without pay
   for any period of time between 1929 and 1945, by the Nazi regime, its allies and sympathizers, or
   enterprises transacting business in any of the areas occupied by or under control of the Nazi regime
   or its allies and sympathizers." -/
def isSlaveLaborVictim (c : Case) : Bool :=
  c.takenFromCampOrGhetto && c.laborWithoutPay && c.laborBetween1929And1945
    && c.forcedByNaziRegimeOrEnterprise

/- P03: "'Second World War forced labor victim' means any person who was a member of the civilian
   population conquered by the Nazi regime, its allies or sympathizers, or prisoner-of-war of the Nazi
   regime, its allies or sympathizers, forced to perform labor without pay for any period of time between
   1929 and 1945, by the Nazi regime, ... or enterprises transacting business in any of the areas
   occupied by or under control of the Nazi regime or its allies and sympathizers." -/
def isForcedLaborVictim (c : Case) : Bool :=
  c.conqueredCivilianOrPow && c.laborWithoutPay && c.laborBetween1929And1945
    && c.forcedByNaziRegimeOrEnterprise

/-- Whether the plaintiff qualifies to bring an action under P06 (true = may bring), counting the definitions in P02/P03 and the forum in P07. Does not cover merits or the amount of compensation. -/
/- P06: "Any Second World War slave labor victim, or heir of a Second World War slave labor victim, Second
   World War forced labor victim, or heir of a Second World War forced labor victim, may bring an action
   to recover compensation ... from any entity or successor in interest thereof, for whom that labor was
   performed, either directly or through a subsidiary or affiliate."
   P07: "That action may be brought in a superior court of this state ..." (read as the forum). -/
def mayBringAction (c : Case) : Bool :=
  (c.plaintiff != Plaintiff.other) && (isSlaveLaborVictim c || isForcedLaborVictim c)
    && c.defendantIsBeneficiaryOrSuccessor && c.filedInCaliforniaSuperiorCourt

/-- Whether P08 forbids dismissing the action for failure to meet the statute of limitations (true = may not be dismissed on that ground; commenced on or before December 31, 2010).
Does not cover other grounds for dismissal. -/
/- P08: "Any action brought under this section shall not be dismissed for failure to comply with the
   applicable statute of limitation, if the action is commenced on or before December 31, 2010."
   Only an action that may be brought under this section; the date is inclusive. -/
def limitationsBarNotAvailable (c : Case) : Bool :=
  mayBringAction c && Nat.ble (dateKey c.commencedOn) 20101231

def okCase : Case :=
  { plaintiff := Plaintiff.victim, takenFromCampOrGhetto := true, laborWithoutPay := true,
    laborBetween1929And1945 := true, forcedByNaziRegimeOrEnterprise := true,
    defendantIsBeneficiaryOrSuccessor := true, filedInCaliforniaSuperiorCourt := true,
    commencedOn := { year := 2010, month := 12, day := 31 } }

#guard mayBringAction okCase == true
#guard mayBringAction { okCase with plaintiff := Plaintiff.heir } == true
#guard mayBringAction { okCase with plaintiff := Plaintiff.other } == false
#guard mayBringAction { okCase with takenFromCampOrGhetto := false } == false
#guard mayBringAction { okCase with takenFromCampOrGhetto := false, conqueredCivilianOrPow := true } == true
#guard mayBringAction { okCase with laborWithoutPay := false } == false
#guard mayBringAction { okCase with laborBetween1929And1945 := false } == false
#guard mayBringAction { okCase with forcedByNaziRegimeOrEnterprise := false } == false
#guard mayBringAction { okCase with defendantIsBeneficiaryOrSuccessor := false } == false
#guard mayBringAction { okCase with filedInCaliforniaSuperiorCourt := false } == false
#guard limitationsBarNotAvailable okCase == true
#guard limitationsBarNotAvailable { okCase with commencedOn := { year := 2011, month := 1, day := 1 } } == false
#guard limitationsBarNotAvailable { okCase with commencedOn := { year := 2010, month := 12, day := 30 } } == true
#guard limitationsBarNotAvailable { okCase with plaintiff := Plaintiff.other } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- slave labor victim (P02 P06 P07): slave labor victim suing beneficiary entity
#guard (mayBringAction {plaintiff := Plaintiff.victim, takenFromCampOrGhetto := true, laborWithoutPay := true, laborBetween1929And1945 := true, forcedByNaziRegimeOrEnterprise := true, defendantIsBeneficiaryOrSuccessor := true, filedInCaliforniaSuperiorCourt := true} == true)

-- heir of slave labor victim (P02 P06): heir may sue
#guard (mayBringAction {plaintiff := Plaintiff.heir, takenFromCampOrGhetto := true, laborWithoutPay := true, laborBetween1929And1945 := true, forcedByNaziRegimeOrEnterprise := true, defendantIsBeneficiaryOrSuccessor := true, filedInCaliforniaSuperiorCourt := true} == true)

-- other plaintiff (P06): only victim or heir
#guard (mayBringAction {plaintiff := Plaintiff.other, takenFromCampOrGhetto := true, laborWithoutPay := true, laborBetween1929And1945 := true, forcedByNaziRegimeOrEnterprise := true, defendantIsBeneficiaryOrSuccessor := true, filedInCaliforniaSuperiorCourt := true} == false)

-- forced labor victim (P03 P06): conquered civilian or POW
#guard (mayBringAction {plaintiff := Plaintiff.victim, conqueredCivilianOrPow := true, laborWithoutPay := true, laborBetween1929And1945 := true, forcedByNaziRegimeOrEnterprise := true, defendantIsBeneficiaryOrSuccessor := true, filedInCaliforniaSuperiorCourt := true} == true)

-- heir of forced labor victim (P03 P06): heir of forced labor victim
#guard (mayBringAction {plaintiff := Plaintiff.heir, conqueredCivilianOrPow := true, laborWithoutPay := true, laborBetween1929And1945 := true, forcedByNaziRegimeOrEnterprise := true, defendantIsBeneficiaryOrSuccessor := true, filedInCaliforniaSuperiorCourt := true} == true)

-- neither victim category (P02 P03 P06): not within either definition
#guard (mayBringAction {plaintiff := Plaintiff.victim, laborWithoutPay := true, laborBetween1929And1945 := true, forcedByNaziRegimeOrEnterprise := true, defendantIsBeneficiaryOrSuccessor := true, filedInCaliforniaSuperiorCourt := true} == false)

-- paid labor (P02 P06): labor must be without pay
#guard (mayBringAction {plaintiff := Plaintiff.victim, takenFromCampOrGhetto := true, laborWithoutPay := false, laborBetween1929And1945 := true, forcedByNaziRegimeOrEnterprise := true, defendantIsBeneficiaryOrSuccessor := true, filedInCaliforniaSuperiorCourt := true} == false)

-- outside period (P03 P06): must be between 1929 and 1945
#guard (mayBringAction {plaintiff := Plaintiff.victim, conqueredCivilianOrPow := true, laborWithoutPay := true, laborBetween1929And1945 := false, forcedByNaziRegimeOrEnterprise := true, defendantIsBeneficiaryOrSuccessor := true, filedInCaliforniaSuperiorCourt := true} == false)

-- not forced by regime (P02 P06): must be by Nazi regime, allies, or enterprises
#guard (mayBringAction {plaintiff := Plaintiff.victim, takenFromCampOrGhetto := true, laborWithoutPay := true, laborBetween1929And1945 := true, forcedByNaziRegimeOrEnterprise := false, defendantIsBeneficiaryOrSuccessor := true, filedInCaliforniaSuperiorCourt := true} == false)

-- wrong defendant (P06): defendant must be entity for whom labor performed or successor
#guard (mayBringAction {plaintiff := Plaintiff.victim, takenFromCampOrGhetto := true, laborWithoutPay := true, laborBetween1929And1945 := true, forcedByNaziRegimeOrEnterprise := true, defendantIsBeneficiaryOrSuccessor := false, filedInCaliforniaSuperiorCourt := true} == false)

-- filed 2010-12-31 (P08): on or before December 31, 2010
#guard (limitationsBarNotAvailable {plaintiff := Plaintiff.victim, takenFromCampOrGhetto := true, laborWithoutPay := true, laborBetween1929And1945 := true, forcedByNaziRegimeOrEnterprise := true, defendantIsBeneficiaryOrSuccessor := true, filedInCaliforniaSuperiorCourt := true, commencedOn := ⟨2010, 12, 31⟩} == true)

-- filed 2010-12-30 (P08): before deadline
#guard (limitationsBarNotAvailable {plaintiff := Plaintiff.victim, takenFromCampOrGhetto := true, laborWithoutPay := true, laborBetween1929And1945 := true, forcedByNaziRegimeOrEnterprise := true, defendantIsBeneficiaryOrSuccessor := true, filedInCaliforniaSuperiorCourt := true, commencedOn := ⟨2010, 12, 30⟩} == true)

-- filed 2011-01-01 (P08): after deadline
#guard (limitationsBarNotAvailable {plaintiff := Plaintiff.victim, takenFromCampOrGhetto := true, laborWithoutPay := true, laborBetween1929And1945 := true, forcedByNaziRegimeOrEnterprise := true, defendantIsBeneficiaryOrSuccessor := true, filedInCaliforniaSuperiorCourt := true, commencedOn := ⟨2011, 1, 1⟩} == false)

-- filed 2005 (P08): well before deadline
#guard (limitationsBarNotAvailable {plaintiff := Plaintiff.heir, conqueredCivilianOrPow := true, laborWithoutPay := true, laborBetween1929And1945 := true, forcedByNaziRegimeOrEnterprise := true, defendantIsBeneficiaryOrSuccessor := true, filedInCaliforniaSuperiorCourt := true, commencedOn := ⟨2005, 6, 15⟩} == true)

-- filed 2012 (P08): after deadline
#guard (limitationsBarNotAvailable {plaintiff := Plaintiff.heir, conqueredCivilianOrPow := true, laborWithoutPay := true, laborBetween1929And1945 := true, forcedByNaziRegimeOrEnterprise := true, defendantIsBeneficiaryOrSuccessor := true, filedInCaliforniaSuperiorCourt := true, commencedOn := ⟨2012, 3, 1⟩} == false)

-- filed 2010-11-30 (P08): before deadline
#guard (limitationsBarNotAvailable {plaintiff := Plaintiff.victim, takenFromCampOrGhetto := true, laborWithoutPay := true, laborBetween1929And1945 := true, forcedByNaziRegimeOrEnterprise := true, defendantIsBeneficiaryOrSuccessor := true, filedInCaliforniaSuperiorCourt := true, commencedOn := ⟨2010, 11, 30⟩} == true)

end CaliforniaLaw.CCP.S354_6
