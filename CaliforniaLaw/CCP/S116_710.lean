/-!
# Code of Civil Procedure § 116.710

Status: **passed**

## The law

Stats. 1990, Ch. 1683, Sec. 6 (AB 3916, 1989-90 session). In force from 1991-01-01.

**P01** (a) The plaintiff in a small claims action shall have no right to appeal the judgment on the plaintiff’s claim, but a plaintiff who did not appear at the hearing may file a motion to vacate the judgment in accordance with Section 116.720.

**P02** (b) The defendant with respect to the plaintiff’s claim, and a plaintiff with respect to a claim of the defendant, may appeal the judgment to the superior court in the county in which the action was heard.

**P03** (c) With respect to the plaintiff’s claim, the insurer of
the defendant may appeal the judgment to the superior court in the county in which the matter was heard if the judgment exceeds two thousand five hundred dollars ($2,500) and the insurer stipulates that its policy with the defendant covers the matter to which the judgment applies.

**P04** (d) A defendant who did not appear at the hearing has no right to appeal the judgment, but may file a motion to vacate the judgment in accordance with Section 116.730 or 116.740 and also may appeal the denial of that motion.
-/

/-!
## Choices made where the text is open

- Subdivision (b) gives a defendant a right to appeal only "with respect to the plaintiff's claim". For a judgment on the defendant's own claim, the text gives the defendant no right to appeal; I return false. Please confirm.
- A plaintiff appealing a judgment on the defendant's claim is allowed under (b) even if the plaintiff did not appear; (d) removes appeal rights only for non-appearing defendants.
- Motion to vacate: I allow it for any non-appearing plaintiff or defendant without checking whose claim the judgment is on. For a plaintiff, (a) may mean only a judgment on the plaintiff's claim. Please confirm.
- The insurer's $2,500 threshold is read as strictly more than 250000 cents.
- The insurer's right under (c) is read as limited to judgments on the plaintiff's claim; the insurer's appearance at the hearing is not required.
- Whether a plaintiff who did not appear can appeal a judgment on the defendant's claim (P02 does not mention appearance, and P04 covers only defendants).
- Whether the insurer may appeal a judgment on a defendant's claim, or whether the defendant's non-appearance affects the insurer.
- Whether a defendant may appeal a judgment on the defendant's own claim.
- Whether an insurer may move to vacate.
-/

/-!
## Points a checker marked as unclear or missing

- P04 bars appeal for 'a defendant who did not appear'. The code does not extend that bar to a non-appearing plaintiff appealing the judgment on the defendant's claim, so such a plaintiff may still appeal under P02. This is a fair literal reading.
- the insurer's right under P03 is modeled without regard to whether the defendant appeared. The text attaches no appearance condition to the insurer.
- the right in P04 to appeal the denial of a motion to vacate is not modeled.
-/

namespace CaliforniaLaw.CCP.S116_710

/-- Who is seeking to appeal (P01-P04). -/
inductive Appellant where
  /-- The plaintiff in the small claims action. -/
  | plaintiff
  /-- The defendant in the small claims action. -/
  | defendant
  /-- The defendant's insurer. -/
  | insurer
  deriving DecidableEq, Repr

/-- A small claims judgment and a would-be appellant. -/
structure Case where
  /-- Who wants to appeal. -/
  appellant : Appellant := Appellant.defendant
  /-- The judgment is on the plaintiff's claim (true) or on a defendant's claim against the plaintiff (false) (P01-P03). -/
  judgmentOnPlaintiffsClaim : Bool := true
  /-- The appellant appeared at the hearing (P01, P04). -/
  appearedAtHearing : Bool := true
  /-- Amount of the judgment in cents (P03). -/
  judgmentCents : Nat := 0
  /-- The insurer stipulates its policy with the defendant covers the matter of the judgment (P03). -/
  insurerStipulatesCoverage : Bool := false
  deriving DecidableEq, Repr

/-- Whether the appellant has a right to appeal the judgment to the superior court of the county where heard. Does NOT cover motions to vacate or appeal of denial of such a motion. -/
/- (a) "The plaintiff ... shall have no right to appeal the judgment on the plaintiff's claim"
   (b) "The defendant with respect to the plaintiff's claim, and a plaintiff with respect to a
   claim of the defendant, may appeal the judgment"
   (c) "With respect to the plaintiff's claim, the insurer of the defendant may appeal ... if the
   judgment exceeds two thousand five hundred dollars ($2,500) and the insurer stipulates"
   (d) "A defendant who did not appear at the hearing has no right to appeal the judgment"
   A defendant's own claim: no right to appeal is given, so false (see the open points above). -/
def canAppealJudgment (c : Case) : Bool :=
  match c.appellant with
  | Appellant.plaintiff => !c.judgmentOnPlaintiffsClaim
  | Appellant.defendant => c.judgmentOnPlaintiffsClaim && c.appearedAtHearing
  | Appellant.insurer =>
    c.judgmentOnPlaintiffsClaim && decide (250000 < c.judgmentCents) && c.insurerStipulatesCoverage

