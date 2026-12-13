/-!
# Commercial Code § 3405

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) In this section:
(1) “Employee” includes an independent contractor and employee of an independent contractor retained by the employer.

**P02** (2) “Fraudulent indorsement” means (A) in the case of an instrument payable to the employer, a forged indorsement purporting to be that of the employer, or (B) in the case of an instrument with respect to which the employer is the issuer, a forged indorsement purporting to be that
of the person identified as payee.

**P03** (3) “Responsibility” with respect to instruments means authority (A) to sign or indorse instruments on behalf of the employer, (B) to process instruments received by the employer for bookkeeping purposes, for deposit to an account, or for other disposition, (C) to prepare or process instruments for issue in the name of the employer, (D) to supply information determining the names or addresses of payees of instruments to be issued in the name of the employer, (E) to control the disposition of instruments to be issued in the name of the employer, or (F) to act otherwise with respect to instruments in a responsible capacity. “Responsibility” does not include authority that merely allows an employee to have access to instruments or blank or incomplete instrument forms that are being stored or transported or are part of incoming or outgoing mail, or similar access.

**P04** (b) For the purpose of determining the rights and liabilities of a person who, in good faith, pays an instrument or takes it for value or for collection, if an employer entrusted an employee with responsibility with respect to the instrument and the employee or a person acting in concert with the employee makes a fraudulent indorsement of the instrument, the indorsement is effective as the indorsement of the person to whom the instrument is payable if it is made in the name of that person.

**P05** If the person paying the instrument or taking it for value or for collection fails to exercise ordinary care in paying or taking the instrument and that failure contributes to loss resulting from the fraud, the person bearing the loss may recover from the person failing to exercise ordinary care to the extent the failure to exercise ordinary care contributed to the loss.

**P06** (c) Under subdivision (b), an
indorsement is made in the name of the person to whom an instrument is payable if (1) it is made in a name substantially similar to the name of that person or (2) the instrument, whether or not indorsed, is deposited in a depositary bank to an account in a name substantially similar to the name of that person.
-/

/-!
## Choices made where the text is open

- P05 (recovery for lack of ordinary care) is not clearly limited to cases where the indorsement is effective under (b). I assumed it is, so mayRecoverFromCarelessParty needs indorsementEffective = 1. Please confirm.
- "Entrusted an employee with responsibility": I treated any authority A-F as enough, even if the employee also has mere access. Please confirm.
- The list of facts has no field saying who bears the loss, so P05 cannot say who may recover. I only model whether recovery is allowed.
- Whether `indorsementEffective` should return 0 when the payer/taker did not act in good faith: (b) only governs rights of good-faith payers/takers, but does not say the indorsement is ineffective otherwise.
- Whether `mayRecoverFromCarelessParty` requires the indorsement to be effective under (b) (P05 sits inside (b) but does not restate its conditions).
-/

/-!
## Points a checker marked as unclear or missing

- P06(2) treats a deposit to a similar-name account 'whether or not indorsed' as an indorsement in the payee's name, but P04 still requires that a 'fraudulent indorsement' be made. The code needs a forged indorsement (forgedAsEmployer/forgedAsPayee) even when the instrument was deposited with no indorsement at all. The text leaves open whether an unindorsed deposit can trigger P04; the code's reading is a fair one.
- P05 is gated on the indorsement being effective under P04, which also requires good faith. P05 sits inside subdivision (b), so reading it as applying only in (b) situations is fair.
- P05 recovery is 'to the extent' the failure contributed. The model gives only a yes/no, not the proportion.
-/

namespace CaliforniaLaw.COM.S3405

/-- Kinds of authority an employee may hold regarding instruments (P03). -/
inductive Authority where
  /-- Authority to sign or indorse instruments on behalf of the employer (A). -/
  | signOrIndorse
  /-- Authority to process received instruments for bookkeeping, deposit or other disposition (B). -/
  | processReceived
  /-- Authority to prepare or process instruments for issue in the employer's name (C). -/
  | prepareForIssue
  /-- Authority to supply information determining names or addresses of payees (D). -/
  | supplyPayeeInfo
  /-- Authority to control disposition of instruments to be issued (E). -/
  | controlDisposition
  /-- Authority to act otherwise with respect to instruments in a responsible capacity (F). -/
  | otherResponsibleCapacity
  /-- Authority only allowing access to instruments or blank/incomplete forms being stored, transported, or in mail, or similar access; this is NOT responsibility (P03). -/
  | mereAccess
  deriving DecidableEq, Repr

