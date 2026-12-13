/-!
# Code of Civil Procedure § 487.030

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 48. In force from 1983-07-01.

**P01** (a) At any time prior to the entry of judgment in the action, the defendant may claim any exemption provided by subdivision (a) of Section 487.020 with respect to real property by following the procedure set forth in Article 2 (commencing with Section 703.510) of Chapter 4 of Division 2 of Title 9.

**P02** A claim of exemption under this subdivision shall be denied if the claim has been denied earlier in the action.

**P03** (b) At any time prior to the entry of judgment in the action, the defendant may claim the exemption provided by subdivision (b) of Section 487.020 with respect
to real property either (1) by following the procedure set forth in Article 2 (commencing with Section 703.510) of Chapter 4 of Division 2 of Title 9 or (2) by following the procedure set forth in subdivision (c) of Section 482.100 except that the requirement of showing changed circumstances under subdivision (a) of Section 482.100 does not apply.

**P04** A claim of exemption under this subdivision shall be denied if the claim has been denied earlier in the action and there is no change in circumstances affecting the claim.

**P05** (c) For the purposes of this section, references in Article 2 (commencing with Section 703.510) of Chapter 4 of Division 2 of Title 9 to the “judgment debtor” shall be deemed references to the defendant, and references to the “judgment creditor” shall be deemed references to the plaintiff.

**P06** (d) Nothing in this section limits the right to claim after the entry of
judgment a homestead exemption for real property under Article 4 (commencing with Section 704.710) of Chapter 4 of Division 2 of Title 9 unless prior to entry of judgment the defendant has claimed the exemption provided by subdivision (a) of Section 487.020 with respect to such property and the claim has been denied.
-/

/-!
## Choices made where the text is open

- P02 and P04: the denial rules sit under subdivisions that begin "At any time prior to the entry of judgment"; I apply them only before judgment.
- P04: "the claim has been denied earlier ... and there is no change in circumstances" - I read "and" as both required, so a change in circumstances lets the claim go forward.
- P04 vs P03(2): the P03 option removes the changed-circumstances showing under 482.100(a); I did not model that procedure, and still allow a changed-circumstances finding to avoid denial under P04.
- P06 "the claim has been denied" - header gives one flag combining claimed and denied; used as is.
- A claim made after entry of judgment (beforeJudgment false) that was denied earlier: the section only governs claims "prior to the entry of judgment", so whether its denial rule produces true or false for such a claim is not settled by the words.
-/

/-!
## Points a checker marked as unclear or missing

- after entry of judgment, claimMustBeDenied returns false. The section does not authorize such claims at all (P01, P03 say 'prior to the entry of judgment'), but the function only describes this section's denial rules. The doc comment flags this as not covered.
- there is no field for which procedure was used (Article 2 versus 482.100(c)) under P03, or for the term substitution in P05. Neither changes these outputs.
-/

namespace CaliforniaLaw.CCP.S487_030

/-- Which exemption is claimed (P01, P03). -/
inductive ExemptionKind where
  /-- Exemption under subdivision (a) of Section 487.020. -/
  | sub487_020a
  /-- Exemption under subdivision (b) of Section 487.020. -/
  | sub487_020b
  deriving DecidableEq, Repr

/-- Facts about a defendant's claim of exemption for real property. -/
structure Case where
  /-- Which exemption the claim is under. -/
  kind : ExemptionKind := ExemptionKind.sub487_020a
  /-- True if judgment has not yet been entered in the action when the claim is made (P01, P03). -/
  beforeJudgment : Bool := true
  /-- True if the same claim was denied earlier in the action (P02, P04). -/
  deniedEarlier : Bool := false
  /-- True if there is a change in circumstances affecting the claim (P04). -/
  changedCircumstances : Bool := false
  /-- True if the defendant, before entry of judgment, claimed the 487.020(a) exemption for this property and that claim was denied (P06). -/
  priorClaim487_020aDenied : Bool := false
  deriving DecidableEq, Repr

-- P02: "A claim of exemption under this subdivision shall be denied if the claim has been denied
-- earlier in the action."
-- P04: "A claim of exemption under this subdivision shall be denied if the claim has been denied
-- earlier in the action and there is no change in circumstances affecting the claim."
-- Reading: both only apply to claims made before entry of judgment (P01, P03).
/-- True if the claim must be denied under this section: a 487.020(a) claim previously denied in the action (P02), or a 487.020(b) claim previously denied with no change in circumstances (P04). False if not barred by this section, including when judgment has been entered (not covered here). Does NOT cover the merits of the claim. -/
def claimMustBeDenied (c : Case) : Bool :=
  c.beforeJudgment &&
    match c.kind with
    | ExemptionKind.sub487_020a => c.deniedEarlier
    | ExemptionKind.sub487_020b => c.deniedEarlier && !c.changedCircumstances

