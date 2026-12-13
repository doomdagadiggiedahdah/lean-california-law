/-!
# Business and Professions Code § 17593

Status: **passed**

## The law

Stats. 2004, Ch. 183, Sec. 17 (AB 3082, 2003-04 session). In force from 2005-01-01.

**P01** (a) The Attorney General, a district attorney, or a city attorney may bring a civil action in any court of competent jurisdiction against a telephone solicitor to enforce the article and to obtain any one or more of the following remedies:

**P02** (1) An order to enjoin the violation.

**P03** (2) A civil penalty of up to the penalty amount that the Federal Trade Commission may seek pursuant to subparagraph (A) of paragraph (1)
of subsection (m) of Section 45 of Title 15 of the United States Code as specified in Section 1.98 of Title 16 of the Code of Federal Regulations.

**P04** (3) Any other relief that the court deems proper.

**P05** (b) Any person who has received a telephone solicitation that is prohibited by Section 17592, or whose telephone number was used in violation of Section 17591, may bring a civil action in small claims court for an injunction or order to prevent further violations.

**P06** If a person obtains an injunction or order under this subdivision and service of the injunction or order is properly effected, a person who thereafter receives further solicitations in violation of the injunction or order within 30 days after service of the initial injunction or order, may file a subsequent action in small claims court seeking enforcement of the injunction or order and a civil penalty to be awarded to the
person in an amount up to one thousand dollars ($1,000).

**P07** For purposes of this subdivision, a person’s claims may not be aggregated to establish jurisdiction in a court other than small claims court.

**P08** For purposes of this subdivision, a defendant is not required to personally appear, but may appear by affidavit or by written instrument.

**P09** (c) The rights, remedies, and penalties established by this article are in addition to the rights, remedies, or penalties established under other laws.

**P10** (d) It shall be an affirmative defense to any action brought under this article that the violation was accidental and in violation of the telephone solicitor’s policies and procedures and telemarketer instruction and training.
-/

/-!
## Choices made where the text is open

- P10 reads "accidental and in violation of the ... policies and procedures and telemarketer instruction and training". I required all three (accidental, against policies, against training). It could mean "policies and procedures" and "instruction and training" are alternatives.
- "Within 30 days after service": I count day 30 as inside and day 0 (same day) as inside. "Thereafter" might exclude day 0.
- Does the P10 defense apply to the small claims penalty action in (b)? It says "any action brought under this article", so I applied it.
- The penalty in P03 is "up to" the FTC amount; I return that amount as the maximum per violation. Is the cap per violation or in total?
- maxSmallClaimsPenaltyCents when the plaintiff is a public prosecutor but all P06 facts are present: the header's condition list does not mention the plaintiff kind.
- A violating solicitation received on day 0 (same day as service): whether that is "thereafter ... within 30 days after service".
-/

namespace CaliforniaLaw.BPC.S17593

/-- Who is suing. -/
inductive Plaintiff where
  /-- P01: Attorney General, a district attorney or a city attorney. -/
  | publicProsecutor
  /-- P05: a person who received a prohibited solicitation or whose number was used in violation of Section 17591. -/
  | privatePerson
  deriving DecidableEq, Repr

/-- Facts about a civil action under the article. -/
structure Case where
  /-- P01/P05: who is suing. -/
  plaintiff : Plaintiff := Plaintiff.publicProsecutor
  /-- P01: the defendant is a telephone solicitor (for public prosecutor suits). -/
  defendantIsTelephoneSolicitor : Bool := true
  /-- P03: the maximum per-violation civil penalty, in cents, that the FTC may seek under 15 USC 45(m)(1)(A) as specified in 16 CFR 1.98 (looked up elsewhere). -/
  ftcMaxPenaltyCents : Nat := 0
  /-- P06: the private plaintiff obtained an injunction or order under subdivision (b). -/
  obtainedInjunction : Bool := false
  /-- P06: service of that injunction or order was properly effected. -/
  serviceProperlyEffected : Bool := false
  /-- P06: for each further solicitation violating the injunction, the number of days after service of the initial injunction on which it was received. -/
  violatingSolicitationDaysAfterService : List Nat := []
  /-- P10: the violation was accidental. -/
  violationAccidental : Bool := false
  /-- P10: the violation was in violation of the solicitor's policies and procedures. -/
  violatedOwnPolicies : Bool := false
  /-- P10: the violation was in violation of telemarketer instruction and training. -/
  violatedTraining : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the affirmative defense.
