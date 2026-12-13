/-!
# Code of Civil Procedure § 488.010

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 50. In force from 1983-07-01.

**P01** The writ of attachment shall include the following information:

**P02** (a) The date of issuance of the writ.

**P03** (b) The title of the court that issued the writ and the cause and number of the action.

**P04** (c) The name and address of the plaintiff and the name and last known address of the defendant.

**P05** (d) The amount to be secured by the attachment.

**P06** (e) A description of the property to be levied upon to satisfy the attachment.
-/

/-!
## Points a checker marked as unclear or missing

- P03 - 'the cause and number of the action' is one field (hasCauseAndNumber), so a writ that has the cause but not the number counts as missing one item, not part of one. Since the count only matters for whether it is zero, the result is still correct.
-/

namespace CaliforniaLaw.CCP.S488_010

/-- A writ of attachment as issued: which required items it contains. -/
structure Case where
  /-- It states the date of issuance (P02). -/
  hasIssuanceDate : Bool := false
  /-- It states the title of the issuing court (P03). -/
  hasCourtTitle : Bool := false
  /-- It states the cause and number of the action (P03). -/
  hasCauseAndNumber : Bool := false
  /-- It states the plaintiff's name (P04). -/
  hasPlaintiffName : Bool := false
  /-- It states the plaintiff's address (P04). -/
  hasPlaintiffAddress : Bool := false
  /-- It states the defendant's name (P04). -/
  hasDefendantName : Bool := false
  /-- It states the defendant's last known address (P04). -/
  hasDefendantLastKnownAddress : Bool := false
  /-- It states the amount to be secured by the attachment (P05). -/
  hasAmountSecured : Bool := false
  /-- It describes the property to be levied upon (P06). -/
  hasPropertyDescription : Bool := false
  deriving DecidableEq, Repr

/- Helper: 1 if an item is absent, 0 if present. -/
def missOne (present : Bool) : Nat := if present then 0 else 1

/- "The writ of attachment shall include the following information:
   (a) The date of issuance of the writ.
   (b) The title of the court that issued the writ and the cause and number of the action.
   (c) The name and address of the plaintiff and the name and last known address of the defendant.
   (d) The amount to be secured by the attachment.
   (e) A description of the property to be levied upon to satisfy the attachment." -/
/-- How many of the nine required items (date, court title, cause and number, plaintiff name, plaintiff address, defendant name, defendant last known address, amount, property description) are missing. 0 means the writ is complete. Does not cover the effect of omissions. -/
def missingItems (c : Case) : Nat :=
  missOne c.hasIssuanceDate + missOne c.hasCourtTitle + missOne c.hasCauseAndNumber
    + missOne c.hasPlaintiffName + missOne c.hasPlaintiffAddress
    + missOne c.hasDefendantName + missOne c.hasDefendantLastKnownAddress
    + missOne c.hasAmountSecured + missOne c.hasPropertyDescription

#guard missingItems {} == 9
#guard missingItems { hasIssuanceDate := true, hasCourtTitle := true, hasCauseAndNumber := true, hasPlaintiffName := true, hasPlaintiffAddress := true, hasDefendantName := true, hasDefendantLastKnownAddress := true, hasAmountSecured := true, hasPropertyDescription := true } == 0
#guard missingItems { hasIssuanceDate := true, hasCourtTitle := true, hasCauseAndNumber := true, hasPlaintiffName := true, hasPlaintiffAddress := true, hasDefendantName := true, hasDefendantLastKnownAddress := true, hasAmountSecured := true } == 1
#guard missingItems { hasIssuanceDate := true, hasCourtTitle := true, hasCauseAndNumber := true, hasPlaintiffName := true, hasPlaintiffAddress := true, hasDefendantName := true, hasAmountSecured := true, hasPropertyDescription := true } == 1
#guard missingItems { hasCourtTitle := true } == 8
#guard missingItems { hasCourtTitle := true, hasCauseAndNumber := true } == 7
#guard missingItems { hasPlaintiffName := true } == 8
#guard missingItems { hasPlaintiffName := true, hasPlaintiffAddress := true } == 7
#guard missingItems { hasAmountSecured := true } == 8
#guard missingItems { hasPropertyDescription := true } == 8
#guard missingItems { hasIssuanceDate := true } == 8

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- empty writ (P01-P06): all nine missing
#guard (missingItems {} == 9)