-- P06: "Nothing in this section limits the right to claim after the entry of judgment a homestead
-- exemption ... unless prior to entry of judgment the defendant has claimed the exemption
-- provided by subdivision (a) of Section 487.020 with respect to such property and the claim has
-- been denied."
/-- True if this section does not stop the defendant from claiming a homestead exemption under Article 4 after entry of judgment. It is false if before judgment the defendant claimed the 487.020(a) exemption for the property and the claim was denied (P06). -/
def mayClaimHomesteadAfterJudgment (c : Case) : Bool :=
  !c.priorClaim487_020aDenied

#guard claimMustBeDenied { kind := .sub487_020a, deniedEarlier := true }
#guard !claimMustBeDenied { kind := .sub487_020a, deniedEarlier := false }
#guard claimMustBeDenied { kind := .sub487_020a, deniedEarlier := true, changedCircumstances := true }
#guard claimMustBeDenied { kind := .sub487_020b, deniedEarlier := true, changedCircumstances := false }
#guard !claimMustBeDenied { kind := .sub487_020b, deniedEarlier := true, changedCircumstances := true }
#guard !claimMustBeDenied { kind := .sub487_020b, deniedEarlier := false }
#guard !claimMustBeDenied { kind := .sub487_020a, deniedEarlier := true, beforeJudgment := false }
#guard !claimMustBeDenied { kind := .sub487_020b, deniedEarlier := true, beforeJudgment := false }
#guard mayClaimHomesteadAfterJudgment {}
#guard !mayClaimHomesteadAfterJudgment { priorClaim487_020aDenied := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- (a) claim denied earlier (P01 P02): (a) claim denied earlier must be denied
#guard (claimMustBeDenied {kind := ExemptionKind.sub487_020a, beforeJudgment := true, deniedEarlier := true} == true)

-- (a) denied earlier despite changed circumstances (P02): (a) has no changed-circumstances exception
#guard (claimMustBeDenied {kind := ExemptionKind.sub487_020a, beforeJudgment := true, deniedEarlier := true, changedCircumstances := true} == true)

-- (a) first claim (P01 P02): not previously denied
#guard (claimMustBeDenied {kind := ExemptionKind.sub487_020a, beforeJudgment := true, deniedEarlier := false} == false)

-- (b) denied earlier, no change (P03 P04): denied earlier and no change
#guard (claimMustBeDenied {kind := ExemptionKind.sub487_020b, beforeJudgment := true, deniedEarlier := true, changedCircumstances := false} == true)

-- (b) denied earlier, changed circumstances (P04): change in circumstances lifts the bar
#guard (claimMustBeDenied {kind := ExemptionKind.sub487_020b, beforeJudgment := true, deniedEarlier := true, changedCircumstances := true} == false)

-- (b) first claim (P03 P04): not previously denied
#guard (claimMustBeDenied {kind := ExemptionKind.sub487_020b, beforeJudgment := true, deniedEarlier := false} == false)

-- (b) first claim with changed circumstances (P04): not previously denied
#guard (claimMustBeDenied {kind := ExemptionKind.sub487_020b, beforeJudgment := true, deniedEarlier := false, changedCircumstances := true} == false)

-- homestead after judgment, default (P06): nothing limits the right
#guard (mayClaimHomesteadAfterJudgment {} == true)

-- homestead after judgment, prior (a) claim denied (P06): unless (a) exemption claimed and denied before judgment
#guard (mayClaimHomesteadAfterJudgment {priorClaim487_020aDenied := true} == false)

-- homestead after judgment, (b) claim denied only (P06): only a denied (a) claim bars it
#guard (mayClaimHomesteadAfterJudgment {kind := ExemptionKind.sub487_020b, deniedEarlier := true, priorClaim487_020aDenied := false} == true)

-- homestead after judgment, (a) denied with changed circumstances (P06): P06 has no changed-circumstances exception
#guard (mayClaimHomesteadAfterJudgment {kind := ExemptionKind.sub487_020a, deniedEarlier := true, changedCircumstances := true, priorClaim487_020aDenied := true} == false)

-- (a) claim, not denied, homestead open (P02 P06): no prior denial
#guard (claimMustBeDenied {kind := ExemptionKind.sub487_020a, deniedEarlier := false} == false && mayClaimHomesteadAfterJudgment {kind := ExemptionKind.sub487_020a, deniedEarlier := false} == true)

end CaliforniaLaw.CCP.S487_030
