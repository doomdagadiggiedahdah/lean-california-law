/-!
# Civil Code § 1691

Status: **passed**

## The law

Stats. 1961, Ch. 589. In force from between 1961-01-01 and 1963-01-01 (exact day not in files).

**P01** Subject to Section 1693, to effect a rescission a party to the contract must, promptly upon discovering the facts which entitle him to rescind if he is free from duress, menace, undue influence or disability and is aware of his right to rescind:

**P02** (a) Give notice of rescission to the party as to whom he rescinds; and

**P03** (b) Restore to the other party everything of value which he has received from him under the contract or offer to restore the same upon condition that the other party do likewise, unless the latter is unable or positively refuses to
do so.

**P04** When notice of rescission has not otherwise been given or an offer to restore the benefits received under the contract has not otherwise been made, the service of a pleading in an action or proceeding that seeks relief based on rescission shall be deemed to be such notice or offer or both.
-/

/-!
## Choices made where the text is open

- If the party was never both free from duress etc. and aware of the right to rescind, is rescission still effective given notice and restoration? Assumed yes (promptness is not required then); a court might say no.
- Does Section 1693 excuse all requirements (promptness, notice and restoration) or only some? Assumed all, as the header says; Section 1693 is not given.
- Does "unable or positively refuses" excuse only restoration or offer, not notice? Assumed only restoration or offer.
- Does the P04 pleading count as the restoration offer only if no offer was "otherwise made"? Modelled as an alternative to notice and offer.
- Section 1693 relieves the party (section1693Relieves = true) but notice/restoration or promptness is missing: Section 1693 is not given, so whether rescission is effected cannot be fixed from these words.
- Other party unable or positively refuses to restore, and the party neither restored nor offered: "unless the latter is unable or positively refuses to do so" may excuse restoration/offer entirely, or may only excuse the condition attached to the offer.
- A pleading served but not promptly after the duty started: whether the deemed notice/offer must itself be prompt is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- P03 'unless the latter is unable or positively refuses to do so'. The code treats the other party's inability or refusal as excusing the whole restoration/offer duty. That is a fair reading.
- P01 promptness when the party is never free of duress etc. or never aware of the right. The code treats promptness as not yet required and still requires notice and restoration. That is a fair reading.
- Section 1693 is outside the file; the code reduces it to one Bool (section1693Relieves) that bypasses everything. Its real effect can't be checked from the section's text.
-/

namespace CaliforniaLaw.CIV.S1691

/-- Facts about whether a party has effected rescission of a contract (CIV 1691). -/
structure Case where
  /-- P01: the party ever became, at some time, both free from duress, menace, undue influence and disability AND aware of the right to rescind (while having discovered the facts). If false, the promptness duty never started. -/
  dutyStarted : Bool := true
  /-- P01: the party acted promptly, measured from the LATEST of: discovering the facts, becoming free from duress/menace/undue influence/disability, and becoming aware of the right to rescind (not from discovery alone). -/
  actedPromptlyFromDutyStart : Bool := false
  /-- P01: Section 1693 (another section, not given) relieves the party of these requirements; one yes/no. -/
  section1693Relieves : Bool := false
  /-- P02: the party gave notice of rescission to the party as to whom they rescind. -/
  gaveNoticeOfRescission : Bool := false
  /-- P03: the party restored to the other everything of value received under the contract. -/
  restoredEverything : Bool := false
  /-- P03: the party offered to restore it on condition that the other party do likewise. -/
  offeredToRestoreConditionally : Bool := false
  /-- P03: the other party is unable to restore. -/
  otherPartyUnableToRestore : Bool := false
  /-- P03: the other party positively refuses to restore. -/
  otherPartyPositivelyRefuses : Bool := false
  /-- P04: a pleading seeking relief based on rescission was served (deemed notice/offer where not otherwise given). -/
  servedPleadingSeekingRescission : Bool := false
  deriving DecidableEq, Repr

/-- True if the party has effected rescission under 1691 (notice and restoration or offer, possibly deemed by a served pleading). Does not cover relief under Section 1692. -/
/- P01 "Subject to Section 1693, to effect a rescission a party to the contract must, promptly upon discovering the facts ... if he is free from duress, menace, undue influence or disability and is aware of his right to rescind:"
   P02 "(a) Give notice of rescission to the party as to whom he rescinds; and"
   P03 "(b) Restore ... everything of value ... or offer to restore the same upon condition that the other party do likewise, unless the latter is unable or positively refuses to do so."
   P04 "the service of a pleading ... that seeks relief based on rescission shall be deemed to be such notice or offer or both."
   Reading: if the duty never started, promptness is not a bar (vacuously met), but notice and restoration are still needed. -/
