/-!
# Civil Code § 1714.1

Status: **passed**

## The law

Stats. 2007, Ch. 738, Sec. 2 (AB 1248, 2007-08 session). In force from 2008-01-01.

**P01** (a) Any act of willful misconduct of a minor that results in injury or death to another person or in any injury to the property of another shall be imputed to the parent or guardian having custody and control of the minor for all purposes of civil damages, and the parent or guardian having custody and control shall be jointly and severally liable with the minor for any damages resulting from the willful misconduct.

**P02** Subject to the provisions of subdivision (c), the joint and several liability of the
parent or guardian having custody and control of a minor under this subdivision shall not exceed twenty-five thousand dollars ($25,000) for each tort of the minor, and in the case of injury to a person, imputed liability shall be further limited to medical, dental and hospital expenses incurred by the injured person, not to exceed twenty-five thousand dollars ($25,000).

**P03** The liability imposed by this section is in addition to any liability now imposed by law.

**P04** (b) Any act of willful misconduct of a minor that results in the defacement of property of another with paint or a similar substance shall be imputed to the parent or guardian having custody and control of the minor for all purposes of civil damages, including court costs, and attorney’s fees, to the prevailing party, and the parent or guardian having custody and control shall be jointly and severally liable with the minor for any damages resulting from the willful misconduct, not to exceed
twenty-five thousand dollars ($25,000), except as provided in subdivision (c), for each tort of the minor.

**P05** (c) The amounts listed in subdivisions (a) and (b) shall be adjusted every two years by the Judicial Council to reflect any increases in the cost of living in California, as indicated by the annual average of the California Consumer Price Index.

**P06** The Judicial Council shall round this adjusted amount up or down to the nearest hundred dollars.

**P07** On or before July 1 of each odd-numbered year, the Judicial Council shall compute and publish the amounts listed in subdivisions (a) and (b), as adjusted according to this subdivision.

**P08** (d) The maximum liability imposed by this section is the maximum liability authorized under this section at the time that the act of willful misconduct by a minor was committed.

**P09** (e) Nothing in
this section shall impose liability on an insurer for a loss caused by the willful act of the insured for purposes of Section 533 of the Insurance Code.

**P10** An insurer shall not be liable for the conduct imputed to a parent or guardian by this section for any amount in excess of ten thousand dollars ($10,000).
-/

/-!
## Choices made where the text is open

- Court costs and attorney's fees to the prevailing party in (b) are not modelled; whether they fall inside or outside the $25,000 cap in (b) is unclear. I treat the cap as applying only to damages.
- For personal injury the liability is the smaller of medical expenses and the cap; whether non-medical damages could be imputed at all under (a)'s first sentence is read as limited by "further limited to" medical expenses.
- "Each tort" is read as each Tort entry in the list; whether one act causing several injuries is one or several torts is a question for a person.
- A tort with both personal injury and property damage or defacement is not representable in the header (one harm kind per tort).
- Non-willful torts yield zero under this section (other law may impose liability).
- Insurer limit ($10,000) and the Judicial Council adjustment procedure are not modelled; the adjusted cap comes from the header field.
- Personal injury where medical expenses exceed the total damages: whether liability is the medical expenses or limited by the damages.
- Whether the medical-expense limit for personal injury is the adjusted cap or always $25,000 (P05 says amounts in (a) adjust, which suggests both, but the medical limit is stated separately).
-/

/-!
## Points a checker marked as unclear or missing

- P02's further limit to medical, dental and hospital expenses is worded for 'injury to a person'. The code also applies it to death, which shares Harm.personal. That is a fair reading but not certain.
- The code does not say whether court costs and attorney's fees under P04 count toward the $25,000 defacement cap. The function's doc excludes them.
- The per-tort cap is one input (capAtTimeOfActCents) used for both the overall cap and the medical-expense cap. P05 adjusts both 'amounts listed', so one adjusted figure is consistent with the text.
- The insurer limit of $10,000 (P10) and the P09 Section 533 rule are not modeled.
-/

namespace CaliforniaLaw.CIV.S1714_1

/-- The kind of harm from a minor's tort. -/
inductive Harm where
  /-- Injury or death to a person (P01, P02). -/
  | personal
  /-- Injury to property other than defacement with paint or similar (P01). -/
  | property
  /-- Defacement of property with paint or a similar substance (P04). -/
  | defacement
  deriving DecidableEq, Repr

