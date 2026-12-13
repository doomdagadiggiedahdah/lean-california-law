/-!
# Code of Civil Procedure § 395

Status: **passed**

## The law

Stats. 2002, Ch. 806, Sec. 8 (AB 3027, 2001-02 session). In force from 2003-01-01.

**P01** (a) Except as otherwise provided by law and subject to the power of the court to transfer actions or proceedings as provided in this title, the superior court in the county where the defendants or some of them reside at the commencement of the action is the proper court for the trial of the action.

**P02** If the action is for injury to person or personal property or for death from wrongful act or negligence, the superior court in either the county where the injury occurs or the injury causing death occurs or the county where the defendants, or some
of them reside at the commencement of the action, is a proper court for the trial of the action.

**P03** In a proceeding for dissolution of marriage, the superior court in the county where either the petitioner or respondent has been a resident for three months next preceding the commencement of the proceeding is the proper court for the trial of the proceeding.

**P04** In a proceeding for nullity of marriage or legal separation of the parties, the superior court in the county where either the petitioner or the respondent resides at the commencement of the proceeding is the proper court for the trial of the proceeding.

**P05** In a proceeding to enforce an obligation of support under Section 3900 of the Family Code, the superior court in the county where the child resides is the proper court for the trial of the action.

**P06** In a proceeding to establish and enforce a foreign judgment or court order for the support of a minor child, the superior court in the county where the child resides is the proper court for the trial of the action.

**P07** Subject to subdivision (b), if a defendant has contracted to perform an obligation in a particular county, the superior court in the county where the obligation is to be performed, where the contract in fact was entered into, or where the defendant or any defendant resides at the commencement of the action is a proper court for the trial of an action founded on that obligation, and the county where the obligation is incurred is the county where it is to be performed, unless there is a special contract in writing to the contrary.

**P08** If none of the defendants reside in the state or if they reside in the state and the county where they reside is unknown to the plaintiff, the action may be tried in the superior court in any county that the plaintiff may designate in his or her complaint, and, if the defendant is about to depart from the state, the action may be tried in the superior court in any county where either of the parties reside or service is made.

**P09** If any person is improperly joined as a defendant or has
been made a defendant solely for the purpose of having the action tried in the superior court in the county where he or she resides, his or her residence shall not be considered in determining the proper place for the trial of the action.

**P10** (b) Subject to the power of the court to transfer actions or proceedings as provided in this title, in an action arising from an offer or provision of goods, services, loans or extensions of credit intended primarily for personal, family or household use, other than an obligation described in Section 1812.10 or Section 2984.4 of the Civil Code, or an action arising from a transaction consummated as a proximate result of either an unsolicited telephone call made by a seller engaged in the business of consummating transactions of that kind or a telephone call or electronic transmission made by the buyer or lessee in response to a solicitation by the seller, the superior court in the county where the buyer or
lessee in fact signed the contract, where the buyer or lessee resided at the time the contract was entered into, or where the buyer or lessee resides at the commencement of the action is the proper court for the trial of the action.

**P11** In the superior court designated in this subdivision as the proper court, the proper court location for trial of a case is the location where the court tries that type of case that is nearest or most accessible to where the buyer or lessee resides, where the buyer or lessee in fact signed the contract, where the buyer or lessee resided at the time the contract was entered into, or where the buyer or lessee resides at the commencement of the action.

**P12** Otherwise, any location of the superior court designated as the proper court in this subdivision is a proper court location for the trial.

**P13** The court may specify by local rule the nearest or most accessible court location where the court tries that type of case.

**P14** (c) Any
provision of an obligation described in subdivision (b) waiving that subdivision is void and unenforceable.
-/

/-!
## Choices made where the text is open