/-- Whether the appellant may file a motion to vacate the judgment (P01: a non-appearing plaintiff; P04: a non-appearing defendant). Does NOT decide whether the motion succeeds. -/
/- (a) "a plaintiff who did not appear at the hearing may file a motion to vacate the judgment in
   accordance with Section 116.720." (d) "A defendant who did not appear ... may file a motion to
   vacate the judgment in accordance with Section 116.730 or 116.740" -/
def canMoveToVacate (c : Case) : Bool :=
  match c.appellant with
  | Appellant.plaintiff => !c.appearedAtHearing
  | Appellant.defendant => !c.appearedAtHearing
  | Appellant.insurer => false

#guard !canAppealJudgment ({ appellant := Appellant.plaintiff } : Case)
#guard canAppealJudgment ({ appellant := Appellant.plaintiff, judgmentOnPlaintiffsClaim := false } : Case)
#guard canAppealJudgment ({ appellant := Appellant.defendant } : Case)
#guard !canAppealJudgment ({ appellant := Appellant.defendant, appearedAtHearing := false } : Case)
#guard !canAppealJudgment ({ appellant := Appellant.defendant, judgmentOnPlaintiffsClaim := false } : Case)
#guard canAppealJudgment ({ appellant := Appellant.insurer, judgmentCents := 250001, insurerStipulatesCoverage := true } : Case)
#guard !canAppealJudgment ({ appellant := Appellant.insurer, judgmentCents := 250000, insurerStipulatesCoverage := true } : Case)
#guard !canAppealJudgment ({ appellant := Appellant.insurer, judgmentCents := 249999, insurerStipulatesCoverage := true } : Case)
#guard !canAppealJudgment ({ appellant := Appellant.insurer, judgmentCents := 300000, insurerStipulatesCoverage := false } : Case)
#guard !canAppealJudgment ({ appellant := Appellant.insurer, judgmentCents := 300000, insurerStipulatesCoverage := true, judgmentOnPlaintiffsClaim := false } : Case)
#guard canMoveToVacate ({ appellant := Appellant.plaintiff, appearedAtHearing := false } : Case)
#guard !canMoveToVacate ({ appellant := Appellant.plaintiff } : Case)
#guard canMoveToVacate ({ appellant := Appellant.defendant, appearedAtHearing := false } : Case)
#guard !canMoveToVacate ({ appellant := Appellant.defendant } : Case)
#guard !canMoveToVacate ({ appellant := Appellant.insurer, appearedAtHearing := false } : Case)

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plaintiff on own claim, appeared (P01): plaintiff has no right to appeal judgment on plaintiff's claim
#guard (canAppealJudgment {appellant := Appellant.plaintiff} == false)

-- plaintiff on defendant's claim (P02): plaintiff may appeal as to a claim of the defendant
#guard (canAppealJudgment {appellant := Appellant.plaintiff, judgmentOnPlaintiffsClaim := false} == true)

-- defendant appeared, plaintiff's claim (P02): defendant may appeal
#guard (canAppealJudgment {} == true)

-- defendant did not appear (P04): non-appearing defendant has no right to appeal
#guard (canAppealJudgment {appearedAtHearing := false} == false)

-- insurer, $2,500.01, stipulates (P03): exceeds $2,500 and stipulates
#guard (canAppealJudgment {appellant := Appellant.insurer, judgmentCents := 250001, insurerStipulatesCoverage := true} == true)

-- insurer, exactly $2,500, stipulates (P03): must exceed $2,500
#guard (canAppealJudgment {appellant := Appellant.insurer, judgmentCents := 250000, insurerStipulatesCoverage := true} == false)

-- insurer, $2,499.99, stipulates (P03): below threshold
#guard (canAppealJudgment {appellant := Appellant.insurer, judgmentCents := 249999, insurerStipulatesCoverage := true} == false)

-- insurer, $10,000, no stipulation (P03): must stipulate coverage
#guard (canAppealJudgment {appellant := Appellant.insurer, judgmentCents := 1000000} == false)

-- insurer, $5,000, stipulates (P03): well over threshold
#guard (canAppealJudgment {appellant := Appellant.insurer, judgmentCents := 500000, insurerStipulatesCoverage := true} == true)

-- plaintiff did not appear, own claim: appeal (P01): no right to appeal own claim
#guard (canAppealJudgment {appellant := Appellant.plaintiff, appearedAtHearing := false} == false)

-- plaintiff did not appear: vacate (P01): non-appearing plaintiff may move to vacate
#guard (canMoveToVacate {appellant := Appellant.plaintiff, appearedAtHearing := false} == true)

-- plaintiff appeared: vacate (P01): motion only for a plaintiff who did not appear
#guard (canMoveToVacate {appellant := Appellant.plaintiff} == false)

-- defendant did not appear: vacate (P04): non-appearing defendant may move to vacate
#guard (canMoveToVacate {appearedAtHearing := false} == true)

-- defendant appeared: vacate (P04): motion only for a defendant who did not appear
#guard (canMoveToVacate {} == false)

end CaliforniaLaw.CCP.S116_710
