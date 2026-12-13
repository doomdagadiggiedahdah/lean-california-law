/-!
# Labor Code § 1197.2

Status: **passed**

## The law

Stats. 2012, Ch. 867, Sec. 13 (SB 1144, 2011-12 session). In force from 2013-01-01.

**P01** (a) In addition to any other penalty imposed by law, an employer who willfully fails to pay and has the ability to pay a final court judgment or final order issued by the Labor Commissioner for all wages due to an employee who has been discharged or who has quit within 90 days of the date that the judgment was entered or the order became final is guilty of a misdemeanor.

**P02** For purposes of this section, “final court judgment or final order” means a court judgment or order as to which the time to appeal has expired and there is no appeal pending.

**P03** If the total amount of wages due is one thousand dollars ($1,000) or less, upon conviction therefor, the employer shall be fined not less than one thousand dollars ($1,000) nor more than ten thousand dollars ($10,000) or imprisoned in a county jail for not more than six months, for each
offense.

**P04** If the total amount of wages due is more than one thousand dollars ($1,000) upon conviction therefor, the employer shall be fined not less than ten thousand dollars ($10,000) nor more than twenty thousand dollars ($20,000), or imprisoned in a county jail for not less than six months, nor more than one year, or both the fine and imprisonment, for each offense.

**P05** If there are multiple failures to pay wages involving more than one employee, the total amount of wages due to all employees shall be aggregated together for purposes of determining the level of fine and the term of imprisonment.

**P06** (b) As used in this section, “willfully” has the same meaning as provided in Section 7 of the Penal Code.

**P07** (c) Nothing in this section precludes prosecution under any other provision of law.
-/

/-!
## Choices made where the text is open

- "who has been discharged or who has quit within 90 days of the date that the judgment was entered or the order became final": does "within 90 days" attach to the discharge or quit, or to the failure to pay? I use the header's notPaidWithin90Days fact (failure to pay within 90 days of the judgment or order). Another reading ties the 90 days to when the employee left.
- Fine-or-jail: the text says a fine "or" jail for wages of $1,000 or less, and "or both" for more. Only the maximums and minimum fine are modelled, as the header says. Is the "or" versus "or both" difference needed?
- Failures that do not meet every element are left out of the aggregate. The section's aggregation sentence says "all employees" and does not say this expressly. The header says to do it this way.
- "Within 90 days" is read as a failure to pay by day 90. Whether day 90 itself is inside the period is not clear.
- Whether "final" is judged at the date the wages were due or at the time of prosecution is not stated.
- A qualifying failure with zero wages due: whether a failure to pay $0 can be a crime is not settled.
-/

/-!
## Points a checker marked as unclear or missing

- P05 aggregates wages where there are 'multiple failures ... involving more than one employee'. The code aggregates all qualifying failures, including several failures for a single employee. P03 and P04 already speak of 'total amount of wages due', so this is a fair reading.
- WageFailure has no employee identifier, so the code cannot tell whether a case involves more than one employee.
- Some sentencing terms are not output: the P04 minimum jail term of 6 months, the P04 'both' option, and the P03 fine-or-jail (not both) restriction. Nothing in the code contradicts them.
-/

namespace CaliforniaLaw.LAB.S1197_2

/-- One failure to pay a final court judgment or final Labor Commissioner order for all wages due to one employee (P01). -/
structure WageFailure where
  /-- The unpaid wages due to this employee under the judgment or order, in cents (P03, P04, P05). -/
  wagesDueCents : Nat := 0
  /-- The employee was discharged or had quit (P01). -/
  employeeDischargedOrQuit : Bool := false
  /-- The judgment or order is final: time to appeal expired and no appeal is pending (P02). -/
  isFinal : Bool := false
  /-- The employer did not pay within 90 days of the date the judgment was entered or the order became final (P01). -/
  notPaidWithin90Days : Bool := false
  /-- The employer failed to pay willfully, as Penal Code Section 7 defines it. Decided by a court; one yes/no (P01, P06). -/
  willful : Bool := false
  /-- The employer had the ability to pay (P01). -/
  hadAbilityToPay : Bool := false
  deriving DecidableEq, Repr

/-- The facts of one employer's case. -/
structure Case where
  /-- The failures to pay prosecuted together, possibly for several employees. Wages of all failures that meet every element are added together to set the penalty level (P05). -/
  failures : List WageFailure := []
  deriving DecidableEq, Repr

-- "an employer who willfully fails to pay and has the ability to pay a final court judgment or
-- final order issued by the Labor Commissioner for all wages due to an employee who has been
-- discharged or who has quit within 90 days of the date that the judgment was entered or the order
-- became final is guilty of a misdemeanor." "final court judgment or final order" means time to
-- appeal expired and no appeal pending. "willfully" per Penal Code 7 (given as one fact).
-- All elements are required (every "and").
def qualifies (f : WageFailure) : Bool :=
  f.employeeDischargedOrQuit && f.isFinal && f.notPaidWithin90Days && f.willful && f.hadAbilityToPay