- When subdivision (b) applies (consumer or telephone/electronic transaction), do its counties replace all the subdivision (a) counties, or only add to them? I made (b) exclusive, because (a) begins "Except as otherwise provided by law" and (b) says "is the proper court".
- Does the Civil Code 1812.10 / 2984.4 exclusion limit only the first branch of (b) (goods, services, loans for personal use) or also the telephone branch? I applied it to the first branch only, as the text places it there.
- P08: does the departing-defendant clause ("if the defendant is about to depart from the state") need the first condition (no defendant resident in the state) too? I read it as standing alone. I also applied P08 only to general, injury and contract actions, not to the marriage or support proceedings.
- P07: "where the obligation is to be performed" is taken as the special written contract's county if there is one, otherwise the county where the obligation was incurred. The header's obligationPerformanceCounty is ignored.
- P03: "resident for three months" is read as 3 or more months.
- P01's "reside at the commencement" uses the header's county field, with improperly joined defendants ignored (P09).
- The header has no field for a waiver of subdivision (b) (P14), or for the court location within a county (P11-P13); say if one is needed.
- Whether the defendant's county of residence remains a proper court in actions where the section names "the proper court" elsewhere (dissolution, nullity, child support, subdivision (b) consumer actions).
- For an obligation excluded from (b) as a Civil Code 1812.10/2984.4 obligation, whether the buyer's signing county is still proper ("except as otherwise provided by law" may import those sections' own venue rules).
- Whether the Civil Code 1812.10/2984.4 exclusion also limits the telephone/electronic solicitation branch of subdivision (b).
- In a contract action, whether the county where the obligation was incurred is proper when a different performance county is also stated, and how a special written contract county interacts with it.
- Whether the "about to depart" clause of P08 applies independently of the none-reside/unknown condition.
- Whether a defendant with county "none" in the list triggers P08 by itself when the flag defendantsNotInStateOrUnknown is false.
-/

/-!
## Points a checker marked as unclear or missing

- The code ignores obligationPerformanceCounty even when an incurrence county X is set. It treats the deeming clause ('the county where the obligation is incurred is the county where it is to be performed, unless there is a special contract in writing to the contrary') as replacing the contractual performance county unless that county is in writing. So an oral promise to perform in Y makes only X proper (see the guard at line 136). That is a possible reading. The other reading is that P07's trigger, 'contracted to perform an obligation in a particular county', makes Y proper as well.
- The Civil Code 1812.10/2984.4 exclusion is applied only to the personal-use branch of subdivision (b), not the telephone/solicitation branch. Grammatically the exclusion follows the first branch, so this is a fair reading.
- The departing-defendant clause in P08 is applied on its own, without requiring that defendants be non-resident or their county unknown, and the P08 fallbacks apply only to general, injury and contract actions. These are fair readings.
- contract, performance county: Reading 1: P07 expressly makes 'the county where the obligation is to be performed' a proper court, and P is the performance county, so the claim is true. Reading 2: the closing clause deems the place of performance to be where the obligation is incurred unless a special written contract says otherwise. No such contract exists here and P is not shown to be where the obligation was incurred (E or D are more likely), so P does not qualify. Both readings are fair.
- audit 1 case 0: One reading: Y is the county where the defendant contracted to perform, so P07 makes it a proper court. The other reading: the deeming clause fixes the place of performance as the county where the obligation was incurred unless a special written contract says otherwise, and no such contract names Y, so Y is not a proper county. The words support either reading.
- defendantsNotInStateOrUnknown is a free flag. It is not derived from the defendant list (for example, every defendant with county = none, or every resident defendant improperly joined under P09), so inconsistent fact patterns are possible.
- If subdivision (b) applies but no buyer or lessee county is known, no county is proper. The code does not fall back to subdivision (a).
- P11-P13 (court location within the county) and P14 (a waiver clause is void) are not modelled. P14 changes no answer, because no waiver input exists.
-/

namespace CaliforniaLaw.CCP.S395

/-- Kind of action (P01-P07). -/
inductive ActionKind where
  /-- Ordinary action (P01). -/
  | general
  /-- Injury to person or personal property, or death from wrongful act or negligence (P02). -/
  | injuryOrDeath
  /-- Dissolution of marriage (P03). -/
  | dissolution
  /-- Nullity of marriage or legal separation (P04). -/
  | nullityOrSeparation
  /-- Enforcing a support obligation under Family Code 3900 (P05). -/
  | familyCodeSupport
  /-- Establishing and enforcing a foreign judgment or order for support of a minor child (P06). -/
  | foreignSupport
  /-- Action founded on an obligation the defendant contracted to perform in a particular county (P07). -/
  | contractObligation
  deriving DecidableEq, Repr

