/-!
# Civil Code § 1917.714

Status: **passed**

## The law

Stats. 1984, Ch. 1701, Sec. 1. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** Each deed of trust and evidence of debt executed in connection with a shared appreciation loan for seniors shall contain a statement, printed or written in a size equal to at least 12-point bold type, consisting of substantially the following language: “THIS IS A [DURATION] SHARED APPRECIATION LOAN FOR SENIORS.

**P02** THE LENDER'S INTEREST INCLUDES [PERCENT] OF THE NET APPRECIATED VALUE OF THE PROPERTY.

**P03** A BALLOON PAYMENT OF PRINCIPAL WILL BE REQUIRED.

**P04** FOR FURTHER INFORMATION, READ THE FLYER ENTITLED " INFORMATION ABOUT THE [NAME OF LENDER] SHARED APPRECIATION LOAN FOR SENIORS.”’ The notice required by this section shall be
completed to state the terms of the shared appreciation loan and the lender’s share of the net appreciated value.
-/

/-!
## Choices made where the text is open

- "Substantially the following language" is judged only through the boolean fields in the header; a person must decide whether actual wording is substantial compliance.
- The section sets no consequence for a non-compliant document; the rule only reports compliance.
-/

/-!
## Points a checker marked as unclear or missing

- 'Substantially the following language' (P01) is reduced to four Booleans. That is a fair way to model a judgment call.
- The Case cannot say whether the document is a deed of trust or evidence of debt for a shared appreciation loan for seniors (P01). The model assumes it is, so it cannot answer for a document the section does not cover.
-/

namespace CaliforniaLaw.CIV.S1917_714

/-- Facts about one document (a deed of trust or evidence of debt) executed in connection with a shared appreciation loan for seniors (P01). -/
structure Case where
  /-- Which kind of document this is is irrelevant; true if the document contains the required statement at all (P01). -/
  hasStatement : Bool := false
  /-- Type size of the statement in points (P01: at least 12 required). -/
  pointSize : Nat := 0
  /-- True if the statement is in bold type (P01). -/
  isBold : Bool := false
  /-- True if the statement says, substantially, "THIS IS A [DURATION] SHARED APPRECIATION LOAN FOR SENIORS" with the duration filled in (P01). -/
  statesDuration : Bool := false
  /-- True if the statement says, substantially, that the lender's interest includes [PERCENT] of the net appreciated value, with the percent filled in correctly for the loan's terms (P02, P04). -/
  statesLenderShare : Bool := false
  /-- True if the statement says, substantially, that a balloon payment of principal will be required (P03). -/
  statesBalloon : Bool := false
  /-- True if the statement refers the reader to the flyer "Information about the [name of lender] Shared Appreciation Loan for Seniors", with the lender's name filled in (P04). -/
  refersToFlyer : Bool := false
  deriving DecidableEq, Repr

/-- True if the document meets the section's notice requirement: statement present, at least 12-point bold, with all four elements completed. Does NOT cover whether the loan is a shared appreciation loan for seniors, or the "substantially" wording judgment beyond the fields given. -/
-- P01: "shall contain a statement, printed or written in a size equal to at least 12-point bold type"
-- P01-P04: the four sentences of the statement; P04: "shall be completed to state the terms ..."
-- All elements are required (conjunction).
def noticeCompliant (c : Case) : Bool :=
  c.hasStatement && decide (c.pointSize ≥ 12) && c.isBold && c.statesDuration
    && c.statesLenderShare && c.statesBalloon && c.refersToFlyer

