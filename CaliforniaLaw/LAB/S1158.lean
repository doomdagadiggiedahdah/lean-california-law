/-!
# Labor Code § 1158

Status: **passed**

## The law

Stats. 2011, Ch. 697, Sec. 2 (SB 126, 2011-12 session). In force from 2012-01-01.

**P01** Whenever an order of the board made pursuant to Section 1160.3 is based in whole or in part upon the facts certified following an investigation pursuant to Sections 1156.3 to 1157.2, inclusive, and there is a petition for review of the order, the certification and the record of
the investigation shall be included in the transcript of the entire record required to be filed under Section 1160.8 and thereupon the decree of the court enforcing, modifying, or setting aside in whole or in part the order of the board shall be made and entered upon the pleadings, testimony, and proceedings set forth in the transcript.

**P02** The filing of a petition for review described in this section shall not be grounds for a stay of proceedings conducted pursuant to Chapter 6.5 (commencing with Section 1164).
-/

/-!
## Choices made where the text is open

- P01 also says the court's decree is made on the transcript; this is not modelled (header excludes the court's decision).
- P02 "a petition for review described in this section": I made petitionGroundsForStay always false, even if the petition is not one described in P01 (the section is silent then). Confirm.
-/

/-!
## Points a checker marked as unclear or missing

- The rule that the court's decree is made on the transcript (P01, second half) is not modelled. It is outside what the functions decide.
-/

namespace CaliforniaLaw.LAB.S1158

/-- Facts about review of a board order (LAB 1158). -/
structure Case where
  /-- The board order was made under Section 1160.3 (P01). -/
  orderUnder1160_3 : Bool := true
  /-- The order is based in whole or in part on facts certified after an investigation under Sections 1156.3 to 1157.2 (P01). -/
  basedOnCertifiedInvestigation : Bool := false
  /-- A petition for review of the order has been filed (P01). -/
  petitionForReviewFiled : Bool := false
  /-- There are proceedings under Chapter 6.5 (commencing with Section 1164) (P02). -/
  chapter6_5ProceedingsPending : Bool := false
  deriving DecidableEq, Repr

/-- Whether the certification and record of the investigation must be included in the transcript of the entire record filed under Section 1160.8 (P01). Does NOT cover the court's decision. -/
/- "Whenever an order of the board made pursuant to Section 1160.3 is based in whole or in part
   upon the facts certified following an investigation pursuant to Sections 1156.3 to 1157.2,
   inclusive, and there is a petition for review of the order, the certification and the record of
   the investigation shall be included in the transcript of the entire record required to be
   filed under Section 1160.8" -/
def certificationInTranscript (c : Case) : Bool :=
  c.orderUnder1160_3 && c.basedOnCertifiedInvestigation && c.petitionForReviewFiled

/-- Whether filing the petition for review is grounds for a stay of the Chapter 6.5 proceedings (P02). -/
/- "The filing of a petition for review described in this section shall not be grounds for a stay
   of proceedings conducted pursuant to Chapter 6.5 (commencing with Section 1164)."
   Plainest reading: never grounds for a stay, so always false. -/
def petitionGroundsForStay (c : Case) : Bool := false

#guard certificationInTranscript { basedOnCertifiedInvestigation := true, petitionForReviewFiled := true } == true
#guard certificationInTranscript { orderUnder1160_3 := false, basedOnCertifiedInvestigation := true, petitionForReviewFiled := true } == false
#guard certificationInTranscript { basedOnCertifiedInvestigation := false, petitionForReviewFiled := true } == false
#guard certificationInTranscript { basedOnCertifiedInvestigation := true, petitionForReviewFiled := false } == false
#guard certificationInTranscript {} == false
#guard petitionGroundsForStay {} == false
#guard petitionGroundsForStay { petitionForReviewFiled := true, chapter6_5ProceedingsPending := true } == false
#guard petitionGroundsForStay { petitionForReviewFiled := true, basedOnCertifiedInvestigation := true, chapter6_5ProceedingsPending := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): order under 1160.3, based on certified facts, petition for review: certification and record must be in transcript
#guard (certificationInTranscript { orderUnder1160_3 := true, basedOnCertifiedInvestigation := true, petitionForReviewFiled := true } == true)

-- order not under 1160.3 (P01): P01 applies only to orders made pursuant to Section 1160.3
#guard (certificationInTranscript { orderUnder1160_3 := false, basedOnCertifiedInvestigation := true, petitionForReviewFiled := true } == false)

-- order not based on certified facts (P01): P01 requires the order be based in whole or part on certified facts
#guard (certificationInTranscript { orderUnder1160_3 := true, basedOnCertifiedInvestigation := false, petitionForReviewFiled := true } == false)

-- no petition for review (P01): P01 requires a petition for review of the order
#guard (certificationInTranscript { orderUnder1160_3 := true, basedOnCertifiedInvestigation := true, petitionForReviewFiled := false } == false)

-- defaults (P01): no certified basis and no petition
#guard (certificationInTranscript {} == false)

-- all met with chapter 6.5 proceedings pending (P01 P02): pending chapter 6.5 proceedings do not affect P01
#guard (certificationInTranscript { orderUnder1160_3 := true, basedOnCertifiedInvestigation := true, petitionForReviewFiled := true, chapter6_5ProceedingsPending := true } == true)

-- based but no petition, proceedings pending (P01): no petition for review
#guard (certificationInTranscript { basedOnCertifiedInvestigation := true, chapter6_5ProceedingsPending := true } == false)

-- petition but neither 1160.3 nor certified basis (P01): both order conditions missing
#guard (certificationInTranscript { orderUnder1160_3 := false, petitionForReviewFiled := true } == false)

-- stay: petition filed, proceedings pending (P02): filing the petition shall not be grounds for a stay of chapter 6.5 proceedings
#guard (petitionGroundsForStay { orderUnder1160_3 := true, basedOnCertifiedInvestigation := true, petitionForReviewFiled := true, chapter6_5ProceedingsPending := true } == false)

-- stay: petition filed, order not on certified facts (P02): never grounds for a stay
#guard (petitionGroundsForStay { basedOnCertifiedInvestigation := false, petitionForReviewFiled := true, chapter6_5ProceedingsPending := true } == false)

-- stay: defaults (P02): no petition, nothing to ground a stay
#guard (petitionGroundsForStay {} == false)

-- stay: petition filed, no proceedings pending (P02): never grounds for a stay
#guard (petitionGroundsForStay { basedOnCertifiedInvestigation := true, petitionForReviewFiled := true } == false)

end CaliforniaLaw.LAB.S1158