/-- A defendant (P01, P09). -/
structure Defendant where
  /-- County of residence at commencement of the action; none if not resident in the state or unknown to the plaintiff (P01, P08). -/
  county : Option String := none
  /-- Improperly joined, or made a defendant solely to fix the trial county; residence then is ignored (P09). -/
  improperlyJoined : Bool := false
  deriving DecidableEq, Repr

/-- Facts for deciding whether one county's superior court is a proper court for trial (P01-P14). -/
structure Case where
  /-- The county being tested as proper court for trial. -/
  candidate : String := ""
  /-- Kind of action (P01-P07). -/
  kind : ActionKind := ActionKind.general
  /-- The defendants (P01, P09). -/
  defendants : List Defendant := []
  /-- County where the injury occurred, or the injury causing death occurred (P02). -/
  injuryCounty : Option String := none
  /-- County where the petitioner is a resident (P03, P04). -/
  petitionerCounty : Option String := none
  /-- County where the respondent is a resident (P03, P04). -/
  respondentCounty : Option String := none
  /-- Months the petitioner has been resident in that county before commencement (P03). -/
  petitionerMonths : Nat := 0
  /-- Months the respondent has been resident in that county before commencement (P03). -/
  respondentMonths : Nat := 0
  /-- County where the child resides (P05, P06). -/
  childCounty : Option String := none
  /-- County where the contract obligation was actually incurred (P07). The section deems this the county of performance unless a special written contract says otherwise. -/
  obligationIncurredCounty : Option String := none
  /-- County where the contract says or expects the obligation is to be physically performed, regardless of where it was incurred (P07). -/
  obligationPerformanceCounty : Option String := none
  /-- County fixed for performance by a special written contract to the contrary; none if there is no such contract (P07). -/
  specialWrittenContractCounty : Option String := none
  /-- County where the contract was in fact entered into (P07). -/
  contractEnteredCounty : Option String := none
  /-- No defendant resides in the state, or their county is unknown to the plaintiff (P08). -/
  defendantsNotInStateOrUnknown : Bool := false
  /-- County the plaintiff designated in the complaint (P08). -/
  plaintiffDesignatedCounty : Option String := none
  /-- The defendant is about to depart from the state (P08). -/
  defendantAboutToDepart : Bool := false
  /-- Counties where either party resides or where service is made (P08). -/
  partyResidenceOrServiceCounties : List String := []
  /-- The action arises from an offer or provision of goods, services, loans or extensions of credit intended primarily for personal, family or household use (first branch of subdivision (b)) (P10). -/
  personalUseGoodsServicesCreditAction : Bool := false
  /-- The obligation is one described in Civil Code Section 1812.10 or 2984.4 (P10). The section attaches this exclusion textually to the first branch; whether it also limits the telephone branch is left to the rules. -/
  isCivilCode1812_10Or2984_4Obligation : Bool := false
  /-- The action arises from a transaction consummated as a proximate result of an unsolicited telephone call by a seller engaged in the business of such transactions, or a telephone call or electronic transmission by the buyer or lessee responding to a seller's solicitation (second branch of subdivision (b)) (P10). -/
  telephoneOrElectronicSolicitationAction : Bool := false
  /-- County where the buyer or lessee in fact signed the contract (P10). -/
  buyerSignedCounty : Option String := none
  /-- County where the buyer or lessee resided when the contract was entered into (P10). -/
  buyerResidedAtContractCounty : Option String := none
  /-- County where the buyer or lessee resides at commencement of the action (P10). -/
  buyerResidesNowCounty : Option String := none
  deriving DecidableEq, Repr

