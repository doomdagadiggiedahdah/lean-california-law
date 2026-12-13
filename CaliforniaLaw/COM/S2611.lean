/-!
# Commercial Code § 2611

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Until the repudiating party’s next performance is due he can retract his repudiation unless the aggrieved party has since the repudiation canceled or materially changed his position or otherwise indicated that he considers the repudiation final.

**P02** (2) Retraction may be by any method which clearly indicates to the aggrieved party that the repudiating party intends to perform, but must include any assurance justifiably demanded under the provisions of this division (Section 2609).

**P03** (3) Retraction reinstates the repudiating party’s rights under the contract with due
excuse and allowance to the aggrieved party for any delay occasioned by the repudiation.
-/

/-!
## Choices made where the text is open

- P01 "Until the repudiating party's next performance is due": whether the day the performance falls due is still inside the period is not stated. The header uses one flag.
- P01 "materially changed his position": what counts as material is for a court.
- P01 "otherwise indicated that he considers the repudiation final": a question of fact for a court.
- P03 (reinstatement with allowance for delay) is not modelled, as the header function covers only whether retraction is effective.
- The section has no in-force day (between 1963-01-01 and 1965-01-01). Not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P01 bars retraction only for acts by the aggrieved party 'since the repudiation' and before the retraction. The fields do not separate acts before the retraction from acts after it, so a position change made after an effective retraction would wrongly defeat it if a caller entered it.
- P03's excuse and allowance for delay is not computed.
-/

namespace CaliforniaLaw.COM.S2611

/-- Facts about a repudiation of a contract and an attempted retraction. -/
structure Case where
  /-- The repudiating party's next performance is not yet due when retraction is made. Source: P01. -/
  retractedBeforeNextPerformanceDue : Bool := false
  /-- Since the repudiation, the aggrieved party has canceled. Source: P01. -/
  aggrievedCanceled : Bool := false
  /-- Since the repudiation, the aggrieved party has materially changed position. Source: P01. -/
  aggrievedChangedPosition : Bool := false
  /-- Since the repudiation, the aggrieved party has otherwise indicated it considers the repudiation final. Source: P01. -/
  aggrievedIndicatedFinal : Bool := false
  /-- The retraction clearly indicates to the aggrieved party that the repudiating party intends to perform. Source: P02. -/
  clearlyIndicatesIntentToPerform : Bool := false
  /-- The aggrieved party justifiably demanded assurance under Section 2609. Source: P02. -/
  assuranceJustifiablyDemanded : Bool := false
  /-- The retraction includes that demanded assurance (true if none was demanded is not required; only matters if demanded). Source: P02. -/
  assuranceIncluded : Bool := false
  deriving DecidableEq, Repr

/-- True if the repudiating party's retraction is effective (and so reinstates his rights under the contract, P03). Does NOT cover the excuse or allowance for delay owed to the aggrieved party.
"(1) Until the repudiating party's next performance is due he can retract his repudiation unless the aggrieved party has since the repudiation canceled or materially changed his position or otherwise indicated that he considers the repudiation final."
"(2) Retraction may be by any method which clearly indicates to the aggrieved party that the repudiating party intends to perform, but must include any assurance justifiably demanded under ... (Section 2609)."
"unless" attaches to all three of canceled, changed position, indicated final: any one blocks retraction. -/
def retractionEffective (c : Case) : Bool :=
  c.retractedBeforeNextPerformanceDue &&
    !(c.aggrievedCanceled || c.aggrievedChangedPosition || c.aggrievedIndicatedFinal) &&
    c.clearlyIndicatesIntentToPerform &&
    (!c.assuranceJustifiablyDemanded || c.assuranceIncluded)

def base : Case := { retractedBeforeNextPerformanceDue := true, clearlyIndicatesIntentToPerform := true }

#guard retractionEffective base = true
#guard retractionEffective {} = false
#guard retractionEffective { base with retractedBeforeNextPerformanceDue := false } = false
#guard retractionEffective { base with aggrievedCanceled := true } = false
#guard retractionEffective { base with aggrievedChangedPosition := true } = false
#guard retractionEffective { base with aggrievedIndicatedFinal := true } = false
#guard retractionEffective { base with clearlyIndicatesIntentToPerform := false } = false
#guard retractionEffective { base with assuranceJustifiablyDemanded := true } = false
#guard retractionEffective { base with assuranceJustifiablyDemanded := true, assuranceIncluded := true } = true
#guard retractionEffective { base with assuranceIncluded := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- timely clear retraction, no demand (P01 P02): effective
#guard (retractionEffective {retractedBeforeNextPerformanceDue := true, clearlyIndicatesIntentToPerform := true} == true)

-- after next performance due (P01): only until next performance due
#guard (retractionEffective {retractedBeforeNextPerformanceDue := false, clearlyIndicatesIntentToPerform := true} == false)

-- aggrieved canceled (P01): canceled since repudiation
#guard (retractionEffective {retractedBeforeNextPerformanceDue := true, clearlyIndicatesIntentToPerform := true, aggrievedCanceled := true} == false)

-- aggrieved materially changed position (P01): materially changed position
#guard (retractionEffective {retractedBeforeNextPerformanceDue := true, clearlyIndicatesIntentToPerform := true, aggrievedChangedPosition := true} == false)

-- aggrieved indicated final (P01): otherwise indicated repudiation final
#guard (retractionEffective {retractedBeforeNextPerformanceDue := true, clearlyIndicatesIntentToPerform := true, aggrievedIndicatedFinal := true} == false)

-- not clear intent (P02): must clearly indicate intent to perform
#guard (retractionEffective {retractedBeforeNextPerformanceDue := true, clearlyIndicatesIntentToPerform := false} == false)

-- assurance demanded and included (P02): includes demanded assurance
#guard (retractionEffective {retractedBeforeNextPerformanceDue := true, clearlyIndicatesIntentToPerform := true, assuranceJustifiablyDemanded := true, assuranceIncluded := true} == true)

-- assurance demanded not included (P02): must include demanded assurance
#guard (retractionEffective {retractedBeforeNextPerformanceDue := true, clearlyIndicatesIntentToPerform := true, assuranceJustifiablyDemanded := true, assuranceIncluded := false} == false)

-- assurance included though not demanded (P02): extra assurance harmless
#guard (retractionEffective {retractedBeforeNextPerformanceDue := true, clearlyIndicatesIntentToPerform := true, assuranceIncluded := true} == true)

-- all bars together (P01): barred
#guard (retractionEffective {retractedBeforeNextPerformanceDue := true, clearlyIndicatesIntentToPerform := true, aggrievedCanceled := true, aggrievedChangedPosition := true, aggrievedIndicatedFinal := true} == false)

-- late and assurance missing (P01 P02): late and missing assurance
#guard (retractionEffective {retractedBeforeNextPerformanceDue := false, clearlyIndicatesIntentToPerform := true, assuranceJustifiablyDemanded := true} == false)

-- defaults (P01): not timely, not clear
#guard (retractionEffective {} == false)

-- changed position but assurance given (P01 P02): position change bars retraction
#guard (retractionEffective {retractedBeforeNextPerformanceDue := true, clearlyIndicatesIntentToPerform := true, assuranceJustifiablyDemanded := true, assuranceIncluded := true, aggrievedChangedPosition := true} == false)

end CaliforniaLaw.COM.S2611
