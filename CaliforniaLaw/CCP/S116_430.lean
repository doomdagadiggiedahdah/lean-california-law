/-!
# Code of Civil Procedure § 116.430

Status: **passed**

## The law

Stats. 1991, Ch. 915, Sec. 12 (SB 771, 1991-92 session). In force from 1992-01-01.

**P01** (a) If the plaintiff operates or does business under a fictitious business name and the claim relates to that business, the claim shall be accompanied by the filing of a declaration stating that the plaintiff has complied with the fictitious business name laws by executing, filing, and publishing a fictitious business name statement as required.

**P02** (b) A small claims action filed by a person who has not complied with the applicable fictitious business name laws by executing, filing, and publishing a fictitious business name statement as required shall be dismissed
without prejudice.

**P03** (c) For purposes of this section, “fictitious business name” means the term as defined in Section 17900 of the Business and Professions Code, and “fictitious business name statement” means the statement described in Section 17913 of the Business and Professions Code.
-/

/-!
## Choices made where the text is open

- Should dismissal also require that the plaintiff actually does business under a fictitious name? I rely only on the flag `fictitiousNameLawsApplyToPlaintiff`; a person should confirm it covers that.
- Does "executing, filing, and publishing" require all three? I assumed yes (missing any one is non-compliance).
- Is the dismissal mandatory even after a late cure? The text is silent; not modelled.
- What happens when the declaration required by (a) is not filed but the plaintiff did comply: the section states no consequence.
-/

/-!
## Points a checker marked as unclear or missing

- whether the FBN laws apply to the plaintiff (P02, P03 cross-references to B&P 17900/17913) is a single input flag; the section's definitions are not modeled.
- the consequence of a missing P01 declaration alone (with full compliance) is not stated by the section; the code does not dismiss in that case, which matches the text.
-/

namespace CaliforniaLaw.CCP.S116_430

/-- Facts about one small claims action (CCP 116.430). -/
structure Case where
  /-- P01: the plaintiff operates or does business under a fictitious business name. -/
  operatesUnderFictitiousName : Bool := false
  /-- P01: the claim relates to that fictitious-name business. -/
  claimRelatesToBusiness : Bool := false
  /-- P01: a declaration stating compliance with the fictitious business name laws accompanies the claim. -/
  declarationFiled : Bool := false
  /-- P02: the plaintiff executed a fictitious business name statement as required. -/
  statementExecuted : Bool := false
  /-- P02: the plaintiff filed a fictitious business name statement as required. -/
  statementFiled : Bool := false
  /-- P02: the plaintiff published a fictitious business name statement as required. -/
  statementPublished : Bool := false
  /-- P02: the plaintiff is a person to whom the applicable fictitious business name laws apply
  (true if the plaintiff must comply with them; Business and Professions Code definitions in P03 are left to this one yes/no). -/
  fictitiousNameLawsApplyToPlaintiff : Bool := false
  deriving DecidableEq, Repr

/-- P01: true if the claim must be accompanied by the compliance declaration.
Does NOT say whether the declaration was filed or whether the action is dismissed. -/
-- "If the plaintiff operates or does business under a fictitious business name and the claim relates to that business, the claim shall be accompanied by the filing of a declaration ..."
def declarationRequired (c : Case) : Bool :=
  c.operatesUnderFictitiousName && c.claimRelatesToBusiness

/-- P02: true if the action must be dismissed without prejudice (plaintiff to whom the laws apply has not executed, filed, and published the statement).
Does NOT cover missing declaration alone. -/
-- "A small claims action filed by a person who has not complied with the applicable fictitious business name laws by executing, filing, and publishing a fictitious business name statement as required shall be dismissed without prejudice."
-- Compliance needs all three steps; missing any one means non-compliance.
def mustDismissWithoutPrejudice (c : Case) : Bool :=
  c.fictitiousNameLawsApplyToPlaintiff &&
    !(c.statementExecuted && c.statementFiled && c.statementPublished)

#guard declarationRequired { operatesUnderFictitiousName := true, claimRelatesToBusiness := true } == true
#guard declarationRequired { operatesUnderFictitiousName := true } == false
#guard declarationRequired { claimRelatesToBusiness := true } == false
#guard declarationRequired {} == false
#guard mustDismissWithoutPrejudice { fictitiousNameLawsApplyToPlaintiff := true } == true
#guard mustDismissWithoutPrejudice { fictitiousNameLawsApplyToPlaintiff := true, statementExecuted := true, statementFiled := true, statementPublished := true } == false
#guard mustDismissWithoutPrejudice { fictitiousNameLawsApplyToPlaintiff := true, statementExecuted := true, statementFiled := true } == true
#guard mustDismissWithoutPrejudice { fictitiousNameLawsApplyToPlaintiff := true, statementExecuted := true, statementPublished := true } == true
#guard mustDismissWithoutPrejudice { statementExecuted := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fictitious name, claim relates (P01): both conditions of (a)
#guard (declarationRequired {operatesUnderFictitiousName := true, claimRelatesToBusiness := true} == true)

-- fictitious name, unrelated claim (P01): claim must relate to the business
#guard (declarationRequired {operatesUnderFictitiousName := true} == false)

-- related claim, no fictitious name (P01): no fictitious name
#guard (declarationRequired {claimRelatesToBusiness := true} == false)

-- neither (P01): no fictitious name
#guard (declarationRequired {} == false)

-- required even when filed (P01): requirement does not depend on filing
#guard (declarationRequired {operatesUnderFictitiousName := true, claimRelatesToBusiness := true, declarationFiled := true} == true)

-- required even when compliant (P01): declaration still must accompany claim
#guard (declarationRequired {operatesUnderFictitiousName := true, claimRelatesToBusiness := true, statementExecuted := true, statementFiled := true, statementPublished := true, fictitiousNameLawsApplyToPlaintiff := true} == true)

-- laws apply, nothing done (P02): not complied
#guard (mustDismissWithoutPrejudice {fictitiousNameLawsApplyToPlaintiff := true} == true)

-- laws apply, fully compliant (P02): complied
#guard (mustDismissWithoutPrejudice {fictitiousNameLawsApplyToPlaintiff := true, statementExecuted := true, statementFiled := true, statementPublished := true} == false)

-- not executed (P02): must execute, file and publish
#guard (mustDismissWithoutPrejudice {fictitiousNameLawsApplyToPlaintiff := true, statementFiled := true, statementPublished := true} == true)

-- not filed (P02): must execute, file and publish
#guard (mustDismissWithoutPrejudice {fictitiousNameLawsApplyToPlaintiff := true, statementExecuted := true, statementPublished := true} == true)

-- not published (P02): must execute, file and publish
#guard (mustDismissWithoutPrejudice {fictitiousNameLawsApplyToPlaintiff := true, statementExecuted := true, statementFiled := true} == true)

-- only executed (P02): not filed or published
#guard (mustDismissWithoutPrejudice {fictitiousNameLawsApplyToPlaintiff := true, statementExecuted := true} == true)

-- laws do not apply (P02): no applicable laws to comply with
#guard (mustDismissWithoutPrejudice {} == false)

-- compliant but declaration missing (P01 P02): (b) turns on compliance, not the declaration
#guard (mustDismissWithoutPrejudice {operatesUnderFictitiousName := true, claimRelatesToBusiness := true, declarationFiled := false, fictitiousNameLawsApplyToPlaintiff := true, statementExecuted := true, statementFiled := true, statementPublished := true} == false)

end CaliforniaLaw.CCP.S116_430
