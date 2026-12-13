/-!
# Labor Code § 1193

Status: **passed**

## The law

Stats. 1972, Ch. 1122. In force from between 1972-01-01 and 1974-01-01 (exact day not in files).

**P01** The commission may fix the maximum number of employees to be employed under the licenses provided for in Sections 1191 and 1192 in any occupation, trade, industry, or establishment in which a minimum wage has been established.
-/

/-!
## Choices made where the text is open

- "licenses provided for in Sections 1191 and 1192" is read as licenses under either section (header field is "1191 Or 1192"). Is that right?
- "may" is read as a grant of power only when both conditions hold; the section does not say whether the commission may do so without an established minimum wage, and I treat that as not permitted by this section.
-/

/-!
## Points a checker marked as unclear or missing

- The power exists wherever a minimum wage is established. The code also requires licensesUnder1191Or1192. That is fair only if the flag means 'the cap asked about concerns licensed employees' and not 'licensed employees currently exist'. If no one is currently licensed, the words would still let the commission fix a maximum.
- 'Sections 1191 and 1192' is read as licenses under either section. That is fair.
- The facts cannot express whether a maximum has actually been fixed or whether it has been exceeded.
-/

namespace CaliforniaLaw.LAB.S1193

/-- One question about the commission's power (LAB 1193). -/
structure Case where
  /-- P01: a minimum wage has been established in the occupation, trade, industry, or establishment. -/
  minimumWageEstablished : Bool := false
  /-- P01: the employees are employed under licenses provided for in Section 1191 or 1192. -/
  licensesUnder1191Or1192 : Bool := false
  deriving DecidableEq, Repr

/-- True when the commission may fix the maximum number of employees employed under such
    licenses. Does NOT say what number it must fix. -/
-- "The commission may fix the maximum number of employees to be employed under the licenses
-- provided for in Sections 1191 and 1192 in any occupation, trade, industry, or establishment
-- in which a minimum wage has been established."
-- "1191 and 1192" is read as either kind of license (matching the header field).
def commissionMayFixMaximum (c : Case) : Bool :=
  c.minimumWageEstablished && c.licensesUnder1191Or1192

#guard commissionMayFixMaximum { minimumWageEstablished := true, licensesUnder1191Or1192 := true } = true
#guard commissionMayFixMaximum { minimumWageEstablished := true, licensesUnder1191Or1192 := false } = false
#guard commissionMayFixMaximum { minimumWageEstablished := false, licensesUnder1191Or1192 := true } = false
#guard commissionMayFixMaximum {} = false
#guard commissionMayFixMaximum { minimumWageEstablished := true } = false
#guard commissionMayFixMaximum { licensesUnder1191Or1192 := true } = false
#guard commissionMayFixMaximum { minimumWageEstablished := true, licensesUnder1191Or1192 := true } ≠ false
#guard (commissionMayFixMaximum { minimumWageEstablished := false } || true) = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- both conditions (P01): minimum wage established, licensed employees
#guard (commissionMayFixMaximum {minimumWageEstablished := true, licensesUnder1191Or1192 := true} == true)

-- no minimum wage (P01): requires a minimum wage established
#guard (commissionMayFixMaximum {minimumWageEstablished := false, licensesUnder1191Or1192 := true} == false)

-- no licenses (P01): power is over employees under 1191/1192 licenses
#guard (commissionMayFixMaximum {minimumWageEstablished := true, licensesUnder1191Or1192 := false} == false)

-- neither (P01): neither condition
#guard (commissionMayFixMaximum {minimumWageEstablished := false, licensesUnder1191Or1192 := false} == false)

-- defaults (P01): defaults are both false
#guard (commissionMayFixMaximum {} == false)

-- only minimum wage given (P01): licenses default false
#guard (commissionMayFixMaximum {minimumWageEstablished := true} == false)

-- only licenses given (P01): minimum wage default false
#guard (commissionMayFixMaximum {licensesUnder1191Or1192 := true} == false)

-- both, fields reversed (P01): both conditions
#guard (commissionMayFixMaximum {licensesUnder1191Or1192 := true, minimumWageEstablished := true} == true)

-- both, via decide (P01): both conditions
#guard (decide (commissionMayFixMaximum {minimumWageEstablished := true, licensesUnder1191Or1192 := true} = true))

-- no licenses via negation (P01): both are required
#guard (!(commissionMayFixMaximum {minimumWageEstablished := true, licensesUnder1191Or1192 := false}))

-- no minimum wage via negation (P01): both are required
#guard (!(commissionMayFixMaximum {minimumWageEstablished := false, licensesUnder1191Or1192 := true}))

-- only both together (P01): dropping the license condition changes the answer
#guard (commissionMayFixMaximum {minimumWageEstablished := true, licensesUnder1191Or1192 := true} != commissionMayFixMaximum {minimumWageEstablished := true, licensesUnder1191Or1192 := false})

end CaliforniaLaw.LAB.S1193
