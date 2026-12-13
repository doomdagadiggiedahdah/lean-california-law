/-!
# Code of Civil Procedure § 483.012

Status: **passed**

## The law

Stats. 1997, Ch. 222, Sec. 3 (AB 1258, 1997-98 session). In force from 1998-01-01.

**P01** Subject to the restrictions of Sections 580b and 580d, in an action to foreclose a mortgage or deed of trust on real property or an estate for years therein, pursuit of any remedy provided by this title shall not constitute an action for the recovery of a debt for purposes of subdivision (a) of Section 726 or a failure to comply with any other statutory or judicial requirement to proceed first against security.
-/

/-!
## Choices made where the text is open

- "Subject to the restrictions of Sections 580b and 580d": I read this as removing the protection whenever either section applies. It might instead only limit the protection in part. Please confirm.
- Foreclosure action, remedy under this title, and Section 580b or 580d restrictions apply: "subject to the restrictions" does not say whether the protection is lost entirely, and the contents of 580b/580d are not in the section.
-/

/-!
## Points a checker marked as unclear or missing

- 'Subject to the restrictions of Sections 580b and 580d' -- the code withdraws the whole protection whenever either section applies. Another reading is that the protection still holds and 580b/580d restrictions apply on top of it. The section text does not settle this.
- the content of the 580b/580d restrictions is not in this section, so whether they actually conflict with the result cannot be expressed.
-/

namespace CaliforniaLaw.CCP.S483_012

/-- Facts about a creditor's pursuit of a remedy. -/
structure Case where
  /-- P01: the action is one to foreclose a mortgage or deed of trust on real property or an estate for years in it. -/
  isForeclosureAction : Bool := false
  /-- P01: the remedy pursued is one provided by this title (attachment title). -/
  remedyUnderThisTitle : Bool := false
  /-- P01: the restrictions of Section 580b apply to the situation. -/
  section580bApplies : Bool := false
  /-- P01: the restrictions of Section 580d apply to the situation. -/
  section580dApplies : Bool := false
  deriving DecidableEq, Repr

/-- True if pursuing the remedy is NOT treated as an action for recovery of a debt under Section 726(a) nor as a failure to proceed first against security (P01). Does NOT cover the content of 580b/580d restrictions. -/
-- "Subject to the restrictions of Sections 580b and 580d, in an action to foreclose a mortgage or deed of trust on real property or an estate for years therein, pursuit of any remedy provided by this title shall not constitute an action for the recovery of a debt ..."
-- Plainest reading: if either 580b or 580d restriction applies, this protection is not given.
def notDebtAction (c : Case) : Bool :=
  c.isForeclosureAction && c.remedyUnderThisTitle && !c.section580bApplies && !c.section580dApplies

#guard notDebtAction {} = false
#guard notDebtAction { isForeclosureAction := true, remedyUnderThisTitle := true } = true
#guard notDebtAction { isForeclosureAction := true, remedyUnderThisTitle := false } = false
#guard notDebtAction { isForeclosureAction := false, remedyUnderThisTitle := true } = false
#guard notDebtAction { isForeclosureAction := true, remedyUnderThisTitle := true, section580bApplies := true } = false
#guard notDebtAction { isForeclosureAction := true, remedyUnderThisTitle := true, section580dApplies := true } = false
#guard notDebtAction { isForeclosureAction := true, remedyUnderThisTitle := true, section580bApplies := true, section580dApplies := true } = false
#guard notDebtAction { isForeclosureAction := true, remedyUnderThisTitle := true, section580bApplies := false, section580dApplies := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- foreclosure, remedy under title, no 580 restrictions (P01): core rule
#guard (notDebtAction {isForeclosureAction := true, remedyUnderThisTitle := true} == true)

-- not foreclosure action (P01): rule only in foreclosure actions
#guard (notDebtAction {isForeclosureAction := false, remedyUnderThisTitle := true} == false)

-- remedy not under this title (P01): only remedies provided by this title
#guard (notDebtAction {isForeclosureAction := true, remedyUnderThisTitle := false} == false)

-- neither (P01): neither condition met
#guard (notDebtAction {} == false)

-- not foreclosure, 580b applies (P01): rule does not apply
#guard (notDebtAction {isForeclosureAction := false, remedyUnderThisTitle := true, section580bApplies := true} == false)

-- not foreclosure, 580d applies (P01): rule does not apply
#guard (notDebtAction {isForeclosureAction := false, remedyUnderThisTitle := true, section580dApplies := true} == false)

-- remedy outside title, 580b (P01): rule does not apply
#guard (notDebtAction {isForeclosureAction := true, remedyUnderThisTitle := false, section580bApplies := true} == false)

-- remedy outside title, 580d (P01): rule does not apply
#guard (notDebtAction {isForeclosureAction := true, remedyUnderThisTitle := false, section580dApplies := true} == false)

-- remedy outside title, both 580 (P01): rule does not apply
#guard (notDebtAction {isForeclosureAction := true, remedyUnderThisTitle := false, section580bApplies := true, section580dApplies := true} == false)

-- not foreclosure, both 580 (P01): rule does not apply
#guard (notDebtAction {isForeclosureAction := false, remedyUnderThisTitle := true, section580bApplies := true, section580dApplies := true} == false)

-- neither, 580b (P01): rule does not apply
#guard (notDebtAction {section580bApplies := true} == false)

-- neither, 580d (P01): rule does not apply
#guard (notDebtAction {section580dApplies := true} == false)

end CaliforniaLaw.CCP.S483_012
