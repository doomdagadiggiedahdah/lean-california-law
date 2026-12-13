/-!
# Labor Code § 1300

Status: **passed**

## The law

Stats. 1972, Ch. 1441. In force from between 1972-01-01 and 1974-01-01 (exact day not in files).

**P01** All certificates and permits to work or to employ shall be subject to cancellation at any time by the Labor Commissioner or by the issuing authority, whenever the commissioner or the issuing authority finds that the conditions for the legal issuance of such certificate or permit no longer exist or have never existed.
-/

/-!
## Choices made where the text is open

- The header does not record who made the finding. I read it as the same person who cancels, as the header says "that person". If the commissioner may cancel on the issuing authority's finding (or the reverse), the text could be read that way too. Please confirm.
-/

namespace CaliforniaLaw.LAB.S1300

/-- Facts about one certificate or permit and one cancellation. -/
structure Case where
  /-- The document is a certificate or permit to work or to employ (P01). -/
  isWorkOrEmployPermit : Bool := true
  /-- The person cancelling is the Labor Commissioner (P01). -/
  cancellerIsCommissioner : Bool := false
  /-- The person cancelling is the authority that issued the document (P01). -/
  cancellerIsIssuingAuthority : Bool := false
  /-- That person found that the conditions for legal issuance no longer exist (P01). -/
  foundConditionsNoLongerExist : Bool := false
  /-- That person found that the conditions for legal issuance never existed (P01). -/
  foundConditionsNeverExisted : Bool := false
  deriving DecidableEq, Repr

/- "All certificates and permits to work or to employ shall be subject to cancellation at any time by the Labor Commissioner or by the issuing authority, whenever the commissioner or the issuing authority finds that the conditions for the legal issuance of such certificate or permit no longer exist or have never existed."
Either canceller suffices; either finding suffices; both a canceller and a finding are needed.
"At any time" means no time limit, so there is no date test. -/
/-- 1 if the document may be cancelled at this time under this section (covered document, cancelled by the commissioner or issuing authority who made a finding that conditions no longer exist or never existed); else 0. Does not cover procedure or notice. -/
def mayCancel (c : Case) : Nat :=
  if c.isWorkOrEmployPermit
      && (c.cancellerIsCommissioner || c.cancellerIsIssuingAuthority)
      && (c.foundConditionsNoLongerExist || c.foundConditionsNeverExisted)
  then 1 else 0

#guard mayCancel { cancellerIsCommissioner := true, foundConditionsNoLongerExist := true } = 1
#guard mayCancel { cancellerIsIssuingAuthority := true, foundConditionsNeverExisted := true } = 1
#guard mayCancel { cancellerIsCommissioner := true, foundConditionsNeverExisted := true } = 1
#guard mayCancel { cancellerIsIssuingAuthority := true, foundConditionsNoLongerExist := true, foundConditionsNeverExisted := true } = 1
#guard mayCancel { foundConditionsNoLongerExist := true } = 0
#guard mayCancel { cancellerIsCommissioner := true } = 0
#guard mayCancel {} = 0
#guard mayCancel { isWorkOrEmployPermit := false, cancellerIsCommissioner := true, foundConditionsNoLongerExist := true } = 0
#guard mayCancel { cancellerIsCommissioner := true, cancellerIsIssuingAuthority := true, foundConditionsNeverExisted := true } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- commissioner, no longer exist (P01): commissioner finds conditions no longer exist
#guard (mayCancel {cancellerIsCommissioner := true, foundConditionsNoLongerExist := true} == 1)

-- commissioner, never existed (P01): or have never existed
#guard (mayCancel {cancellerIsCommissioner := true, foundConditionsNeverExisted := true} == 1)

-- issuing authority, no longer (P01): or by the issuing authority
#guard (mayCancel {cancellerIsIssuingAuthority := true, foundConditionsNoLongerExist := true} == 1)

-- issuing authority, never (P01): issuing authority, never existed
#guard (mayCancel {cancellerIsIssuingAuthority := true, foundConditionsNeverExisted := true} == 1)

-- both cancellers both findings (P01): all conditions
#guard (mayCancel {cancellerIsCommissioner := true, cancellerIsIssuingAuthority := true, foundConditionsNoLongerExist := true, foundConditionsNeverExisted := true} == 1)

-- commissioner, no finding (P01): requires the finding
#guard (mayCancel {cancellerIsCommissioner := true} == 0)

-- issuing authority, no finding (P01): requires the finding
#guard (mayCancel {cancellerIsIssuingAuthority := true} == 0)

-- someone else with finding (P01): only commissioner or issuing authority
#guard (mayCancel {foundConditionsNoLongerExist := true, foundConditionsNeverExisted := true} == 0)

-- not a work permit (P01): only certificates/permits to work or employ
#guard (mayCancel {isWorkOrEmployPermit := false, cancellerIsCommissioner := true, foundConditionsNoLongerExist := true} == 0)

-- not a work permit, issuing authority never (P01): not covered document
#guard (mayCancel {isWorkOrEmployPermit := false, cancellerIsIssuingAuthority := true, foundConditionsNeverExisted := true} == 0)

-- defaults (P01): no canceller, no finding
#guard (mayCancel {} == 0)

-- explicit permit, commissioner, never (P01): all conditions
#guard (mayCancel {isWorkOrEmployPermit := true, cancellerIsCommissioner := true, foundConditionsNeverExisted := true} == 1)

end CaliforniaLaw.LAB.S1300
