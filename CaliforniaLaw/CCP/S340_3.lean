/-!
# Code of Civil Procedure § 340.3

Status: **passed**

## The law

Stats. 2015, Ch. 465, Sec. 1 (AB 538, 2015-16 session). In force from 2016-01-01.

**P01** (a) Unless a longer period is prescribed for a specific action, in any action for damages against a defendant based upon the defendant’s commission of a felony offense for which the defendant has been convicted, the time for commencement of the action shall be within one year after judgment is pronounced.

**P02** (b) (1) Notwithstanding subdivision (a), an action for damages against a defendant based upon the defendant’s commission of a felony offense for which the defendant has been convicted may be commenced within 10 years of the date on which the defendant is discharged from parole if the conviction was for any offense specified in paragraph (1), except voluntary manslaughter, (2), (3), (4), (5), (6), (7), (9), (16), (17), (20), (22), (25), (34), or (35) of subdivision (c) of Section 1192.7 of the Penal Code.

**P03** (2) No civil action may be commenced pursuant to paragraph (1) if any of the following applies:

**P04** (A) The defendant has received either a certificate of rehabilitation as provided in Chapter 3.5 (commencing with Section 4852.01) of Title 6 of Part 3 of the Penal Code or a pardon as provided in Chapter 1 (commencing with Section 4800) or Chapter 3 (commencing with Section
4850) of Title 6 of Part 3 of the Penal Code.

**P05** (B) Following a conviction for murder or attempted murder, the defendant has been paroled based in whole or in part upon evidence presented to the Board of Prison Terms that the defendant committed the crime because he or she was the victim of intimate partner battering.

**P06** (C) The defendant was convicted of murder or attempted murder in the second degree in a trial at which substantial evidence was presented that the person committed the crime because he or she was a victim of intimate partner battering.

**P07** (D) The defendant was unlawfully imprisoned or restrained but has been released from prison after successfully prosecuting a writ of habeas corpus pursuant to Chapter 1 (commencing with Section 1473) of Title 12 of Part 2 of the Penal Code.

**P08** (c) If the sentence or judgment is stayed, the time for the commencement of the action shall be tolled until the stay is lifted.

**P09** For purposes of this section, a judgment is not stayed if the judgment is appealed or the defendant is placed on probation.

**P10** (d) (1) Subdivision (b) shall apply to any action commenced before, on, or after the effective date of this section, including any action otherwise barred by a limitation of time in effect prior to the effective date of this section, thereby reviving those causes of action that had lapsed or expired under the law in effect prior to the effective date of this section.

**P11** (2) Paragraph (1) does not apply to either of the following:

**P12** (A) Any claim that has been litigated to finality on the
merits in any court of competent jurisdiction prior to January 1, 2003.

**P13** For purposes of this section, termination of a prior action on the basis of the statute of limitations does not constitute a claim that has been litigated to finality on the merits.

**P14** (B) Any written, compromised settlement agreement that has been entered into between a plaintiff and a defendant if the plaintiff was represented by an attorney who was admitted to practice law in this state at the time of the settlement, and the plaintiff signed the agreement.

**P15** (e) Any restitution paid by the defendant to the victim shall be credited against any judgment, award, or settlement obtained pursuant to this section.

**P16** Any judgment, award, or settlement obtained pursuant to an action under this section shall be subject to the provisions of Section 13963 of the Government Code.
-/

/-!
## Choices made where the text is open

