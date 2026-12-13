/-!
# Code of Civil Procedure § 412.20

Status: **passed**

## The law

Stats. 2025, Ch. 344, Sec. 1 (AB 863, 2025-26 session). In force from 2026-01-01.

**P01** (a) Except as otherwise required by statute, a summons shall be directed to the defendant, signed by the clerk and issued under the seal of the court in which the action is pending, and it shall contain:

**P02** (1) The title of the court in which the action is pending.

**P03** (2) The names of the parties to the action.

**P04** (3) A direction that the defendant file with the court a written pleading in response to the complaint within 30 days after summons is served on the defendant.

**P05** (4) A notice that, unless the defendant so
responds, their default will be entered upon application by the plaintiff, and the plaintiff may apply to the court for the relief demanded in the complaint, which could result in garnishment of wages, taking of money or property, or other relief.

**P06** (5) The following statement in boldface type: “You may seek the advice of an attorney in any matter connected with the complaint or this summons.

**P07** Such attorney should be consulted promptly so that your pleading may be filed or entered within the time required by this summons.”

**P08** (6) The following introductory legend at the top of the summons above all other matter, in boldface type, in English and Spanish:
“Notice! You have been sued.

**P09** The
court may decide against you without your being heard unless you respond within 30 days.

**P10** Read information below.”
(b) Each county may, by ordinance, require that the legend contained in paragraph (6) of subdivision (a) be set forth in every summons issued out of the courts of that county in any additional foreign language, if the legend in the additional foreign language is set forth in the summons in the same manner as required in that paragraph.

**P11** (c) A summons in a form approved by the Judicial Council is deemed to comply with this section.

**P12** (d) For actions regarding residential property brought pursuant to Section 1161, the Judicial Council shall, by January 1, 2027, create for mandatory use a single summons form that includes the information described in paragraphs (3) to (6), inclusive, of subdivision (a) in English, Spanish, Chinese, Tagalog, Vietnamese, and Korean.

**P13** The Judicial Council shall publish this form on its internet website.
-/

/-!
## Choices made where the text is open

- "Except as otherwise required by statute": the section does not say what then applies. I treated a summons as complying whenever the statute-override flag is set. Should it instead be decided by that other statute?
- The header has one flag for the legend (top, boldface) and a separate one for English and Spanish; I required both. Is "top above all other matter" fully captured by hasLegendTopBold?
- The attorney statement (P06-P07) is one flag; I did not separately check the second sentence.
- Once Judicial Council creates the mandatory unlawful detainer form (P12), may other summonses for Section 1161 actions still comply under (a)? Not modelled; header has no field for it.
- Whether a summons that meets (a) but lacks the additional-language legend a county ordinance requires fails "this section", or only fails the ordinance; (b) authorizes the ordinance but does not say the summons then fails this section.
- What result follows when `otherwiseRequiredByStatute` is true: the section does not say what the other statute requires, so compliance cannot be decided from these words.
- Whether a Judicial Council form that lacks a county-required extra-language legend is still deemed to comply under (c).
-/

/-!
## Points a checker marked as unclear or missing

- P01 'Except as otherwise required by statute' is modeled as making the summons compliant outright (returns true). Under the words, the other statute's requirements would govern instead. The facts cannot say whether those were met, so the code picked a fair simplification.
- P10 'same manner' for the extra-language legend (top, boldface) is folded into hasExtraLanguageLegend; this is acceptable.
- P12 (d): for residential-property actions under Section 1161, the Judicial Council must create a mandatory single summons form with items (3)-(6) in six languages. The facts have no field for an 1161 residential action or for use of that mandatory form, so the code cannot express that such a summons must use it once it exists.
-/

namespace CaliforniaLaw.CCP.S412_20

/-- A summons and its contents. -/
structure Case where
  /-- A statute requires something different from subdivision (a) (P01). -/
  otherwiseRequiredByStatute : Bool := false
  /-- The summons is in a form approved by the Judicial Council (P11). -/
  judicialCouncilForm : Bool := false
  /-- Directed to the defendant (P01). -/
  directedToDefendant : Bool := false
  /-- Signed by the clerk (P01). -/
  signedByClerk : Bool := false
  /-- Issued under the seal of the court where the action is pending (P01). -/
  underSeal : Bool := false
  /-- Contains the title of the court (P02). -/
  hasCourtTitle : Bool := false
  /-- Contains the names of the parties (P03). -/
  hasPartyNames : Bool := false
  /-- Directs the defendant to file a written response within 30 days after service (P04). -/
  hasThirtyDayDirection : Bool := false
  /-- Contains notice that on non-response default will be entered and relief may follow, including garnishment (P05). -/
  hasDefaultNotice : Bool := false
  /-- Contains the attorney-advice statement in boldface (P06, P07). -/
  hasAttorneyStatementBold : Bool := false
  /-- Contains the "Notice! You have been sued" legend at the top above all other matter, in boldface (P08-P10). -/
  hasLegendTopBold : Bool := false
  /-- The legend appears in both English and Spanish (P08). -/
  legendEnglishAndSpanish : Bool := false
  /-- The county has by ordinance required the legend in an additional language (P10). -/
  countyRequiresExtraLanguage : Bool := false
  /-- The legend is set forth in that additional language in the same manner (P10). -/
  hasExtraLanguageLegend : Bool := false
  deriving DecidableEq, Repr