def rescissionEffected (c : Case) : Bool :=
  c.section1693Relieves ||
  ((!c.dutyStarted || c.actedPromptlyFromDutyStart) &&
   (c.gaveNoticeOfRescission || c.servedPleadingSeekingRescission) &&
   (c.restoredEverything || c.offeredToRestoreConditionally || c.servedPleadingSeekingRescission
     || c.otherPartyUnableToRestore || c.otherPartyPositivelyRefuses))

#guard rescissionEffected ({ actedPromptlyFromDutyStart := true, gaveNoticeOfRescission := true, restoredEverything := true } : Case) == true
#guard rescissionEffected ({ actedPromptlyFromDutyStart := true, gaveNoticeOfRescission := true, offeredToRestoreConditionally := true } : Case) == true
#guard rescissionEffected ({ actedPromptlyFromDutyStart := true, gaveNoticeOfRescission := true } : Case) == false
#guard rescissionEffected ({ actedPromptlyFromDutyStart := true, gaveNoticeOfRescission := true, otherPartyUnableToRestore := true } : Case) == true
#guard rescissionEffected ({ actedPromptlyFromDutyStart := true, gaveNoticeOfRescission := true, otherPartyPositivelyRefuses := true } : Case) == true
#guard rescissionEffected ({ actedPromptlyFromDutyStart := true, restoredEverything := true } : Case) == false
#guard rescissionEffected ({ actedPromptlyFromDutyStart := true, servedPleadingSeekingRescission := true } : Case) == true
#guard rescissionEffected ({ gaveNoticeOfRescission := true, restoredEverything := true } : Case) == false
#guard rescissionEffected ({ dutyStarted := false, gaveNoticeOfRescission := true, restoredEverything := true } : Case) == true
#guard rescissionEffected ({ section1693Relieves := true } : Case) == true
#guard rescissionEffected ({} : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing done (P01 P02 P03): no notice and no restoration
#guard (rescissionEffected ({} : Case) == false)

-- prompt notice and full restoration (P01 P02 P03): all of (a) and (b) done promptly
#guard (rescissionEffected ({actedPromptlyFromDutyStart := true, gaveNoticeOfRescission := true, restoredEverything := true} : Case) == true)

-- prompt notice and conditional offer (P01 P02 P03): (b) allows an offer to restore on condition the other does likewise
#guard (rescissionEffected ({actedPromptlyFromDutyStart := true, gaveNoticeOfRescission := true, offeredToRestoreConditionally := true} : Case) == true)

-- prompt notice, no restoration or offer (P01 P03): (b) not met
#guard (rescissionEffected ({actedPromptlyFromDutyStart := true, gaveNoticeOfRescission := true} : Case) == false)

-- prompt restoration, no notice (P01 P02): (a) notice not given and no pleading served
#guard (rescissionEffected ({actedPromptlyFromDutyStart := true, restoredEverything := true} : Case) == false)

-- prompt offer, no notice (P01 P02): (a) notice not given
#guard (rescissionEffected ({actedPromptlyFromDutyStart := true, offeredToRestoreConditionally := true} : Case) == false)

-- restored and offered, no notice (P02 P03): notice still missing
#guard (rescissionEffected ({actedPromptlyFromDutyStart := true, restoredEverything := true, offeredToRestoreConditionally := true} : Case) == false)

-- duty started, not prompt (P01): must act promptly once free and aware
#guard (rescissionEffected ({dutyStarted := true, actedPromptlyFromDutyStart := false, gaveNoticeOfRescission := true, restoredEverything := true} : Case) == false)

-- duty never started, notice and restore (P01 P02 P03): promptness only runs once free of duress etc. and aware; notice and restoration done
#guard (rescissionEffected ({dutyStarted := false, actedPromptlyFromDutyStart := false, gaveNoticeOfRescission := true, restoredEverything := true} : Case) == true)

-- duty never started, nothing done (P01 P02 P03): notice and restoration still needed
#guard (rescissionEffected ({dutyStarted := false} : Case) == false)

-- duty never started, restoration only (P02): no notice
#guard (rescissionEffected ({dutyStarted := false, restoredEverything := true} : Case) == false)

-- prompt pleading only (P04): pleading deemed both notice and offer
#guard (rescissionEffected ({actedPromptlyFromDutyStart := true, servedPleadingSeekingRescission := true} : Case) == true)

-- prompt pleading plus restoration (P03 P04): pleading deemed notice; restoration done
#guard (rescissionEffected ({actedPromptlyFromDutyStart := true, servedPleadingSeekingRescission := true, restoredEverything := true} : Case) == true)

-- prompt notice plus pleading (P02 P04): pleading deemed the offer not otherwise made
#guard (rescissionEffected ({actedPromptlyFromDutyStart := true, gaveNoticeOfRescission := true, servedPleadingSeekingRescission := true} : Case) == true)

end CaliforniaLaw.CIV.S1691
