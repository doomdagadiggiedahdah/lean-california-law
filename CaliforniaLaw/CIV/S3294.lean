/-!
# Civil Code § 3294

Status: **passed**

## The law

Stats. 1992, Ch. 178, Sec. 5 (SB 1496, 1991-92 session). In force from 1993-01-01.

**P01** (a) In an action for the breach of an obligation not arising from contract, where it is proven by clear and convincing evidence that the defendant has been guilty of oppression, fraud, or malice, the plaintiff, in addition to the actual damages, may recover damages for the sake of example and by way of punishing the defendant.

**P02** (b) An employer shall not be liable for damages pursuant to subdivision (a), based upon acts of an employee of the employer, unless the employer had
advance knowledge of the unfitness of the employee and employed him or her with a conscious disregard of the rights or safety of others or authorized or ratified the wrongful conduct for which the damages are awarded or was personally guilty of oppression, fraud, or malice.

**P03** With respect to a corporate employer, the advance knowledge and conscious disregard, authorization, ratification or act of oppression, fraud, or malice must be on the part of an officer, director, or managing agent of the corporation.

**P04** (c) As used in this section, the following definitions shall apply:

**P05** (1) “Malice” means conduct which is intended by the defendant to cause injury to the plaintiff or despicable conduct which is carried on by the defendant with a willful and conscious disregard of the rights or safety of others.

**P06** (2) “Oppression” means
despicable conduct that subjects a person to cruel and unjust hardship in conscious disregard of that person’s rights.

**P07** (3) “Fraud” means an intentional misrepresentation, deceit, or concealment of a material fact known to the defendant with the intention on the part of the defendant of thereby depriving a person of property or legal rights or otherwise causing injury.

**P08** (d) Damages may be recovered pursuant to this section in an action pursuant to Chapter 4 (commencing with Section 377.10) of Title 3 of Part 2 of the Code of Civil Procedure based upon a death which resulted from a homicide for which the defendant has been convicted of a felony, whether or not the decedent died instantly or survived the fatal injury for some period of time.

**P09** The procedures for joinder and consolidation contained in Section 377.62 of the Code of Civil Procedure shall apply to prevent multiple
recoveries of punitive or exemplary damages based upon the same wrongful act.

**P10** (e) The amendments to this section made by Chapter 1498 of the Statutes of 1987 apply to all actions in which the initial trial has not commenced prior to January 1, 1988.
-/

/-!
## Choices made where the text is open

- (d): does a felony-homicide death action allow punitive damages even without proof of oppression, fraud or malice, or only make such an action eligible? I took the second (proof still required). I also made (d) an alternative to nonContractAction, not a requirement on top of it.
- In an employee case I required both the employee's proven oppression/fraud/malice and one of the employer grounds. If the employer was itself personally guilty, the employee's guilt might not be needed; the header gives no separate proof flag for the employer's own conduct.
- In the employer limit, "unless A and B or C or D or E": I read it as (advance knowledge AND conscious disregard) OR authorized OR ratified OR personally guilty, as the header field combines the first two.
- The corporate officer/director/managing-agent requirement (P03) is applied only to employer-liability cases (basedOnEmployeeActs), where subdivision (b) applies; a corporate defendant sued for its own conduct is not subject to it here.
- P10: the header says a trial begun before 1988 means the section "does not govern", so I return notGoverned. The text only says the 1987 amendments do not apply.
- The definitions of malice, oppression and fraud (P05-P07) are not applied by code; the header supplies each as an already-decided fact.
- Death action under CCP 377.10 with felony homicide conviction (P08): whether oppression, fraud or malice must still be separately proven, and whether nonContractAction must also be true, is not stated.
- Employee acts where only the employer is personally guilty but the employee's oppression/fraud/malice is not proven.
-/

/-!
## Points a checker marked as unclear or missing