- Stay (c): I read "tolled until the stay is lifted" as the one year starting afresh on the lift date; an alternative is that only the remaining time resumes. Please confirm.
- Does "within one year after judgment" include the same calendar date one year later? I allowed it (last day = anniversary).
- If the defendant has not yet been discharged from parole, is the 10-year path available? I treated it as unavailable (header gives none); arguably the action is already within 10 years.
- Do the (d)(2) exceptions (pre-2003 final litigation; signed attorney-represented settlement) block the 10-year path for all claims, or only for claims that had lapsed before 2016? I applied them to all; lapsedBeforeEffectiveDate is therefore unused.
- Does the 10-year rule also need the defendant to be on or past parole at the time? Not modelled.
- Feb 29 anniversaries are not adjusted.
- Header facts possibly missing: whether the defendant was ever on parole at all (distinct from not yet discharged), and the Gov Code 13963 amount (P16 not modelled).
- Specified offense but defendant not yet discharged from parole: whether an action "within 10 years of" discharge may be commenced before discharge.
- Claim litigated to finality before 2003, or settled with a CA attorney and signed, that had not lapsed before the effective date: whether P11 bars subdivision (b) entirely or only the revival.
- Restitution larger than the award (credit capped at award or not), and restitution with no award.
- A stay that began after judgment was pronounced (no fact records when it began), so how much of the year had already run.
-/

/-!
## Points a checker marked as unclear or missing

- if the defendant has not yet been discharged from parole (paroleDischargeDate = none), the 10-year route is treated as unavailable. But when a discharge date is given, commencing before that date counts as timely. Whether 'within 10 years of the date on which the defendant is discharged' allows suing before discharge is ambiguous.
- P08 tolling is modeled as the full one year running from the day the stay is lifted, regardless of when the stay began. 'Tolled until the stay is lifted' could also be read as pausing a clock that had already started at judgment.
- the (d)(2) exceptions block the 10-year route even for claims that never lapsed. P11 removes these claims from (d)(1), which itself covers every action whenever commenced, so this is a fair reading.
- addYears does not adjust Feb 29. A judgment on 2020-02-29 gives a deadline of 2021-02-29, which compares as falling after 2021-02-28 and before 2021-03-01.
- P16 (Gov. Code 13963) is not modeled.
-/

namespace CaliforniaLaw.CCP.S340_3

/-- A calendar date. -/
structure Date where
  year : Nat := 0
  month : Nat := 0
  day : Nat := 0
  deriving DecidableEq, Repr

/-- Facts about one civil action for damages against a defendant convicted of a felony. Money in cents. -/
structure Case where
  /-- True if the action is for damages based on the defendant's commission of a felony offense of which the defendant was convicted (P01). -/
  felonyConviction : Bool := false
  /-- Date judgment was pronounced (P01). -/
  judgmentDate : Date := {}
  /-- True if the sentence or judgment was stayed (P08). Appeal or probation does not count as a stay (P09). -/
  judgmentStayed : Bool := false
  /-- Date the stay was lifted; none if not yet lifted (P08). -/
  stayLiftedDate : Option Date := none
  /-- Last day of a longer limitation period prescribed for a specific action, if any (P01). -/
  otherLongerPeriodEnd : Option Date := none
  /-- True if the conviction was for an offense specified in the listed paragraphs of Section 1192.7(c) of the Penal Code (voluntary manslaughter excepted from paragraph (1)) (P02). One yes/no from that section. -/
  specifiedOffense : Bool := false
  /-- Date the defendant was discharged from parole; none if not yet discharged (P02). -/
  paroleDischargeDate : Option Date := none
  /-- True if the defendant received a certificate of rehabilitation (P04). -/
  certificateOfRehabilitation : Bool := false
  /-- True if the defendant received a pardon (P04). -/
  pardon : Bool := false
  /-- True if, after a murder or attempted murder conviction, the defendant was paroled based at least partly on evidence to the Board of Prison Terms of intimate partner battering as the reason for the crime (P05). -/
  paroledOnBatteringEvidence : Bool := false
  /-- True if convicted of second degree murder or attempted murder at a trial with substantial evidence that the crime was committed because of being a victim of intimate partner battering (P06). -/
  secondDegreeBatteringTrial : Bool := false
  /-- True if the defendant was unlawfully imprisoned or restrained and released after successfully prosecuting a habeas corpus writ (P07). -/
  releasedAfterHabeas : Bool := false
  /-- Date the action was or will be commenced (P01, P02). -/
  actionCommencedDate : Date := {}
  /-- True if the claim was litigated to finality on the merits in a court of competent jurisdiction before January 1, 2003. Termination on limitations grounds does not count (P12, P13). -/
  litigatedToFinalityBefore2003 : Bool := false
  /-- True if there is a written compromise settlement agreement between plaintiff and defendant (P14). -/
  writtenSettlementAgreement : Bool := false
  /-- True if the plaintiff was represented by an attorney admitted to practice in California at the time of settlement (P14). -/
  plaintiffRepresentedByCaAttorney : Bool := false
  /-- True if the plaintiff signed the settlement agreement (P14). -/
  plaintiffSignedSettlement : Bool := false
  /-- True if the claim had already lapsed under the law in effect before 2016-01-01 (P10). -/
  lapsedBeforeEffectiveDate : Bool := false
  /-- Cents of restitution the defendant paid to the victim (P15). -/
  restitutionPaidCents : Nat := 0
  /-- Cents of any judgment, award or settlement obtained in the action (P15). -/
  awardCents : Nat := 0
  deriving DecidableEq, Repr

