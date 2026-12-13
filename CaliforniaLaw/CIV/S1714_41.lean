/-!
# Civil Code § 1714.41

Status: **passed**

## The law

Stats. 2006, Ch. 820, Sec. 3 (AB 2440, 2005-06 session). In force from 2007-01-01.

**P01** (a) Any person or business entity that knowingly assists a child support obligor who has an unpaid child support obligation to escape, evade, or avoid paying court-ordered or court-approved child support shall be liable for three times the value of the assistance provided, such as the fair market value of the assets transferred or hidden, or the amount of the wages or other compensation paid to the child support obligor but not reported.

**P02** The maximum liability imposed by this section shall not exceed the entire child support obligation due.

**P03** Any funds or assets collected pursuant to this section shall be paid to the child support obligee, and shall not reduce the amount of the unpaid child support obligation.

**P04** Upon the satisfaction of the unpaid child support obligation, this section shall not apply.

**P05** (b) For purposes of this section, actions taken to knowingly assist a child support obligor to escape, evade, or avoid paying court-ordered or court-approved child support include, but are not limited to, any of the following actions taken when the individual or entity knew or should have known of the child support obligation:

**P06** (1) Hiring or employing the child support obligor as an employee in a trade or business and failing to timely file a report of new employees with the California New Employee Registry maintained by the Employment Development Department.

**P07** (2) Engaging the child support obligor as a service provider and failing to timely file a report with the Employment Development Department as required by Section 1088.8 of the Unemployment Insurance Code.

**P08** (3) When engaged in a trade or business, paying wages or other forms of compensation for services rendered by a child support obligor that are not reported to the Employment Development Department as required, including, but not limited to, payment in cash or via barter or trade.
-/

/-!
## Choices made where the text is open

- P01 requires "knowingly" assisting; P05 says the listed actions count when the person "knew or should have known". I treat a listed kind plus knew-or-should-have-known as enough for liability even without proof of actual knowing assistance. Confirm.
- "three times the value of the assistance": I use the sum of all items in the list, tripled, then cap at the unpaid obligation. Confirm that items are added together before the cap.
- When no value is listed (empty list) the result is 0.
- assistedEvasion true but knewOrShouldHaveKnown false: "knowingly" is already in P01, but P05's knowledge test applies to the listed examples; whether the separate field must also be true is unclear.
- assistedEvasion false but the assistance is a listed kind and knewOrShouldHaveKnown true: P05 says those actions count as knowing assistance, so whether that alone creates liability depends on how the fields interact.
-/

/-!
## Points a checker marked as unclear or missing

- P02 caps liability at 'the entire child support obligation due'; the code uses one field (unpaidObligationCents) for both the P04 satisfied test and the cap. Reading 'entire obligation due' as the amount still due is fair.
- P05 is a non-exhaustive list ('include, but are not limited to'). The code treats general knowing assistance (assistedEvasion) or a listed kind with knew/should-have-known as enough for liability. That is a fair reading.
- P03 (collected funds go to the obligee and do not reduce the unpaid obligation) is not modeled. Nothing in the code reduces the obligation, so no answer changes.
-/

namespace CaliforniaLaw.CIV.S1714_41

/-- Facts about a person or business that may have assisted a child support obligor (CIV 1714.41). -/
structure Case where
  /-- P01: true if the person or entity knowingly assisted an obligor with an unpaid child support obligation to escape, evade or avoid paying court-ordered or court-approved support. -/
  assistedEvasion : Bool := false
  /-- P05: true if the person or entity knew or should have known of the child support obligation when acting (applies to the listed examples). -/
  knewOrShouldHaveKnown : Bool := false
  /-- P06-P08: true if the assistance was one of the listed kinds (failure to timely report a new employee, failure to report a service provider, or unreported wages or compensation including cash, barter or trade). -/
  assistanceIsListedKind : Bool := false
  /-- P01: value of each item of assistance, in cents (fair market value of assets transferred or hidden, or unreported wages or compensation). -/
  assistanceValuesCents : List Nat := []
  /-- P02, P04: the entire child support obligation still due, in cents; 0 if satisfied. -/
  unpaidObligationCents : Nat := 0
  deriving DecidableEq, Repr

/-- Maximum liability in cents: three times the total value of the assistance, capped at the entire child support obligation due; 0 if no liability or the obligation is satisfied (P01-P04). Does not cover who receives the money (the obligee) and does not reduce the obligation. -/
/- "shall be liable for three times the value of the assistance provided ... The maximum liability imposed by this section shall not exceed the entire child support obligation due." "Upon the satisfaction of the unpaid child support obligation, this section shall not apply."
   P05: the listed actions "include" assistance when the person "knew or should have known of the child support obligation". Plainest reading: liable if assistance was proven, or if a listed kind with knew-or-should-have-known. -/
def maxLiabilityCents (c : Case) : Nat :=
  let total := c.assistanceValuesCents.foldl (· + ·) 0
  let liable : Bool := c.assistedEvasion || (c.assistanceIsListedKind && c.knewOrShouldHaveKnown)
  if (liable && decide (c.unpaidObligationCents > 0)) then
    Nat.min (3 * total) c.unpaidObligationCents
  else 0

