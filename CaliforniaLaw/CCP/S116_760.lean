/-!
# Code of Civil Procedure § 116.760

Status: **passed**

## The law

Stats. 2005, Ch. 75, Sec. 23 (AB 145, 2005-06 session). In force from 2006-01-01.

**P01** (a) The appealing party shall pay a fee of seventy-five dollars ($75) for filing a notice of appeal.

**P02** (b) A party who does not appeal shall not be charged any fee for filing any document relating to the appeal.

**P03** (c) The fee shall be distributed as follows:

**P04** (1) To the county law library fund, as provided in Section 6320
of the Business and Professions Code, the amount specified in Section 6321 and 6322.1 of the Business and Professions Code.

**P05** (2) To the Trial Court Trust Fund, the remainder of the fee.
-/

/-!
## Choices made where the text is open

- Does the appealing party pay any fee for filing documents other than the notice of appeal? I read (a) as charging only for the notice (other documents 0 under this section).
- If the law library amount from the other sections exceeds the $75 fee, I capped the library share at the fee; confirm.
- A non-appealing party filing a notice of appeal (a contradictory combination; P01 vs P02).
- A law library amount larger than the $75 fee: whether the library gets the full amount, is capped at the fee, and what the remainder is.
-/

/-!
## Points a checker marked as unclear or missing

- the law-library share is capped at $75, so the remainder never goes below zero. The text gives no rule for the case where the amounts under B&P 6321 and 6322.1 are more than the fee.
- other appeal documents filed by the appealing party carry no fee under this section. The section is silent on them, so 0 here is fair.
-/

namespace CaliforniaLaw.CCP.S116_760

/-- Role of the person filing (P01, P02). -/
inductive Filer where
  /-- The appealing party. -/
  | appealingParty
  /-- A party who does not appeal. -/
  | nonAppealingParty
  deriving DecidableEq, Repr

/-- What is being filed (P01, P02). -/
inductive Document where
  /-- The notice of appeal. -/
  | noticeOfAppeal
  /-- Any other document relating to the appeal. -/
  | otherAppealDocument
  deriving DecidableEq, Repr

/-- Facts about one filing in a small claims appeal. Money in cents. -/
structure Case where
  /-- Who is filing (P01, P02). -/
  filer : Filer := Filer.appealingParty
  /-- What is filed (P01, P02). -/
  document : Document := Document.noticeOfAppeal
  /-- Cents specified in Business and Professions Code Sections 6321 and 6322.1 for the county law library fund (P04). -/
  lawLibraryAmountCents : Nat := 0
  deriving DecidableEq, Repr

/-- Cents of fee charged for this filing under this section (P01, P02). Does NOT cover fees under other sections. -/
-- (a) "The appealing party shall pay a fee of seventy-five dollars ($75) for filing a notice of appeal."
-- (b) "A party who does not appeal shall not be charged any fee for filing any document relating to the appeal."
-- The fee attaches only to the notice of appeal by the appealing party; everything else is 0 here.
def feeCents (c : Case) : Nat :=
  match c.filer, c.document with
  | Filer.appealingParty, Document.noticeOfAppeal => 7500
  | _, _ => 0

/-- Cents of the fee distributed to the county law library fund (P04). 0 if no fee. -/
-- (c)(1) "To the county law library fund ... the amount specified in Section 6321 and 6322.1".
-- Capped at the fee, since the remainder cannot be negative.
def lawLibraryShareCents (c : Case) : Nat :=
  if c.lawLibraryAmountCents < feeCents c then c.lawLibraryAmountCents else feeCents c

/-- Cents of the fee distributed to the Trial Court Trust Fund, the remainder (P05). 0 if no fee. -/
-- (c)(2) "To the Trial Court Trust Fund, the remainder of the fee."
def trialCourtTrustFundCents (c : Case) : Nat :=
  feeCents c - lawLibraryShareCents c

