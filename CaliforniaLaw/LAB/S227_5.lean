/-!
# Labor Code § 227.5

Status: **passed**

## The law

Stats. 1963, Ch. 898. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** Whenever an employer has agreed with any employee to make payments to a health or welfare fund, pension fund or vacation plan, or such other plan for the benefit of the employee, or has entered into a collective bargaining agreement providing for such payments, the employer upon written request of the employee shall furnish such employee annually a statement indicating whether or not such payments have been made and for what periods.
-/

/-!
## Choices made where the text is open

- "Annually": does it mean one statement per year on request, or a statement every year? The rule requires a statement on written request unless one was furnished in the last 12 months.
- Does "such payments" in the statement cover only the plans named, or any plan "for the benefit of the employee"? The rule treats any such agreed plan as enough.
- Must the written request be made each year, or does one request cover later years? The rule requires a written request and does not carry it forward.
-/

/-!
## Points a checker marked as unclear or missing

- 'Annually' is read as 'no new statement is owed if one was furnished in the last 12 months'. It could also mean once per calendar year. Both are fair readings.
- The required content of the statement (whether payments were made and for what periods) is not modelled.
-/

namespace CaliforniaLaw.LAB.S227_5

/-- Facts about an employer's benefit-payment obligation and an employee's request. -/
structure Case where
  /-- The employer agreed with the employee to make payments to a health or welfare fund, pension fund, vacation plan, or other plan for the employee's benefit. (P01) -/
  agreedToPayments : Bool := false
  /-- The employer entered a collective bargaining agreement providing for such payments. (P01) -/
  collectiveBargainingAgreement : Bool := false
  /-- The employee made a written request for a statement. (P01) -/
  writtenRequestMade : Bool := false
  /-- The employer already furnished this employee a statement within the past 12 months. (P01, "annually") -/
  statementFurnishedWithinLast12Months : Bool := false
  deriving DecidableEq, Repr

/-- True if the employer must furnish the employee a statement showing whether payments were made and for what periods. Does NOT cover penalties. -/
/- "Whenever an employer has agreed with any employee to make payments to a health or welfare fund,
   pension fund or vacation plan, or such other plan for the benefit of the employee, or has entered
   into a collective bargaining agreement providing for such payments, the employer upon written
   request of the employee shall furnish such employee annually a statement indicating whether or not
   such payments have been made and for what periods."
   The agreement and the collective bargaining agreement are alternatives ("or"); the written request
   is required. "Annually" is read as: no new statement is owed if one was furnished in the last 12 months. -/
def mustFurnishStatement (c : Case) : Bool :=
  (c.agreedToPayments || c.collectiveBargainingAgreement) && c.writtenRequestMade &&
    !c.statementFurnishedWithinLast12Months

#guard mustFurnishStatement {} = false
#guard mustFurnishStatement { agreedToPayments := true, writtenRequestMade := true } = true
#guard mustFurnishStatement { collectiveBargainingAgreement := true, writtenRequestMade := true } = true
#guard mustFurnishStatement { agreedToPayments := true, collectiveBargainingAgreement := true, writtenRequestMade := true } = true
#guard mustFurnishStatement { agreedToPayments := true } = false
#guard mustFurnishStatement { writtenRequestMade := true } = false
#guard mustFurnishStatement { agreedToPayments := true, writtenRequestMade := true, statementFurnishedWithinLast12Months := true } = false
#guard mustFurnishStatement { collectiveBargainingAgreement := true, writtenRequestMade := true, statementFurnishedWithinLast12Months := true } = false
#guard mustFurnishStatement { collectiveBargainingAgreement := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing (P01): no agreement and no request
#guard (mustFurnishStatement {} == false)

-- agreement and written request (P01): agreed payments plus written request
#guard (mustFurnishStatement {agreedToPayments := true, writtenRequestMade := true} == true)

-- CBA and written request (P01): collective bargaining agreement plus written request
#guard (mustFurnishStatement {collectiveBargainingAgreement := true, writtenRequestMade := true} == true)

-- both and written request (P01): either basis suffices
#guard (mustFurnishStatement {agreedToPayments := true, collectiveBargainingAgreement := true, writtenRequestMade := true} == true)

-- written request without any agreement (P01): no payment obligation
#guard (mustFurnishStatement {writtenRequestMade := true} == false)

-- agreement, no written request (P01): duty arises on written request
#guard (mustFurnishStatement {agreedToPayments := true} == false)

-- CBA, no written request (P01): duty arises on written request
#guard (mustFurnishStatement {collectiveBargainingAgreement := true} == false)

-- agreement, request, already furnished this year (P01): statement due annually
#guard (mustFurnishStatement {agreedToPayments := true, writtenRequestMade := true, statementFurnishedWithinLast12Months := true} == false)

-- CBA, request, already furnished this year (P01): statement due annually
#guard (mustFurnishStatement {collectiveBargainingAgreement := true, writtenRequestMade := true, statementFurnishedWithinLast12Months := true} == false)

-- both, no request, not furnished (P01): no written request
#guard (mustFurnishStatement {agreedToPayments := true, collectiveBargainingAgreement := true} == false)

-- furnished recently, no agreement (P01): no payment obligation
#guard (mustFurnishStatement {writtenRequestMade := true, statementFurnishedWithinLast12Months := true} == false)

-- both, request, furnished (P01): statement due annually
#guard (mustFurnishStatement {agreedToPayments := true, collectiveBargainingAgreement := true, writtenRequestMade := true, statementFurnishedWithinLast12Months := true} == false)

end CaliforniaLaw.LAB.S227_5
