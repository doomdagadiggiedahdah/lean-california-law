/-!
# Labor Code § 1199

Status: **passed**

## The law

Stats. 1983, Ch. 1092, Sec. 205. In force from 1984-01-01.

**P01** Every employer or other person acting either individually or as an officer, agent, or employee of another person is guilty of a misdemeanor and is punishable by a fine of not less than one hundred dollars ($100) or by imprisonment for not less than 30 days, or by both, who does any of the following:

**P02** (a) Requires or causes any employee to work for longer hours than those fixed, or under conditions of labor prohibited by an order of the commission.

**P03** (b) Pays or causes to be paid to any employee a wage less than the minimum fixed by an order of the commission.

**P04** (c) Violates or refuses or neglects to comply with any provision of this chapter or any order or ruling of the commission.
-/

/-!
## Choices made where the text is open

- P01: the $100 fine and the 30-day imprisonment are alternatives ("or ... or both"). minFineCents returns 10000 for a guilty person, but a court may instead impose only imprisonment of 30 days or more. Is a single "minimum fine" figure acceptable?
- P01 does not say whether the fine floor applies per offense or per employee.
- The list (a) to (c) is read as alternatives ("any of the following"), so any one is enough.
- "Order of the commission" and "this chapter" are not defined here; the header facts already assume them.
-/

/-!
## Points a checker marked as unclear or missing

- the alternative minimum imprisonment of 30 days and the 'or both' option are not represented as outputs; only the fine minimum is computed.
-/

namespace CaliforniaLaw.LAB.S1199

/-- Facts about a person's conduct toward an employee (LAB 1199). -/
structure Case where
  /-- The person is an employer or other person acting individually or as officer, agent or employee of another person. P01 -/
  isEmployerOrActingPerson : Bool := false
  /-- Required or caused an employee to work longer hours than fixed, or under conditions prohibited, by an order of the commission. P02 -/
  violatesHoursOrConditionsOrder : Bool := false
  /-- Paid or caused to be paid a wage below the minimum fixed by an order of the commission. P03 -/
  paidBelowMinimumWage : Bool := false
  /-- Violated, refused or neglected to comply with any provision of this chapter or any order or ruling of the commission. P04 -/
  violatesChapterOrOrder : Bool := false
  deriving DecidableEq, Repr

/-- Is the person guilty of a misdemeanor under this section? true = guilty. -/
/- P01: "Every employer or other person acting either individually or as an officer, agent, or
employee of another person is guilty of a misdemeanor ... who does any of the following:"
(a) "Requires or causes any employee to work for longer hours than those fixed, or under conditions
of labor prohibited by an order of the commission." (b) "Pays or causes to be paid to any employee a
wage less than the minimum fixed by an order of the commission." (c) "Violates or refuses or
neglects to comply with any provision of this chapter or any order or ruling of the commission."
The list items are alternatives: any one suffices. -/
def isGuilty (c : Case) : Bool :=
  c.isEmployerOrActingPerson &&
  (c.violatesHoursOrConditionsOrder || c.paidBelowMinimumWage || c.violatesChapterOrOrder)

/-- Minimum fine in cents the section sets if guilty (10000 = $100; the section alternatively allows imprisonment of not less than 30 days, or both); 0 if not guilty. -/
/- P01: "punishable by a fine of not less than one hundred dollars ($100) or by imprisonment for not
less than 30 days, or by both" -/
def minFineCents (c : Case) : Nat :=
  if isGuilty c then 10000 else 0

#guard isGuilty {} == false
#guard isGuilty { isEmployerOrActingPerson := true } == false
#guard isGuilty { isEmployerOrActingPerson := true, violatesHoursOrConditionsOrder := true } == true
#guard isGuilty { isEmployerOrActingPerson := true, paidBelowMinimumWage := true } == true
#guard isGuilty { isEmployerOrActingPerson := true, violatesChapterOrOrder := true } == true
#guard isGuilty { violatesHoursOrConditionsOrder := true, paidBelowMinimumWage := true, violatesChapterOrOrder := true } == false
#guard minFineCents { isEmployerOrActingPerson := true, paidBelowMinimumWage := true } == 10000
#guard minFineCents { isEmployerOrActingPerson := true } == 0
#guard minFineCents {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- excess hours (P01 P02): (a)
#guard (isGuilty {isEmployerOrActingPerson := true, violatesHoursOrConditionsOrder := true} == true)

-- below minimum wage (P01 P03): (b)
#guard (isGuilty {isEmployerOrActingPerson := true, paidBelowMinimumWage := true} == true)

-- violates chapter (P01 P04): (c)
#guard (isGuilty {isEmployerOrActingPerson := true, violatesChapterOrOrder := true} == true)

-- all three (P01 P02 P03 P04): any of the following
#guard (isGuilty {isEmployerOrActingPerson := true, violatesHoursOrConditionsOrder := true, paidBelowMinimumWage := true, violatesChapterOrOrder := true} == true)

-- no conduct (P01): none of (a)-(c)
#guard (isGuilty {isEmployerOrActingPerson := true} == false)

-- not an employer or acting person (P01): section covers employers and persons acting
#guard (isGuilty {isEmployerOrActingPerson := false, paidBelowMinimumWage := true} == false)

-- min fine excess hours (P01 P02): not less than $100
#guard (minFineCents {isEmployerOrActingPerson := true, violatesHoursOrConditionsOrder := true} == 10000)

-- min fine minimum wage (P01 P03): not less than $100
#guard (minFineCents {isEmployerOrActingPerson := true, paidBelowMinimumWage := true} == 10000)

-- min fine chapter (P01 P04): not less than $100
#guard (minFineCents {isEmployerOrActingPerson := true, violatesChapterOrOrder := true} == 10000)

-- min fine multiple violations (P01): one misdemeanor, $100 floor
#guard (minFineCents {isEmployerOrActingPerson := true, paidBelowMinimumWage := true, violatesChapterOrOrder := true} == 10000)

-- min fine not guilty (P01): no violation
#guard (minFineCents {isEmployerOrActingPerson := true} == 0)

-- min fine not acting person (P01): not covered person
#guard (minFineCents {violatesHoursOrConditionsOrder := true} == 0)

end CaliforniaLaw.LAB.S1199