/-- True if the superior court in the candidate county is a proper court for trial of the action under this section. Does not cover court location within a county, transfers, or other laws that provide otherwise. -/
-- (a) "...the superior court in the county where the defendants or some of them reside at the commencement of the action is the proper court for the trial of the action."
-- P02 "If the action is for injury to person or personal property or for death ... either the county where the injury occurs ... or the county where the defendants, or some of them reside ... is a proper court"
-- P03 "...the county where either the petitioner or respondent has been a resident for three months next preceding the commencement of the proceeding"
-- P04 "...the county where either the petitioner or the respondent resides at the commencement of the proceeding"
-- P05, P06 "...the superior court in the county where the child resides"
-- P07 "...if a defendant has contracted to perform an obligation in a particular county, the superior court in the county where the obligation is to be performed, where the contract in fact was entered into, or where the defendant or any defendant resides ... and the county where the obligation is incurred is the county where it is to be performed, unless there is a special contract in writing to the contrary."
-- P08 "If none of the defendants reside in the state or ... the county where they reside is unknown to the plaintiff, the action may be tried in ... any county that the plaintiff may designate ..., and, if the defendant is about to depart from the state, ... any county where either of the parties reside or service is made."
-- P09 "If any person is improperly joined as a defendant ... his or her residence shall not be considered in determining the proper place for the trial of the action."
-- (b) "...the superior court in the county where the buyer or lessee in fact signed the contract, where the buyer or lessee resided at the time the contract was entered into, or where the buyer or lessee resides at the commencement of the action is the proper court for the trial of the action."
-- Readings (see the open points above): (b) controls when it applies and displaces the other counties; the Civil Code exclusion limits only the first branch; the P08 fallbacks apply to general, injury and contract actions; the departing-defendant clause stands alone.
def isProperCounty (c : Case) : Bool :=
  let cand := some c.candidate
  let defResides := c.defendants.any (fun d => !d.improperlyJoined && d.county == cand)
  let subdivB := (c.personalUseGoodsServicesCreditAction && !c.isCivilCode1812_10Or2984_4Obligation)
    || c.telephoneOrElectronicSolicitationAction
  let bCounty := c.buyerSignedCounty == cand || c.buyerResidedAtContractCounty == cand
    || c.buyerResidesNowCounty == cand
  let fallback := (c.defendantsNotInStateOrUnknown && c.plaintiffDesignatedCounty == cand)
    || (c.defendantAboutToDepart && c.partyResidenceOrServiceCounties.contains c.candidate)
  let performance : Option String :=
    match c.specialWrittenContractCounty with
    | some x => some x
    | none => c.obligationIncurredCounty
  if subdivB then bCounty
  else
    match c.kind with
    | ActionKind.general => defResides || fallback
    | ActionKind.injuryOrDeath => c.injuryCounty == cand || defResides || fallback
    | ActionKind.dissolution =>
        (c.petitionerCounty == cand && decide (3 ≤ c.petitionerMonths))
          || (c.respondentCounty == cand && decide (3 ≤ c.respondentMonths))
    | ActionKind.nullityOrSeparation => c.petitionerCounty == cand || c.respondentCounty == cand
    | ActionKind.familyCodeSupport => c.childCounty == cand
    | ActionKind.foreignSupport => c.childCounty == cand
    | ActionKind.contractObligation =>
        performance == cand || c.contractEnteredCounty == cand || defResides || fallback

