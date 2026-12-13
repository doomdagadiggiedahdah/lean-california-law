/-!
# Commercial Code § 3115

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) ‛Incomplete instrument‛ means a signed writing, whether or not issued by the signer, the contents of which show at the time of signing that it is incomplete but that the signer intended it to be completed by the addition of words or numbers.

**P02** (b) Subject to subdivision (c), if an incomplete instrument is an instrument under Section 3104, it may be enforced according to its terms if it is not completed, or according to its terms as augmented by completion.

**P03** If an incomplete
instrument is not an instrument under Section 3104, but, after completion, the requirements of Section 3104 are met, the instrument may be enforced according to its terms as augmented by completion.

**P04** (c) If words or numbers are added to an incomplete instrument without authority of the signer, there is an alteration of the incomplete instrument under Section 3407.

**P05** (d) The burden of establishing that words or numbers were added to an incomplete instrument without authority of the signer is on the person asserting the lack of authority.
-/

/-!
## Choices made where the text is open

- P02 says an incomplete instrument that is a 3104 instrument "may be enforced as written if not completed, or as augmented by completion". Modelled: if completed with authority it is enforceable as completed, without checking 3104 again after completion.
- An incomplete instrument that is not a 3104 instrument and is never completed (or whose completion fails 3104) is reported as notEnforceableUnderThisSection; the section is silent, so a person should confirm.
- Whether a completion without authority that is not established (burden under P05 unmet) is treated as authorized: modelled yes.
- Whether the "signed writing" requirement and "contents show incomplete" are judged by a court is left to the facts supplied.
- Incomplete instrument that is not a 3104 instrument as written, completed without authority (established): P03 is not expressly "subject to subdivision (c)", so whether the result is alteration or enforcement as completed/not enforceable is not settled.
- Instrument under 3104 as written, completed with authority, but no longer meeting 3104 after completion: P02 does not say.
- Lack of authority "established" while the instrument was never completed: facts inconsistent.
-/

/-!
## Points a checker marked as unclear or missing

- P02 is expressly 'subject to subdivision (c)' and P03 is not. The code applies the P04 alteration result before both P02 and P03. P04 is stated unconditionally ('there is an alteration'), so returning alterationUnder3407 for any unauthorized completion is a fair reading.
- an instrument that is a 3104 instrument as written but fails 3104 after completion is still returned as enforceableAsCompleted under P02. P02 literally allows enforcement 'as augmented by completion' for any incomplete instrument that is a 3104 instrument, so this follows the text.
- P05 is modelled by counting lack of authority only when the asserting party has established it (lackOfAuthorityEstablished). Otherwise the completion is treated as authorized. That is consistent with where P05 puts the burden.
-/

namespace CaliforniaLaw.COM.S3115

/-- How an instrument may be enforced (P02-P04). -/
inductive Enforcement where
  /-- Not an incomplete instrument under (a), so this section gives no answer. -/
  | notIncompleteInstrument
  /-- Enforceable according to its terms as written, because it was not completed (P02). -/
  | enforceableAsWritten
  /-- Enforceable according to its terms as augmented by authorized completion (P02, P03). -/
  | enforceableAsCompleted
  /-- Words or numbers were added without authority, so there is an alteration under Section 3407 (P04). -/
  | alterationUnder3407
  /-- Incomplete instrument that is not an instrument under 3104 and does not meet 3104 after completion (or was not completed): not enforceable under this section. -/
  | notEnforceableUnderThisSection
  deriving DecidableEq, Repr

/-- Facts about a possibly incomplete instrument. -/
structure Case where
  /-- It is a signed writing, whether or not issued by the signer (P01). -/
  signedWriting : Bool := true
  /-- Its contents show at the time of signing that it is incomplete (P01). -/
  contentsShowIncomplete : Bool := false
  /-- The signer intended it to be completed by adding words or numbers (P01). -/
  signerIntendedCompletion : Bool := false
  /-- As written (before any completion) it is an instrument under Section 3104 (P02). -/
  instrumentUnder3104AsWritten : Bool := false
  /-- After completion it meets the requirements of Section 3104 (P03). Only meaningful if completed. -/
  meetsUnder3104AfterCompletion : Bool := false
  /-- Words or numbers were in fact added to complete it (P02). -/
  completed : Bool := false
  /-- It is established, by the person asserting lack of authority (who bears the burden), that the added words or numbers were added without the signer's authority (P04, P05). False if not established. -/
  lackOfAuthorityEstablished : Bool := false
  deriving DecidableEq, Repr

/-- How the incomplete instrument may be enforced (P01-P05). Does NOT cover the effects of alteration under Section 3407 or holder-in-due-course questions. -/
-- P01: "'Incomplete instrument' means a signed writing, whether or not issued by the signer, the
-- contents of which show at the time of signing that it is incomplete but that the signer intended
-- it to be completed by the addition of words or numbers."
-- P02: "Subject to subdivision (c), if an incomplete instrument is an instrument under Section 3104,
-- it may be enforced according to its terms if it is not completed, or according to its terms as
-- augmented by completion."
-- P03: "If an incomplete instrument is not an instrument under Section 3104, but, after completion,
-- the requirements of Section 3104 are met, the instrument may be enforced according to its terms as
-- augmented by completion."
-- P04: "If words or numbers are added to an incomplete instrument without authority of the signer,
-- there is an alteration of the incomplete instrument under Section 3407."
-- P05: burden on the person asserting lack of authority: so lack of authority counts only if
-- established (lackOfAuthorityEstablished).
def enforcement (c : Case) : Enforcement :=
  if !(c.signedWriting && c.contentsShowIncomplete && c.signerIntendedCompletion) then
    Enforcement.notIncompleteInstrument
  else if c.completed && c.lackOfAuthorityEstablished then
    Enforcement.alterationUnder3407
  else if c.instrumentUnder3104AsWritten then
    if c.completed then Enforcement.enforceableAsCompleted
    else Enforcement.enforceableAsWritten
  else if c.completed && c.meetsUnder3104AfterCompletion then
    Enforcement.enforceableAsCompleted
  else Enforcement.notEnforceableUnderThisSection

