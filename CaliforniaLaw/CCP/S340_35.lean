/-!
# Code of Civil Procedure § 340.35

Status: **passed**

## The law

Stats. 2004, Ch. 741, Sec. 1 (SB 1678, 2003-04 session). In force from 2005-01-01.

**P01** (a) This section shall apply if both of the following conditions are met:

**P02** (1) A complaint, information, or indictment was filed in a criminal case initiated pursuant to subdivision (f), (g), or (h) of Section 803 of the Penal Code.

**P03** (2) The case was dismissed or overturned pursuant to the United States Supreme Court’s decision in Stogner v.

**P04** California (2003) 156 L.Ed.2d 544.

**P05** (b) Unless a longer period is prescribed for a specific action, any action for damages against an individual for committing an act of childhood sexual abuse shall be commenced before January 1, 2006.

**P06** (c) This section shall apply to any action commenced before, on, or after the effective date of this section, including any action otherwise barred by a limitation of time in effect prior to the effective date of this section, thereby reviving those causes of action that had lapsed or expired under the law in effect prior to the effective date of this section.

**P07** (d) This section shall not apply to any of the following:

**P08** (1) Any claim against a person or entity other than the individual against whom a complaint, information, or indictment was filed as described in
paragraph (1) of subdivision (a).

**P09** (2) Any claim that has been litigated to finality on the merits in any court of competent jurisdiction prior to the effective date of this section.

**P10** For purposes of this section, termination of a prior action on the basis of the statute of limitations does not constitute a claim that has been “litigated to finality on the merits.”

**P11** (3) Any written, compromised settlement agreement that has been entered into between a plaintiff and a defendant, if the plaintiff was represented by an attorney who was admitted to practice law in this state at the time of the settlement, and the plaintiff signed the agreement.

**P12** (e) Any restitution paid by the defendant to the victim shall be credited against any judgment, award, or settlement obtained pursuant to this section.

**P13** Any judgment, award, or
settlement obtained pursuant to an action under this section shall be subject to Section 13966.01 of the Government Code.
-/

/-!
## Choices made where the text is open

- net_recovery_cents is not gated on action_allowed; it only subtracts restitution from the recovery. Please confirm.
- P05: an action commenced on or after 2006-01-01 is allowed only if the header fact longerPeriodAllowsAction is true. The reading of "Unless a longer period is prescribed for a specific action" is left to that fact.
- (d)(3) settlement exemption is one combined header fact (written, compromised, signed, attorney admitted in California); a settlement missing any of these is treated as not exempt.
- P10: termination of a prior action on limitations grounds does not count as litigated on the merits; this is assumed to be already reflected in litigatedToFinalityOnMerits.
- P01/P02: header has one fact for the case being under 803(f), (g), or (h); no separate check of which subdivision.
- Whether restitution is credited (net_recovery_cents) when the section does not apply to the case; the answers only test cases where (a) is met.
- Whether the (d)(3) settlement exclusion bars the whole action or only that settled claim, and whether it requires the settlement to predate the section.
-/

/-!
## Points a checker marked as unclear or missing

- The P11 settlement exclusion is a single Bool that already folds in 'represented by a California-admitted attorney at the time' and 'plaintiff signed'. Likewise, P10 (termination on statute-of-limitations grounds is not 'litigated to finality') lives only in the field's documentation. The facts cannot express the parts separately, so the code depends on the caller combining them correctly.
- Gov. Code 13966.01 (P13) is not modeled.
-/

namespace CaliforniaLaw.CCP.S340_35

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2005. -/
  year : Nat := 2005
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a childhood sexual abuse damages action (CCP 340.35). -/
structure Case where
  /-- A complaint, information, or indictment was filed in a criminal case initiated under Penal Code 803(f), (g), or (h) (P02). -/
  criminalCaseUnder803 : Bool := false
  /-- That criminal case was dismissed or overturned under Stogner v. California (2003) (P03-P04). -/
  dismissedUnderStogner : Bool := false
  /-- The damages action is against the same individual against whom the complaint, information, or indictment was filed; false if against another person or entity (P08). -/
  defendantIsChargedIndividual : Bool := false
  /-- The date the damages action was commenced (P05-P06). -/
  actionCommenced : Date := {}
  /-- A longer limitations period is prescribed for this specific action and the action is timely under it (P05). -/
  longerPeriodAllowsAction : Bool := false
  /-- The claim was litigated to finality on the merits in a court before the effective date (2005-01-01). Termination on statute-of-limitations grounds does not count (P09-P10). -/
  litigatedToFinalityOnMerits : Bool := false
  /-- There is a written, compromised settlement agreement between plaintiff and defendant, signed by the plaintiff, who was represented by an attorney admitted in California at the time (P11). -/
  writtenSettlementWithAttorney : Bool := false
  /-- Judgment, award, or settlement obtained in the action, in cents (P12). -/
  recoveryCents : Nat := 0
  /-- Restitution the defendant paid to the victim, in cents (P12). -/
  restitutionPaidCents : Nat := 0
  deriving DecidableEq, Repr

