/-!
# Civil Code § 1786.60

Status: **passed**

## The law

Stats. 2003, Ch. 907, Sec. 4 (SB 25, 2003-04 session). In force from 2004-01-01.

**P01** Notwithstanding subdivision (a) of Section 1798.85, prior to July 1, 2004, any financial institution may print the social security number of an individual on any account statement or similar document mailed to that individual, if the social security number is provided in connection with a transaction governed by the rules of the National Automated Clearing House Association, or a transaction initiated by a federal governmental entity through an automated clearing house network.
-/

/-!
## Choices made where the text is open

- "Prior to July 1, 2004" read as: any date through June 30, 2004 qualifies; July 1, 2004 does not.
- The text says "any financial institution" without defining it; the header's single yes/no flag is used.
- Printing dates before 2004-01-01 (before the section was in force): the words say only "prior to July 1, 2004", but the section did not exist yet, so whether it "permits" such printing is unclear.
-/

/-!
## Points a checker marked as unclear or missing

- the section takes effect 2004-01-01, but the code also grants permission for print dates before that (for example 2003-12-31). The text says only 'prior to July 1, 2004' and sets no lower bound, so this is a fair reading.
- 'account statement or similar document' and 'mailed to that individual' are merged into one Boolean. That's harmless as long as the field is set as documented.
-/

namespace CaliforniaLaw.CIV.S1786_60

/-- A calendar date. -/
structure Date where
  /-- Year (P01). -/
  year : Nat := 0
  /-- Month, 1-12 (P01). -/
  month : Nat := 1
  /-- Day of month (P01). -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about printing a social security number on a mailed document. -/
structure Case where
  /-- The date the number is printed (P01). The exception applies only before July 1, 2004. -/
  printDate : Date := {}
  /-- The printer is a financial institution (P01). -/
  isFinancialInstitution : Bool := false
  /-- The document is an account statement or similar document mailed to that individual (P01). -/
  isStatementMailedToIndividual : Bool := false
  /-- The number is provided in connection with a transaction governed by National Automated Clearing House Association rules (P01). -/
  nachaTransaction : Bool := false
  /-- The number is provided in connection with a transaction initiated by a federal governmental entity through an automated clearing house network (P01). -/
  federalAchTransaction : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the date is before July 1, 2004. -/
def beforeJuly2004 (d : Date) : Bool :=
  decide (d.year < 2004) || (d.year == 2004 && decide (d.month < 7))

/-- True if this section permits the printing despite Section 1798.85(a) (P01). False means this section
gives no permission; it does NOT say printing is otherwise prohibited. -/
-- "prior to July 1, 2004, any financial institution may print the social security number of an
-- individual on any account statement or similar document mailed to that individual, if the social
-- security number is provided in connection with a transaction governed by the rules of the National
-- Automated Clearing House Association, or a transaction initiated by a federal governmental entity
-- through an automated clearing house network."
-- The "or" joins only the two transaction kinds; all other conditions are required.
def mayPrintSsn (c : Case) : Bool :=
  beforeJuly2004 c.printDate && c.isFinancialInstitution && c.isStatementMailedToIndividual
    && (c.nachaTransaction || c.federalAchTransaction)

