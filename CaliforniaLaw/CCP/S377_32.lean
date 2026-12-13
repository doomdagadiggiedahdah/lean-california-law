/-!
# Code of Civil Procedure § 377.32

Status: **passed**

## The law

Stats. 1992, Ch. 178, Sec. 20 (SB 1496, 1991-92 session). In force from 1993-01-01.

**P01** (a) The person who seeks to commence an action or proceeding or to continue a pending action or proceeding as the decedent’s successor in interest under this article, shall execute and file an affidavit or a declaration under penalty of perjury under the laws of this state stating all of the following:

**P02** (1) The decedent’s name.
(2) The date and place of the decedent’s death.

**P03** (3) “No proceeding is now pending in California for administration of the decedent’s estate.”

**P04** (4) If the decedent’s estate was administered, a copy of the final order showing the distribution of the decedent’s cause of action to the successor in interest.

**P05** (5) Either of the following, as appropriate, with facts in support thereof:

**P06** (A) “The affiant or declarant is the decedent’s successor in interest (as defined in Section 377.11 of the California Code of Civil Procedure) and succeeds to the decedent’s interest in the action or proceeding.”

**P07** (B) “The affiant or declarant is authorized to act on behalf of the decedent’s successor in interest (as defined in Section 377.11 of the California Code of
Civil Procedure) with respect to the decedent’s interest in the action or proceeding.”

**P08** (6) “No other person has a superior right to commence the action or proceeding or to be substituted for the decedent in the pending action or proceeding.”

**P09** (7) “The affiant or declarant affirms or declares under penalty of perjury under the laws of the State of California that the foregoing is true and correct.”

**P10** (b) Where more than one person executes the affidavit or declaration under this section, the statements required by subdivision (a) shall be modified as appropriate to reflect that fact.

**P11** (c) A certified copy of the decedent’s death certificate shall be attached to the affidavit or declaration.
-/

/-!
## Choices made where the text is open

- The header has no field for multiple affiants (subdivision (b)); a person should decide whether one is needed. I did not model it.
- Are the quoted statements required verbatim? I treated them as required in substance only (the header gives booleans).
- "Facts in support" is only represented by the claim being isSuccessor or authorizedForSuccessor; adequacy of the facts is for a court.
- The header lacks a field for whether the declaration is under California law specifically; I folded this into executedAndFiled.
-/

/-!
## Points a checker marked as unclear or missing

- P05 requires the (A) or (B) statement 'as appropriate'. No field records whether the filer is actually the successor or an authorized agent, so a filing that makes the wrong statement still counts as compliant.
- P10 (b), modifying the statements when there are several affiants, is not modelled.
-/

namespace CaliforniaLaw.CCP.S377_32

/-- Which successor statement the affidavit makes (P05-P07). -/
inductive SuccessorClaim where
  /-- No successor statement made. -/
  | none
  /-- Affiant is the decedent's successor in interest and succeeds to the interest, with supporting facts (P06). -/
  | isSuccessor
  /-- Affiant is authorized to act for the successor in interest, with supporting facts (P07). -/
  | authorizedForSuccessor
  /-- A statement was made but without facts in support (P05). -/
  | withoutFacts
  deriving DecidableEq, Repr

/-- An affidavit or declaration by a person seeking to proceed as a decedent's successor in interest (P01-P11). -/
structure Case where
  /-- It is executed and filed as an affidavit or declaration under penalty of perjury under California law (P01). -/
  executedAndFiled : Bool := false
  /-- It states the decedent's name (P02). -/
  statesName : Bool := false
  /-- It states the date and place of death (P02). -/
  statesDeathDatePlace : Bool := false
  /-- It states that no proceeding is pending in California for administration of the estate (P03). -/
  statesNoProbatePending : Bool := false
  /-- The decedent's estate was administered (P04). -/
  estateWasAdministered : Bool := false
  /-- A copy of the final order showing distribution of the cause of action to the successor is included (P04). -/
  finalOrderCopyIncluded : Bool := false
  /-- Which successor statement is made (P05-P07). -/
  successorClaim : SuccessorClaim := SuccessorClaim.none
  /-- It states that no other person has a superior right to commence or be substituted (P08). -/
  statesNoSuperiorRight : Bool := false
  /-- It affirms under penalty of perjury that the foregoing is true and correct (P09). -/
  statesPerjuryAffirmation : Bool := false
  /-- A certified copy of the death certificate is attached (P11). -/
  deathCertificateAttached : Bool := false
  deriving DecidableEq, Repr