/-- A fraudulent indorsement situation. -/
structure Case where
  /-- The person who made or took part is an employee, including an independent contractor or an independent contractor's employee retained by the employer (P01). -/
  isEmployee : Bool := false
  /-- The kinds of authority the employer gave that employee regarding the instrument (P03, P04). -/
  authorities : List Authority := []
  /-- The instrument is payable to the employer (P02A). -/
  payableToEmployer : Bool := false
  /-- The employer is the issuer of the instrument (P02B). -/
  employerIsIssuer : Bool := false
  /-- The indorsement is forged and purports to be that of the employer (P02A). -/
  forgedAsEmployer : Bool := false
  /-- The indorsement is forged and purports to be that of the payee identified by the employer-issuer (P02B). -/
  forgedAsPayee : Bool := false
  /-- The indorsement was made by the employee or a person acting in concert with the employee (P04). -/
  madeByEmployeeOrConfederate : Bool := false
  /-- The indorsement is made in a name substantially similar to the name of the person to whom the instrument is payable (P06(1)). -/
  nameSubstantiallySimilar : Bool := false
  /-- The instrument, indorsed or not, was deposited in a depositary bank to an account in a name substantially similar to the payee's name (P06(2)). -/
  depositedToSimilarNameAccount : Bool := false
  /-- The person paying or taking the instrument for value or collection acted in good faith (P04). -/
  goodFaith : Bool := false
  /-- That person failed to exercise ordinary care in paying or taking the instrument (P05). -/
  failedOrdinaryCare : Bool := false
  /-- That failure contributed to the loss resulting from the fraud (P05). -/
  failureContributedToLoss : Bool := false
  deriving DecidableEq, Repr

/- "'Responsibility' with respect to instruments means authority (A) to sign or indorse ...,
   (B) to process ..., (C) to prepare or process ..., (D) to supply information ..., (E) to control ...,
   or (F) to act otherwise ... in a responsible capacity. 'Responsibility' does not include authority
   that merely allows an employee to have access to instruments ..."
   Any one of A-F suffices; mereAccess alone does not. -/
def hasResponsibility (c : Case) : Bool :=
  c.authorities.any (fun a => a != Authority.mereAccess)

/- "'Fraudulent indorsement' means (A) in the case of an instrument payable to the employer, a forged
   indorsement purporting to be that of the employer, or (B) in the case of an instrument with respect
   to which the employer is the issuer, a forged indorsement purporting to be that of the person
   identified as payee." -/
def isFraudulentIndorsement (c : Case) : Bool :=
  (c.payableToEmployer && c.forgedAsEmployer) || (c.employerIsIssuer && c.forgedAsPayee)

/- "an indorsement is made in the name of the person to whom an instrument is payable if (1) it is made
   in a name substantially similar ... or (2) the instrument, whether or not indorsed, is deposited in a
   depositary bank to an account in a name substantially similar ..." -/
def madeInPayeeName (c : Case) : Bool :=
  c.nameSubstantiallySimilar || c.depositedToSimilarNameAccount

/-- Whether the fraudulent indorsement is effective as the indorsement of the person to whom the instrument is payable, for deciding rights and liabilities of a good-faith payer or taker (P04, P06): employer entrusted employee with responsibility, indorsement fraudulent and made by employee or confederate, in the payee's name per P06. 1 = effective, 0 = not. Does NOT cover loss reallocation. -/
/- "(b) For the purpose of determining the rights and liabilities of a person who, in good faith, pays an
   instrument or takes it for value or for collection, if an employer entrusted an employee with
   responsibility with respect to the instrument and the employee or a person acting in concert with the
   employee makes a fraudulent indorsement of the instrument, the indorsement is effective as the
   indorsement of the person to whom the instrument is payable if it is made in the name of that person."
   "Employee" includes an independent contractor (P01), reflected in isEmployee. -/
