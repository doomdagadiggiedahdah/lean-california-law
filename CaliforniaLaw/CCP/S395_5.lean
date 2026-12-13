/-!
# Code of Civil Procedure § 395.5

Status: **passed**

## The law

Stats. 1972, Ch. 118. In force from between 1972-01-01 and 1974-01-01 (exact day not in files).

**P01** A corporation or association may be sued in the county where the contract is made or is to be performed, or where the obligation or liability arises, or the breach occurs; or in the county where the principal place of business of such corporation is situated, subject to the power of the court to change the place of trial as in other cases.
-/

/-!
## Choices made where the text is open

- The court's power "to change the place of trial as in other cases" is left to a court and is not modelled; a proper county can still be changed.
- "such corporation" in the principal-place clause: read as applying to the defendant corporation or association alike.
- Where a contract is "made", "performed", or an obligation "arises" can be disputed; taken as given facts.
- Whether the principal-place-of-business option applies to an association (the text says "such corporation") rather than only a corporation.
-/

/-!
## Points a checker marked as unclear or missing

- P01 phrases the principal-place option as 'of such corporation'. The code applies it to associations as well, which is a fair reading.
- The court's power to change the place of trial is not modelled. It does not change whether the original county was permissible.
-/

namespace CaliforniaLaw.CCP.S395_5

/-- Facts for venue in an action against a corporation or association (P01). Counties are named by String. -/
structure Case where
  /-- The defendant is a corporation or association (P01). -/
  defendantIsCorpOrAssociation : Bool := true
  /-- County where the contract is made (P01). -/
  contractMadeCounty : String := ""
  /-- County where the contract is to be performed (P01). -/
  performanceCounty : String := ""
  /-- County where the obligation or liability arises (P01). -/
  obligationArisesCounty : String := ""
  /-- County where the breach occurs (P01). -/
  breachCounty : String := ""
  /-- County where the corporation's principal place of business is situated (P01). -/
  principalPlaceCounty : String := ""
  /-- County in which the action is filed. -/
  filedCounty : String := ""
  deriving DecidableEq, Repr

/-- Answer 1 if filedCounty equals one of the five listed counties (made, performance, obligation arises, breach, principal place of business) and the defendant is a corporation or association, else 0. Does NOT cover the court's power to change the place of trial. An empty-string county is not a county. -/
-- "A corporation or association may be sued in the county where the contract is made or is to
-- be performed, or where the obligation or liability arises, or the breach occurs; or in the
-- county where the principal place of business of such corporation is situated, subject to
-- the power of the court to change the place of trial as in other cases."
-- Any one of the five counties suffices. The court's power to change venue is not modelled.
def isProperCounty (c : Case) : Nat :=
  if c.defendantIsCorpOrAssociation && c.filedCounty != "" &&
      (c.filedCounty == c.contractMadeCounty || c.filedCounty == c.performanceCounty ||
       c.filedCounty == c.obligationArisesCounty || c.filedCounty == c.breachCounty ||
       c.filedCounty == c.principalPlaceCounty)
  then 1 else 0

#guard isProperCounty { filedCounty := "Kern", contractMadeCounty := "Kern" } == 1
#guard isProperCounty { filedCounty := "Kern", performanceCounty := "Kern" } == 1
#guard isProperCounty { filedCounty := "Kern", obligationArisesCounty := "Kern" } == 1
#guard isProperCounty { filedCounty := "Kern", breachCounty := "Kern" } == 1
#guard isProperCounty { filedCounty := "Kern", principalPlaceCounty := "Kern" } == 1
#guard isProperCounty { filedCounty := "Kern", principalPlaceCounty := "Inyo" } == 0
#guard isProperCounty { filedCounty := "", contractMadeCounty := "" } == 0
#guard isProperCounty { filedCounty := "Kern", contractMadeCounty := "Kern", defendantIsCorpOrAssociation := false } == 0
#guard isProperCounty { filedCounty := "Kern", contractMadeCounty := "Inyo", breachCounty := "Kern" } == 1
#guard isProperCounty {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- filed where contract made (P01): county where contract is made
#guard (isProperCounty {contractMadeCounty := "Alameda", filedCounty := "Alameda"} == 1)

-- filed where to be performed (P01): county where contract is to be performed
#guard (isProperCounty {contractMadeCounty := "Alameda", performanceCounty := "Fresno", filedCounty := "Fresno"} == 1)

-- filed where obligation arises (P01): where obligation or liability arises
#guard (isProperCounty {contractMadeCounty := "Alameda", obligationArisesCounty := "Kern", filedCounty := "Kern"} == 1)

-- filed where breach occurs (P01): where breach occurs
#guard (isProperCounty {contractMadeCounty := "Alameda", breachCounty := "Napa", filedCounty := "Napa"} == 1)

-- filed at principal place of business (P01): principal place of business
#guard (isProperCounty {contractMadeCounty := "Alameda", principalPlaceCounty := "Yolo", filedCounty := "Yolo"} == 1)

-- filed elsewhere (P01): not one of the listed counties
#guard (isProperCounty {contractMadeCounty := "Alameda", performanceCounty := "Fresno", obligationArisesCounty := "Kern", breachCounty := "Napa", principalPlaceCounty := "Yolo", filedCounty := "Marin"} == 0)

-- defendant not corporation (P01): section applies to corporations or associations
#guard (isProperCounty {defendantIsCorpOrAssociation := false, contractMadeCounty := "Alameda", filedCounty := "Alameda"} == 0)

-- all empty (P01): empty string is not a county
#guard (isProperCounty {} == 0)

-- all counties same, filed there (P01): matches
#guard (isProperCounty {contractMadeCounty := "Kern", performanceCounty := "Kern", obligationArisesCounty := "Kern", breachCounty := "Kern", principalPlaceCounty := "Kern", filedCounty := "Kern"} == 1)

-- only principal place matches, others differ (P01): principal place of business alternative
#guard (isProperCounty {contractMadeCounty := "Alameda", performanceCounty := "Fresno", breachCounty := "Napa", principalPlaceCounty := "Yolo", filedCounty := "Yolo"} == 1)

-- filed empty while counties set (P01): empty string is not a county
#guard (isProperCounty {contractMadeCounty := "Alameda", filedCounty := ""} == 0)

-- non-corp filed at principal place (P01): section limited to corporations or associations
#guard (isProperCounty {defendantIsCorpOrAssociation := false, principalPlaceCounty := "Yolo", filedCounty := "Yolo"} == 0)

end CaliforniaLaw.CCP.S395_5