/-- One tort of a minor. -/
structure Tort where
  /-- The kind of harm (P01, P04). -/
  harm : Harm := Harm.property
  /-- The tort was willful misconduct by the minor (P01). -/
  willful : Bool := false
  /-- Total damages resulting, in cents (P01). -/
  damagesCents : Nat := 0
  /-- For personal injury: medical, dental and hospital expenses incurred by the injured person, in cents (P02). -/
  medicalExpensesCents : Nat := 0
  /-- The per-tort maximum, in cents, in force when the act was committed (the $25,000 figure as adjusted by the Judicial Council) (P02, P05, P08). -/
  capAtTimeOfActCents : Nat := 2500000
  deriving DecidableEq, Repr

/-- Facts about a minor's torts and the parent or guardian (CIV 1714.1). -/
structure Case where
  /-- The person has custody and control of the minor (P01). -/
  parentHasCustodyAndControl : Bool := false
  /-- The minor's torts, each treated separately for the cap (P02). -/
  torts : List Tort := []
  deriving DecidableEq, Repr

/- (a) "Any act of willful misconduct of a minor that results in injury or death to another person or in
any injury to the property of another shall be imputed to the parent or guardian having custody and
control ... jointly and severally liable ... the joint and several liability ... shall not exceed
$25,000 for each tort of the minor, and in the case of injury to a person, imputed liability shall be
further limited to medical, dental and hospital expenses incurred by the injured person, not to exceed
$25,000."
(b) defacement of property with paint ... "not to exceed $25,000 ... for each tort of the minor."
(d) "The maximum liability ... is the maximum liability authorized under this section at the time that the
act of willful misconduct by a minor was committed." (the cap field carries that figure) -/
/-- Liability for one tort: willful only; personal injury is limited to medical expenses, all capped. -/
def tortLiabilityCents (t : Tort) : Nat :=
  if t.willful then
    match t.harm with
    | Harm.personal => Nat.min t.medicalExpensesCents t.capAtTimeOfActCents
    | Harm.property => Nat.min t.damagesCents t.capAtTimeOfActCents
    | Harm.defacement => Nat.min t.damagesCents t.capAtTimeOfActCents
  else 0

/-- Sum of a list of per-tort liabilities. -/
def sumTortLiabilities : List Tort → Nat
  | [] => 0
  | t :: ts => tortLiabilityCents t + sumTortLiabilities ts

/-- Total imputed joint and several liability of the parent or guardian, in cents, summed over torts (P01, P02, P04, P08). Each willful tort counts the smaller of the damages (for personal injury, medical expenses only) and that tort's cap; 0 if the person lacks custody and control. Does NOT cover court costs and attorney's fees under P04, or insurer liability. -/
def parentLiabilityCents (c : Case) : Nat :=
  if c.parentHasCustodyAndControl then sumTortLiabilities c.torts else 0

#guard parentLiabilityCents { parentHasCustodyAndControl := true, torts := [{ willful := true, damagesCents := 2500000 }] } == 2500000
#guard parentLiabilityCents { parentHasCustodyAndControl := true, torts := [{ willful := true, damagesCents := 2500001 }] } == 2500000
#guard parentLiabilityCents { parentHasCustodyAndControl := true, torts := [{ willful := true, damagesCents := 2499999 }] } == 2499999
#guard parentLiabilityCents { parentHasCustodyAndControl := true, torts := [{ willful := true, harm := Harm.personal, damagesCents := 9000000, medicalExpensesCents := 1000000 }] } == 1000000
#guard parentLiabilityCents { parentHasCustodyAndControl := true, torts := [{ willful := true, harm := Harm.personal, damagesCents := 9000000, medicalExpensesCents := 3000000 }] } == 2500000
#guard parentLiabilityCents { parentHasCustodyAndControl := true, torts := [{ willful := true, harm := Harm.defacement, damagesCents := 3000000 }] } == 2500000
#guard parentLiabilityCents { parentHasCustodyAndControl := true, torts := [{ willful := false, damagesCents := 1000000 }] } == 0
#guard parentLiabilityCents { parentHasCustodyAndControl := false, torts := [{ willful := true, damagesCents := 1000000 }] } == 0
#guard parentLiabilityCents { parentHasCustodyAndControl := true, torts := [{ willful := true, damagesCents := 3000000 }, { willful := true, damagesCents := 100 }] } == 2500100
#guard parentLiabilityCents { parentHasCustodyAndControl := true, torts := [{ willful := true, damagesCents := 3000000, capAtTimeOfActCents := 2000000 }] } == 2000000
#guard parentLiabilityCents { parentHasCustodyAndControl := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- property at cap (P01 P02): exactly $25,000
#guard (parentLiabilityCents {parentHasCustodyAndControl := true, torts := [{harm := Harm.property, willful := true, damagesCents := 2500000}]} == 2500000)

