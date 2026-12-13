/-!
# Civil Code § 1633.10

Status: **passed**

## The law

Stats. 1999, Ch. 428, Sec. 1 (SB 820, 1999-00 session). In force from 2000-01-01.

**P01** If a change or error in an electronic record occurs in a transmission between parties to a transaction, the following rules apply:

**P02** (1) If the parties have agreed to use a security procedure to detect changes or errors and one party has conformed to the procedure, but the other party has not, and the nonconforming party would have detected the change or error had that party also conformed, the conforming party may avoid the effect of the changed or erroneous electronic record.

**P03** (2) In an automated transaction involving an individual, the individual may avoid the effect of an electronic record that resulted from an error made by the individual in dealing with the electronic agent of another person if the electronic agent did not provide an opportunity for the prevention or correction of the error and, at the time the individual learns of the error, all of the following conditions are met:

**P04** (i) The individual promptly notifies the other person of the error and that the individual did not intend to be bound by the electronic record received by the other person.

**P05** (ii) The individual takes reasonable steps, including steps that conform to the other person’s reasonable instructions, to return to the other person or, if instructed by the other person, to destroy the consideration received, if any, as a
result of the erroneous electronic record.
(iii)The individual has not used or received any benefit or value from the consideration, if any, received from the other person.

**P06** (3) If neither paragraph (1) nor (2) applies, the change or error has the effect provided by other law, including the law of mistake, and the parties’ contract, if any.

**P07** (4) Paragraphs (2) and (3) may not be varied by agreement.
-/

/-!
## Choices made where the text is open