/-- a is on or before b. -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year) ||
    (decide (a.year = b.year) &&
      (decide (a.month < b.month) || (decide (a.month = b.month) && decide (a.day ≤ b.day))))

/-- Same date, n years later (Feb 29 is not adjusted; comparison is by year/month/day order). -/
def addYears (d : Date) (n : Nat) : Date := { d with year := d.year + n }

/-- (a) "the time for commencement of the action shall be within one year after judgment is pronounced."
    (c) "If the sentence or judgment is stayed, the time ... shall be tolled until the stay is lifted."
    (P09) appeal or probation is not a stay: the header's judgmentStayed already excludes them.
    Reading: when stayed, the one year runs from the date the stay is lifted; while the stay is
    not lifted, the time has not run. "Unless a longer period is prescribed": otherLongerPeriodEnd. -/
def baseTimely (c : Case) : Bool :=
  let oneYear :=
    match (if c.judgmentStayed then c.stayLiftedDate else some c.judgmentDate) with
    | none => true
    | some d => dateLe c.actionCommencedDate (addYears d 1)
  let longer :=
    match c.otherLongerPeriodEnd with
    | none => false
    | some e => dateLe c.actionCommencedDate e
  oneYear || longer

/-- (b)(2) "No civil action may be commenced pursuant to paragraph (1) if any of the following applies":
    (A) certificate of rehabilitation or pardon; (B) paroled on battering evidence; (C) second degree
    battering trial; (D) released after habeas. Any one of them excludes (an "or" list). -/
def tenYearExcluded (c : Case) : Bool :=
  c.certificateOfRehabilitation || c.pardon || c.paroledOnBatteringEvidence ||
    c.secondDegreeBatteringTrial || c.releasedAfterHabeas

/-- (d)(2) "Paragraph (1) does not apply to ... (A) Any claim that has been litigated to finality on the
    merits ... prior to January 1, 2003. ... (B) Any written, compromised settlement agreement ... if the
    plaintiff was represented by an attorney admitted ... and the plaintiff signed the agreement."
    (B) needs agreement AND attorney AND signature. Plainest reading: these block the 10-year path
    whether or not the claim had lapsed (see the open points above). -/
def revivalBlocked (c : Case) : Bool :=
  c.litigatedToFinalityBefore2003 ||
    (c.writtenSettlementAgreement && c.plaintiffRepresentedByCaAttorney && c.plaintiffSignedSettlement)

/-- (b)(1) "may be commenced within 10 years of the date on which the defendant is discharged from parole
    if the conviction was for any offense specified" in the listed paragraphs. If not yet discharged,
    the 10-year path is treated as unavailable (see the open points above). -/
def tenYearTimely (c : Case) : Bool :=
  c.specifiedOffense && !tenYearExcluded c && !revivalBlocked c &&
    match c.paroleDischargeDate with
    | none => false
    | some d => dateLe c.actionCommencedDate (addYears d 10)