"(d) It shall be an affirmative defense to any action brought under this article that the violation was
accidental and in violation of the telephone solicitor's policies and procedures and telemarketer instruction
and training." Read as all three together (see the open points above). -/
def defenseApplies (c : Case) : Bool :=
  c.violationAccidental && c.violatedOwnPolicies && c.violatedTraining

/-- Maximum civil penalty in cents available to a public prosecutor under P03; 0 if the defense in P10 applies, the defendant is not a telephone solicitor, or the plaintiff is not a public prosecutor. Does NOT cover injunctions or other relief. -/
-- "(a) The Attorney General, a district attorney, or a city attorney may bring a civil action ... against a
-- telephone solicitor ... (2) A civil penalty of up to the penalty amount that the Federal Trade Commission
-- may seek ..."
def maxProsecutorPenaltyCents (c : Case) : Nat :=
  if decide (c.plaintiff = Plaintiff.publicProsecutor) && c.defendantIsTelephoneSolicitor && !defenseApplies c
  then c.ftcMaxPenaltyCents else 0

/-- Maximum civil penalty in cents a private plaintiff may be awarded in a subsequent small claims enforcement action (P06): 100000 if the injunction was obtained, properly served, a violating solicitation came within 30 days after service, and no P10 defense; else 0. -/
-- "If a person obtains an injunction or order under this subdivision and service ... is properly effected, a
-- person who thereafter receives further solicitations in violation of the injunction or order within 30 days
-- after service ..., may file a subsequent action in small claims court ... a civil penalty ... up to one
-- thousand dollars ($1,000)." $1,000 = 100000 cents. Day 30 counts; day 31 does not.
def maxSmallClaimsPenaltyCents (c : Case) : Nat :=
  if decide (c.plaintiff = Plaintiff.privatePerson) && c.obtainedInjunction && c.serviceProperlyEffected &&
     c.violatingSolicitationDaysAfterService.any (fun d => decide (d ≤ 30)) && !defenseApplies c
  then 100000 else 0

def priv : Case :=
  { plaintiff := Plaintiff.privatePerson, obtainedInjunction := true, serviceProperlyEffected := true,
    violatingSolicitationDaysAfterService := [30] }

#guard maxProsecutorPenaltyCents { ftcMaxPenaltyCents := 5000000 } == 5000000
#guard maxProsecutorPenaltyCents { ftcMaxPenaltyCents := 5000000, defendantIsTelephoneSolicitor := false } == 0
#guard maxProsecutorPenaltyCents { ftcMaxPenaltyCents := 5000000, plaintiff := Plaintiff.privatePerson } == 0
#guard maxProsecutorPenaltyCents { ftcMaxPenaltyCents := 5000000, violationAccidental := true, violatedOwnPolicies := true, violatedTraining := true } == 0
#guard maxProsecutorPenaltyCents { ftcMaxPenaltyCents := 5000000, violationAccidental := true, violatedOwnPolicies := true } == 5000000
#guard maxSmallClaimsPenaltyCents priv == 100000
#guard maxSmallClaimsPenaltyCents { priv with violatingSolicitationDaysAfterService := [31] } == 0
#guard maxSmallClaimsPenaltyCents { priv with violatingSolicitationDaysAfterService := [45, 29] } == 100000
#guard maxSmallClaimsPenaltyCents { priv with violatingSolicitationDaysAfterService := [] } == 0
#guard maxSmallClaimsPenaltyCents { priv with serviceProperlyEffected := false } == 0
#guard maxSmallClaimsPenaltyCents { priv with obtainedInjunction := false } == 0
#guard maxSmallClaimsPenaltyCents { priv with violationAccidental := true, violatedOwnPolicies := true, violatedTraining := true } == 0
#guard maxSmallClaimsPenaltyCents { priv with plaintiff := Plaintiff.publicProsecutor } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- prosecutor gets FTC max (P01 P03): up to FTC amount
#guard (maxProsecutorPenaltyCents { plaintiff := Plaintiff.publicProsecutor, defendantIsTelephoneSolicitor := true, ftcMaxPenaltyCents := 5012000 } == 5012000)

-- prosecutor, defendant not solicitor (P01): action is against a telephone solicitor
#guard (maxProsecutorPenaltyCents { plaintiff := Plaintiff.publicProsecutor, defendantIsTelephoneSolicitor := false, ftcMaxPenaltyCents := 5012000 } == 0)

