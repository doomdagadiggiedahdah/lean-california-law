/-!
# Business and Professions Code § 17538.6

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 1 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) It is unlawful for any person conducting business in this state to require or request a consumer to issue a postdated check unless (1) the person accepting the check advises the consumer in writing that the check may be cashed immediately, notwithstanding the postdating, unless the consumer files a postdating order with the consumer’s bank pursuant to Section 4401 of the Commercial Code, and (2) either of the following occurs:

**P02** (A) Receipt of the advice is acknowledged by the
consumer in writing.

**P03** (B) The advice is clearly printed on an invoice for goods or services that is provided to the consumer at the same time that the check is solicited.

**P04** (b) This section shall not apply to any person who requires or requests a consumer to issue a postdated check if the recipient of the check does not submit the check for collection or cause it to be submitted for collection until on or after its date.

**P05** (c) As used in this section:

**P06** (1) “Bank” means any person engaged in the business of banking and includes, in addition to a commercial bank, a savings and loan association, savings bank, or credit union.

**P07** (2) “Check” means a draft, other than a documentary draft, payable on
demand drawn on a bank, even though it is described by another term, such as “share draft” or “negotiable order of withdrawal.”
-/

/-!
## Choices made where the text is open

- Subdivision (b) is read as: no violation unless the check was submitted for collection before its date. Confirm.
- The advice must be given with or before the request/acceptance; the text gives no timing for the written advice (1) or for the acknowledgment (A). Header has no timing facts.
- Header has no fact for whether the payee is a "bank" (P06); the drawee-bank part is folded into isCheckAsDefined.
- Advice clearly printed on the invoice at solicitation but advisedInWriting false, check submitted early: printing the advice on an invoice is itself written advice, so it is unclear whether (1) is met.
-/

/-!
## Points a checker marked as unclear or missing

- P04 turns on later conduct (submission timing); the model evaluates unlawfulness after the fact, treating a check never submitted early as exempt. This is the literal reading.
- P06 'bank' definition is folded into the single isCheckAsDefined Boolean.
-/

namespace CaliforniaLaw.BPC.S17538_6

/-- Facts about a person who requires or requests a postdated check. -/
structure Case where
  /-- Person conducts business in California (P01). -/
  inState : Bool := true
  /-- Person required or requested a consumer to issue a postdated check (P01). -/
  requestedPostdatedCheck : Bool := false
  /-- The instrument is a "check": a draft, other than a documentary draft, payable on demand drawn on a bank (including share draft, negotiable order of withdrawal) (P07). -/
  isCheckAsDefined : Bool := true
  /-- The recipient advised the consumer in writing that the check may be cashed immediately notwithstanding postdating unless the consumer files a postdating order with their bank under Commercial Code 4401 (P01). -/
  advisedInWriting : Bool := false
  /-- The consumer acknowledged receipt of the advice in writing (P02). -/
  consumerAcknowledgedInWriting : Bool := false
  /-- The advice is clearly printed on an invoice for goods or services given to the consumer at the same time the check is solicited (P03). -/
  adviceOnInvoiceAtSolicitation : Bool := false
  /-- The recipient submitted, or caused submission of, the check for collection before its date (P04). -/
  submittedBeforeCheckDate : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person's request is unlawful under subdivision (a) (true = unlawful). Does not cover penalties. -/
-- "It is unlawful for any person conducting business in this state to require or request a
-- consumer to issue a postdated check unless (1) the person accepting the check advises the
-- consumer in writing ... and (2) either of the following occurs: (A) Receipt of the advice is
-- acknowledged by the consumer in writing. (B) The advice is clearly printed on an invoice ..."
-- "(b) This section shall not apply to any person who requires or requests ... if the recipient
-- of the check does not submit the check for collection ... until on or after its date."
-- "Check" per (c)(2) is a defined term. Reading: the (b) exemption applies exactly when the
-- check was not submitted before its date.
def requestUnlawful (c : Case) : Bool :=
  c.inState && c.requestedPostdatedCheck && c.isCheckAsDefined
    && c.submittedBeforeCheckDate
    && !(c.advisedInWriting && (c.consumerAcknowledgedInWriting || c.adviceOnInvoiceAtSolicitation))