-- complete writ (P01-P06): all present
#guard (missingItems {hasIssuanceDate := true, hasCourtTitle := true, hasCauseAndNumber := true, hasPlaintiffName := true, hasPlaintiffAddress := true, hasDefendantName := true, hasDefendantLastKnownAddress := true, hasAmountSecured := true, hasPropertyDescription := true} == 0)

-- missing date (P02): date missing
#guard (missingItems {hasCourtTitle := true, hasCauseAndNumber := true, hasPlaintiffName := true, hasPlaintiffAddress := true, hasDefendantName := true, hasDefendantLastKnownAddress := true, hasAmountSecured := true, hasPropertyDescription := true} == 1)

-- missing court title (P03): title missing
#guard (missingItems {hasIssuanceDate := true, hasCauseAndNumber := true, hasPlaintiffName := true, hasPlaintiffAddress := true, hasDefendantName := true, hasDefendantLastKnownAddress := true, hasAmountSecured := true, hasPropertyDescription := true} == 1)

-- missing cause and number (P03): cause/number missing
#guard (missingItems {hasIssuanceDate := true, hasCourtTitle := true, hasPlaintiffName := true, hasPlaintiffAddress := true, hasDefendantName := true, hasDefendantLastKnownAddress := true, hasAmountSecured := true, hasPropertyDescription := true} == 1)

-- missing plaintiff name (P04): plaintiff name missing
#guard (missingItems {hasIssuanceDate := true, hasCourtTitle := true, hasCauseAndNumber := true, hasPlaintiffAddress := true, hasDefendantName := true, hasDefendantLastKnownAddress := true, hasAmountSecured := true, hasPropertyDescription := true} == 1)

-- missing plaintiff address (P04): plaintiff address missing
#guard (missingItems {hasIssuanceDate := true, hasCourtTitle := true, hasCauseAndNumber := true, hasPlaintiffName := true, hasDefendantName := true, hasDefendantLastKnownAddress := true, hasAmountSecured := true, hasPropertyDescription := true} == 1)

-- missing defendant name (P04): defendant name missing
#guard (missingItems {hasIssuanceDate := true, hasCourtTitle := true, hasCauseAndNumber := true, hasPlaintiffName := true, hasPlaintiffAddress := true, hasDefendantLastKnownAddress := true, hasAmountSecured := true, hasPropertyDescription := true} == 1)

-- missing defendant address (P04): defendant last known address missing
#guard (missingItems {hasIssuanceDate := true, hasCourtTitle := true, hasCauseAndNumber := true, hasPlaintiffName := true, hasPlaintiffAddress := true, hasDefendantName := true, hasAmountSecured := true, hasPropertyDescription := true} == 1)

-- missing amount (P05): amount missing
#guard (missingItems {hasIssuanceDate := true, hasCourtTitle := true, hasCauseAndNumber := true, hasPlaintiffName := true, hasPlaintiffAddress := true, hasDefendantName := true, hasDefendantLastKnownAddress := true, hasPropertyDescription := true} == 1)

-- missing property description (P06): description missing
#guard (missingItems {hasIssuanceDate := true, hasCourtTitle := true, hasCauseAndNumber := true, hasPlaintiffName := true, hasPlaintiffAddress := true, hasDefendantName := true, hasDefendantLastKnownAddress := true, hasAmountSecured := true} == 1)

-- only names and addresses (P04): 9 - 4 = 5
#guard (missingItems {hasPlaintiffName := true, hasPlaintiffAddress := true, hasDefendantName := true, hasDefendantLastKnownAddress := true} == 5)

-- only date (P02): 9 - 1 = 8
#guard (missingItems {hasIssuanceDate := true} == 8)

end CaliforniaLaw.CCP.S488_010