- In a P08 felony-homicide death action the code still requires proof of oppression, fraud or malice. 'Damages may be recovered pursuant to this section' can fairly be read as still needing the (a) showing.
- P10 only says the 1987 amendments apply to actions whose initial trial had not commenced before 1988-01-01; the code answers notGoverned for such older actions, which is a fair reading since the section does not say what rule then applies.
- P08 (death action after felony homicide conviction) is read as making that action a qualifying action while still requiring clear-and-convincing proof of oppression, fraud or malice; 'pursuant to this section' supports that.
- P03 uses one flag (byOfficerDirectorOrManagingAgent) for every employer ground. It cannot say that, for example, authorization was by an officer while ratification was not. Since any single qualifying ground is enough, the outcome matches if the flag means 'some qualifying ground was by such a person'.
- employerPersonallyGuilty is not tied to the clear-and-convincing standard of P01; the field has to be read as already meaning 'proven by clear and convincing evidence'.
- P09 (joinder/consolidation to prevent multiple recoveries) and the amount of damages are not modeled.
-/

namespace CaliforniaLaw.CIV.S3294

/-- Answer that may be undecided by this section. -/
inductive Answer where
  /-- Yes. -/
  | yes
  /-- No. -/
  | no
  /-- The current text of the section does not govern (see initialTrialCommencedBefore1988). -/
  | notGoverned
  deriving DecidableEq, Repr

structure Case where
  /-- True if the action is for breach of an obligation not arising from contract (P01). -/
  nonContractAction : Bool := false
  /-- True if the action is brought under CCP Chapter 4 (section 377.10 ff.) on a death (P08). -/
  deathActionUnderCCP377 : Bool := false
  /-- True if, in that death action, the death resulted from a homicide for which the defendant has been convicted of a felony (P08). Applies whether or not the decedent died instantly. -/
  defendantConvictedFelonyHomicide : Bool := false
  /-- True if the defendant is sued as an employer for damages based upon acts of its employee (P02). False if the defendant is sued for its own conduct. -/
  basedOnEmployeeActs : Bool := false
  /-- True if it is proven by clear and convincing evidence that the PERSON WHOSE CONDUCT IS SUED ON was guilty of oppression (P01, P06): the defendant itself when basedOnEmployeeActs is false, the employee when it is true. -/
  actorOppressionProven : Bool := false
  /-- Same, for fraud (P01, P07). -/
  actorFraudProven : Bool := false
  /-- Same, for malice (P01, P05). -/
  actorMaliceProven : Bool := false
  /-- True if the employer had advance knowledge of the employee's unfitness and employed the employee with conscious disregard of the rights or safety of others (P02). -/
  employerKnewUnfitAndDisregarded : Bool := false
  /-- True if the employer authorized the wrongful conduct for which damages are awarded (P02). -/
  employerAuthorized : Bool := false
  /-- True if the employer ratified the wrongful conduct for which damages are awarded (P02). -/
  employerRatified : Bool := false
  /-- True if the employer itself (not just its employee) was personally guilty of oppression, fraud or malice (P02). -/
  employerPersonallyGuilty : Bool := false
  /-- True if the employer is a corporation (P03). -/
  employerIsCorporation : Bool := false
  /-- True if the knowledge and conscious disregard, authorization, ratification or personal guilt of the employer was on the part of an officer, director or managing agent of the corporation (P03). Only matters for corporate employers. -/
  byOfficerDirectorOrManagingAgent : Bool := false
  /-- True if the action's initial trial began before January 1, 1988; then the 1987 amendments do not apply (P10). -/
  initialTrialCommencedBefore1988 : Bool := false
  deriving DecidableEq, Repr

-- "(a) In an action for the breach of an obligation not arising from contract, where it is proven by clear and convincing evidence that the defendant has been guilty of oppression, fraud, or malice, the plaintiff ... may recover [punitive] damages"
-- "(d) Damages may be recovered pursuant to this section in an action pursuant to Chapter 4 ... based upon a death which resulted from a homicide for which the defendant has been convicted of a felony"
-- Reading: (d) makes that death action a qualifying action; the proof of oppression, fraud or malice is still needed (see questions).
def qualifyingAction (c : Case) : Bool :=
  c.nonContractAction || (c.deathActionUnderCCP377 && c.defendantConvictedFelonyHomicide)

def actorGuilty (c : Case) : Bool :=
  c.actorOppressionProven || c.actorFraudProven || c.actorMaliceProven