-- "the total amount of wages due to all employees shall be aggregated together for purposes of
-- determining the level of fine and the term of imprisonment." Only qualifying failures count.
def totalQualifyingCents (c : Case) : Nat :=
  (c.failures.filter qualifies).foldl (fun acc f => acc + f.wagesDueCents) 0

/-- Whether the employer is guilty of the misdemeanor, true if at least one failure meets every element (P01, P02). Does not cover other prosecutions (P07). -/
def guilty (c : Case) : Bool :=
  c.failures.any qualifies

-- "$1,000 or less" is 100000 cents or less; "more than $1,000" is over 100000.
/-- Minimum fine in cents on conviction: 100000 if the aggregated wages of qualifying failures are $1,000 or less, 1000000 if more (P03, P04, P05). 0 if not guilty. Does not cover jail. -/
-- "fined not less than one thousand dollars ($1,000)" / "not less than ten thousand dollars ($10,000)"
def minFineCents (c : Case) : Nat :=
  if !guilty c then 0 else if totalQualifyingCents c ≤ 100000 then 100000 else 1000000

/-- Maximum fine in cents on conviction: 1000000 if aggregated wages of qualifying failures are $1,000 or less, 2000000 if more (P03, P04, P05). 0 if not guilty. -/
-- "nor more than ten thousand dollars ($10,000)" / "nor more than twenty thousand dollars ($20,000)"
def maxFineCents (c : Case) : Nat :=
  if !guilty c then 0 else if totalQualifyingCents c ≤ 100000 then 1000000 else 2000000

/-- Maximum county jail term in months on conviction: 6 if aggregated wages are $1,000 or less, 12 if more (P03, P04, P05). 0 if not guilty. Does not give the minimum term. -/
-- "imprisoned in a county jail for not more than six months" / "nor more than one year"
def maxJailMonths (c : Case) : Nat :=
  if !guilty c then 0 else if totalQualifyingCents c ≤ 100000 then 6 else 12

def wf (n : Nat) : WageFailure :=
  { wagesDueCents := n, employeeDischargedOrQuit := true, isFinal := true,
    notPaidWithin90Days := true, willful := true, hadAbilityToPay := true }

#guard guilty {} == false
#guard guilty { failures := [wf 100] } == true
#guard guilty { failures := [{ wf 100 with willful := false }] } == false
#guard guilty { failures := [{ wf 100 with hadAbilityToPay := false }] } == false
#guard guilty { failures := [{ wf 100 with isFinal := false }] } == false
#guard guilty { failures := [{ wf 100 with employeeDischargedOrQuit := false }] } == false
#guard guilty { failures := [{ wf 100 with notPaidWithin90Days := false }] } == false
#guard minFineCents { failures := [wf 100000] } == 100000
#guard maxFineCents { failures := [wf 100000] } == 1000000
#guard maxJailMonths { failures := [wf 100000] } == 6
#guard minFineCents { failures := [wf 100001] } == 1000000
#guard maxFineCents { failures := [wf 100001] } == 2000000
#guard maxJailMonths { failures := [wf 100001] } == 12
#guard maxJailMonths { failures := [wf 99999] } == 6
#guard maxJailMonths { failures := [wf 60000, wf 60000] } == 12
#guard maxJailMonths { failures := [wf 60000, { wf 60000 with willful := false }] } == 6
#guard minFineCents {} == 0
#guard maxFineCents { failures := [{ wf 500000 with willful := false }] } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no failures (P01): nothing to prosecute
#guard (guilty {} == false)

-- exactly $1,000 guilty (P01 P02): all elements met
#guard (guilty {failures := [{wagesDueCents := 100000, employeeDischargedOrQuit := true, isFinal := true, notPaidWithin90Days := true, willful := true, hadAbilityToPay := true}]} == true)

-- exactly $1,000 min fine (P03): $1,000 or less: not less than $1,000
#guard (minFineCents {failures := [{wagesDueCents := 100000, employeeDischargedOrQuit := true, isFinal := true, notPaidWithin90Days := true, willful := true, hadAbilityToPay := true}]} == 100000)

-- exactly $1,000 max fine (P03): $1,000 or less: not more than $10,000
#guard (maxFineCents {failures := [{wagesDueCents := 100000, employeeDischargedOrQuit := true, isFinal := true, notPaidWithin90Days := true, willful := true, hadAbilityToPay := true}]} == 1000000)

-- exactly $1,000 jail (P03): not more than six months
#guard (maxJailMonths {failures := [{wagesDueCents := 100000, employeeDischargedOrQuit := true, isFinal := true, notPaidWithin90Days := true, willful := true, hadAbilityToPay := true}]} == 6)

-- $1,000.01 min fine (P04): more than $1,000: not less than $10,000
#guard (minFineCents {failures := [{wagesDueCents := 100001, employeeDischargedOrQuit := true, isFinal := true, notPaidWithin90Days := true, willful := true, hadAbilityToPay := true}]} == 1000000)

-- $1,000.01 max fine (P04): not more than $20,000
#guard (maxFineCents {failures := [{wagesDueCents := 100001, employeeDischargedOrQuit := true, isFinal := true, notPaidWithin90Days := true, willful := true, hadAbilityToPay := true}]} == 2000000)