/-- (a) one-year rule (with stay tolling and longer periods), or (b) ten-year rule; both need a felony conviction.
    (d)(1) applies (b) to old actions too, so no extra lapse test is needed. -/
def actionTimely (c : Case) : Bool :=
  c.felonyConviction && (baseTimely c || tenYearTimely c)

/-- (e) "Any restitution paid by the defendant to the victim shall be credited against any judgment, award,
    or settlement". The credit cannot exceed the award. -/
def restitutionCreditCents (c : Case) : Nat :=
  if c.restitutionPaidCents < c.awardCents then c.restitutionPaidCents else c.awardCents

-- Tests
-- one year: exactly at the limit, one day over
#guard actionTimely { felonyConviction := true, judgmentDate := { year := 2020, month := 6, day := 15 }, actionCommencedDate := { year := 2021, month := 6, day := 15 } } == true
#guard actionTimely { felonyConviction := true, judgmentDate := { year := 2020, month := 6, day := 15 }, actionCommencedDate := { year := 2021, month := 6, day := 16 } } == false
#guard actionTimely { felonyConviction := true, judgmentDate := { year := 2020, month := 6, day := 15 }, actionCommencedDate := { year := 2021, month := 6, day := 14 } } == true
-- no felony conviction
#guard actionTimely { judgmentDate := { year := 2020, month := 6, day := 15 }, actionCommencedDate := { year := 2020, month := 7, day := 1 } } == false
-- stay: tolled until lifted, then one year
#guard actionTimely { felonyConviction := true, judgmentStayed := true, judgmentDate := { year := 2010, month := 1, day := 1 }, actionCommencedDate := { year := 2015, month := 1, day := 1 } } == true
#guard actionTimely { felonyConviction := true, judgmentStayed := true, stayLiftedDate := some { year := 2014, month := 1, day := 1 }, judgmentDate := { year := 2010, month := 1, day := 1 }, actionCommencedDate := { year := 2015, month := 1, day := 2 } } == false
-- ten year rule: at limit, one over, excluded by pardon
#guard actionTimely { felonyConviction := true, specifiedOffense := true, paroleDischargeDate := some { year := 2010, month := 3, day := 1 }, judgmentDate := { year := 1990, month := 1, day := 1 }, actionCommencedDate := { year := 2020, month := 3, day := 1 } } == true
#guard actionTimely { felonyConviction := true, specifiedOffense := true, paroleDischargeDate := some { year := 2010, month := 3, day := 1 }, judgmentDate := { year := 1990, month := 1, day := 1 }, actionCommencedDate := { year := 2020, month := 3, day := 2 } } == false
#guard actionTimely { felonyConviction := true, specifiedOffense := true, pardon := true, paroleDischargeDate := some { year := 2010, month := 3, day := 1 }, judgmentDate := { year := 1990, month := 1, day := 1 }, actionCommencedDate := { year := 2015, month := 3, day := 1 } } == false
-- settlement exception needs all three
#guard actionTimely { felonyConviction := true, specifiedOffense := true, writtenSettlementAgreement := true, plaintiffRepresentedByCaAttorney := true, plaintiffSignedSettlement := false, paroleDischargeDate := some { year := 2010, month := 3, day := 1 }, judgmentDate := { year := 1990, month := 1, day := 1 }, actionCommencedDate := { year := 2015, month := 3, day := 1 } } == true
#guard actionTimely { felonyConviction := true, specifiedOffense := true, litigatedToFinalityBefore2003 := true, paroleDischargeDate := some { year := 2010, month := 3, day := 1 }, judgmentDate := { year := 1990, month := 1, day := 1 }, actionCommencedDate := { year := 2015, month := 3, day := 1 } } == false
-- restitution credit
#guard restitutionCreditCents { restitutionPaidCents := 500, awardCents := 1000 } == 500
#guard restitutionCreditCents { restitutionPaidCents := 1000, awardCents := 1000 } == 1000
#guard restitutionCreditCents { restitutionPaidCents := 1500, awardCents := 1000 } == 1000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one year exactly after judgment (P01): within one year after judgment
#guard (actionTimely {felonyConviction := true, judgmentDate := ⟨2020, 3, 15⟩, actionCommencedDate := ⟨2021, 3, 15⟩} == true)