def indorsementEffective (c : Case) : Nat :=
  if c.goodFaith && c.isEmployee && hasResponsibility c && isFraudulentIndorsement c
      && c.madeByEmployeeOrConfederate && madeInPayeeName c then 1 else 0

/-- Whether the person bearing the loss may recover from the payer or taker who failed to exercise ordinary care, to the extent the failure contributed (P05). 1 = may recover, 0 = may not. Does NOT give the amount. -/
/- "If the person paying the instrument or taking it for value or for collection fails to exercise
   ordinary care in paying or taking the instrument and that failure contributes to loss resulting from
   the fraud, the person bearing the loss may recover from the person failing to exercise ordinary care
   to the extent the failure ... contributed to the loss."
   Reading: P05 sits inside (b), so it applies only where the indorsement is effective under (b). -/
def mayRecoverFromCarelessParty (c : Case) : Nat :=
  if indorsementEffective c == 1 && c.failedOrdinaryCare && c.failureContributedToLoss then 1 else 0

def fullCase : Case :=
  { isEmployee := true, authorities := [Authority.signOrIndorse], payableToEmployer := true,
    forgedAsEmployer := true, madeByEmployeeOrConfederate := true,
    nameSubstantiallySimilar := true, goodFaith := true }

#guard indorsementEffective fullCase == 1
#guard indorsementEffective { fullCase with authorities := [Authority.mereAccess] } == 0
#guard indorsementEffective { fullCase with authorities := [] } == 0
#guard indorsementEffective { fullCase with authorities := [Authority.mereAccess, Authority.processReceived] } == 1
#guard indorsementEffective { fullCase with isEmployee := false } == 0
#guard indorsementEffective { fullCase with nameSubstantiallySimilar := false } == 0
#guard indorsementEffective { fullCase with nameSubstantiallySimilar := false, depositedToSimilarNameAccount := true } == 1
#guard indorsementEffective { fullCase with goodFaith := false } == 0
#guard indorsementEffective { fullCase with forgedAsEmployer := false } == 0
#guard indorsementEffective { fullCase with payableToEmployer := false, employerIsIssuer := true, forgedAsEmployer := false, forgedAsPayee := true } == 1
#guard mayRecoverFromCarelessParty fullCase == 0
#guard mayRecoverFromCarelessParty { fullCase with failedOrdinaryCare := true, failureContributedToLoss := true } == 1
#guard mayRecoverFromCarelessParty { fullCase with failedOrdinaryCare := true } == 0
#guard mayRecoverFromCarelessParty { fullCase with failedOrdinaryCare := true, failureContributedToLoss := true, isEmployee := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- employee with signing authority forges employer indorsement, similar name (P01 P02 P03 P04 P06): all elements of (b) met with (c)(1)
#guard (indorsementEffective {isEmployee := true, authorities := [Authority.signOrIndorse], payableToEmployer := true, forgedAsEmployer := true, madeByEmployeeOrConfederate := true, nameSubstantiallySimilar := true, goodFaith := true} == 1)

-- mere access only is not responsibility (P03 P04): responsibility does not include mere access
#guard (indorsementEffective {isEmployee := true, authorities := [Authority.mereAccess], payableToEmployer := true, forgedAsEmployer := true, madeByEmployeeOrConfederate := true, nameSubstantiallySimilar := true, goodFaith := true} == 0)

-- no authority at all (P04): employer did not entrust responsibility
#guard (indorsementEffective {isEmployee := true, authorities := [], payableToEmployer := true, forgedAsEmployer := true, madeByEmployeeOrConfederate := true, nameSubstantiallySimilar := true, goodFaith := true} == 0)

-- mere access plus processing authority (P03 P04): (B) processing authority is responsibility
#guard (indorsementEffective {isEmployee := true, authorities := [Authority.mereAccess, Authority.processReceived], payableToEmployer := true, forgedAsEmployer := true, madeByEmployeeOrConfederate := true, nameSubstantiallySimilar := true, goodFaith := true} == 1)