-- $1,000.01 jail (P04): not more than one year
#guard (maxJailMonths {failures := [{wagesDueCents := 100001, employeeDischargedOrQuit := true, isFinal := true, notPaidWithin90Days := true, willful := true, hadAbilityToPay := true}]} == 12)

-- $999.99 max fine (P03): under $1,000
#guard (maxFineCents {failures := [{wagesDueCents := 99999, employeeDischargedOrQuit := true, isFinal := true, notPaidWithin90Days := true, willful := true, hadAbilityToPay := true}]} == 1000000)

-- $999.99 min fine (P03): under $1,000
#guard (minFineCents {failures := [{wagesDueCents := 99999, employeeDischargedOrQuit := true, isFinal := true, notPaidWithin90Days := true, willful := true, hadAbilityToPay := true}]} == 100000)

-- two employees aggregate over $1,000 (P04 P05): 50000+50001=100001 > $1,000 aggregated
#guard (minFineCents {failures := [{wagesDueCents := 50000, employeeDischargedOrQuit := true, isFinal := true, notPaidWithin90Days := true, willful := true, hadAbilityToPay := true}, {wagesDueCents := 50001, employeeDischargedOrQuit := true, isFinal := true, notPaidWithin90Days := true, willful := true, hadAbilityToPay := true}]} == 1000000)

-- two employees aggregate exactly $1,000 (P03 P05): 50000+50000=100000, $1,000 or less
#guard (maxJailMonths {failures := [{wagesDueCents := 50000, employeeDischargedOrQuit := true, isFinal := true, notPaidWithin90Days := true, willful := true, hadAbilityToPay := true}, {wagesDueCents := 50000, employeeDischargedOrQuit := true, isFinal := true, notPaidWithin90Days := true, willful := true, hadAbilityToPay := true}]} == 6)

-- two employees $1,200 jail (P04 P05): 60000+60000=120000 > $1,000
#guard (maxJailMonths {failures := [{wagesDueCents := 60000, employeeDischargedOrQuit := true, isFinal := true, notPaidWithin90Days := true, willful := true, hadAbilityToPay := true}, {wagesDueCents := 60000, employeeDischargedOrQuit := true, isFinal := true, notPaidWithin90Days := true, willful := true, hadAbilityToPay := true}]} == 12)

-- non-qualifying failure not aggregated (P03 P05): only qualifying 50000 counts
#guard (minFineCents {failures := [{wagesDueCents := 50000, employeeDischargedOrQuit := true, isFinal := true, notPaidWithin90Days := true, willful := true, hadAbilityToPay := true}, {wagesDueCents := 60000, employeeDischargedOrQuit := true, isFinal := true, notPaidWithin90Days := true, willful := false, hadAbilityToPay := true}]} == 100000)

-- one qualifying among two guilty (P01): at least one failure meets every element
#guard (guilty {failures := [{wagesDueCents := 60000, employeeDischargedOrQuit := true, isFinal := true, notPaidWithin90Days := true, willful := false, hadAbilityToPay := true}, {wagesDueCents := 50000, employeeDischargedOrQuit := true, isFinal := true, notPaidWithin90Days := true, willful := true, hadAbilityToPay := true}]} == true)

-- not final (P01 P02): must be final judgment or order
#guard (guilty {failures := [{wagesDueCents := 100000, employeeDischargedOrQuit := true, isFinal := false, notPaidWithin90Days := true, willful := true, hadAbilityToPay := true}]} == false)

-- not willful (P01 P06): must willfully fail
#guard (guilty {failures := [{wagesDueCents := 100000, employeeDischargedOrQuit := true, isFinal := true, notPaidWithin90Days := true, willful := false, hadAbilityToPay := true}]} == false)

-- no ability to pay (P01): must have ability to pay
#guard (guilty {failures := [{wagesDueCents := 100000, employeeDischargedOrQuit := true, isFinal := true, notPaidWithin90Days := true, willful := true, hadAbilityToPay := false}]} == false)

-- employee still employed (P01): employee must have been discharged or quit
#guard (guilty {failures := [{wagesDueCents := 100000, employeeDischargedOrQuit := false, isFinal := true, notPaidWithin90Days := true, willful := true, hadAbilityToPay := true}]} == false)

-- paid within 90 days (P01): failure must last 90 days
#guard (guilty {failures := [{wagesDueCents := 100000, employeeDischargedOrQuit := true, isFinal := true, notPaidWithin90Days := false, willful := true, hadAbilityToPay := true}]} == false)

-- not guilty min fine zero (P01 P02): not guilty, 0
#guard (minFineCents {failures := [{wagesDueCents := 500000, employeeDischargedOrQuit := true, isFinal := false, notPaidWithin90Days := true, willful := true, hadAbilityToPay := true}]} == 0)

-- empty case max fine and jail zero (P01): not guilty, 0
#guard (maxFineCents {} == 0 && maxJailMonths {} == 0)

end CaliforniaLaw.LAB.S1197_2
