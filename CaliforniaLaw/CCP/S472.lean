/-!
# Code of Civil Procedure § 472

Status: **passed**

## The law

Stats. 2020, Ch. 36, Sec. 19 (AB 3364, 2019-20 session). In force from 2021-01-01.

**P01** (a) A party may amend its pleading once without leave of the court at any time before the answer, demurrer, or motion to strike is filed, or after a demurrer or motion to strike is filed but before the demurrer or motion to strike is heard if the amended pleading is filed and served no later than the date for filing an opposition to the demurrer or motion to strike.

**P02** A party may amend the pleading after the date for filing an opposition to the demurrer or motion to strike, upon stipulation by the parties.

**P03** The time for responding to an amended pleading shall be computed from the date of service of the amended pleading.

**P04** (b) This section shall not apply to a special motion brought pursuant
to Section 425.16.
-/

/-!
## Choices made where the text is open

- If an answer has been filed and a demurrer or motion to strike is also pending and not heard, the text of the second limb does not mention the answer. The model lets the second limb apply anyway. Please confirm.
- Amendment by stipulation is not limited to "once" and does not need a demurrer to be on file in the model; it needs only that the opposition date has passed and the parties stipulate.
- Whether "once" counts amendments made by stipulation or leave of court is not stated; the model counts only amendments without leave under this section.
- Amending after the opposition date without stipulation (by leave) and after the demurrer is heard is left to the court and is not modelled.
- Subdivision (b) is read as removing both amendment rights for a special motion under 425.16.
- Both an answer and a demurrer/motion to strike filed, with the demurrer pending and amendment filed by the opposition date: whether the post-demurrer window still applies.
-/

/-!
## Points a checker marked as unclear or missing

- when an answer and a demurrer are both filed, the code allows limb 2. The text of limb 2 does not mention an answer, so this is a fair reading.
-/

namespace CaliforniaLaw.CCP.S472

/-- Facts about one party wishing to amend its pleading (P01-P04). -/
structure Case where
  /-- The proposed amendment is in connection with a special motion under Section 425.16, so this section does not apply (P04). -/
  isSpecialMotion425_16 : Bool := false
  /-- Number of times the party has already amended this pleading without leave of court under this section (P01: "once"). -/
  priorAmendmentsWithoutLeave : Nat := 0
  /-- An answer has been filed against the pleading (P01). -/
  answerFiled : Bool := false
  /-- A demurrer or motion to strike against the pleading has been filed (P01). -/
  demurrerOrMotionToStrikeFiled : Bool := false
  /-- That demurrer or motion to strike has already been heard (P01). -/
  demurrerOrMotionHeard : Bool := false
  /-- The amended pleading is filed and served no later than the date for filing an opposition to the demurrer or motion to strike (P01). -/
  amendedFiledServedByOppositionDate : Bool := false
  /-- The date for filing an opposition to the demurrer or motion to strike has passed (P02). -/
  oppositionDatePassed : Bool := false
  /-- The parties have stipulated to the amendment (P02). -/
  partiesStipulate : Bool := false
  deriving DecidableEq, Repr

/-- True when the party may amend once without leave of court under the first paragraph of subdivision (a). Does not cover amendment by stipulation or leave of court. -/
/- (a) "A party may amend its pleading once without leave of the court at any time before the answer,
   demurrer, or motion to strike is filed, or after a demurrer or motion to strike is filed but before the
   demurrer or motion to strike is heard if the amended pleading is filed and served no later than the date
   for filing an opposition to the demurrer or motion to strike."
   (b) "This section shall not apply to a special motion brought pursuant to Section 425.16."
   Reading: the "if" condition (filed and served by the opposition date) attaches to the second limb only;
   the second limb does not itself mention an answer, so an answer does not block it. -/
def mayAmendWithoutLeave (c : Case) : Bool :=
  !c.isSpecialMotion425_16 && decide (c.priorAmendmentsWithoutLeave = 0) &&
    ((!c.answerFiled && !c.demurrerOrMotionToStrikeFiled) ||
      (c.demurrerOrMotionToStrikeFiled && !c.demurrerOrMotionHeard &&
        c.amendedFiledServedByOppositionDate))

/-- True when the party may amend the pleading after the opposition date upon the parties' stipulation (P02). Does not cover amendment without leave or by leave of court. -/
/- (a) "A party may amend the pleading after the date for filing an opposition to the demurrer or motion to
   strike, upon stipulation by the parties." and (b) the section does not apply to a special motion. -/