#guard enforcement {} = Enforcement.notIncompleteInstrument
#guard enforcement { contentsShowIncomplete := true } = Enforcement.notIncompleteInstrument
#guard enforcement { contentsShowIncomplete := true, signerIntendedCompletion := true, signedWriting := false } = Enforcement.notIncompleteInstrument
#guard enforcement { contentsShowIncomplete := true, signerIntendedCompletion := true, instrumentUnder3104AsWritten := true } = Enforcement.enforceableAsWritten
#guard enforcement { contentsShowIncomplete := true, signerIntendedCompletion := true, instrumentUnder3104AsWritten := true, completed := true } = Enforcement.enforceableAsCompleted
#guard enforcement { contentsShowIncomplete := true, signerIntendedCompletion := true, completed := true, meetsUnder3104AfterCompletion := true } = Enforcement.enforceableAsCompleted
#guard enforcement { contentsShowIncomplete := true, signerIntendedCompletion := true, completed := true } = Enforcement.notEnforceableUnderThisSection
#guard enforcement { contentsShowIncomplete := true, signerIntendedCompletion := true } = Enforcement.notEnforceableUnderThisSection
#guard enforcement { contentsShowIncomplete := true, signerIntendedCompletion := true, instrumentUnder3104AsWritten := true, completed := true, lackOfAuthorityEstablished := true } = Enforcement.alterationUnder3407
#guard enforcement { contentsShowIncomplete := true, signerIntendedCompletion := true, instrumentUnder3104AsWritten := true, lackOfAuthorityEstablished := true } = Enforcement.enforceableAsWritten

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not signed (P01): must be a signed writing
#guard (enforcement {signedWriting := false, contentsShowIncomplete := true, signerIntendedCompletion := true, instrumentUnder3104AsWritten := true} == Enforcement.notIncompleteInstrument)

-- contents do not show incomplete (P01): contents must show incompleteness
#guard (enforcement {contentsShowIncomplete := false, signerIntendedCompletion := true, instrumentUnder3104AsWritten := true} == Enforcement.notIncompleteInstrument)

-- signer did not intend completion (P01): intent to complete required
#guard (enforcement {contentsShowIncomplete := true, signerIntendedCompletion := false, instrumentUnder3104AsWritten := true} == Enforcement.notIncompleteInstrument)

-- defaults (P01): not shown incomplete
#guard (enforcement {} == Enforcement.notIncompleteInstrument)

-- 3104 instrument not completed (P01 P02): enforced per its terms if not completed
#guard (enforcement {contentsShowIncomplete := true, signerIntendedCompletion := true, instrumentUnder3104AsWritten := true} == Enforcement.enforceableAsWritten)

-- 3104 instrument completed with authority (P02): terms as augmented by completion
#guard (enforcement {contentsShowIncomplete := true, signerIntendedCompletion := true, instrumentUnder3104AsWritten := true, completed := true, meetsUnder3104AfterCompletion := true} == Enforcement.enforceableAsCompleted)

-- 3104 instrument completed without authority (P02 P04): (b) subject to (c): alteration
#guard (enforcement {contentsShowIncomplete := true, signerIntendedCompletion := true, instrumentUnder3104AsWritten := true, completed := true, meetsUnder3104AfterCompletion := true, lackOfAuthorityEstablished := true} == Enforcement.alterationUnder3407)

-- non-3104 completed meets 3104 (P03): P03
#guard (enforcement {contentsShowIncomplete := true, signerIntendedCompletion := true, completed := true, meetsUnder3104AfterCompletion := true} == Enforcement.enforceableAsCompleted)

-- non-3104 completed fails 3104 (P03): requirements not met after completion
#guard (enforcement {contentsShowIncomplete := true, signerIntendedCompletion := true, completed := true, meetsUnder3104AfterCompletion := false} == Enforcement.notEnforceableUnderThisSection)

-- non-3104 not completed (P02 P03): neither (b) sentence applies
#guard (enforcement {contentsShowIncomplete := true, signerIntendedCompletion := true} == Enforcement.notEnforceableUnderThisSection)

-- non-3104 not completed, meets flag set (P03): P03 needs completion
#guard (enforcement {contentsShowIncomplete := true, signerIntendedCompletion := true, meetsUnder3104AfterCompletion := true} == Enforcement.notEnforceableUnderThisSection)

-- lack of authority asserted but not established (P02 P05): burden on person asserting lack of authority
#guard (enforcement {contentsShowIncomplete := true, signerIntendedCompletion := true, instrumentUnder3104AsWritten := true, completed := true, meetsUnder3104AfterCompletion := true, lackOfAuthorityEstablished := false} == Enforcement.enforceableAsCompleted)

-- unsigned but completed (P01): not signed writing
#guard (enforcement {signedWriting := false, contentsShowIncomplete := true, signerIntendedCompletion := true, completed := true, meetsUnder3104AfterCompletion := true} == Enforcement.notIncompleteInstrument)

-- unsigned, lack of authority (P01 P04): not an incomplete instrument at all
#guard (enforcement {signedWriting := false, contentsShowIncomplete := true, signerIntendedCompletion := true, instrumentUnder3104AsWritten := true, completed := true, lackOfAuthorityEstablished := true} == Enforcement.notIncompleteInstrument)

end CaliforniaLaw.COM.S3115