#guard mayPrintSsn { printDate := { year := 2004, month := 6, day := 30 }, isFinancialInstitution := true, isStatementMailedToIndividual := true, nachaTransaction := true } = true
#guard mayPrintSsn { printDate := { year := 2004, month := 7, day := 1 }, isFinancialInstitution := true, isStatementMailedToIndividual := true, nachaTransaction := true } = false
#guard mayPrintSsn { printDate := { year := 2004, month := 6, day := 1 }, isFinancialInstitution := true, isStatementMailedToIndividual := true, federalAchTransaction := true } = true
#guard mayPrintSsn { printDate := { year := 2003, month := 12, day := 31 }, isFinancialInstitution := true, isStatementMailedToIndividual := true, federalAchTransaction := true } = true
#guard mayPrintSsn { printDate := { year := 2005, month := 1, day := 1 }, isFinancialInstitution := true, isStatementMailedToIndividual := true, nachaTransaction := true } = false
#guard mayPrintSsn { printDate := { year := 2004, month := 1, day := 1 }, isFinancialInstitution := false, isStatementMailedToIndividual := true, nachaTransaction := true } = false
#guard mayPrintSsn { printDate := { year := 2004, month := 1, day := 1 }, isFinancialInstitution := true, isStatementMailedToIndividual := false, nachaTransaction := true } = false
#guard mayPrintSsn { printDate := { year := 2004, month := 1, day := 1 }, isFinancialInstitution := true, isStatementMailedToIndividual := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- day before cutoff, NACHA (P01): June 30, 2004 is prior to July 1, 2004; all other conditions met
#guard (mayPrintSsn {printDate := {year := 2004, month := 6, day := 30}, isFinancialInstitution := true, isStatementMailedToIndividual := true, nachaTransaction := true} == true)

-- exactly July 1 2004 (P01): July 1, 2004 is not prior to July 1, 2004
#guard (mayPrintSsn {printDate := {year := 2004, month := 7, day := 1}, isFinancialInstitution := true, isStatementMailedToIndividual := true, nachaTransaction := true} == false)

-- day after cutoff (P01): after the cutoff
#guard (mayPrintSsn {printDate := {year := 2004, month := 7, day := 2}, isFinancialInstitution := true, isStatementMailedToIndividual := true, nachaTransaction := true} == false)

-- Jan 1 2004 federal ACH (P01): federal entity ACH transaction is the second permitted kind; date before cutoff
#guard (mayPrintSsn {printDate := {year := 2004, month := 1, day := 1}, isFinancialInstitution := true, isStatementMailedToIndividual := true, federalAchTransaction := true} == true)

-- federal ACH mid-May (P01): all conditions met
#guard (mayPrintSsn {printDate := {year := 2004, month := 5, day := 15}, isFinancialInstitution := true, isStatementMailedToIndividual := true, federalAchTransaction := true} == true)

-- federal ACH on July 1 (P01): not prior to July 1, 2004
#guard (mayPrintSsn {printDate := {year := 2004, month := 7, day := 1}, isFinancialInstitution := true, isStatementMailedToIndividual := true, federalAchTransaction := true} == false)

-- no qualifying transaction (P01): number must be provided in connection with a NACHA or federal ACH transaction
#guard (mayPrintSsn {printDate := {year := 2004, month := 6, day := 1}, isFinancialInstitution := true, isStatementMailedToIndividual := true} == false)

-- not a financial institution (P01): only a financial institution may print
#guard (mayPrintSsn {printDate := {year := 2004, month := 6, day := 1}, isFinancialInstitution := false, isStatementMailedToIndividual := true, nachaTransaction := true} == false)

-- not a mailed statement (P01): must be an account statement or similar document mailed to the individual
#guard (mayPrintSsn {printDate := {year := 2004, month := 6, day := 1}, isFinancialInstitution := true, isStatementMailedToIndividual := false, nachaTransaction := true} == false)

-- both transaction kinds (P01): either suffices; both certainly does
#guard (mayPrintSsn {printDate := {year := 2004, month := 3, day := 10}, isFinancialInstitution := true, isStatementMailedToIndividual := true, nachaTransaction := true, federalAchTransaction := true} == true)

-- 2005 (P01): well after the cutoff
#guard (mayPrintSsn {printDate := {year := 2005, month := 1, day := 1}, isFinancialInstitution := true, isStatementMailedToIndividual := true, nachaTransaction := true} == false)

-- end of 2004 (P01): after the cutoff
#guard (mayPrintSsn {printDate := {year := 2004, month := 12, day := 31}, isFinancialInstitution := true, isStatementMailedToIndividual := true, federalAchTransaction := true} == false)

-- neither FI nor statement (P01): both FI and mailed statement conditions fail
#guard (mayPrintSsn {printDate := {year := 2004, month := 2, day := 1}, nachaTransaction := true, federalAchTransaction := true} == false)

end CaliforniaLaw.CIV.S1786_60
