/-!
# Commercial Code § 3604

Status: **passed**

## The law

Stats. 2023, Ch. 210, Sec. 14 (SB 95, 2023-24 session). In force from 2024-01-01.

**P01** (a) A person entitled to enforce an instrument, with or without consideration, may discharge the obligation of a party to pay the instrument (1) by an intentional voluntary act, such as surrender of the instrument to the party, destruction, mutilation, or cancellation of the instrument, cancellation or striking out of the party’s signature, or the addition of words to the instrument indicating discharge, or (2) by agreeing not to sue or otherwise renouncing rights against the party by a signed record.

**P02** The obligation of a party to pay a check is not discharged solely by destruction of the check in connection with a process in which information is extracted from the check and an image of the check is made
and, subsequently, the information and image are transmitted for payment.

**P03** (b) Cancellation or striking out of an indorsement pursuant to subdivision (a) does not affect the status and rights of a party derived from the indorsement.
-/

/-!
## Choices made where the text is open

- P01 "intentional voluntary act" is read as qualifying only branch (1) (surrender, destruction, etc.). Branch (2) (signed record) is treated as discharging without checking that flag. A person should confirm.
- P02 "not discharged solely by destruction": applied only when the method is destruction of a check in the image process. Other methods on such a check (for example cancellation) still discharge.
- P01 "entitled to enforce" is required for both branches.
- P01 "mutilation" and "destruction" of an instrument other than a check are treated as discharging if intentional and voluntary.
- Signed-record renunciation with intentionalVoluntary false: the "intentional voluntary act" wording is in clause (1) only.
- A check destroyed in the image process where another discharging act also occurred ("not discharged solely by destruction").
-/

/-!
## Points a checker marked as unclear or missing

- P01's list of intentional voluntary acts is introduced by 'such as' and is only illustrative. Method.other lumps unlisted intentional voluntary acts that would discharge together with unsigned agreements, and always returns false, so an unlisted discharging act can't be expressed.
- P03 (striking an indorsement does not affect rights derived from it) is not modeled.
- the Case holds only one method, so a check destroyed in an imaging process together with another discharging act can't be expressed; P02's 'solely' only matters in that combination.
-/

namespace CaliforniaLaw.COM.S3604

/-- How the discharge was attempted. -/
inductive Method where
  /-- Surrender of the instrument to the party (P01). -/
  | surrender
  /-- Destruction of the instrument (P01, P02). -/
  | destruction
  /-- Mutilation of the instrument (P01). -/
  | mutilation
  /-- Cancellation of the instrument (P01). -/
  | cancellation
  /-- Cancellation or striking out of the party's signature (P01). -/
  | strikeSignature
  /-- Adding words to the instrument indicating discharge (P01). -/
  | addWords
  /-- Agreeing not to sue or renouncing rights against the party by a signed record (P01). -/
  | signedRecordRenunciation
  /-- Any other act or an unsigned agreement (P01). -/
  | other
  deriving DecidableEq, Repr

/-- An attempt to discharge a party's obligation on an instrument. -/
structure Case where
  /-- The person acting is entitled to enforce the instrument; consideration is irrelevant (P01). -/
  actorEntitledToEnforce : Bool := false
  /-- What was done (P01). -/
  method : Method := Method.other
  /-- The act was intentional and voluntary (P01). -/
  intentionalVoluntary : Bool := true
  /-- The instrument is a check (P02). -/
  instrumentIsCheck : Bool := false
  /-- The check was destroyed in connection with a process in which information is extracted and an image made and then transmitted for payment (P02). -/
  destroyedInImageProcess : Bool := false
  deriving DecidableEq, Repr

