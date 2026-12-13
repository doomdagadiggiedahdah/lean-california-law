/-!
# Code of Civil Procedure § 456

Status: **passed**

## The law

Stats. 1957, Ch. 1365. In force from between 1957-01-01 and 1959-01-01 (exact day not in files).

**P01** In pleading a judgment or other determination of a court, officer, or board, it is not necessary to state the facts conferring jurisdiction, but such judgment or determination may be stated to have been duly given or made and to have become final.

**P02** If such allegation be controverted, the party pleading must establish on the trial the facts conferring jurisdiction and creating finality.
-/

/-!
## Choices made where the text is open

- When no determination is pleaded, this section does not say whether jurisdiction facts must be stated. I return true for mustStateJurisdictionFacts in that case. Is that the wanted result, or should it be left undecided?
- "Such allegation" in P02 is read as the allegation that the determination was duly given and became final. If the pleader chose not to make that allegation, I say there is no duty to prove at trial.
- What counts as "controverted" (denial, general or specific) is left to a court.
- mustStateJurisdictionFacts when no judgment or determination is pleaded (pleadsDetermination false): the section says nothing about such pleadings.
-/

/-!
## Points a checker marked as unclear or missing

- mustStateJurisdictionFacts returns true when no determination is pleaded. The section is silent on that case, so this is a default, not something the section decides.
-/

namespace CaliforniaLaw.CCP.S456

/-- Facts about pleading a judgment or other determination (CCP 456). -/
structure Case where
  /-- The pleading relies on a judgment or other determination of a court, officer, or board (P01). -/
  pleadsDetermination : Bool := true
  /-- The pleading alleges the determination was duly given or made and became final (P01). -/
  allegesDulyGivenAndFinal : Bool := true
  /-- The opposing party controverted that allegation (P02). -/
  allegationControverted : Bool := false
  deriving DecidableEq, Repr

/-- Whether the pleader must establish at trial the facts conferring jurisdiction and creating finality (P02): true only if the determination is pleaded, the allegation was made and it was controverted. Does NOT cover whether jurisdiction actually existed. -/
-- "If such allegation be controverted, the party pleading must establish on the trial the facts conferring jurisdiction and creating finality."
def mustProveJurisdictionAtTrial (c : Case) : Bool :=
  c.pleadsDetermination && c.allegesDulyGivenAndFinal && c.allegationControverted

/-- Whether the pleader must state in the pleading the facts conferring jurisdiction (P01): not necessary when pleading a determination. -/
-- "In pleading a judgment or other determination of a court, officer, or board, it is not necessary to state the facts conferring jurisdiction"
-- When no determination is pleaded, this section says nothing; we return true (no relief from the general rule).
def mustStateJurisdictionFacts (c : Case) : Bool :=
  !c.pleadsDetermination

#guard mustProveJurisdictionAtTrial { allegationControverted := true } = true
#guard mustProveJurisdictionAtTrial { allegationControverted := false } = false
#guard mustProveJurisdictionAtTrial { allegationControverted := true, allegesDulyGivenAndFinal := false } = false
#guard mustProveJurisdictionAtTrial { allegationControverted := true, pleadsDetermination := false } = false
#guard mustProveJurisdictionAtTrial {} = false
#guard mustStateJurisdictionFacts { pleadsDetermination := true } = false
#guard mustStateJurisdictionFacts { pleadsDetermination := false } = true
#guard mustStateJurisdictionFacts {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- pleaded, alleged, controverted (P01 P02): if controverted, must establish facts
#guard (mustProveJurisdictionAtTrial {allegationControverted := true} == true)

-- pleaded, alleged, not controverted (P02): only if controverted
#guard (mustProveJurisdictionAtTrial {} == false)

-- not alleged, controverted (P02): no such allegation to controvert
#guard (mustProveJurisdictionAtTrial {allegesDulyGivenAndFinal := false, allegationControverted := true} == false)

-- not alleged, not controverted (P02): no allegation, no controversion
#guard (mustProveJurisdictionAtTrial {allegesDulyGivenAndFinal := false} == false)

-- no determination pleaded, controverted (P02): rule is about pleading a determination
#guard (mustProveJurisdictionAtTrial {pleadsDetermination := false, allegationControverted := true} == false)

-- no determination, alleged false, controverted (P02): conditions not met
#guard (mustProveJurisdictionAtTrial {pleadsDetermination := false, allegesDulyGivenAndFinal := false, allegationControverted := true} == false)

-- no determination, not controverted (P02): conditions not met
#guard (mustProveJurisdictionAtTrial {pleadsDetermination := false} == false)

-- nothing (P02): conditions not met
#guard (mustProveJurisdictionAtTrial {pleadsDetermination := false, allegesDulyGivenAndFinal := false} == false)

-- pleading judgment: no need to state facts (P01): not necessary to state facts conferring jurisdiction
#guard (mustStateJurisdictionFacts {} == false)

-- pleading judgment, controverted (P01): controversion affects proof at trial, not pleading
#guard (mustStateJurisdictionFacts {allegationControverted := true} == false)

-- pleading judgment without duly-made allegation (P01): not necessary in pleading a judgment
#guard (mustStateJurisdictionFacts {allegesDulyGivenAndFinal := false} == false)

-- pleading judgment, no allegation, controverted (P01): not necessary in pleading a judgment
#guard (mustStateJurisdictionFacts {allegesDulyGivenAndFinal := false, allegationControverted := true} == false)

end CaliforniaLaw.CCP.S456
