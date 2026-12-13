/-!
# Code of Civil Procedure § 475

Status: **passed**

## The law

Stats. 1897, Ch. 47. In force from between 1897-01-01 and 1899-01-01 (exact day not in files).

**P01** The court must, in every stage of an action, disregard any error, improper ruling, instruction, or defect, in the pleadings or proceedings which, in the opinion of said court, does not affect the substantial rights of the parties.

**P02** No judgment, decision, or decree shall be reversed or affected by reason of any error, ruling, instruction, or defect, unless it shall appear from the record that such error, ruling, instruction, or defect was prejudicial, and also that by reason of such error, ruling, instruction, or defect, the said party complaining or appealing sustained and suffered substantial injury, and that a different result would have been probable if such error, ruling,
instruction, or defect had not occurred or existed.

**P03** There shall be no presumption that error is prejudicial, or that injury was done if error is shown.
-/

/-!
## Choices made where the text is open

- If the court's opinion under P01 is that the error does affect substantial rights, I still require all three P02 showings. Is P01 only a duty to disregard, with P02 the separate test for reversal? I assumed yes.
- P02 "prejudicial" and "substantial injury" are modelled as separate showings, as the header has them, though they may overlap.
- The exact in-force date is not in the files.
- All three P02 showings made, but the court is of the opinion the error does not affect substantial rights (P01): unclear how the P01 opinion interacts with the P02 record showings.
- All P02 showings flagged true while errorOccurred is false: inconsistent facts.
-/

/-!
## Points a checker marked as unclear or missing

- The code lets 'the court's' opinion of no effect on substantial rights (P01) block reversal even when the record shows all three P02 elements. If 'the court' means the trial court, P01 would not bind review under P02. 'Said court' in an 'every stage' clause can fairly mean the reviewing court, so this is a fair reading.
- P02 requires the showing to appear 'from the record'. The prejudice field says so, but the substantial-injury and different-result fields do not say they must come from the record.
-/

namespace CaliforniaLaw.CCP.S475

/-- Facts for harmless-error review (CCP 475). -/
structure Case where
  /-- True if an error, improper ruling, instruction or defect occurred (P01). -/
  errorOccurred : Bool := false
  /-- True if the court is of the opinion that the error does not affect the parties' substantial rights (P01). A single yes/no left to the court. -/
  courtOpinesNoEffectOnSubstantialRights : Bool := false
  /-- True if it appears from the record that the error was prejudicial (P02). No presumption of prejudice (P03). -/
  recordShowsPrejudicial : Bool := false
  /-- True if it appears that the complaining or appealing party sustained and suffered substantial injury by reason of the error (P02). -/
  recordShowsSubstantialInjury : Bool := false
  /-- True if it appears that a different result would have been probable absent the error (P02). -/
  differentResultProbable : Bool := false
  deriving DecidableEq, Repr

/-- True if the judgment, decision or decree may be reversed or affected because of the error. Does NOT cover other grounds for reversal. -/
-- P01: "The court must ... disregard any error ... which, in the opinion of said court, does not affect the substantial rights of the parties."
-- P02: "No judgment ... shall be reversed ... unless it shall appear from the record that such error ... was prejudicial, and also that ... [the party] sustained and suffered substantial injury, and that a different result would have been probable"
-- P03: "There shall be no presumption that error is prejudicial" -> each fact defaults to false; absent showing means no reversal.
-- Reading: all three showings are required (the "and"s); the court's no-effect opinion blocks reversal.
def mayReverse (c : Case) : Bool :=
  c.errorOccurred
    && !c.courtOpinesNoEffectOnSubstantialRights
    && c.recordShowsPrejudicial
    && c.recordShowsSubstantialInjury
    && c.differentResultProbable

#guard mayReverse { errorOccurred := true, recordShowsPrejudicial := true, recordShowsSubstantialInjury := true, differentResultProbable := true } = true
#guard mayReverse { errorOccurred := true, recordShowsPrejudicial := true, recordShowsSubstantialInjury := true, differentResultProbable := false } = false
#guard mayReverse { errorOccurred := true, recordShowsPrejudicial := true, recordShowsSubstantialInjury := false, differentResultProbable := true } = false
#guard mayReverse { errorOccurred := true, recordShowsPrejudicial := false, recordShowsSubstantialInjury := true, differentResultProbable := true } = false
#guard mayReverse { errorOccurred := false, recordShowsPrejudicial := true, recordShowsSubstantialInjury := true, differentResultProbable := true } = false
#guard mayReverse { errorOccurred := true, courtOpinesNoEffectOnSubstantialRights := true, recordShowsPrejudicial := true, recordShowsSubstantialInjury := true, differentResultProbable := true } = false
#guard mayReverse { errorOccurred := true } = false
#guard mayReverse {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all three shown (P02): prejudice, substantial injury and probable different result all appear
#guard (mayReverse {errorOccurred := true, recordShowsPrejudicial := true, recordShowsSubstantialInjury := true, differentResultProbable := true} == true)

-- no prejudice shown (P02 P03): prejudice must appear; not presumed
#guard (mayReverse {errorOccurred := true, recordShowsPrejudicial := false, recordShowsSubstantialInjury := true, differentResultProbable := true} == false)

-- no substantial injury (P02): and also substantial injury
#guard (mayReverse {errorOccurred := true, recordShowsPrejudicial := true, recordShowsSubstantialInjury := false, differentResultProbable := true} == false)

-- different result not probable (P02): different result must be probable
#guard (mayReverse {errorOccurred := true, recordShowsPrejudicial := true, recordShowsSubstantialInjury := true, differentResultProbable := false} == false)

-- error only (P02 P03): no presumption of prejudice or injury
#guard (mayReverse {errorOccurred := true} == false)

-- no error (P02): nothing to reverse on
#guard (mayReverse {errorOccurred := false} == false)

-- prejudice only (P02): missing injury and different result
#guard (mayReverse {errorOccurred := true, recordShowsPrejudicial := true} == false)

-- injury only (P02): missing prejudice and different result
#guard (mayReverse {errorOccurred := true, recordShowsSubstantialInjury := true} == false)

-- different result only (P02): missing prejudice and injury
#guard (mayReverse {errorOccurred := true, differentResultProbable := true} == false)

-- prejudice and injury, no different result (P02): all three required
#guard (mayReverse {errorOccurred := true, recordShowsPrejudicial := true, recordShowsSubstantialInjury := true} == false)

-- error, court opines no effect, nothing shown (P01 P02): disregarded and nothing shown
#guard (mayReverse {errorOccurred := true, courtOpinesNoEffectOnSubstantialRights := true} == false)

-- prejudice and different result, no injury (P02): substantial injury must appear
#guard (mayReverse {errorOccurred := true, recordShowsPrejudicial := true, differentResultProbable := true} == false)

end CaliforniaLaw.CCP.S475
