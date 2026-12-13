/-!
# Labor Code § 1143

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** The board shall, at the close of each fiscal year, make a report in writing to the Legislature and to the Governor stating in detail the cases it has heard, the decisions it has rendered, the names, salaries, and duties of all employees and officers in the employ or under the supervision of the board, and an account of all moneys it has disbursed.
-/

/-!
## Choices made where the text is open

- "In detail": how much detail is enough is a judgment; the header gives only yes/no fields, so I take them as already decided.
- "At the close of each fiscal year": whether this means on the last day, or shortly after, is not decided by the text; I only require the single yes/no field.
- Whether "to the Legislature and to the Governor" can be satisfied by one joint document: not distinguished.
-/

namespace CaliforniaLaw.LAB.S1143

/-- Facts about the board's year-end report (P01). -/
structure Case where
  /-- The report is in writing (P01). -/
  inWriting : Bool := false
  /-- The report was made to the Legislature (P01). -/
  toLegislature : Bool := false
  /-- The report was made to the Governor (P01). -/
  toGovernor : Bool := false
  /-- The report was made at the close of the fiscal year (P01). -/
  atCloseOfFiscalYear : Bool := false
  /-- States in detail the cases heard (P01). -/
  statesCasesHeard : Bool := false
  /-- States in detail the decisions rendered (P01). -/
  statesDecisions : Bool := false
  /-- States names, salaries and duties of all employees and officers in the board's employ or under its supervision (P01). -/
  statesEmployeeNamesSalariesDuties : Bool := false
  /-- Gives an account of all moneys disbursed (P01). -/
  accountsForDisbursements : Bool := false
  deriving DecidableEq, Repr

/-- True if the report meets every requirement of this section. Does not cover the exact due date. -/
/- "The board shall, at the close of each fiscal year, make a report in writing to the
Legislature and to the Governor stating in detail the cases it has heard, the decisions it
has rendered, the names, salaries, and duties of all employees and officers in the employ or
under the supervision of the board, and an account of all moneys it has disbursed."
Reading: "and" lists are all required; "to the Legislature and to the Governor" means both. -/
def reportComplies (c : Case) : Bool :=
  c.inWriting && c.toLegislature && c.toGovernor && c.atCloseOfFiscalYear
    && c.statesCasesHeard && c.statesDecisions
    && c.statesEmployeeNamesSalariesDuties && c.accountsForDisbursements

-- Tests
def fullReport : Case :=
  { inWriting := true, toLegislature := true, toGovernor := true, atCloseOfFiscalYear := true
    statesCasesHeard := true, statesDecisions := true
    statesEmployeeNamesSalariesDuties := true, accountsForDisbursements := true }

#guard reportComplies fullReport
#guard !reportComplies {}
#guard !reportComplies { fullReport with inWriting := false }
#guard !reportComplies { fullReport with toLegislature := false }
#guard !reportComplies { fullReport with toGovernor := false }
#guard !reportComplies { fullReport with atCloseOfFiscalYear := false }
#guard !reportComplies { fullReport with statesCasesHeard := false }
#guard !reportComplies { fullReport with statesDecisions := false }
#guard !reportComplies { fullReport with statesEmployeeNamesSalariesDuties := false }
#guard !reportComplies { fullReport with accountsForDisbursements := false }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- complete report (P01): every requirement met
#guard (reportComplies { inWriting := true, toLegislature := true, toGovernor := true, atCloseOfFiscalYear := true, statesCasesHeard := true, statesDecisions := true, statesEmployeeNamesSalariesDuties := true, accountsForDisbursements := true } == true)

-- oral report (P01): must be in writing
#guard (reportComplies { toLegislature := true, toGovernor := true, atCloseOfFiscalYear := true, statesCasesHeard := true, statesDecisions := true, statesEmployeeNamesSalariesDuties := true, accountsForDisbursements := true } == false)

-- not to Legislature (P01): must go to Legislature and Governor
#guard (reportComplies { inWriting := true, toGovernor := true, atCloseOfFiscalYear := true, statesCasesHeard := true, statesDecisions := true, statesEmployeeNamesSalariesDuties := true, accountsForDisbursements := true } == false)

-- not to Governor (P01): must go to Legislature and Governor
#guard (reportComplies { inWriting := true, toLegislature := true, atCloseOfFiscalYear := true, statesCasesHeard := true, statesDecisions := true, statesEmployeeNamesSalariesDuties := true, accountsForDisbursements := true } == false)

-- not at close of fiscal year (P01): made at the close of each fiscal year
#guard (reportComplies { inWriting := true, toLegislature := true, toGovernor := true, statesCasesHeard := true, statesDecisions := true, statesEmployeeNamesSalariesDuties := true, accountsForDisbursements := true } == false)

-- no cases heard (P01): must state cases heard
#guard (reportComplies { inWriting := true, toLegislature := true, toGovernor := true, atCloseOfFiscalYear := true, statesDecisions := true, statesEmployeeNamesSalariesDuties := true, accountsForDisbursements := true } == false)

-- no decisions (P01): must state decisions rendered
#guard (reportComplies { inWriting := true, toLegislature := true, toGovernor := true, atCloseOfFiscalYear := true, statesCasesHeard := true, statesEmployeeNamesSalariesDuties := true, accountsForDisbursements := true } == false)

-- no employee details (P01): must state names, salaries and duties
#guard (reportComplies { inWriting := true, toLegislature := true, toGovernor := true, atCloseOfFiscalYear := true, statesCasesHeard := true, statesDecisions := true, accountsForDisbursements := true } == false)

-- no account of moneys (P01): must account for all moneys disbursed
#guard (reportComplies { inWriting := true, toLegislature := true, toGovernor := true, atCloseOfFiscalYear := true, statesCasesHeard := true, statesDecisions := true, statesEmployeeNamesSalariesDuties := true } == false)

-- nothing done (P01): no requirement met
#guard (reportComplies {} == false)

-- to neither recipient (P01): neither Legislature nor Governor
#guard (reportComplies { inWriting := true, atCloseOfFiscalYear := true, statesCasesHeard := true, statesDecisions := true, statesEmployeeNamesSalariesDuties := true, accountsForDisbursements := true } == false)

-- only in writing to both (P01): contents missing
#guard (reportComplies { inWriting := true, toLegislature := true, toGovernor := true, atCloseOfFiscalYear := true } == false)

-- contents only, no form (P01): not written, not delivered
#guard (reportComplies { statesCasesHeard := true, statesDecisions := true, statesEmployeeNamesSalariesDuties := true, accountsForDisbursements := true } == false)

end CaliforniaLaw.LAB.S1143