#guard feeCents {} == 7500
#guard feeCents { filer := Filer.nonAppealingParty } == 0
#guard feeCents { filer := Filer.nonAppealingParty, document := Document.otherAppealDocument } == 0
#guard feeCents { document := Document.otherAppealDocument } == 0
#guard lawLibraryShareCents { lawLibraryAmountCents := 2000 } == 2000
#guard trialCourtTrustFundCents { lawLibraryAmountCents := 2000 } == 5500
#guard lawLibraryShareCents { lawLibraryAmountCents := 7500 } == 7500
#guard trialCourtTrustFundCents { lawLibraryAmountCents := 7500 } == 0
#guard lawLibraryShareCents { lawLibraryAmountCents := 7501 } == 7500
#guard trialCourtTrustFundCents { lawLibraryAmountCents := 7501 } == 0
#guard lawLibraryShareCents { filer := Filer.nonAppealingParty, lawLibraryAmountCents := 2000 } == 0
#guard trialCourtTrustFundCents { lawLibraryAmountCents := 0 } == 7500

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- appealing party files notice of appeal (P01): $75 fee
#guard (feeCents {filer := Filer.appealingParty, document := Document.noticeOfAppeal} == 7500)

-- non-appealing party files other document (P02): party who does not appeal shall not be charged any fee
#guard (feeCents {filer := Filer.nonAppealingParty, document := Document.otherAppealDocument} == 0)

-- appealing party files other document (P01): this section's fee is only for the notice of appeal
#guard (feeCents {filer := Filer.appealingParty, document := Document.otherAppealDocument} == 0)

-- law library share 20 dollars (P04): amount specified in B&P 6321/6322.1
#guard (lawLibraryShareCents {filer := Filer.appealingParty, document := Document.noticeOfAppeal, lawLibraryAmountCents := 2000} == 2000)

-- trust fund remainder with 20 dollar library share (P05): 7500 - 2000 = 5500
#guard (trialCourtTrustFundCents {filer := Filer.appealingParty, document := Document.noticeOfAppeal, lawLibraryAmountCents := 2000} == 5500)

-- library share 0 (P04): specified amount zero
#guard (lawLibraryShareCents {filer := Filer.appealingParty, document := Document.noticeOfAppeal, lawLibraryAmountCents := 0} == 0)

-- trust fund gets whole fee when library 0 (P05): remainder is all
#guard (trialCourtTrustFundCents {filer := Filer.appealingParty, document := Document.noticeOfAppeal, lawLibraryAmountCents := 0} == 7500)

-- library share equals whole fee (P04): specified amount
#guard (lawLibraryShareCents {filer := Filer.appealingParty, document := Document.noticeOfAppeal, lawLibraryAmountCents := 7500} == 7500)

-- trust fund 0 when library takes whole fee (P05): 7500 - 7500 = 0
#guard (trialCourtTrustFundCents {filer := Filer.appealingParty, document := Document.noticeOfAppeal, lawLibraryAmountCents := 7500} == 0)

-- library share 1 cent below fee (P04 P05): 7500 - 7499 = 1
#guard (trialCourtTrustFundCents {filer := Filer.appealingParty, document := Document.noticeOfAppeal, lawLibraryAmountCents := 7499} == 1)

-- no fee, no library share (P02 P04): 0 if no fee
#guard (lawLibraryShareCents {filer := Filer.nonAppealingParty, document := Document.otherAppealDocument, lawLibraryAmountCents := 2000} == 0)

-- no fee, no trust share (P02 P05): 0 if no fee
#guard (trialCourtTrustFundCents {filer := Filer.nonAppealingParty, document := Document.otherAppealDocument, lawLibraryAmountCents := 2000} == 0)

-- appealing other document, no shares (P04 P05): no fee charged under this section
#guard (lawLibraryShareCents {filer := Filer.appealingParty, document := Document.otherAppealDocument, lawLibraryAmountCents := 2000} == 0 && trialCourtTrustFundCents {filer := Filer.appealingParty, document := Document.otherAppealDocument, lawLibraryAmountCents := 2000} == 0)

end CaliforniaLaw.CCP.S116_760