-- supply payee info authority, employer is issuer, forged payee (P02 P03 P04 P06): (D) authority and fraudulent indorsement under (a)(2)(B)
#guard (indorsementEffective {isEmployee := true, authorities := [Authority.supplyPayeeInfo], employerIsIssuer := true, forgedAsPayee := true, madeByEmployeeOrConfederate := true, nameSubstantiallySimilar := true, goodFaith := true} == 1)

-- other responsible capacity authority (P03 P04): (F) is responsibility
#guard (indorsementEffective {isEmployee := true, authorities := [Authority.otherResponsibleCapacity], payableToEmployer := true, forgedAsEmployer := true, madeByEmployeeOrConfederate := true, nameSubstantiallySimilar := true, goodFaith := true} == 1)

-- control disposition authority, deposited to similar account (P03 P04 P06): (c)(2) deposit in substantially similar name counts as payee's name
#guard (indorsementEffective {isEmployee := true, authorities := [Authority.controlDisposition], employerIsIssuer := true, forgedAsPayee := true, madeByEmployeeOrConfederate := true, depositedToSimilarNameAccount := true, goodFaith := true} == 1)

-- neither similar name nor similar account (P04 P06): not made in the name of the payee
#guard (indorsementEffective {isEmployee := true, authorities := [Authority.signOrIndorse], payableToEmployer := true, forgedAsEmployer := true, madeByEmployeeOrConfederate := true, goodFaith := true} == 0)

-- indorsement not by employee or confederate (P04): must be made by employee or person acting in concert
#guard (indorsementEffective {isEmployee := true, authorities := [Authority.signOrIndorse], payableToEmployer := true, forgedAsEmployer := true, nameSubstantiallySimilar := true, goodFaith := true} == 0)

-- not an employee (P01 P04): employer must entrust an employee
#guard (indorsementEffective {authorities := [Authority.prepareForIssue], payableToEmployer := true, forgedAsEmployer := true, madeByEmployeeOrConfederate := true, nameSubstantiallySimilar := true, goodFaith := true} == 0)

-- independent contractor counts as employee, prepare for issue (P01 P03 P04): (C) authority, employee includes contractor
#guard (indorsementEffective {isEmployee := true, authorities := [Authority.prepareForIssue], employerIsIssuer := true, forgedAsPayee := true, madeByEmployeeOrConfederate := true, nameSubstantiallySimilar := true, goodFaith := true} == 1)

-- no forged indorsement of the right kind (P02 P04): no forged indorsement, so not fraudulent indorsement
#guard (indorsementEffective {isEmployee := true, authorities := [Authority.signOrIndorse], payableToEmployer := true, madeByEmployeeOrConfederate := true, nameSubstantiallySimilar := true, goodFaith := true} == 0)

-- careless taker still gets effective indorsement (P04 P05): lack of ordinary care only reallocates loss under P05
#guard (indorsementEffective {isEmployee := true, authorities := [Authority.signOrIndorse], payableToEmployer := true, forgedAsEmployer := true, madeByEmployeeOrConfederate := true, nameSubstantiallySimilar := true, goodFaith := true, failedOrdinaryCare := true, failureContributedToLoss := true} == 1)

-- recover from careless taker whose failure contributed (P04 P05): P05 recovery
#guard (mayRecoverFromCarelessParty {isEmployee := true, authorities := [Authority.signOrIndorse], payableToEmployer := true, forgedAsEmployer := true, madeByEmployeeOrConfederate := true, nameSubstantiallySimilar := true, goodFaith := true, failedOrdinaryCare := true, failureContributedToLoss := true} == 1)

-- careless but failure did not contribute (P05): failure must contribute to loss
#guard (mayRecoverFromCarelessParty {isEmployee := true, authorities := [Authority.signOrIndorse], payableToEmployer := true, forgedAsEmployer := true, madeByEmployeeOrConfederate := true, nameSubstantiallySimilar := true, goodFaith := true, failedOrdinaryCare := true} == 0)

-- ordinary care exercised (P05): no failure of ordinary care
#guard (mayRecoverFromCarelessParty {isEmployee := true, authorities := [Authority.signOrIndorse], payableToEmployer := true, forgedAsEmployer := true, madeByEmployeeOrConfederate := true, nameSubstantiallySimilar := true, goodFaith := true} == 0)

end CaliforniaLaw.COM.S3405