#guard noticeCompliant { hasStatement := true, pointSize := 12, isBold := true, statesDuration := true, statesLenderShare := true, statesBalloon := true, refersToFlyer := true }
#guard noticeCompliant { hasStatement := true, pointSize := 14, isBold := true, statesDuration := true, statesLenderShare := true, statesBalloon := true, refersToFlyer := true }
#guard !noticeCompliant { hasStatement := true, pointSize := 11, isBold := true, statesDuration := true, statesLenderShare := true, statesBalloon := true, refersToFlyer := true }
#guard !noticeCompliant { hasStatement := true, pointSize := 12, isBold := false, statesDuration := true, statesLenderShare := true, statesBalloon := true, refersToFlyer := true }
#guard !noticeCompliant { hasStatement := false, pointSize := 12, isBold := true, statesDuration := true, statesLenderShare := true, statesBalloon := true, refersToFlyer := true }
#guard !noticeCompliant { hasStatement := true, pointSize := 12, isBold := true, statesDuration := false, statesLenderShare := true, statesBalloon := true, refersToFlyer := true }
#guard !noticeCompliant { hasStatement := true, pointSize := 12, isBold := true, statesDuration := true, statesLenderShare := false, statesBalloon := true, refersToFlyer := true }
#guard !noticeCompliant { hasStatement := true, pointSize := 12, isBold := true, statesDuration := true, statesLenderShare := true, statesBalloon := false, refersToFlyer := true }
#guard !noticeCompliant { hasStatement := true, pointSize := 12, isBold := true, statesDuration := true, statesLenderShare := true, statesBalloon := true, refersToFlyer := false }
#guard !noticeCompliant {}

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements, exactly 12-point bold (P01 P02 P03 P04): at least 12-point bold, all four parts completed
#guard (noticeCompliant {hasStatement := true, pointSize := 12, isBold := true, statesDuration := true, statesLenderShare := true, statesBalloon := true, refersToFlyer := true} == true)

-- all elements, 11-point bold (P01): below 12-point minimum
#guard (noticeCompliant {hasStatement := true, pointSize := 11, isBold := true, statesDuration := true, statesLenderShare := true, statesBalloon := true, refersToFlyer := true} == false)

-- all elements, 13-point bold (P01): above minimum is fine
#guard (noticeCompliant {hasStatement := true, pointSize := 13, isBold := true, statesDuration := true, statesLenderShare := true, statesBalloon := true, refersToFlyer := true} == true)

-- 24-point bold (P01): at least 12-point
#guard (noticeCompliant {hasStatement := true, pointSize := 24, isBold := true, statesDuration := true, statesLenderShare := true, statesBalloon := true, refersToFlyer := true} == true)

-- 12-point not bold (P01): must be bold type
#guard (noticeCompliant {hasStatement := true, pointSize := 12, isBold := false, statesDuration := true, statesLenderShare := true, statesBalloon := true, refersToFlyer := true} == false)

-- 14-point not bold (P01): size alone not enough; bold required
#guard (noticeCompliant {hasStatement := true, pointSize := 14, isBold := false, statesDuration := true, statesLenderShare := true, statesBalloon := true, refersToFlyer := true} == false)

-- no statement at all (P01): statement must be contained
#guard (noticeCompliant {hasStatement := false, pointSize := 12, isBold := true, statesDuration := true, statesLenderShare := true, statesBalloon := true, refersToFlyer := true} == false)

-- missing duration (P01 P04): duration must be stated
#guard (noticeCompliant {hasStatement := true, pointSize := 12, isBold := true, statesDuration := false, statesLenderShare := true, statesBalloon := true, refersToFlyer := true} == false)

-- missing lender share (P02 P04): must state lender's share of net appreciated value
#guard (noticeCompliant {hasStatement := true, pointSize := 12, isBold := true, statesDuration := true, statesLenderShare := false, statesBalloon := true, refersToFlyer := true} == false)

-- missing balloon (P03): balloon payment sentence required
#guard (noticeCompliant {hasStatement := true, pointSize := 12, isBold := true, statesDuration := true, statesLenderShare := true, statesBalloon := false, refersToFlyer := true} == false)

-- missing flyer reference (P04): flyer sentence required
#guard (noticeCompliant {hasStatement := true, pointSize := 12, isBold := true, statesDuration := true, statesLenderShare := true, statesBalloon := true, refersToFlyer := false} == false)

-- empty document (P01): nothing present
#guard (noticeCompliant {} == false)

-- 11-point not bold missing all (P01): fails every requirement
#guard (noticeCompliant {hasStatement := true, pointSize := 11, isBold := false} == false)

end CaliforniaLaw.CIV.S1917_714