/-- True if the party's obligation to pay the instrument is discharged (P01, P02). Does NOT cover the effect on other parties' rights from an indorsement; P03 says cancelling an indorsement does not affect rights derived from it. -/
-- P01: "A person entitled to enforce an instrument, with or without consideration, may discharge the obligation of a party to pay the instrument (1) by an intentional voluntary act, such as surrender ..., or (2) by agreeing not to sue or otherwise renouncing rights against the party by a signed record."
-- Reading: "intentional voluntary" qualifies only branch (1); branch (2) is a signed record.
-- P02: "The obligation of a party to pay a check is not discharged solely by destruction of the check in connection with a process in which information is extracted ..." Applied only when the method is destruction.
def obligationDischarged (c : Case) : Bool :=
  let act : Bool :=
    match c.method with
    | Method.signedRecordRenunciation => true
    | Method.other => false
    | _ => c.intentionalVoluntary
  let imageExcluded : Bool :=
    match c.method with
    | Method.destruction => c.instrumentIsCheck && c.destroyedInImageProcess
    | _ => false
  c.actorEntitledToEnforce && act && !imageExcluded

#guard obligationDischarged { actorEntitledToEnforce := true, method := Method.surrender } == true
#guard obligationDischarged { method := Method.surrender } == false
#guard obligationDischarged { actorEntitledToEnforce := true, method := Method.surrender, intentionalVoluntary := false } == false
#guard obligationDischarged { actorEntitledToEnforce := true, method := Method.destruction, instrumentIsCheck := true, destroyedInImageProcess := true } == false
#guard obligationDischarged { actorEntitledToEnforce := true, method := Method.destruction, instrumentIsCheck := true } == true
#guard obligationDischarged { actorEntitledToEnforce := true, method := Method.destruction, destroyedInImageProcess := true } == true
#guard obligationDischarged { actorEntitledToEnforce := true, method := Method.signedRecordRenunciation } == true
#guard obligationDischarged { method := Method.signedRecordRenunciation } == false
#guard obligationDischarged { actorEntitledToEnforce := true, method := Method.other } == false
#guard obligationDischarged { actorEntitledToEnforce := true, method := Method.cancellation, instrumentIsCheck := true, destroyedInImageProcess := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- surrender (P01): intentional voluntary surrender
#guard (obligationDischarged {actorEntitledToEnforce := true, method := Method.surrender} == true)

-- destruction of note (P01): intentional destruction
#guard (obligationDischarged {actorEntitledToEnforce := true, method := Method.destruction} == true)

-- mutilation (P01): listed act
#guard (obligationDischarged {actorEntitledToEnforce := true, method := Method.mutilation} == true)

-- cancellation (P01): listed act
#guard (obligationDischarged {actorEntitledToEnforce := true, method := Method.cancellation} == true)

-- strike signature (P01): listed act
#guard (obligationDischarged {actorEntitledToEnforce := true, method := Method.strikeSignature} == true)

-- add words (P01): listed act
#guard (obligationDischarged {actorEntitledToEnforce := true, method := Method.addWords} == true)

-- signed record renunciation (P01): agreeing not to sue by signed record
#guard (obligationDischarged {actorEntitledToEnforce := true, method := Method.signedRecordRenunciation} == true)

-- other method (P01): not a listed means
#guard (obligationDischarged {actorEntitledToEnforce := true, method := Method.other} == false)

-- not entitled to enforce (P01): only person entitled to enforce may discharge
#guard (obligationDischarged {actorEntitledToEnforce := false, method := Method.surrender} == false)

-- not intentional surrender (P01): act must be intentional and voluntary
#guard (obligationDischarged {actorEntitledToEnforce := true, method := Method.surrender, intentionalVoluntary := false} == false)

-- accidental destruction (P01): act must be intentional and voluntary
#guard (obligationDischarged {actorEntitledToEnforce := true, method := Method.destruction, intentionalVoluntary := false} == false)

-- check destroyed in image process (P02): not discharged solely by destruction in imaging process
#guard (obligationDischarged {actorEntitledToEnforce := true, method := Method.destruction, instrumentIsCheck := true, destroyedInImageProcess := true} == false)

-- check destroyed outside image process (P01 P02): ordinary intentional destruction
#guard (obligationDischarged {actorEntitledToEnforce := true, method := Method.destruction, instrumentIsCheck := true, destroyedInImageProcess := false} == true)

-- check surrendered (P01): surrender of check
#guard (obligationDischarged {actorEntitledToEnforce := true, method := Method.surrender, instrumentIsCheck := true} == true)

-- defaults (P01): not entitled, other method
#guard (obligationDischarged {} == false)

end CaliforniaLaw.COM.S3604
