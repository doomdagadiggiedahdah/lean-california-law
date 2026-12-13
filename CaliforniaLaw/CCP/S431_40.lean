/-!
# Code of Civil Procedure § 431.40

Status: **passed**

## The law

Stats. 1977, Ch. 93. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** (a) Any provision of law to the contrary notwithstanding, in any action in which the demand, exclusive of interest, or the value of the property in controversy does not exceed one thousand dollars ($1000), the defendant at his option, in lieu of demurrer or other answer, may file a general written denial and a brief statement of any new matter constituting a defense.

**P02** (b) Nothing in this section excuses the defendant from complying with the provisions of law applicable to a cross-complaint, and any cross-complaint of the defendant shall be subject to the requirements applicable in any
other action.

**P03** (c) The general written denial described in subdivision (a) shall be on a blank available at the place of filing and shall be in a form prescribed by the Judicial Council.

**P04** This form need not be verified.
-/

/-!
## Choices made where the text is open

- "the demand ... or the value of the property in controversy does not exceed $1000": if both a demand and a property value exist and only one is within the limit, does the option apply? I required every amount present to be within $1000.
- If neither a demand nor a property value exists, the option is allowed (nothing exceeds the limit). A person may want to confirm.
- Is the form requirement in (c) a condition on the option itself or only a rule of form? I treated it as a condition, as the header does.
- Action with no money demand and no property in controversy (both none): whether the $1000 condition is met vacuously.
- Where the demand is within the limit but property value exceeds it (or vice versa), the text's "demand ... or the value of the property" could be read either way; the answers follow the header's "every applicable amount" rule.
-/

/-!
## Points a checker marked as unclear or missing

- Take an action that has both a demand and property in controversy, where one is within $1000 and the other is not (for example, a demand of $500 and property worth $1500). P01's 'or' could mean that either one being within the limit qualifies. The code requires every amount that is present to be within the limit. Both readings are fair.
- The code makes using the Judicial Council form (P03) a condition of being allowed to file the denial. P03 is phrased as a form requirement, so treating it as a gate is a fair reading.
- audit 1 case 0: Reading 1: when there is no money demand and no property in controversy, nothing exceeds $1000, so the condition is met and the defendant may file the denial, which makes the claim false. Reading 2: the words assume a demand or property value that can be measured against $1000; an action with neither (for example, one seeking only non-monetary relief) falls outside the section, which makes the claim true.
- P02 (cross-complaint requirements) and P04 (no verification) are not modeled. They do not change the eligibility answer.
-/

namespace CaliforniaLaw.CCP.S431_40

/-- Facts about a civil action and a defendant's answer (CCP 431.40). -/
structure Case where
  /-- Amount demanded, exclusive of interest, in cents; `none` if the action demands no sum (P01). -/
  demandCents : Option Nat := none
  /-- Value of the property in controversy in cents; `none` if no property is in controversy (P01). -/
  propertyValueCents : Option Nat := none
  /-- The defendant's general written denial is on the blank form prescribed by the Judicial Council (P03). -/
  usesJudicialCouncilForm : Bool := true
  deriving DecidableEq, Repr

/- Helper: an amount that is present must be at most 100000 cents ($1000); absent means not applicable. -/
def withinLimit (o : Option Nat) : Bool :=
  match o with
  | none => true
  | some n => decide (n ≤ 100000)

/-- True if the defendant may, instead of demurrer or other answer, file a general written denial with a brief statement of new matter: every applicable amount (demand, property value) is at most $1000 (100000 cents) and the prescribed form is used. Does NOT cover cross-complaints (P02), and verification is not required (P04). -/
/- (a) "in any action in which the demand, exclusive of interest, or the value of the property in
   controversy does not exceed one thousand dollars ($1000), the defendant at his option, in lieu of
   demurrer or other answer, may file a general written denial and a brief statement of any new
   matter constituting a defense."
   (c) "The general written denial described in subdivision (a) shall be on a blank available at the
   place of filing and shall be in a form prescribed by the Judicial Council."
   Reading: each amount that exists must be within the limit ("or" read as "whichever applies"). -/
def mayFileGeneralDenial (c : Case) : Bool :=
  withinLimit c.demandCents && withinLimit c.propertyValueCents && c.usesJudicialCouncilForm

/- Tests -/
#guard mayFileGeneralDenial { demandCents := some 100000 } = true
#guard mayFileGeneralDenial { demandCents := some 100001 } = false
#guard mayFileGeneralDenial { demandCents := some 99999 } = true
#guard mayFileGeneralDenial { propertyValueCents := some 100000 } = true
#guard mayFileGeneralDenial { propertyValueCents := some 100001 } = false
#guard mayFileGeneralDenial { demandCents := some 50000, propertyValueCents := some 150000 } = false
#guard mayFileGeneralDenial { demandCents := some 50000, usesJudicialCouncilForm := false } = false
#guard mayFileGeneralDenial { demandCents := some 0 } = true
#guard mayFileGeneralDenial {} = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- demand exactly $1000 (P01 P03): does not exceed $1000
#guard (mayFileGeneralDenial {demandCents := some 100000} == true)

-- demand $1000.01 (P01): exceeds $1000
#guard (mayFileGeneralDenial {demandCents := some 100001} == false)

-- demand $999.99 (P01): under limit
#guard (mayFileGeneralDenial {demandCents := some 99999} == true)

-- property exactly $1000 (P01): does not exceed
#guard (mayFileGeneralDenial {propertyValueCents := some 100000} == true)

-- property $1000.01 (P01): exceeds
#guard (mayFileGeneralDenial {propertyValueCents := some 100001} == false)

-- demand ok, property over (P01): every applicable amount must be within limit
#guard (mayFileGeneralDenial {demandCents := some 50000, propertyValueCents := some 100001} == false)

-- both at limit (P01): both within
#guard (mayFileGeneralDenial {demandCents := some 100000, propertyValueCents := some 100000} == true)

-- form not used (P03): must be on prescribed form
#guard (mayFileGeneralDenial {demandCents := some 50000, usesJudicialCouncilForm := false} == false)

-- demand zero (P01): does not exceed
#guard (mayFileGeneralDenial {demandCents := some 0} == true)

-- demand over, property ok (P01): demand exceeds
#guard (mayFileGeneralDenial {demandCents := some 100001, propertyValueCents := some 50000} == false)

-- at limit but form not used (P01 P03): form required
#guard (mayFileGeneralDenial {demandCents := some 100000, usesJudicialCouncilForm := false} == false)

-- demand large (P01): exceeds
#guard (mayFileGeneralDenial {demandCents := some 2500000} == false)

end CaliforniaLaw.CCP.S431_40