/-- True if the summons complies with this section (P01-P11). Does not cover service or the Judicial Council's unlawful detainer form duty in (d). -/
-- "A summons in a form approved by the Judicial Council is deemed to comply with this section." (P11)
-- "Except as otherwise required by statute, a summons shall be directed to the defendant,
-- signed by the clerk and issued under the seal of the court ..., and it shall contain: ..." (P01-P10)
-- "Each county may, by ordinance, require that the legend ... be set forth ... in any
-- additional foreign language" (P10)
-- Reading: if a statute requires otherwise, subdivision (a) is not applied (returns true);
-- see the open points above.
def summonsComplies (c : Case) : Bool :=
  c.judicialCouncilForm || c.otherwiseRequiredByStatute ||
  (c.directedToDefendant && c.signedByClerk && c.underSeal
    && c.hasCourtTitle && c.hasPartyNames && c.hasThirtyDayDirection
    && c.hasDefaultNotice && c.hasAttorneyStatementBold
    && c.hasLegendTopBold && c.legendEnglishAndSpanish
    && (!c.countyRequiresExtraLanguage || c.hasExtraLanguageLegend))

#guard summonsComplies { judicialCouncilForm := true } == true
#guard summonsComplies {} == false
#guard summonsComplies { otherwiseRequiredByStatute := true } == true
#guard summonsComplies { directedToDefendant := true, signedByClerk := true, underSeal := true, hasCourtTitle := true, hasPartyNames := true, hasThirtyDayDirection := true, hasDefaultNotice := true, hasAttorneyStatementBold := true, hasLegendTopBold := true, legendEnglishAndSpanish := true } == true
#guard summonsComplies { directedToDefendant := true, signedByClerk := true, underSeal := true, hasCourtTitle := true, hasPartyNames := true, hasThirtyDayDirection := true, hasDefaultNotice := true, hasAttorneyStatementBold := true, hasLegendTopBold := true, legendEnglishAndSpanish := false } == false
#guard summonsComplies { directedToDefendant := true, signedByClerk := true, underSeal := true, hasCourtTitle := true, hasPartyNames := true, hasThirtyDayDirection := true, hasDefaultNotice := true, hasAttorneyStatementBold := true, hasLegendTopBold := true, legendEnglishAndSpanish := true, countyRequiresExtraLanguage := true } == false
#guard summonsComplies { directedToDefendant := true, signedByClerk := true, underSeal := true, hasCourtTitle := true, hasPartyNames := true, hasThirtyDayDirection := true, hasDefaultNotice := true, hasAttorneyStatementBold := true, hasLegendTopBold := true, legendEnglishAndSpanish := true, countyRequiresExtraLanguage := true, hasExtraLanguageLegend := true } == true
#guard summonsComplies { directedToDefendant := true, signedByClerk := false, underSeal := true, hasCourtTitle := true, hasPartyNames := true, hasThirtyDayDirection := true, hasDefaultNotice := true, hasAttorneyStatementBold := true, hasLegendTopBold := true, legendEnglishAndSpanish := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements present (P01 P02 P03 P04 P05 P06 P07 P08 P09 P10): every requirement of (a) met, no county ordinance
#guard (summonsComplies {directedToDefendant := true, signedByClerk := true, underSeal := true, hasCourtTitle := true, hasPartyNames := true, hasThirtyDayDirection := true, hasDefaultNotice := true, hasAttorneyStatementBold := true, hasLegendTopBold := true, legendEnglishAndSpanish := true} == true)

-- nothing present (P01): none of the required matter
#guard (summonsComplies {} == false)

-- not directed to defendant (P01): shall be directed to the defendant
#guard (summonsComplies {directedToDefendant := false, signedByClerk := true, underSeal := true, hasCourtTitle := true, hasPartyNames := true, hasThirtyDayDirection := true, hasDefaultNotice := true, hasAttorneyStatementBold := true, hasLegendTopBold := true, legendEnglishAndSpanish := true} == false)

-- not signed by clerk (P01): shall be signed by the clerk
#guard (summonsComplies {directedToDefendant := true, signedByClerk := false, underSeal := true, hasCourtTitle := true, hasPartyNames := true, hasThirtyDayDirection := true, hasDefaultNotice := true, hasAttorneyStatementBold := true, hasLegendTopBold := true, legendEnglishAndSpanish := true} == false)