def mayAmendByStipulation (c : Case) : Bool :=
  !c.isSpecialMotion425_16 && c.oppositionDatePassed && c.partiesStipulate

#guard mayAmendWithoutLeave {} == true
#guard mayAmendWithoutLeave { priorAmendmentsWithoutLeave := 1 } == false
#guard mayAmendWithoutLeave { answerFiled := true } == false
#guard mayAmendWithoutLeave { isSpecialMotion425_16 := true } == false
#guard mayAmendWithoutLeave { demurrerOrMotionToStrikeFiled := true } == false
#guard mayAmendWithoutLeave { demurrerOrMotionToStrikeFiled := true, amendedFiledServedByOppositionDate := true } == true
#guard mayAmendWithoutLeave { demurrerOrMotionToStrikeFiled := true, demurrerOrMotionHeard := true, amendedFiledServedByOppositionDate := true } == false
#guard mayAmendWithoutLeave { demurrerOrMotionToStrikeFiled := true, amendedFiledServedByOppositionDate := true, priorAmendmentsWithoutLeave := 1 } == false
#guard mayAmendByStipulation {} == false
#guard mayAmendByStipulation { oppositionDatePassed := true } == false
#guard mayAmendByStipulation { oppositionDatePassed := true, partiesStipulate := true } == true
#guard mayAmendByStipulation { partiesStipulate := true } == false
#guard mayAmendByStipulation { oppositionDatePassed := true, partiesStipulate := true, isSpecialMotion425_16 := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing filed yet (P01): before answer, demurrer or motion is filed
#guard (mayAmendWithoutLeave {} == true)

-- already amended once (P01): only once
#guard (mayAmendWithoutLeave {priorAmendmentsWithoutLeave := 1} == false)

-- already amended twice (P01): only once
#guard (mayAmendWithoutLeave {priorAmendmentsWithoutLeave := 2} == false)

-- answer filed (P01): after answer is filed, no unilateral amendment
#guard (mayAmendWithoutLeave {answerFiled := true} == false)

-- demurrer pending, by opposition date (P01): after demurrer, before hearing, filed and served by opposition date
#guard (mayAmendWithoutLeave {demurrerOrMotionToStrikeFiled := true, amendedFiledServedByOppositionDate := true} == true)

-- demurrer pending, late (P01): not filed by opposition date
#guard (mayAmendWithoutLeave {demurrerOrMotionToStrikeFiled := true, amendedFiledServedByOppositionDate := false, oppositionDatePassed := true} == false)

-- demurrer already heard (P01): must be before demurrer is heard
#guard (mayAmendWithoutLeave {demurrerOrMotionToStrikeFiled := true, demurrerOrMotionHeard := true, amendedFiledServedByOppositionDate := true} == false)

-- demurrer pending, already amended once (P01): once only
#guard (mayAmendWithoutLeave {demurrerOrMotionToStrikeFiled := true, amendedFiledServedByOppositionDate := true, priorAmendmentsWithoutLeave := 1} == false)

-- special motion 425.16 (P04): section does not apply
#guard (mayAmendWithoutLeave {isSpecialMotion425_16 := true} == false)

-- stipulation after opposition date (P02): after opposition date upon stipulation
#guard (mayAmendByStipulation {demurrerOrMotionToStrikeFiled := true, oppositionDatePassed := true, partiesStipulate := true} == true)

-- no stipulation after opposition date (P02): stipulation required
#guard (mayAmendByStipulation {demurrerOrMotionToStrikeFiled := true, oppositionDatePassed := true, partiesStipulate := false} == false)

-- stipulation but date not passed (P02): P02 covers amendment after the opposition date
#guard (mayAmendByStipulation {demurrerOrMotionToStrikeFiled := true, oppositionDatePassed := false, partiesStipulate := true} == false)

-- stipulation, prior amendment (P02): P02 has no once-only limit
#guard (mayAmendByStipulation {demurrerOrMotionToStrikeFiled := true, oppositionDatePassed := true, partiesStipulate := true, priorAmendmentsWithoutLeave := 1} == true)

-- stipulation, special motion (P02 P04): section does not apply
#guard (mayAmendByStipulation {isSpecialMotion425_16 := true, demurrerOrMotionToStrikeFiled := true, oppositionDatePassed := true, partiesStipulate := true} == false)

end CaliforniaLaw.CCP.S472