- Paragraph (2) is read as also needing a change or error in a transmission (the P01 lead-in); the text does not say so outright.
- "Promptly" and "reasonable steps" are left to the court; the header takes them as facts already decided.
- The timing phrase "at the time the individual learns of the error" is folded into the header facts; whether the conditions must all hold at that exact moment is unclear.
- P07 (paragraphs (2) and (3) may not be varied by agreement) is not modelled because the header has no fact or output for it.
- Header may lack a fact: whether the security procedure was a procedure agreed by both parties versus one imposed; not needed under the plain reading.
- Whether paragraph (2) (individual's own error dealing with an electronic agent) applies when the error did not "occur in a transmission between parties" (errorInTransmission false); P01 frames all rules around a transmission error, but an individual's input error is arguably not one.
-/

/-!
## Points a checker marked as unclear or missing

- P05 'consideration received, if any' is handled by setting tookReasonableReturnSteps true and usedOrBenefited false when no consideration was received. That is a fair reading of 'if any'.
- P07 (paragraphs (2) and (3) cannot be varied by agreement, while (1) can) is not modelled; there is no fact for an agreement varying the rules, so a contract that changes paragraph (1) cannot be represented.
-/

namespace CaliforniaLaw.CIV.S1633_10

/-- Facts about a change or error in an electronic record, from the viewpoint of the party who wants to avoid its effect (Civil Code 1633.10). -/
structure Case where
  /-- True if a change or error occurred in an electronic record in a transmission between parties to a transaction (P01). -/
  errorInTransmission : Bool := false
  /-- True if the parties agreed to use a security procedure to detect changes or errors (P02). -/
  agreedSecurityProcedure : Bool := false
  /-- True if the party wanting to avoid (this party) conformed to the security procedure (P02). -/
  thisPartyConformed : Bool := false
  /-- True if the other party conformed to the security procedure (P02). -/
  otherPartyConformed : Bool := false
  /-- True if the nonconforming party would have detected the change or error had it conformed (P02). -/
  wouldHaveDetected : Bool := false
  /-- True if this is an automated transaction involving an individual, and this party is that individual (P03). -/
  individualInAutomatedTransaction : Bool := false
  /-- True if the electronic record resulted from an error made by the individual in dealing with the other person's electronic agent (P03). -/
  errorMadeByIndividual : Bool := false
  /-- True if the electronic agent provided an opportunity to prevent or correct the error (P03). -/
  agentOfferedCorrection : Bool := false
  /-- True if, on learning of the error, the individual promptly notified the other person of the error and that the individual did not intend to be bound (P04). -/
  promptlyNotified : Bool := false
  /-- True if the individual took reasonable steps, including following the other person's reasonable instructions, to return or (if instructed) destroy any consideration received (P05(ii)). True also if there was no consideration. -/
  tookReasonableReturnSteps : Bool := false
  /-- True if the individual has used or received any benefit or value from consideration received from the other person (P05(iii)). -/
  usedOrBenefited : Bool := false
  deriving DecidableEq, Repr

/-- Result of applying the section. -/
inductive Outcome where
  /-- The party may avoid the effect of the changed or erroneous record (P02 or P03). -/
  | mayAvoid
  /-- Neither paragraph (1) nor (2) applies; other law, including mistake law and the contract, governs (P06). -/
  | otherLawGoverns
  /-- No change or error in a transmission, so the section does not apply (P01). -/
  | notApplicable
  deriving DecidableEq, Repr

-- "If the parties have agreed to use a security procedure to detect changes or errors and one
-- party has conformed to the procedure, but the other party has not, and the nonconforming party
-- would have detected the change or error had that party also conformed, the conforming party
-- may avoid the effect of the changed or erroneous electronic record."
def para1Applies (c : Case) : Bool :=
  c.agreedSecurityProcedure && c.thisPartyConformed && !c.otherPartyConformed && c.wouldHaveDetected

-- "In an automated transaction involving an individual, the individual may avoid the effect of an
-- electronic record that resulted from an error made by the individual ... if the electronic agent
-- did not provide an opportunity for the prevention or correction of the error and ... all of the
-- following conditions are met: (i) promptly notifies ... (ii) takes reasonable steps ...
-- (iii) has not used or received any benefit or value ..."
-- Reading: all three conditions are conjoined; the P01 lead-in (error in transmission) also applies.
def para2Applies (c : Case) : Bool :=
  c.individualInAutomatedTransaction && c.errorMadeByIndividual && !c.agentOfferedCorrection &&
  c.promptlyNotified && c.tookReasonableReturnSteps && !c.usedOrBenefited

/-- Whether this party may avoid the record's effect under paragraph (1) or (2), or other law governs (P01-P06). Does not decide the result under other law. -/
-- "If neither paragraph (1) nor (2) applies, the change or error has the effect provided by other law"
def outcome (c : Case) : Outcome :=
  if !c.errorInTransmission then Outcome.notApplicable
  else if para1Applies c || para2Applies c then Outcome.mayAvoid
  else Outcome.otherLawGoverns

#guard outcome {} == Outcome.notApplicable
#guard outcome { errorInTransmission := true } == Outcome.otherLawGoverns
#guard outcome { errorInTransmission := true, agreedSecurityProcedure := true, thisPartyConformed := true, wouldHaveDetected := true } == Outcome.mayAvoid
#guard outcome { errorInTransmission := true, agreedSecurityProcedure := true, thisPartyConformed := true, wouldHaveDetected := false } == Outcome.otherLawGoverns
#guard outcome { errorInTransmission := true, agreedSecurityProcedure := true, thisPartyConformed := true, otherPartyConformed := true, wouldHaveDetected := true } == Outcome.otherLawGoverns
#guard outcome { errorInTransmission := true, individualInAutomatedTransaction := true, errorMadeByIndividual := true, promptlyNotified := true, tookReasonableReturnSteps := true } == Outcome.mayAvoid
#guard outcome { errorInTransmission := true, individualInAutomatedTransaction := true, errorMadeByIndividual := true, promptlyNotified := true, tookReasonableReturnSteps := true, usedOrBenefited := true } == Outcome.otherLawGoverns
#guard outcome { errorInTransmission := true, individualInAutomatedTransaction := true, errorMadeByIndividual := true, promptlyNotified := true, tookReasonableReturnSteps := true, agentOfferedCorrection := true } == Outcome.otherLawGoverns
#guard outcome { errorInTransmission := true, individualInAutomatedTransaction := true, errorMadeByIndividual := true, promptlyNotified := false, tookReasonableReturnSteps := true } == Outcome.otherLawGoverns
#guard outcome { errorInTransmission := false, agreedSecurityProcedure := true, thisPartyConformed := true, wouldHaveDetected := true } == Outcome.notApplicable

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no error in transmission (P01): rules apply only if a change or error occurs in a transmission
#guard (decide (outcome {} = Outcome.notApplicable))

-- error only, nothing else (P01 P06): neither paragraph (1) nor (2) applies
#guard (decide (outcome {errorInTransmission := true} = Outcome.otherLawGoverns))

-- security procedure: other party failed and would have detected (P02): conforming party may avoid
#guard (decide (outcome {errorInTransmission := true, agreedSecurityProcedure := true, thisPartyConformed := true, otherPartyConformed := false, wouldHaveDetected := true} = Outcome.mayAvoid))

-- no agreed security procedure (P02 P06): paragraph (1) needs an agreed procedure
#guard (decide (outcome {errorInTransmission := true, agreedSecurityProcedure := false, thisPartyConformed := true, otherPartyConformed := false, wouldHaveDetected := true} = Outcome.otherLawGoverns))

-- both parties conformed (P02 P06): paragraph (1) needs the other party not to have conformed
#guard (decide (outcome {errorInTransmission := true, agreedSecurityProcedure := true, thisPartyConformed := true, otherPartyConformed := true, wouldHaveDetected := true} = Outcome.otherLawGoverns))

-- this party did not conform (P02 P06): only a conforming party may avoid
#guard (decide (outcome {errorInTransmission := true, agreedSecurityProcedure := true, thisPartyConformed := false, otherPartyConformed := false, wouldHaveDetected := true} = Outcome.otherLawGoverns))

-- would not have detected (P02 P06): nonconforming party must have been able to detect it
#guard (decide (outcome {errorInTransmission := true, agreedSecurityProcedure := true, thisPartyConformed := true, otherPartyConformed := false, wouldHaveDetected := false} = Outcome.otherLawGoverns))

-- individual error, all conditions met (P03 P04 P05): paragraph (2) satisfied
#guard (decide (outcome {errorInTransmission := true, individualInAutomatedTransaction := true, errorMadeByIndividual := true, agentOfferedCorrection := false, promptlyNotified := true, tookReasonableReturnSteps := true, usedOrBenefited := false} = Outcome.mayAvoid))

-- agent offered correction (P03 P06): paragraph (2) needs no opportunity to prevent or correct
#guard (decide (outcome {errorInTransmission := true, individualInAutomatedTransaction := true, errorMadeByIndividual := true, agentOfferedCorrection := true, promptlyNotified := true, tookReasonableReturnSteps := true, usedOrBenefited := false} = Outcome.otherLawGoverns))

-- individual did not promptly notify (P04 P06): condition (i) fails
#guard (decide (outcome {errorInTransmission := true, individualInAutomatedTransaction := true, errorMadeByIndividual := true, promptlyNotified := false, tookReasonableReturnSteps := true, usedOrBenefited := false} = Outcome.otherLawGoverns))

-- no reasonable return steps (P05 P06): condition (ii) fails
#guard (decide (outcome {errorInTransmission := true, individualInAutomatedTransaction := true, errorMadeByIndividual := true, promptlyNotified := true, tookReasonableReturnSteps := false, usedOrBenefited := false} = Outcome.otherLawGoverns))

-- individual used the consideration (P05 P06): condition (iii) fails
#guard (decide (outcome {errorInTransmission := true, individualInAutomatedTransaction := true, errorMadeByIndividual := true, promptlyNotified := true, tookReasonableReturnSteps := true, usedOrBenefited := true} = Outcome.otherLawGoverns))

-- not an automated transaction with individual (P03 P06): paragraph (2) only for individual in automated transaction
#guard (decide (outcome {errorInTransmission := true, individualInAutomatedTransaction := false, errorMadeByIndividual := true, promptlyNotified := true, tookReasonableReturnSteps := true, usedOrBenefited := false} = Outcome.otherLawGoverns))

-- error not made by individual (P03 P06): paragraph (2) needs an error made by the individual
#guard (decide (outcome {errorInTransmission := true, individualInAutomatedTransaction := true, errorMadeByIndividual := false, promptlyNotified := true, tookReasonableReturnSteps := true, usedOrBenefited := false} = Outcome.otherLawGoverns))

-- paragraph (1) met, paragraph (2) fails (P02 P03): paragraph (1) alone suffices
#guard (decide (outcome {errorInTransmission := true, agreedSecurityProcedure := true, thisPartyConformed := true, wouldHaveDetected := true, individualInAutomatedTransaction := true, errorMadeByIndividual := true, promptlyNotified := true, tookReasonableReturnSteps := true, usedOrBenefited := true} = Outcome.mayAvoid))

-- both paragraphs met (P02 P03): either paragraph allows avoidance
#guard (decide (outcome {errorInTransmission := true, agreedSecurityProcedure := true, thisPartyConformed := true, wouldHaveDetected := true, individualInAutomatedTransaction := true, errorMadeByIndividual := true, promptlyNotified := true, tookReasonableReturnSteps := true} = Outcome.mayAvoid))

end CaliforniaLaw.CIV.S1633_10