-- one year and one day after judgment (P01): beyond one year, no other rule applies
#guard (actionTimely {felonyConviction := true, judgmentDate := ⟨2020, 3, 15⟩, actionCommencedDate := ⟨2021, 3, 16⟩} == false)

-- not a felony-conviction action (P01): section applies only to actions based on felony conviction
#guard (actionTimely {felonyConviction := false, judgmentDate := ⟨2020, 3, 15⟩, actionCommencedDate := ⟨2020, 6, 1⟩} == false)

-- stay never lifted (P08): time tolled until stay is lifted
#guard (actionTimely {felonyConviction := true, judgmentDate := ⟨2020, 3, 15⟩, judgmentStayed := true, stayLiftedDate := none, actionCommencedDate := ⟨2024, 1, 1⟩} == true)

-- stay lifted, more than a year later (P08): more than one year after even the lifting of the stay
#guard (actionTimely {felonyConviction := true, judgmentDate := ⟨2020, 3, 15⟩, judgmentStayed := true, stayLiftedDate := some ⟨2021, 1, 1⟩, actionCommencedDate := ⟨2022, 6, 1⟩} == false)

-- stay lifted, within a year of lifting (P08): judgment stayed from pronouncement; year runs from lifting
#guard (actionTimely {felonyConviction := true, judgmentDate := ⟨2020, 3, 15⟩, judgmentStayed := true, stayLiftedDate := some ⟨2022, 6, 1⟩, actionCommencedDate := ⟨2022, 12, 1⟩} == true)

-- longer period, last day (P01): unless a longer period is prescribed
#guard (actionTimely {felonyConviction := true, judgmentDate := ⟨2020, 3, 15⟩, otherLongerPeriodEnd := some ⟨2025, 1, 1⟩, actionCommencedDate := ⟨2025, 1, 1⟩} == true)

-- longer period, day after (P01): past the longer period and the one year
#guard (actionTimely {felonyConviction := true, judgmentDate := ⟨2020, 3, 15⟩, otherLongerPeriodEnd := some ⟨2025, 1, 1⟩, actionCommencedDate := ⟨2025, 1, 2⟩} == false)

-- 10 years exactly after parole discharge (P02): within 10 years of parole discharge
#guard (actionTimely {felonyConviction := true, judgmentDate := ⟨2010, 1, 1⟩, specifiedOffense := true, paroleDischargeDate := some ⟨2018, 5, 1⟩, actionCommencedDate := ⟨2028, 5, 1⟩} == true)

-- 10 years and a day after parole discharge (P02): beyond 10 years
#guard (actionTimely {felonyConviction := true, judgmentDate := ⟨2010, 1, 1⟩, specifiedOffense := true, paroleDischargeDate := some ⟨2018, 5, 1⟩, actionCommencedDate := ⟨2028, 5, 2⟩} == false)

-- not a specified offense (P01 P02): 10-year rule needs a listed offense; one year has run
#guard (actionTimely {felonyConviction := true, judgmentDate := ⟨2010, 1, 1⟩, specifiedOffense := false, paroleDischargeDate := some ⟨2018, 5, 1⟩, actionCommencedDate := ⟨2020, 1, 1⟩} == false)

-- certificate of rehabilitation bars 10-year rule (P02 P04): P04 certificate of rehabilitation
#guard (actionTimely {felonyConviction := true, judgmentDate := ⟨2010, 1, 1⟩, specifiedOffense := true, paroleDischargeDate := some ⟨2018, 5, 1⟩, certificateOfRehabilitation := true, actionCommencedDate := ⟨2020, 1, 1⟩} == false)