-- general
#guard isProperCounty { candidate := "A", defendants := [{ county := some "A" }] }
#guard !isProperCounty { candidate := "B", defendants := [{ county := some "A" }] }
#guard isProperCounty { candidate := "B", defendants := [{ county := some "A" }, { county := some "B" }] }
-- improperly joined defendant's residence ignored
#guard !isProperCounty { candidate := "B", defendants := [{ county := some "A" }, { county := some "B", improperlyJoined := true }] }
-- injury
#guard isProperCounty { candidate := "I", kind := ActionKind.injuryOrDeath, injuryCounty := some "I", defendants := [{ county := some "A" }] }
#guard !isProperCounty { candidate := "I", kind := ActionKind.general, injuryCounty := some "I", defendants := [{ county := some "A" }] }
-- dissolution: three months boundary
#guard isProperCounty { candidate := "P", kind := ActionKind.dissolution, petitionerCounty := some "P", petitionerMonths := 3 }
#guard !isProperCounty { candidate := "P", kind := ActionKind.dissolution, petitionerCounty := some "P", petitionerMonths := 2 }
#guard isProperCounty { candidate := "R", kind := ActionKind.dissolution, respondentCounty := some "R", respondentMonths := 4 }
-- nullity
#guard isProperCounty { candidate := "R", kind := ActionKind.nullityOrSeparation, respondentCounty := some "R" }
-- support
#guard isProperCounty { candidate := "C", kind := ActionKind.familyCodeSupport, childCounty := some "C" }
#guard isProperCounty { candidate := "C", kind := ActionKind.foreignSupport, childCounty := some "C" }
#guard !isProperCounty { candidate := "D", kind := ActionKind.foreignSupport, childCounty := some "C" }
-- contract obligation
#guard isProperCounty { candidate := "X", kind := ActionKind.contractObligation, obligationIncurredCounty := some "X" }
#guard !isProperCounty { candidate := "Y", kind := ActionKind.contractObligation, obligationIncurredCounty := some "X",obligationPerformanceCounty := some "Y" }
#guard isProperCounty { candidate := "S", kind := ActionKind.contractObligation, obligationIncurredCounty := some "X",specialWrittenContractCounty := some "S" }
#guard !isProperCounty { candidate := "X", kind := ActionKind.contractObligation, obligationIncurredCounty := some "X",specialWrittenContractCounty := some "S" }
#guard isProperCounty { candidate := "E", kind := ActionKind.contractObligation, contractEnteredCounty := some "E" }
-- fallbacks
#guard isProperCounty { candidate := "Z", defendantsNotInStateOrUnknown := true, plaintiffDesignatedCounty := some "Z" }
#guard !isProperCounty { candidate := "Z", plaintiffDesignatedCounty := some "Z" }
#guard isProperCounty { candidate := "V", defendantAboutToDepart := true, partyResidenceOrServiceCounties := ["V"] }
-- subdivision (b)
#guard isProperCounty { candidate := "B1", personalUseGoodsServicesCreditAction := true, buyerSignedCounty := some "B1", defendants := [{ county := some "A" }] }
#guard !isProperCounty { candidate := "A", personalUseGoodsServicesCreditAction := true, buyerSignedCounty := some "B1", defendants := [{ county := some "A" }] }
#guard isProperCounty { candidate := "A", personalUseGoodsServicesCreditAction := true, isCivilCode1812_10Or2984_4Obligation := true, defendants := [{ county := some "A" }] }
#guard !isProperCounty { candidate := "A", telephoneOrElectronicSolicitationAction := true, buyerResidesNowCounty := some "N", defendants := [{ county := some "A" }] }
#guard isProperCounty { candidate := "N", telephoneOrElectronicSolicitationAction := true, buyerResidesNowCounty := some "N" }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- general, defendant's county (P01): county where defendant resides
#guard (isProperCounty {candidate := "A", defendants := [{county := some "A"}]} == true)

-- general, other county (P01): no defendant resides there
#guard (isProperCounty {candidate := "B", defendants := [{county := some "A"}]} == false)

-- general, one of several defendants (P01): some of them reside there
#guard (isProperCounty {candidate := "B", defendants := [{county := some "A"}, {county := some "B"}]} == true)

-- improperly joined defendant's county (P09): residence of improperly joined defendant not considered
#guard (isProperCounty {candidate := "A", defendants := [{county := some "A", improperlyJoined := true}, {county := some "B"}]} == false)

-- properly joined defendant's county with improper co-defendant (P09): remaining defendant's residence counts
#guard (isProperCounty {candidate := "B", defendants := [{county := some "A", improperlyJoined := true}, {county := some "B"}]} == true)

-- injury county (P02): county where injury occurs
#guard (isProperCounty {candidate := "B", kind := ActionKind.injuryOrDeath, defendants := [{county := some "A"}], injuryCounty := some "B"} == true)