-- property one cent over cap (P01 P02): capped at $25,000
#guard (parentLiabilityCents {parentHasCustodyAndControl := true, torts := [{harm := Harm.property, willful := true, damagesCents := 2500001}]} == 2500000)

-- property one cent under cap (P01 P02): under cap, full damages
#guard (parentLiabilityCents {parentHasCustodyAndControl := true, torts := [{harm := Harm.property, willful := true, damagesCents := 2499999}]} == 2499999)

-- not willful (P01): only willful misconduct imputed
#guard (parentLiabilityCents {parentHasCustodyAndControl := true, torts := [{harm := Harm.property, willful := false, damagesCents := 1000000}]} == 0)

-- no custody (P01): only parent with custody and control
#guard (parentLiabilityCents {parentHasCustodyAndControl := false, torts := [{harm := Harm.property, willful := true, damagesCents := 1000000}]} == 0)

-- personal, medical only (P02): personal injury limited to medical expenses
#guard (parentLiabilityCents {parentHasCustodyAndControl := true, torts := [{harm := Harm.personal, willful := true, damagesCents := 5000000, medicalExpensesCents := 1000000}]} == 1000000)

-- personal, medical over cap (P02): medical expenses capped at $25,000
#guard (parentLiabilityCents {parentHasCustodyAndControl := true, torts := [{harm := Harm.personal, willful := true, damagesCents := 5000000, medicalExpensesCents := 3000000}]} == 2500000)

-- personal, no medical (P02): no medical expenses, nothing imputed
#guard (parentLiabilityCents {parentHasCustodyAndControl := true, torts := [{harm := Harm.personal, willful := true, damagesCents := 1000000, medicalExpensesCents := 0}]} == 0)

-- defacement over cap (P04): defacement capped at $25,000
#guard (parentLiabilityCents {parentHasCustodyAndControl := true, torts := [{harm := Harm.defacement, willful := true, damagesCents := 3000000}]} == 2500000)

-- defacement under cap (P04): under cap
#guard (parentLiabilityCents {parentHasCustodyAndControl := true, torts := [{harm := Harm.defacement, willful := true, damagesCents := 1234500}]} == 1234500)

-- adjusted cap, under it (P05 P08): cap at time of act is $40,000
#guard (parentLiabilityCents {parentHasCustodyAndControl := true, torts := [{harm := Harm.property, willful := true, damagesCents := 3500000, capAtTimeOfActCents := 4000000}]} == 3500000)

-- adjusted cap, defacement over (P04 P05 P08): capped at the cap in force when committed
#guard (parentLiabilityCents {parentHasCustodyAndControl := true, torts := [{harm := Harm.defacement, willful := true, damagesCents := 4500000, capAtTimeOfActCents := 4100000}]} == 4100000)

-- two torts each capped separately (P02): cap is per tort
#guard (parentLiabilityCents {parentHasCustodyAndControl := true, torts := [{harm := Harm.property, willful := true, damagesCents := 2000000}, {harm := Harm.property, willful := true, damagesCents := 2000000}]} == 4000000)

-- two torts both over cap (P02 P04): each capped at $25,000
#guard (parentLiabilityCents {parentHasCustodyAndControl := true, torts := [{harm := Harm.property, willful := true, damagesCents := 3000000}, {harm := Harm.defacement, willful := true, damagesCents := 3000000}]} == 5000000)

-- willful and non-willful (P01 P02): only the willful tort counts, capped
#guard (parentLiabilityCents {parentHasCustodyAndControl := true, torts := [{harm := Harm.property, willful := true, damagesCents := 3000000}, {harm := Harm.property, willful := false, damagesCents := 1000000}]} == 2500000)

-- no torts (P01): nothing to impute
#guard (parentLiabilityCents {parentHasCustodyAndControl := true, torts := []} == 0)

-- personal plus property mix (P01 P02): 500000 medical + 700000 property
#guard (parentLiabilityCents {parentHasCustodyAndControl := true, torts := [{harm := Harm.personal, willful := true, damagesCents := 9000000, medicalExpensesCents := 500000}, {harm := Harm.property, willful := true, damagesCents := 700000}]} == 1200000)

end CaliforniaLaw.CIV.S1714_1