-- "(b) An employer shall not be liable ... based upon acts of an employee ..., unless the employer had advance knowledge of the unfitness of the employee and employed him or her with a conscious disregard ... or authorized or ratified the wrongful conduct ... or was personally guilty of oppression, fraud, or malice."
-- "With respect to a corporate employer, [these] must be on the part of an officer, director, or managing agent of the corporation."
-- If the employer is itself personally guilty, (a) is satisfied by the employer's own guilt, so no finding against the employee is needed.
-- Otherwise the employee must have been proven guilty AND one of the other employer grounds must hold.
def employerLiable (c : Case) : Bool :=
  if c.basedOnEmployeeActs then
    (c.employerPersonallyGuilty
      || (actorGuilty c && (c.employerKnewUnfitAndDisregarded || c.employerAuthorized || c.employerRatified)))
      && (!c.employerIsCorporation || c.byOfficerDirectorOrManagingAgent)
  else actorGuilty c

/-- Whether the plaintiff may recover punitive (exemplary) damages in addition to actual damages (P01-P08, P10). `notGoverned` if the initial trial began before 1988. Does not say how much, and does not cover joinder/consolidation under CCP 377.62 (P09). -/
-- "(e) The amendments to this section made by Chapter 1498 of the Statutes of 1987 apply to all actions in which the initial trial has not commenced prior to January 1, 1988."
def mayRecoverPunitive (c : Case) : Answer :=
  if c.initialTrialCommencedBefore1988 then Answer.notGoverned
  else if qualifyingAction c && employerLiable c then Answer.yes
  else Answer.no

#guard mayRecoverPunitive {} == Answer.no
#guard mayRecoverPunitive { nonContractAction := true, actorMaliceProven := true } == Answer.yes
#guard mayRecoverPunitive { nonContractAction := true, actorOppressionProven := true } == Answer.yes
#guard mayRecoverPunitive { nonContractAction := true, actorFraudProven := true } == Answer.yes
#guard mayRecoverPunitive { nonContractAction := true } == Answer.no
#guard mayRecoverPunitive { actorMaliceProven := true } == Answer.no
#guard mayRecoverPunitive { nonContractAction := true, actorMaliceProven := true, initialTrialCommencedBefore1988 := true } == Answer.notGoverned
#guard mayRecoverPunitive { nonContractAction := true, actorMaliceProven := true, basedOnEmployeeActs := true } == Answer.no
#guard mayRecoverPunitive { nonContractAction := true, actorMaliceProven := true, basedOnEmployeeActs := true, employerAuthorized := true } == Answer.yes
#guard mayRecoverPunitive { nonContractAction := true, actorMaliceProven := true, basedOnEmployeeActs := true, employerRatified := true } == Answer.yes
#guard mayRecoverPunitive { nonContractAction := true, actorMaliceProven := true, basedOnEmployeeActs := true, employerKnewUnfitAndDisregarded := true } == Answer.yes
#guard mayRecoverPunitive { nonContractAction := true, actorMaliceProven := true, basedOnEmployeeActs := true, employerPersonallyGuilty := true } == Answer.yes
#guard mayRecoverPunitive { nonContractAction := true, basedOnEmployeeActs := true, employerPersonallyGuilty := true } == Answer.yes
#guard mayRecoverPunitive { nonContractAction := true, basedOnEmployeeActs := true, employerAuthorized := true } == Answer.no
#guard mayRecoverPunitive { nonContractAction := true, actorMaliceProven := true, basedOnEmployeeActs := true, employerAuthorized := true, employerIsCorporation := true } == Answer.no
#guard mayRecoverPunitive { nonContractAction := true, actorMaliceProven := true, basedOnEmployeeActs := true, employerAuthorized := true, employerIsCorporation := true, byOfficerDirectorOrManagingAgent := true } == Answer.yes
#guard mayRecoverPunitive { deathActionUnderCCP377 := true, defendantConvictedFelonyHomicide := true, actorFraudProven := true } == Answer.yes
#guard mayRecoverPunitive { deathActionUnderCCP377 := true, actorFraudProven := true } == Answer.no

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- tort, malice proven (P01): non-contract obligation, malice by clear and convincing evidence
#guard (mayRecoverPunitive {nonContractAction := true, actorMaliceProven := true} == Answer.yes)

-- tort, fraud proven (P01): fraud
#guard (mayRecoverPunitive {nonContractAction := true, actorFraudProven := true} == Answer.yes)

-- tort, oppression proven (P01): oppression
#guard (mayRecoverPunitive {nonContractAction := true, actorOppressionProven := true} == Answer.yes)