-- injury, defendant's county (P02): or county where defendants reside
#guard (isProperCounty {candidate := "A", kind := ActionKind.injuryOrDeath, defendants := [{county := some "A"}], injuryCounty := some "B"} == true)

-- injury, unrelated county (P02): neither injury nor residence
#guard (isProperCounty {candidate := "C", kind := ActionKind.injuryOrDeath, defendants := [{county := some "A"}], injuryCounty := some "B"} == false)

-- dissolution, petitioner exactly 3 months (P03): resident three months
#guard (isProperCounty {candidate := "A", kind := ActionKind.dissolution, petitionerCounty := some "A", petitionerMonths := 3, respondentCounty := some "B", respondentMonths := 0} == true)

-- dissolution, petitioner 2 months (P03): less than three months
#guard (isProperCounty {candidate := "A", kind := ActionKind.dissolution, petitionerCounty := some "A", petitionerMonths := 2, respondentCounty := some "B", respondentMonths := 0} == false)

-- dissolution, respondent 4 months (P03): either party three months
#guard (isProperCounty {candidate := "B", kind := ActionKind.dissolution, petitionerCounty := some "A", petitionerMonths := 2, respondentCounty := some "B", respondentMonths := 4} == true)

-- nullity, petitioner county no duration (P04): resides at commencement, no duration
#guard (isProperCounty {candidate := "A", kind := ActionKind.nullityOrSeparation, petitionerCounty := some "A", respondentCounty := some "B"} == true)

-- nullity, unrelated county (P04): neither party resides there
#guard (isProperCounty {candidate := "C", kind := ActionKind.nullityOrSeparation, petitionerCounty := some "A", respondentCounty := some "B"} == false)

-- family code support, child's county (P05): county where child resides
#guard (isProperCounty {candidate := "K", kind := ActionKind.familyCodeSupport, childCounty := some "K"} == true)

-- foreign support, child's county (P06): county where child resides
#guard (isProperCounty {candidate := "K", kind := ActionKind.foreignSupport, childCounty := some "K"} == true)

-- contract, entered county (P07): where contract in fact entered into
#guard (isProperCounty {candidate := "E", kind := ActionKind.contractObligation, defendants := [{county := some "D"}], obligationPerformanceCounty := some "P", contractEnteredCounty := some "E"} == true)

-- contract, defendant county (P07): where defendant resides
#guard (isProperCounty {candidate := "D", kind := ActionKind.contractObligation, defendants := [{county := some "D"}], obligationPerformanceCounty := some "P", contractEnteredCounty := some "E"} == true)

-- contract, unrelated county (P07): no tie
#guard (isProperCounty {candidate := "Q", kind := ActionKind.contractObligation, defendants := [{county := some "D"}], obligationPerformanceCounty := some "P", contractEnteredCounty := some "E"} == false)

-- defendants out of state, designated county (P08): any county plaintiff designates
#guard (isProperCounty {candidate := "X", defendants := [{county := none}], defendantsNotInStateOrUnknown := true, plaintiffDesignatedCounty := some "X"} == true)

-- defendant departing, service county (P08): county where service made
#guard (isProperCounty {candidate := "S", defendants := [{county := none}], defendantsNotInStateOrUnknown := true, defendantAboutToDepart := true, partyResidenceOrServiceCounties := ["S"]} == true)

-- consumer goods, buyer signed county (P10): where buyer signed
#guard (isProperCounty {candidate := "S", defendants := [{county := some "D"}], personalUseGoodsServicesCreditAction := true, buyerSignedCounty := some "S", buyerResidesNowCounty := some "N"} == true)

-- consumer goods, residence at contract (P10): where buyer resided at contract
#guard (isProperCounty {candidate := "R", defendants := [{county := some "D"}], personalUseGoodsServicesCreditAction := true, buyerResidedAtContractCounty := some "R"} == true)

-- telephone solicitation, buyer signed county (P10): second branch of (b)
#guard (isProperCounty {candidate := "S", defendants := [{county := some "D"}], telephoneOrElectronicSolicitationAction := true, buyerSignedCounty := some "S"} == true)

end CaliforniaLaw.CCP.S395