-- pardon bars 10-year rule (P02 P04): P04 pardon
#guard (actionTimely {felonyConviction := true, judgmentDate := ⟨2010, 1, 1⟩, specifiedOffense := true, paroleDischargeDate := some ⟨2018, 5, 1⟩, pardon := true, actionCommencedDate := ⟨2020, 1, 1⟩} == false)

-- paroled on battering evidence (P02 P05): P05 exclusion
#guard (actionTimely {felonyConviction := true, judgmentDate := ⟨2010, 1, 1⟩, specifiedOffense := true, paroleDischargeDate := some ⟨2018, 5, 1⟩, paroledOnBatteringEvidence := true, actionCommencedDate := ⟨2020, 1, 1⟩} == false)

-- second degree battering trial (P02 P06): P06 exclusion
#guard (actionTimely {felonyConviction := true, judgmentDate := ⟨2010, 1, 1⟩, specifiedOffense := true, paroleDischargeDate := some ⟨2018, 5, 1⟩, secondDegreeBatteringTrial := true, actionCommencedDate := ⟨2020, 1, 1⟩} == false)

-- released after habeas (P02 P07): P07 exclusion
#guard (actionTimely {felonyConviction := true, judgmentDate := ⟨2010, 1, 1⟩, specifiedOffense := true, paroleDischargeDate := some ⟨2018, 5, 1⟩, releasedAfterHabeas := true, actionCommencedDate := ⟨2020, 1, 1⟩} == false)

-- pardon does not bar one-year rule (P01 P03 P04): exclusions only bar actions under paragraph (1) of (b)
#guard (actionTimely {felonyConviction := true, judgmentDate := ⟨2020, 3, 15⟩, pardon := true, actionCommencedDate := ⟨2020, 12, 1⟩} == true)

-- lapsed claim revived (P02 P10): subdivision (b) revives lapsed claims
#guard (actionTimely {felonyConviction := true, judgmentDate := ⟨2010, 1, 1⟩, specifiedOffense := true, paroleDischargeDate := some ⟨2018, 5, 1⟩, lapsedBeforeEffectiveDate := true, actionCommencedDate := ⟨2020, 1, 1⟩} == true)

-- lapsed claim litigated to finality before 2003 (P10 P11 P12): revival does not apply
#guard (actionTimely {felonyConviction := true, judgmentDate := ⟨2010, 1, 1⟩, specifiedOffense := true, paroleDischargeDate := some ⟨2018, 5, 1⟩, lapsedBeforeEffectiveDate := true, litigatedToFinalityBefore2003 := true, actionCommencedDate := ⟨2020, 1, 1⟩} == false)

-- lapsed claim with attorney-represented signed settlement (P10 P11 P14): revival does not apply to such settlements
#guard (actionTimely {felonyConviction := true, judgmentDate := ⟨2010, 1, 1⟩, specifiedOffense := true, paroleDischargeDate := some ⟨2018, 5, 1⟩, lapsedBeforeEffectiveDate := true, writtenSettlementAgreement := true, plaintiffRepresentedByCaAttorney := true, plaintiffSignedSettlement := true, actionCommencedDate := ⟨2020, 1, 1⟩} == false)

-- lapsed claim, settlement without CA attorney (P10 P14): P14 needs a California attorney
#guard (actionTimely {felonyConviction := true, judgmentDate := ⟨2010, 1, 1⟩, specifiedOffense := true, paroleDischargeDate := some ⟨2018, 5, 1⟩, lapsedBeforeEffectiveDate := true, writtenSettlementAgreement := true, plaintiffRepresentedByCaAttorney := false, plaintiffSignedSettlement := true, actionCommencedDate := ⟨2020, 1, 1⟩} == true)

-- restitution less than award (P15): restitution credited against award
#guard (restitutionCreditCents {restitutionPaidCents := 3000, awardCents := 10000} == 3000)

-- restitution equals award (P15): full restitution credited
#guard (restitutionCreditCents {restitutionPaidCents := 10000, awardCents := 10000} == 10000)

end CaliforniaLaw.CCP.S340_3
