/-!
# Commercial Code § 5107

Status: **passed**

## The law

Stats. 1996, Ch. 176, Sec. 7 (SB 1599, 1995-96 session). In force from 1997-01-01.

**P01** (a) A confirmer is directly obligated on a letter of credit and has the rights and obligations of an issuer to the extent of its confirmation.

**P02** The confirmer also has rights against and obligations to the issuer as if the issuer were an applicant and the confirmer had issued the letter of credit at the request and for the account of the issuer.

**P03** (b) A nominated person who is not a confirmer is not obligated to honor or otherwise give value for a presentation.

**P04** (c) A person requested to advise may decline to act as an adviser.

**P05** An adviser that is not a confirmer is not obligated to honor or give value for a presentation.

**P06** An adviser undertakes to the issuer and to the beneficiary accurately to advise the terms of the letter of credit, confirmation, amendment, or advice received by that person and undertakes to the beneficiary to check the apparent authenticity of the request to advise.

**P07** Even if the advice is inaccurate,
the letter of credit, confirmation, or amendment is enforceable as issued.

**P08** (d) A person who notifies a transferee beneficiary of the terms of a letter of credit, confirmation, amendment, or advice has the rights and obligations of an adviser under subdivision (c).

**P09** The terms in the notice to the transferee beneficiary may differ from the terms in any notice to the transferor beneficiary to the extent permitted by the letter of credit, confirmation, amendment, or advice received by the person who so notifies.
-/

/-!
## Choices made where the text is open

- P04: the header has no fact for whether a requested person actually acted as adviser. I treated "requested and did not decline" as acting as adviser. Is silence or inaction enough?
- P08: a person who notifies a transferee beneficiary has the adviser's undertakings even if they declined as adviser earlier. I allowed that. Confirm.
- P07: I made enforceableAsIssued always true, since the text says it holds even if the advice is inaccurate and gives no case where it fails.
- P01: "to the extent of its confirmation" limits the confirmer's obligation; the header has no amount fact.
- Whether `obligatedToHonor` should be false for a person with no role at all (not confirmer, nominated person or adviser); the section speaks only to the listed roles.
-/

/-!
## Points a checker marked as unclear or missing

- 'to the extent of its confirmation' (P01) is not quantified. obligatedToHonor is a plain boolean.
- A person who acts as adviser without having been requested cannot be expressed. Who the adviser's undertakings run to (P06: issuer and beneficiary, authenticity check to the beneficiary only) and the P09 limit on differing terms are not modelled.
-/

namespace CaliforniaLaw.COM.S5107

/-- A person's role on a letter of credit (COM 5107). -/
structure Case where
  /-- The person is a confirmer of the letter of credit (P01). -/
  isConfirmer : Bool := false
  /-- The person is a nominated person (P03). -/
  isNominatedPerson : Bool := false
  /-- The person was requested to advise (P04). -/
  requestedToAdvise : Bool := false
  /-- The person declined to act as adviser (P04). -/
  declinedToAdvise : Bool := false
  /-- The person notified a transferee beneficiary of the terms of the letter, confirmation, amendment or advice (P08). -/
  notifiedTransfereeBeneficiary : Bool := false
  /-- The advice given was inaccurate (P07). -/
  adviceInaccurate : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person is obligated to honor or give value for a presentation: true for a confirmer (to the extent of its confirmation); false for a nominated person or adviser who is not a confirmer (P01, P03, P05). Does NOT give the amount. -/
-- "A confirmer is directly obligated on a letter of credit and has the rights and obligations of an
-- issuer"; "A nominated person who is not a confirmer is not obligated to honor"; "An adviser that is not
-- a confirmer is not obligated to honor or give value for a presentation."
def obligatedToHonor (c : Case) : Bool :=
  c.isConfirmer