-- private plaintiff cannot get prosecutor penalty (P01 P05): only AG/DA/city attorney
#guard (maxProsecutorPenaltyCents { plaintiff := Plaintiff.privatePerson, ftcMaxPenaltyCents := 5012000 } == 0)

-- prosecutor, full defense (P10): affirmative defense
#guard (maxProsecutorPenaltyCents { ftcMaxPenaltyCents := 5012000, violationAccidental := true, violatedOwnPolicies := true, violatedTraining := true } == 0)

-- prosecutor, accidental only (P10): defense needs all elements
#guard (maxProsecutorPenaltyCents { ftcMaxPenaltyCents := 5012000, violationAccidental := true } == 5012000)

-- prosecutor, accidental and policies but not training (P10): defense needs training element
#guard (maxProsecutorPenaltyCents { ftcMaxPenaltyCents := 5012000, violationAccidental := true, violatedOwnPolicies := true, violatedTraining := false } == 5012000)

-- prosecutor, policies and training but not accidental (P10): defense needs accident
#guard (maxProsecutorPenaltyCents { ftcMaxPenaltyCents := 5012000, violationAccidental := false, violatedOwnPolicies := true, violatedTraining := true } == 5012000)

-- prosecutor, other FTC amount (P03): tracks FTC amount
#guard (maxProsecutorPenaltyCents { ftcMaxPenaltyCents := 4365400 } == 4365400)

-- small claims: day 30 (P06): within 30 days, up to $1,000
#guard (maxSmallClaimsPenaltyCents { plaintiff := Plaintiff.privatePerson, obtainedInjunction := true, serviceProperlyEffected := true, violatingSolicitationDaysAfterService := [30] } == 100000)

-- small claims: day 29 (P06): within 30 days
#guard (maxSmallClaimsPenaltyCents { plaintiff := Plaintiff.privatePerson, obtainedInjunction := true, serviceProperlyEffected := true, violatingSolicitationDaysAfterService := [29] } == 100000)

-- small claims: day 31 (P06): outside 30 days
#guard (maxSmallClaimsPenaltyCents { plaintiff := Plaintiff.privatePerson, obtainedInjunction := true, serviceProperlyEffected := true, violatingSolicitationDaysAfterService := [31] } == 0)

-- small claims: one inside, one outside (P06): a solicitation within 30 days
#guard (maxSmallClaimsPenaltyCents { plaintiff := Plaintiff.privatePerson, obtainedInjunction := true, serviceProperlyEffected := true, violatingSolicitationDaysAfterService := [45, 10] } == 100000)

-- small claims: no solicitations (P06): no further solicitation
#guard (maxSmallClaimsPenaltyCents { plaintiff := Plaintiff.privatePerson, obtainedInjunction := true, serviceProperlyEffected := true, violatingSolicitationDaysAfterService := [] } == 0)

-- small claims: not properly served (P06): service must be properly effected
#guard (maxSmallClaimsPenaltyCents { plaintiff := Plaintiff.privatePerson, obtainedInjunction := true, serviceProperlyEffected := false, violatingSolicitationDaysAfterService := [5] } == 0)

-- small claims: no injunction (P06): must have obtained injunction
#guard (maxSmallClaimsPenaltyCents { plaintiff := Plaintiff.privatePerson, obtainedInjunction := false, serviceProperlyEffected := true, violatingSolicitationDaysAfterService := [5] } == 0)

-- small claims: full defense (P06 P10): affirmative defense to any action under the article
#guard (maxSmallClaimsPenaltyCents { plaintiff := Plaintiff.privatePerson, obtainedInjunction := true, serviceProperlyEffected := true, violatingSolicitationDaysAfterService := [5], violationAccidental := true, violatedOwnPolicies := true, violatedTraining := true } == 0)

-- small claims: partial defense (P06 P10): defense requires all elements
#guard (maxSmallClaimsPenaltyCents { plaintiff := Plaintiff.privatePerson, obtainedInjunction := true, serviceProperlyEffected := true, violatingSolicitationDaysAfterService := [5], violationAccidental := true, violatedOwnPolicies := true } == 100000)

-- small claims: FTC amount irrelevant (P06): cap is $1,000
#guard (maxSmallClaimsPenaltyCents { plaintiff := Plaintiff.privatePerson, obtainedInjunction := true, serviceProperlyEffected := true, violatingSolicitationDaysAfterService := [1], ftcMaxPenaltyCents := 5012000 } == 100000)

end CaliforniaLaw.BPC.S17593