#guard maxLiabilityCents { assistedEvasion := true, assistanceValuesCents := [100, 200], unpaidObligationCents := 10000 } == 900
#guard maxLiabilityCents { assistedEvasion := true, assistanceValuesCents := [100, 200], unpaidObligationCents := 900 } == 900
#guard maxLiabilityCents { assistedEvasion := true, assistanceValuesCents := [100, 200], unpaidObligationCents := 899 } == 899
#guard maxLiabilityCents { assistedEvasion := true, assistanceValuesCents := [100, 200], unpaidObligationCents := 901 } == 900
#guard maxLiabilityCents { assistedEvasion := true, assistanceValuesCents := [100, 200], unpaidObligationCents := 0 } == 0
#guard maxLiabilityCents { assistanceValuesCents := [100, 200], unpaidObligationCents := 10000 } == 0
#guard maxLiabilityCents { assistanceIsListedKind := true, knewOrShouldHaveKnown := true, assistanceValuesCents := [50], unpaidObligationCents := 10000 } == 150
#guard maxLiabilityCents { assistanceIsListedKind := true, assistanceValuesCents := [50], unpaidObligationCents := 10000 } == 0
#guard maxLiabilityCents { assistedEvasion := true, unpaidObligationCents := 10000 } == 0
#guard maxLiabilityCents { assistedEvasion := true, assistanceValuesCents := [1], unpaidObligationCents := 1 } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- triple value under cap (P01 P02): 3 x 1000 = 3000, below 10000
#guard (maxLiabilityCents {assistedEvasion := true, knewOrShouldHaveKnown := true, assistanceIsListedKind := true, assistanceValuesCents := [1000], unpaidObligationCents := 10000} == 3000)

-- two items summed (P01): 3 x 3000 = 9000
#guard (maxLiabilityCents {assistedEvasion := true, knewOrShouldHaveKnown := true, assistanceIsListedKind := true, assistanceValuesCents := [1000, 2000], unpaidObligationCents := 100000} == 9000)

-- cap exactly equal (P01 P02): 3000 equals obligation
#guard (maxLiabilityCents {assistedEvasion := true, knewOrShouldHaveKnown := true, assistanceIsListedKind := true, assistanceValuesCents := [1000], unpaidObligationCents := 3000} == 3000)

-- cap one under triple (P02): capped at the entire obligation due
#guard (maxLiabilityCents {assistedEvasion := true, knewOrShouldHaveKnown := true, assistanceIsListedKind := true, assistanceValuesCents := [1000], unpaidObligationCents := 2999} == 2999)

-- cap one over triple (P02): triple value 3000 below cap 3001
#guard (maxLiabilityCents {assistedEvasion := true, knewOrShouldHaveKnown := true, assistanceIsListedKind := true, assistanceValuesCents := [1000], unpaidObligationCents := 3001} == 3000)

-- obligation satisfied (P04): section does not apply once satisfied
#guard (maxLiabilityCents {assistedEvasion := true, knewOrShouldHaveKnown := true, assistanceIsListedKind := true, assistanceValuesCents := [1000], unpaidObligationCents := 0} == 0)

-- no assistance (P01): no knowing assistance, no liability
#guard (maxLiabilityCents {assistedEvasion := false, knewOrShouldHaveKnown := false, assistanceIsListedKind := false, assistanceValuesCents := [1000], unpaidObligationCents := 10000} == 0)

-- empty assistance list (P01): three times zero
#guard (maxLiabilityCents {assistedEvasion := true, knewOrShouldHaveKnown := true, assistanceIsListedKind := true, assistanceValuesCents := [], unpaidObligationCents := 10000} == 0)

-- unlisted kind still liable (P01 P05): list is not limited; hiding assets is assistance
#guard (maxLiabilityCents {assistedEvasion := true, knewOrShouldHaveKnown := true, assistanceIsListedKind := false, assistanceValuesCents := [1000], unpaidObligationCents := 10000} == 3000)

-- large cap three items (P01 P02): 3 x 1500 = 4500 capped at 4000
#guard (maxLiabilityCents {assistedEvasion := true, knewOrShouldHaveKnown := true, assistanceIsListedKind := true, assistanceValuesCents := [500, 500, 500], unpaidObligationCents := 4000} == 4000)

-- obligation 1 cent (P02): capped at 1
#guard (maxLiabilityCents {assistedEvasion := true, knewOrShouldHaveKnown := true, assistanceIsListedKind := true, assistanceValuesCents := [1000], unpaidObligationCents := 1} == 1)

-- single cent value (P01): 3 x 1
#guard (maxLiabilityCents {assistedEvasion := true, knewOrShouldHaveKnown := true, assistanceIsListedKind := true, assistanceValuesCents := [1], unpaidObligationCents := 100} == 3)

end CaliforniaLaw.CIV.S1714_41