/- Helper. "shall be commenced before January 1, 2006": a date is before that day exactly when its year is under 2006. -/
def commencedBefore2006 (d : Date) : Bool := decide (d.year < 2006)

/-- 1 if this section applies and the action may proceed (revived if previously lapsed) because it was commenced before January 1, 2006 or a longer period permits it; 0 otherwise (P01-P11).
Does NOT cover the merits of the claim. -/
/- "(a) This section shall apply if both of the following conditions are met: (1) A complaint, information, or indictment was filed in a criminal case initiated pursuant to subdivision (f), (g), or (h) of Section 803 ... (2) The case was dismissed or overturned pursuant to ... Stogner"
   "(b) Unless a longer period is prescribed for a specific action, any action for damages against an individual for committing an act of childhood sexual abuse shall be commenced before January 1, 2006."
   "(c) ... thereby reviving those causes of action that had lapsed or expired" (so no earlier bar is consulted)
   "(d) This section shall not apply to ... (1) Any claim against a person or entity other than the individual against whom a complaint ... was filed ... (2) Any claim that has been litigated to finality on the merits ... (3) Any written, compromised settlement agreement ..." -/
def action_allowed (c : Case) : Nat :=
  if c.criminalCaseUnder803 ∧ c.dismissedUnderStogner
      ∧ c.defendantIsChargedIndividual
      ∧ ¬ c.litigatedToFinalityOnMerits
      ∧ ¬ c.writtenSettlementWithAttorney
      ∧ (commencedBefore2006 c.actionCommenced ∨ c.longerPeriodAllowsAction)
  then 1 else 0

/-- Cents of the judgment, award, or settlement remaining after crediting restitution already paid by the defendant; never below 0 (P12).
Does NOT cover the Government Code 13966.01 rules. -/
/- "(e) Any restitution paid by the defendant to the victim shall be credited against any judgment, award, or settlement obtained pursuant to this section." -/
def net_recovery_cents (c : Case) : Nat :=
  c.recoveryCents - c.restitutionPaidCents

/- Test helper: a case where everything but the date is satisfied. -/
def okCase : Case :=
  { criminalCaseUnder803 := true, dismissedUnderStogner := true,
    defendantIsChargedIndividual := true,
    actionCommenced := { year := 2005, month := 12, day := 31 } }

#guard action_allowed ({} : Case) = 0
#guard action_allowed okCase = 1
#guard action_allowed { okCase with actionCommenced := { year := 2006, month := 1, day := 1 } } = 0
#guard action_allowed { okCase with actionCommenced := { year := 2006, month := 1, day := 1 }, longerPeriodAllowsAction := true } = 1
#guard action_allowed { okCase with actionCommenced := { year := 2004, month := 6, day := 1 } } = 1
#guard action_allowed { okCase with criminalCaseUnder803 := false } = 0
#guard action_allowed { okCase with dismissedUnderStogner := false } = 0
#guard action_allowed { okCase with defendantIsChargedIndividual := false } = 0
#guard action_allowed { okCase with litigatedToFinalityOnMerits := true } = 0
#guard action_allowed { okCase with writtenSettlementWithAttorney := true } = 0
#guard net_recovery_cents ({ recoveryCents := 1000, restitutionPaidCents := 400 } : Case) = 600
#guard net_recovery_cents ({ recoveryCents := 1000, restitutionPaidCents := 1000 } : Case) = 0
#guard net_recovery_cents ({ recoveryCents := 400, restitutionPaidCents := 1000 } : Case) = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions, mid 2005 (P01 P02 P03 P05): section applies, commenced before 2006-01-01
#guard (action_allowed {criminalCaseUnder803 := true, dismissedUnderStogner := true, defendantIsChargedIndividual := true, actionCommenced := {year := 2005, month := 6, day := 1}} == 1)

