/-!
# Labor Code § 1178

Status: **passed**

## The law

Stats. 1980, Ch. 1083. In force from between 1980-01-01 and 1982-01-01 (exact day not in files).

**P01** If after investigation the commission finds that in any occupation, trade, or industry, the wages paid to employees may be inadequate to supply the cost of proper living, or that the hours or conditions of labor may be prejudicial to the health, morals, or welfare of employees, the commission shall select a wage board to consider any of such matters and transmit to such wage board the information supporting its findings gathered in the investigation.

**P02** Such investigation shall include at least one public hearing.
-/

/-!
## Choices made where the text is open

- Does a missing public hearing (P02) block the duty to select a wage board (P01)? I model the two rules as independent, as the header states them.
- The findings are "may be inadequate" / "may be prejudicial": the standard is for the commission to judge and is taken as a Bool fact.
- The timing of selecting the wage board is not stated in the text and is not modelled.
- Whether the duty to select a wage board arises when a finding is made but the investigation had no public hearing.
- Whether investigationHasRequiredHearing depends on investigationDone being true.
-/

/-!
## Points a checker marked as unclear or missing

- mustSelectWageBoard does not require the P02 public hearing. P02 sets a requirement on the investigation, and the code checks it separately in investigationHasRequiredHearing. Whether an investigation with no hearing still triggers the duty is not settled by the text.
- the duty to transmit the supporting information to the wage board is bundled into mustSelectWageBoard and not modelled separately.
-/

namespace CaliforniaLaw.LAB.S1178

/-- Facts about a commission investigation of an occupation, trade or industry (LAB 1178). -/
structure Case where
  /-- The commission has investigated the occupation, trade or industry (P01). -/
  investigationDone : Bool := false
  /-- After investigation the commission finds wages paid may be inadequate to supply the cost of proper living (P01). -/
  findsWagesInadequate : Bool := false
  /-- After investigation the commission finds hours or conditions of labor may be prejudicial to health, morals or welfare of employees (P01). -/
  findsHoursOrConditionsPrejudicial : Bool := false
  /-- Number of public hearings held during the investigation (P02). -/
  publicHearings : Nat := 0
  deriving DecidableEq, Repr

/-- True iff the commission must select a wage board and transmit its supporting information: investigation done and at least one of the two findings made (P01). -/
-- "If after investigation the commission finds that in any occupation, trade, or industry, the
-- wages paid to employees may be inadequate to supply the cost of proper living, or that the hours
-- or conditions of labor may be prejudicial to the health, morals, or welfare of employees, the
-- commission shall select a wage board ..."
-- The "or" is inclusive: either finding is enough.
def mustSelectWageBoard (c : Case) : Bool :=
  c.investigationDone && (c.findsWagesInadequate || c.findsHoursOrConditionsPrejudicial)

/-- True iff the investigation meets the requirement of at least one public hearing (P02). -/
-- "Such investigation shall include at least one public hearing."
def investigationHasRequiredHearing (c : Case) : Bool :=
  decide (c.publicHearings ≥ 1)

#guard mustSelectWageBoard { investigationDone := true, findsWagesInadequate := true } == true
#guard mustSelectWageBoard { investigationDone := true, findsHoursOrConditionsPrejudicial := true } == true
#guard mustSelectWageBoard { investigationDone := true, findsWagesInadequate := true, findsHoursOrConditionsPrejudicial := true } == true
#guard mustSelectWageBoard { investigationDone := true } == false
#guard mustSelectWageBoard { investigationDone := false, findsWagesInadequate := true } == false
#guard mustSelectWageBoard {} == false
#guard investigationHasRequiredHearing { publicHearings := 0 } == false
#guard investigationHasRequiredHearing { publicHearings := 1 } == true
#guard investigationHasRequiredHearing { publicHearings := 2 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- wages inadequate (P01): finding made
#guard (mustSelectWageBoard {investigationDone := true, findsWagesInadequate := true, publicHearings := 1} == true)

-- conditions prejudicial (P01): finding made
#guard (mustSelectWageBoard {investigationDone := true, findsHoursOrConditionsPrejudicial := true, publicHearings := 1} == true)

-- both findings (P01): either suffices
#guard (mustSelectWageBoard {investigationDone := true, findsWagesInadequate := true, findsHoursOrConditionsPrejudicial := true, publicHearings := 2} == true)

-- no findings (P01): no finding
#guard (mustSelectWageBoard {investigationDone := true, publicHearings := 1} == false)

-- no investigation (P01): after investigation
#guard (mustSelectWageBoard {investigationDone := false, findsWagesInadequate := true, publicHearings := 1} == false)

-- no investigation, conditions (P01): after investigation
#guard (mustSelectWageBoard {investigationDone := false, findsHoursOrConditionsPrejudicial := true} == false)

-- defaults (P01): nothing
#guard (mustSelectWageBoard {} == false)

-- zero hearings (P02): at least one
#guard (investigationHasRequiredHearing {investigationDone := true, publicHearings := 0} == false)

-- one hearing (P02): exactly at minimum
#guard (investigationHasRequiredHearing {investigationDone := true, publicHearings := 1} == true)

-- two hearings (P02): over minimum
#guard (investigationHasRequiredHearing {investigationDone := true, publicHearings := 2} == true)

-- many hearings (P02): at least one
#guard (investigationHasRequiredHearing {investigationDone := true, findsWagesInadequate := true, publicHearings := 10} == true)

-- zero hearings with finding (P02): at least one required
#guard (investigationHasRequiredHearing {investigationDone := true, findsWagesInadequate := true, publicHearings := 0} == false)

end CaliforniaLaw.LAB.S1178