/-- Whether the person has the adviser's undertakings (to advise the terms accurately and check apparent authenticity of the request): true if they acted as an adviser without declining, or notified a transferee beneficiary (P04, P06, P08). -/
-- "A person requested to advise may decline to act as an adviser." "A person who notifies a transferee
-- beneficiary ... has the rights and obligations of an adviser under subdivision (c)."
-- Reading: requested and not declined means acted as adviser; notifying a transferee suffices regardless.
def hasAdviserUndertakings (c : Case) : Bool :=
  (c.requestedToAdvise && !c.declinedToAdvise) || c.notifiedTransfereeBeneficiary

/-- Whether the letter of credit, confirmation or amendment is enforceable as issued despite the advice (P07). -/
-- "Even if the advice is inaccurate, the letter of credit, confirmation, or amendment is enforceable as issued."
def enforceableAsIssued (c : Case) : Bool :=
  c.adviceInaccurate || true

#guard obligatedToHonor { isConfirmer := true } == true
#guard obligatedToHonor { isNominatedPerson := true } == false
#guard obligatedToHonor { requestedToAdvise := true } == false
#guard obligatedToHonor { isConfirmer := true, isNominatedPerson := true } == true
#guard obligatedToHonor {} == false
#guard hasAdviserUndertakings { requestedToAdvise := true } == true
#guard hasAdviserUndertakings { requestedToAdvise := true, declinedToAdvise := true } == false
#guard hasAdviserUndertakings { requestedToAdvise := true, declinedToAdvise := true, notifiedTransfereeBeneficiary := true } == true
#guard hasAdviserUndertakings { notifiedTransfereeBeneficiary := true } == true
#guard hasAdviserUndertakings {} == false
#guard enforceableAsIssued { adviceInaccurate := true } == true
#guard enforceableAsIssued {} == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- confirmer obligated (P01): confirmer directly obligated on the letter of credit
#guard (obligatedToHonor ({isConfirmer := true} : Case) == true)

-- nominated non-confirmer (P03): nominated person who is not a confirmer is not obligated
#guard (obligatedToHonor ({isNominatedPerson := true} : Case) == false)

-- nominated confirmer (P01 P03): confirmer is obligated
#guard (obligatedToHonor ({isConfirmer := true, isNominatedPerson := true} : Case) == true)

-- adviser non-confirmer (P05): adviser not a confirmer is not obligated
#guard (obligatedToHonor ({requestedToAdvise := true} : Case) == false)

-- adviser who is confirmer (P01 P05): confirmer is obligated
#guard (obligatedToHonor ({isConfirmer := true, requestedToAdvise := true} : Case) == true)

-- adviser undertakings (P04 P06): acting adviser undertakes to advise accurately
#guard (hasAdviserUndertakings ({requestedToAdvise := true} : Case) == true)

-- declined to advise (P04): may decline to act as adviser
#guard (hasAdviserUndertakings ({requestedToAdvise := true, declinedToAdvise := true} : Case) == false)

-- notified transferee beneficiary (P08): has rights and obligations of an adviser
#guard (hasAdviserUndertakings ({notifiedTransfereeBeneficiary := true} : Case) == true)

-- declined but notified transferee (P04 P08): notifying a transferee beneficiary independently gives adviser obligations
#guard (hasAdviserUndertakings ({requestedToAdvise := true, declinedToAdvise := true, notifiedTransfereeBeneficiary := true} : Case) == true)

-- no role, no undertakings (P06): not an adviser or notifier
#guard (hasAdviserUndertakings ({} : Case) == false)

-- inaccurate advice still enforceable (P07): even if advice inaccurate, enforceable as issued
#guard (enforceableAsIssued ({requestedToAdvise := true, adviceInaccurate := true} : Case) == true)

-- accurate advice enforceable (P07): enforceable as issued
#guard (enforceableAsIssued ({requestedToAdvise := true, adviceInaccurate := false} : Case) == true)

end CaliforniaLaw.COM.S5107
