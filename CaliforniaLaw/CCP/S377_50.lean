/-!
# Code of Civil Procedure § 377.50

Status: **passed**

## The law

Stats. 1992, Ch. 178, Sec. 20 (SB 1496, 1991-92 session). In force from 1993-01-01.

**P01** An action to establish the decedent’s liability for which the decedent was protected by insurance may be commenced or continued against the decedent’s estate as provided in Chapter 1 (commencing with Section 550) of Part 13 of Division 2 of the Probate Code.
-/

/-!
## Choices made where the text is open

- "As provided in" the Probate Code: I read this as making the Probate Code requirements a condition of proceeding. The text is not clear whether it is a condition or only a pointer to procedure. Please confirm.
-/

/-!
## Points a checker marked as unclear or missing

- the code adds probateCode550RequirementsMet as a precondition. The text says the action may proceed 'as provided in' Probate Code §550 and following. That can be read as a condition or only as a reference to procedure. Making the Probate Code requirements a condition is a fair reading.
- what those Probate Code requirements are, and the limits on recovery, fall outside this section.
-/

namespace CaliforniaLaw.CCP.S377_50

/-- Facts about an action against a decedent's estate (CCP 377.50). -/
structure Case where
  /-- True if the action is brought to establish the decedent's liability (P01). -/
  actionToEstablishDecedentLiability : Bool := false
  /-- True if the decedent was protected by insurance for that liability (P01). -/
  decedentProtectedByInsurance : Bool := false
  /-- True if the requirements of Chapter 1 (commencing with Probate Code Section 550) of Part 13 of Division 2 are met. The section leaves these to the Probate Code (P01). -/
  probateCode550RequirementsMet : Bool := false
  deriving DecidableEq, Repr

/-- True if the action may be commenced or continued against the decedent's estate under this section. It does NOT cover how far recovery is limited, which the Probate Code decides. -/
-- "An action to establish the decedent's liability for which the decedent was protected
-- by insurance may be commenced or continued against the decedent's estate as provided in
-- Chapter 1 (commencing with Section 550) of Part 13 of Division 2 of the Probate Code."
def mayProceedAgainstEstate (c : Case) : Bool :=
  c.actionToEstablishDecedentLiability &&
    c.decedentProtectedByInsurance &&
    c.probateCode550RequirementsMet

#guard mayProceedAgainstEstate { actionToEstablishDecedentLiability := true, decedentProtectedByInsurance := true, probateCode550RequirementsMet := true } = true
#guard mayProceedAgainstEstate { actionToEstablishDecedentLiability := true, decedentProtectedByInsurance := true } = false
#guard mayProceedAgainstEstate { actionToEstablishDecedentLiability := true, probateCode550RequirementsMet := true } = false
#guard mayProceedAgainstEstate { decedentProtectedByInsurance := true, probateCode550RequirementsMet := true } = false
#guard mayProceedAgainstEstate {} = false
#guard mayProceedAgainstEstate { actionToEstablishDecedentLiability := true } = false
#guard mayProceedAgainstEstate { decedentProtectedByInsurance := true } = false
#guard mayProceedAgainstEstate { probateCode550RequirementsMet := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- insured liability, probate requirements met (P01): may be commenced or continued as provided in Probate Code
#guard (mayProceedAgainstEstate {actionToEstablishDecedentLiability := true, decedentProtectedByInsurance := true, probateCode550RequirementsMet := true} == true)

-- not insured (P01): liability must be protected by insurance
#guard (mayProceedAgainstEstate {actionToEstablishDecedentLiability := true, probateCode550RequirementsMet := true} == false)

-- probate requirements not met (P01): only as provided in Chapter 1 of Part 13
#guard (mayProceedAgainstEstate {actionToEstablishDecedentLiability := true, decedentProtectedByInsurance := true} == false)

-- not an action to establish liability (P01): section covers actions to establish decedent's liability
#guard (mayProceedAgainstEstate {decedentProtectedByInsurance := true, probateCode550RequirementsMet := true} == false)

-- defaults (P01): nothing met
#guard (mayProceedAgainstEstate {} == false)

-- only action (P01): no insurance, no probate compliance
#guard (mayProceedAgainstEstate {actionToEstablishDecedentLiability := true} == false)

-- only insured (P01): missing conditions
#guard (mayProceedAgainstEstate {decedentProtectedByInsurance := true} == false)

-- only probate met (P01): missing conditions
#guard (mayProceedAgainstEstate {probateCode550RequirementsMet := true} == false)

-- insured but not action and no probate (P01): missing conditions
#guard (mayProceedAgainstEstate {decedentProtectedByInsurance := true, actionToEstablishDecedentLiability := false, probateCode550RequirementsMet := false} == false)

-- all met, explicit (P01): all conditions
#guard (decide (mayProceedAgainstEstate {actionToEstablishDecedentLiability := true, decedentProtectedByInsurance := true, probateCode550RequirementsMet := true} = true))

-- action and probate, no insurance (explicit false) (P01): insurance required
#guard (mayProceedAgainstEstate {actionToEstablishDecedentLiability := true, decedentProtectedByInsurance := false, probateCode550RequirementsMet := true} == false)

-- insured action, probate explicitly unmet (P01): probate compliance required
#guard (mayProceedAgainstEstate {actionToEstablishDecedentLiability := true, decedentProtectedByInsurance := true, probateCode550RequirementsMet := false} == false)

end CaliforniaLaw.CCP.S377_50