-- tort, nothing proven (P01): no oppression, fraud or malice proven
#guard (mayRecoverPunitive {nonContractAction := true} == Answer.no)

-- contract action, malice proven (P01): obligation must not arise from contract
#guard (mayRecoverPunitive {nonContractAction := false, actorMaliceProven := true} == Answer.no)

-- trial before 1988 (P10): amendments do not apply
#guard (mayRecoverPunitive {nonContractAction := true, actorMaliceProven := true, initialTrialCommencedBefore1988 := true} == Answer.notGoverned)

-- trial before 1988, nothing proven (P10): amendments do not apply
#guard (mayRecoverPunitive {initialTrialCommencedBefore1988 := true} == Answer.notGoverned)

-- employee malice, no employer link (P02): employer not liable without knowledge, authorization, ratification or own guilt
#guard (mayRecoverPunitive {nonContractAction := true, basedOnEmployeeActs := true, actorMaliceProven := true} == Answer.no)

-- employee malice, employer authorized (P02): employer authorized
#guard (mayRecoverPunitive {nonContractAction := true, basedOnEmployeeActs := true, actorMaliceProven := true, employerAuthorized := true} == Answer.yes)

-- employee fraud, employer ratified (P02): employer ratified
#guard (mayRecoverPunitive {nonContractAction := true, basedOnEmployeeActs := true, actorFraudProven := true, employerRatified := true} == Answer.yes)

-- employee oppression, employer knew unfit (P02): advance knowledge and conscious disregard
#guard (mayRecoverPunitive {nonContractAction := true, basedOnEmployeeActs := true, actorOppressionProven := true, employerKnewUnfitAndDisregarded := true} == Answer.yes)

-- employee malice, employer personally guilty (P02): employer personally guilty
#guard (mayRecoverPunitive {nonContractAction := true, basedOnEmployeeActs := true, actorMaliceProven := true, employerPersonallyGuilty := true} == Answer.yes)

-- corporation ratified via officer (P02 P03): ratification by officer, director or managing agent
#guard (mayRecoverPunitive {nonContractAction := true, basedOnEmployeeActs := true, actorMaliceProven := true, employerRatified := true, employerIsCorporation := true, byOfficerDirectorOrManagingAgent := true} == Answer.yes)

-- corporation ratified, not via officer (P02 P03): corporate ratification must be by officer, director or managing agent
#guard (mayRecoverPunitive {nonContractAction := true, basedOnEmployeeActs := true, actorMaliceProven := true, employerRatified := true, employerIsCorporation := true, byOfficerDirectorOrManagingAgent := false} == Answer.no)

-- corporation authorized, not via officer (P03): corporate authorization must be by officer etc.
#guard (mayRecoverPunitive {nonContractAction := true, basedOnEmployeeActs := true, actorFraudProven := true, employerAuthorized := true, employerIsCorporation := true} == Answer.no)

-- non-corporate employer, officer flag irrelevant (P02 P03): P03 only for corporate employers
#guard (mayRecoverPunitive {nonContractAction := true, basedOnEmployeeActs := true, actorMaliceProven := true, employerAuthorized := true, employerIsCorporation := false, byOfficerDirectorOrManagingAgent := false} == Answer.yes)

-- employer link but contract action (P01 P02): contract obligation, death action not involved
#guard (mayRecoverPunitive {nonContractAction := false, basedOnEmployeeActs := true, actorMaliceProven := true, employerAuthorized := true} == Answer.no)

-- employer authorized, nothing proven against employee (P01 P02): no proven oppression, fraud or malice in the conduct sued on
#guard (mayRecoverPunitive {nonContractAction := true, basedOnEmployeeActs := true, employerAuthorized := true} == Answer.no)

-- audit 1 case 0 (whole section): P01 needs only that the defendant has been guilty of oppression, fraud, or malice. Here the defendant is the employer, and it was personally guilty, which satisfies P01 without any finding against the employee. Personal guilt is also one of the listed exceptions in P02, and P03 does not apply because the employer is not a corporation. The best argument for false is that the employee's own wrongdoing was not proven, but neither P01 nor P02 requires that when the employer is personally guilty.
#guard (mayRecoverPunitive { nonContractAction := true, basedOnEmployeeActs := true, employerPersonallyGuilty := true } == Answer.yes)

end CaliforniaLaw.CIV.S3294