-- last day 2005-12-31 (P05): before January 1, 2006
#guard (action_allowed {criminalCaseUnder803 := true, dismissedUnderStogner := true, defendantIsChargedIndividual := true, actionCommenced := {year := 2005, month := 12, day := 31}} == 1)

-- on 2006-01-01 (P05): not before January 1, 2006
#guard (action_allowed {criminalCaseUnder803 := true, dismissedUnderStogner := true, defendantIsChargedIndividual := true, actionCommenced := {year := 2006, month := 1, day := 1}} == 0)

-- on 2006-01-02 (P05): after deadline
#guard (action_allowed {criminalCaseUnder803 := true, dismissedUnderStogner := true, defendantIsChargedIndividual := true, actionCommenced := {year := 2006, month := 1, day := 2}} == 0)

-- late but longer period (P05): unless a longer period is prescribed
#guard (action_allowed {criminalCaseUnder803 := true, dismissedUnderStogner := true, defendantIsChargedIndividual := true, actionCommenced := {year := 2007, month := 3, day := 1}, longerPeriodAllowsAction := true} == 1)

-- commenced before effective date (P06): applies to actions commenced before effective date
#guard (action_allowed {criminalCaseUnder803 := true, dismissedUnderStogner := true, defendantIsChargedIndividual := true, actionCommenced := {year := 2004, month := 3, day := 1}} == 1)

-- no 803 criminal case (P01 P02): condition (a)(1) not met
#guard (action_allowed {dismissedUnderStogner := true, defendantIsChargedIndividual := true, actionCommenced := {year := 2005, month := 6, day := 1}} == 0)

-- not dismissed under Stogner (P01 P03): condition (a)(2) not met
#guard (action_allowed {criminalCaseUnder803 := true, defendantIsChargedIndividual := true, actionCommenced := {year := 2005, month := 6, day := 1}} == 0)

-- against other person (P08): claim against someone other than charged individual
#guard (action_allowed {criminalCaseUnder803 := true, dismissedUnderStogner := true, actionCommenced := {year := 2005, month := 6, day := 1}} == 0)

-- litigated to finality (P09): excluded by (d)(2)
#guard (action_allowed {criminalCaseUnder803 := true, dismissedUnderStogner := true, defendantIsChargedIndividual := true, actionCommenced := {year := 2005, month := 6, day := 1}, litigatedToFinalityOnMerits := true} == 0)

-- written settlement with attorney (P11): excluded by (d)(3)
#guard (action_allowed {criminalCaseUnder803 := true, dismissedUnderStogner := true, defendantIsChargedIndividual := true, actionCommenced := {year := 2005, month := 6, day := 1}, writtenSettlementWithAttorney := true} == 0)

-- other person even with longer period (P08): section does not apply to that claim
#guard (action_allowed {criminalCaseUnder803 := true, dismissedUnderStogner := true, actionCommenced := {year := 2005, month := 6, day := 1}, longerPeriodAllowsAction := true} == 0)

-- late and no longer period, 2010 (P05): after deadline
#guard (action_allowed {criminalCaseUnder803 := true, dismissedUnderStogner := true, defendantIsChargedIndividual := true, actionCommenced := {year := 2010, month := 1, day := 1}} == 0)

-- restitution credited (P12): 1,000,000 - 300,000
#guard (net_recovery_cents {criminalCaseUnder803 := true, dismissedUnderStogner := true, defendantIsChargedIndividual := true, recoveryCents := 1000000, restitutionPaidCents := 300000} == 700000)

-- no restitution (P12): nothing to credit
#guard (net_recovery_cents {criminalCaseUnder803 := true, dismissedUnderStogner := true, defendantIsChargedIndividual := true, recoveryCents := 500000} == 500000)

-- restitution equals recovery (P12): fully credited
#guard (net_recovery_cents {criminalCaseUnder803 := true, dismissedUnderStogner := true, defendantIsChargedIndividual := true, recoveryCents := 400000, restitutionPaidCents := 400000} == 0)

-- restitution exceeds recovery (P12): never below 0
#guard (net_recovery_cents {criminalCaseUnder803 := true, dismissedUnderStogner := true, defendantIsChargedIndividual := true, recoveryCents := 400000, restitutionPaidCents := 400001} == 0)

-- restitution one under recovery (P12): 400,000 - 399,999
#guard (net_recovery_cents {criminalCaseUnder803 := true, dismissedUnderStogner := true, defendantIsChargedIndividual := true, recoveryCents := 400000, restitutionPaidCents := 399999} == 1)

end CaliforniaLaw.CCP.S340_35