#guard requestUnlawful { requestedPostdatedCheck := true, submittedBeforeCheckDate := true } = true
#guard requestUnlawful { requestedPostdatedCheck := true, submittedBeforeCheckDate := false } = false
#guard requestUnlawful { requestedPostdatedCheck := true, submittedBeforeCheckDate := true, advisedInWriting := true, consumerAcknowledgedInWriting := true } = false
#guard requestUnlawful { requestedPostdatedCheck := true, submittedBeforeCheckDate := true, advisedInWriting := true, adviceOnInvoiceAtSolicitation := true } = false
#guard requestUnlawful { requestedPostdatedCheck := true, submittedBeforeCheckDate := true, advisedInWriting := true } = true
#guard requestUnlawful { requestedPostdatedCheck := true, submittedBeforeCheckDate := true, consumerAcknowledgedInWriting := true } = true
#guard requestUnlawful { submittedBeforeCheckDate := true } = false
#guard requestUnlawful { requestedPostdatedCheck := true, submittedBeforeCheckDate := true, inState := false } = false
#guard requestUnlawful { requestedPostdatedCheck := true, submittedBeforeCheckDate := true, isCheckAsDefined := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no request (P01): no postdated check required or requested
#guard (requestUnlawful {} == false)

-- request, no advice, cashed early (P01 P04): no written advice and (b) not met
#guard (requestUnlawful {requestedPostdatedCheck := true, submittedBeforeCheckDate := true} == true)

-- request, no advice, held until date (P01 P04): (b): check not submitted until on or after its date
#guard (requestUnlawful {requestedPostdatedCheck := true} == false)

-- advised and acknowledged (P01 P02): (1) and (2)(A) met
#guard (requestUnlawful {requestedPostdatedCheck := true, submittedBeforeCheckDate := true, advisedInWriting := true, consumerAcknowledgedInWriting := true} == false)

-- advised, advice on invoice (P01 P03): (1) and (2)(B) met
#guard (requestUnlawful {requestedPostdatedCheck := true, submittedBeforeCheckDate := true, advisedInWriting := true, adviceOnInvoiceAtSolicitation := true} == false)

-- advised, neither acknowledgment nor invoice (P01 P02 P03): (2) not met
#guard (requestUnlawful {requestedPostdatedCheck := true, submittedBeforeCheckDate := true, advisedInWriting := true} == true)

-- acknowledgment without advice (P01 P02): (1) written advice missing
#guard (requestUnlawful {requestedPostdatedCheck := true, submittedBeforeCheckDate := true, consumerAcknowledgedInWriting := true} == true)

-- all safeguards (P01 P02 P03): both conditions met
#guard (requestUnlawful {requestedPostdatedCheck := true, submittedBeforeCheckDate := true, advisedInWriting := true, consumerAcknowledgedInWriting := true, adviceOnInvoiceAtSolicitation := true} == false)

-- business not in state (P01): applies to business in this state
#guard (requestUnlawful {inState := false, requestedPostdatedCheck := true, submittedBeforeCheckDate := true} == false)

-- instrument not a check (P01 P07): only checks as defined
#guard (requestUnlawful {isCheckAsDefined := false, requestedPostdatedCheck := true, submittedBeforeCheckDate := true} == false)

-- submitted early without request (P01): no request
#guard (requestUnlawful {submittedBeforeCheckDate := true} == false)

-- advised and acknowledged, held until date (P01 P02 P04): compliant and exempt
#guard (requestUnlawful {requestedPostdatedCheck := true, advisedInWriting := true, consumerAcknowledgedInWriting := true} == false)

-- advised only, held until date (P01 P04): (b) exemption
#guard (requestUnlawful {requestedPostdatedCheck := true, advisedInWriting := true} == false)

-- advised and acknowledged, out of state (P01): not in state and compliant
#guard (requestUnlawful {inState := false, requestedPostdatedCheck := true, submittedBeforeCheckDate := true, advisedInWriting := true, consumerAcknowledgedInWriting := true} == false)

-- invoice and acknowledgment but no separate advice flag, held (P04): (b) exemption
#guard (requestUnlawful {requestedPostdatedCheck := true, consumerAcknowledgedInWriting := true, adviceOnInvoiceAtSolicitation := true} == false)

end CaliforniaLaw.BPC.S17538_6