-- no seal (P01): issued under the seal of the court
#guard (summonsComplies {directedToDefendant := true, signedByClerk := true, underSeal := false, hasCourtTitle := true, hasPartyNames := true, hasThirtyDayDirection := true, hasDefaultNotice := true, hasAttorneyStatementBold := true, hasLegendTopBold := true, legendEnglishAndSpanish := true} == false)

-- no court title (P02): (a)(1) required
#guard (summonsComplies {directedToDefendant := true, signedByClerk := true, underSeal := true, hasCourtTitle := false, hasPartyNames := true, hasThirtyDayDirection := true, hasDefaultNotice := true, hasAttorneyStatementBold := true, hasLegendTopBold := true, legendEnglishAndSpanish := true} == false)

-- no party names (P03): (a)(2) required
#guard (summonsComplies {directedToDefendant := true, signedByClerk := true, underSeal := true, hasCourtTitle := true, hasPartyNames := false, hasThirtyDayDirection := true, hasDefaultNotice := true, hasAttorneyStatementBold := true, hasLegendTopBold := true, legendEnglishAndSpanish := true} == false)

-- no 30-day direction (P04): (a)(3) required
#guard (summonsComplies {directedToDefendant := true, signedByClerk := true, underSeal := true, hasCourtTitle := true, hasPartyNames := true, hasThirtyDayDirection := false, hasDefaultNotice := true, hasAttorneyStatementBold := true, hasLegendTopBold := true, legendEnglishAndSpanish := true} == false)

-- no default notice (P05): (a)(4) required
#guard (summonsComplies {directedToDefendant := true, signedByClerk := true, underSeal := true, hasCourtTitle := true, hasPartyNames := true, hasThirtyDayDirection := true, hasDefaultNotice := false, hasAttorneyStatementBold := true, hasLegendTopBold := true, legendEnglishAndSpanish := true} == false)

-- no bold attorney statement (P06 P07): (a)(5) required
#guard (summonsComplies {directedToDefendant := true, signedByClerk := true, underSeal := true, hasCourtTitle := true, hasPartyNames := true, hasThirtyDayDirection := true, hasDefaultNotice := true, hasAttorneyStatementBold := false, hasLegendTopBold := true, legendEnglishAndSpanish := true} == false)

-- no top bold legend (P08 P09 P10): (a)(6) required
#guard (summonsComplies {directedToDefendant := true, signedByClerk := true, underSeal := true, hasCourtTitle := true, hasPartyNames := true, hasThirtyDayDirection := true, hasDefaultNotice := true, hasAttorneyStatementBold := true, hasLegendTopBold := false, legendEnglishAndSpanish := true} == false)

-- legend not in English and Spanish (P08): legend must be in English and Spanish
#guard (summonsComplies {directedToDefendant := true, signedByClerk := true, underSeal := true, hasCourtTitle := true, hasPartyNames := true, hasThirtyDayDirection := true, hasDefaultNotice := true, hasAttorneyStatementBold := true, hasLegendTopBold := true, legendEnglishAndSpanish := false} == false)

-- Judicial Council form, nothing else (P11): approved form deemed to comply
#guard (summonsComplies {judicialCouncilForm := true} == true)

-- extra language legend without ordinance (P10): all of (a) met; extra legend not forbidden
#guard (summonsComplies {directedToDefendant := true, signedByClerk := true, underSeal := true, hasCourtTitle := true, hasPartyNames := true, hasThirtyDayDirection := true, hasDefaultNotice := true, hasAttorneyStatementBold := true, hasLegendTopBold := true, legendEnglishAndSpanish := true, hasExtraLanguageLegend := true} == true)

-- county ordinance satisfied (P10): all of (a) plus the county language legend
#guard (summonsComplies {directedToDefendant := true, signedByClerk := true, underSeal := true, hasCourtTitle := true, hasPartyNames := true, hasThirtyDayDirection := true, hasDefaultNotice := true, hasAttorneyStatementBold := true, hasLegendTopBold := true, legendEnglishAndSpanish := true, countyRequiresExtraLanguage := true, hasExtraLanguageLegend := true} == true)

-- county ordinance satisfied but legend missing in Spanish (P08 P10): extra language does not replace English and Spanish
#guard (summonsComplies {directedToDefendant := true, signedByClerk := true, underSeal := true, hasCourtTitle := true, hasPartyNames := true, hasThirtyDayDirection := true, hasDefaultNotice := true, hasAttorneyStatementBold := true, hasLegendTopBold := true, legendEnglishAndSpanish := false, countyRequiresExtraLanguage := true, hasExtraLanguageLegend := true} == false)

end CaliforniaLaw.CCP.S412_20