/-- True if the affidavit or declaration meets all content and attachment requirements of this section.
Does NOT cover who is a successor in interest (Section 377.11) or whether the action may proceed. -/
-- P01: "shall execute and file an affidavit or a declaration under penalty of perjury ...
--   stating all of the following:" (1) name; (2) date and place of death; (3) "No proceeding
--   is now pending in California for administration of the decedent's estate."; (4) "If the
--   decedent's estate was administered, a copy of the final order ..."; (5) "Either of the
--   following, as appropriate, with facts in support thereof" (A) successor or (B) authorized;
--   (6) "No other person has a superior right ..."; (7) perjury affirmation;
-- (c) "A certified copy of the decedent's death certificate shall be attached".
-- (b) multiple affiants is not modelled (no field).
def compliant (c : Case) : Bool :=
  c.executedAndFiled
  && c.statesName
  && c.statesDeathDatePlace
  && c.statesNoProbatePending
  && (!c.estateWasAdministered || c.finalOrderCopyIncluded)
  && (decide (c.successorClaim = SuccessorClaim.isSuccessor)
      || decide (c.successorClaim = SuccessorClaim.authorizedForSuccessor))
  && c.statesNoSuperiorRight
  && c.statesPerjuryAffirmation
  && c.deathCertificateAttached

-- Tests
def good : Case :=
  { executedAndFiled := true, statesName := true, statesDeathDatePlace := true,
    statesNoProbatePending := true, successorClaim := SuccessorClaim.isSuccessor,
    statesNoSuperiorRight := true, statesPerjuryAffirmation := true, deathCertificateAttached := true }

#guard compliant good == true
#guard compliant { good with successorClaim := SuccessorClaim.authorizedForSuccessor } == true
#guard compliant { good with successorClaim := SuccessorClaim.withoutFacts } == false
#guard compliant { good with successorClaim := SuccessorClaim.none } == false
#guard compliant { good with estateWasAdministered := true } == false
#guard compliant { good with estateWasAdministered := true, finalOrderCopyIncluded := true } == true
#guard compliant { good with finalOrderCopyIncluded := true } == true
#guard compliant { good with deathCertificateAttached := false } == false
#guard compliant { good with executedAndFiled := false } == false
#guard compliant { good with statesName := false } == false
#guard compliant { good with statesDeathDatePlace := false } == false
#guard compliant { good with statesNoProbatePending := false } == false
#guard compliant { good with statesNoSuperiorRight := false } == false
#guard compliant { good with statesPerjuryAffirmation := false } == false
#guard compliant {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- complete, is successor (P01 P02 P03 P06 P08 P09 P11): all statements and attachment
#guard (compliant {executedAndFiled := true, statesName := true, statesDeathDatePlace := true, statesNoProbatePending := true, successorClaim := SuccessorClaim.isSuccessor, statesNoSuperiorRight := true, statesPerjuryAffirmation := true, deathCertificateAttached := true} == true)

-- complete, authorized for successor (P05 P07): either statement suffices
#guard (compliant {executedAndFiled := true, statesName := true, statesDeathDatePlace := true, statesNoProbatePending := true, successorClaim := SuccessorClaim.authorizedForSuccessor, statesNoSuperiorRight := true, statesPerjuryAffirmation := true, deathCertificateAttached := true} == true)

-- successor statement without facts (P05): facts in support required
#guard (compliant {executedAndFiled := true, statesName := true, statesDeathDatePlace := true, statesNoProbatePending := true, successorClaim := SuccessorClaim.withoutFacts, statesNoSuperiorRight := true, statesPerjuryAffirmation := true, deathCertificateAttached := true} == false)

-- no successor statement (P05): item 5 missing
#guard (compliant {executedAndFiled := true, statesName := true, statesDeathDatePlace := true, statesNoProbatePending := true, successorClaim := SuccessorClaim.none, statesNoSuperiorRight := true, statesPerjuryAffirmation := true, deathCertificateAttached := true} == false)

-- administered estate with final order (P04): order copy included
#guard (compliant {executedAndFiled := true, statesName := true, statesDeathDatePlace := true, statesNoProbatePending := true, estateWasAdministered := true, finalOrderCopyIncluded := true, successorClaim := SuccessorClaim.isSuccessor, statesNoSuperiorRight := true, statesPerjuryAffirmation := true, deathCertificateAttached := true} == true)

-- administered estate without final order (P04): order copy required when administered
#guard (compliant {executedAndFiled := true, statesName := true, statesDeathDatePlace := true, statesNoProbatePending := true, estateWasAdministered := true, finalOrderCopyIncluded := false, successorClaim := SuccessorClaim.isSuccessor, statesNoSuperiorRight := true, statesPerjuryAffirmation := true, deathCertificateAttached := true} == false)

-- not administered, order included anyway (P04): extra copy does no harm
#guard (compliant {executedAndFiled := true, statesName := true, statesDeathDatePlace := true, statesNoProbatePending := true, estateWasAdministered := false, finalOrderCopyIncluded := true, successorClaim := SuccessorClaim.isSuccessor, statesNoSuperiorRight := true, statesPerjuryAffirmation := true, deathCertificateAttached := true} == true)

-- administered with order, authorized (P04 P07): all met
#guard (compliant {executedAndFiled := true, statesName := true, statesDeathDatePlace := true, statesNoProbatePending := true, estateWasAdministered := true, finalOrderCopyIncluded := true, successorClaim := SuccessorClaim.authorizedForSuccessor, statesNoSuperiorRight := true, statesPerjuryAffirmation := true, deathCertificateAttached := true} == true)

-- not executed and filed (P01): must execute and file
#guard (compliant {executedAndFiled := false, statesName := true, statesDeathDatePlace := true, statesNoProbatePending := true, successorClaim := SuccessorClaim.isSuccessor, statesNoSuperiorRight := true, statesPerjuryAffirmation := true, deathCertificateAttached := true} == false)

-- name missing (P02): item 1
#guard (compliant {executedAndFiled := true, statesName := false, statesDeathDatePlace := true, statesNoProbatePending := true, successorClaim := SuccessorClaim.isSuccessor, statesNoSuperiorRight := true, statesPerjuryAffirmation := true, deathCertificateAttached := true} == false)

-- date and place missing (P02): item 2
#guard (compliant {executedAndFiled := true, statesName := true, statesDeathDatePlace := false, statesNoProbatePending := true, successorClaim := SuccessorClaim.isSuccessor, statesNoSuperiorRight := true, statesPerjuryAffirmation := true, deathCertificateAttached := true} == false)

-- no-pending-proceeding statement missing (P03): item 3
#guard (compliant {executedAndFiled := true, statesName := true, statesDeathDatePlace := true, statesNoProbatePending := false, successorClaim := SuccessorClaim.isSuccessor, statesNoSuperiorRight := true, statesPerjuryAffirmation := true, deathCertificateAttached := true} == false)

-- no-superior-right statement missing (P08): item 6
#guard (compliant {executedAndFiled := true, statesName := true, statesDeathDatePlace := true, statesNoProbatePending := true, successorClaim := SuccessorClaim.isSuccessor, statesNoSuperiorRight := false, statesPerjuryAffirmation := true, deathCertificateAttached := true} == false)

-- perjury affirmation missing (P09): item 7
#guard (compliant {executedAndFiled := true, statesName := true, statesDeathDatePlace := true, statesNoProbatePending := true, successorClaim := SuccessorClaim.isSuccessor, statesNoSuperiorRight := true, statesPerjuryAffirmation := false, deathCertificateAttached := true} == false)

-- death certificate not attached (P11): certified copy must be attached
#guard (compliant {executedAndFiled := true, statesName := true, statesDeathDatePlace := true, statesNoProbatePending := true, successorClaim := SuccessorClaim.isSuccessor, statesNoSuperiorRight := true, statesPerjuryAffirmation := true, deathCertificateAttached := false} == false)

-- nothing done (P01): nothing
#guard (compliant {} == false)

end CaliforniaLaw.CCP.S377_32
