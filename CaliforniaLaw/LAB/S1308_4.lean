/-!
# Labor Code § 1308.4

Status: **passed**

## The law

Stats. 1994, Ch. 1175, Sec. 22 (AB 1900, 1993-94 session). In force from 1995-01-01.

**P01** The Labor Commissioner may revoke, suspend, or refuse to renew any registration under Section 1308.2 or 1308.3 when any of the following have occurred:

**P02** (a) The registrant or any agent of the registrant has violated or failed to comply with Section 1308.2 or 1308.3.

**P03** (b) The registrant has made any misrepresentation or false statement in his or her application for registration under Section 1308.2 or 1308.3.

**P04** (c) The registrant has operated in a manner substantially different from the conditions of operation stated in the application for registration.

**P05** (d) The registrant, or any agent of the registrant, has been found by a court of law or the Labor Commissioner to have violated, or willfully aided or abetted any person in the violation of, any law of this state regulating the employment of minors, the payment of wages to minors, or the conditions, terms, or places of employment affecting the health and safety of minors.

**P06** (e) The registrant has been found, by a court of law or the Secretary of Labor, to have violated any provision of the child labor provisions set forth in Section 12 of the federal Fair Labor Standards Act of 1938, as amended (29 U.S.C.

**P07** Sec. 212).
-/

/-!
## Points a checker marked as unclear or missing

- P02/P05 (registrant or agent), P05 (finding by court or Labor Commissioner, willful aiding) and P06 (finding by court or Secretary of Labor) are folded into single Booleans; the field docs carry these limits, so the disjunction over grounds matches P01.
-/

namespace CaliforniaLaw.LAB.S1308_4

/-- Facts for Labor Code 1308.4 (grounds to revoke, suspend or refuse to renew registration). -/
structure Case where
  /-- P01: the registration is under Section 1308.2 or 1308.3. -/
  registrationUnder1308_2or3 : Bool := true
  /-- P02: the registrant or an agent violated or failed to comply with 1308.2 or 1308.3. -/
  violatedRegistrationLaw : Bool := false
  /-- P03: the registrant made a misrepresentation or false statement in the application. -/
  misrepresentedInApplication : Bool := false
  /-- P04: the registrant operated in a manner substantially different from the application's stated conditions. -/
  operatedDifferentlyFromApplication : Bool := false
  /-- P05: the registrant or an agent was found by a court or the Labor Commissioner to have violated, or willfully aided a violation of, a California law on minors' employment, wages, or health and safety conditions. -/
  foundViolatingStateMinorLaw : Bool := false
  /-- P06, P07: the registrant was found by a court or the Secretary of Labor to have violated the child labor provisions of FLSA Section 12 (29 U.S.C. 212). -/
  foundViolatingFederalChildLabor : Bool := false
  deriving DecidableEq, Repr

/-- Whether the Labor Commissioner may revoke, suspend, or refuse to renew the registration (true if any ground applies). The Commissioner's choice among the three actions is not covered. -/
-- "The Labor Commissioner may revoke, suspend, or refuse to renew any registration under
-- Section 1308.2 or 1308.3 when any of the following have occurred: (a) ... violated or failed
-- to comply ... (b) ... misrepresentation or false statement ... (c) ... operated in a manner
-- substantially different ... (d) ... found by a court of law or the Labor Commissioner ...
-- (e) ... found, by a court of law or the Secretary of Labor ..."
-- "Any of" the grounds: the grounds are alternatives, joined by the registration condition.
def mayActAgainstRegistration (c : Case) : Bool :=
  c.registrationUnder1308_2or3 &&
    (c.violatedRegistrationLaw || c.misrepresentedInApplication ||
     c.operatedDifferentlyFromApplication || c.foundViolatingStateMinorLaw ||
     c.foundViolatingFederalChildLabor)

#guard mayActAgainstRegistration {} == false
#guard mayActAgainstRegistration { violatedRegistrationLaw := true } == true
#guard mayActAgainstRegistration { misrepresentedInApplication := true } == true
#guard mayActAgainstRegistration { operatedDifferentlyFromApplication := true } == true
#guard mayActAgainstRegistration { foundViolatingStateMinorLaw := true } == true
#guard mayActAgainstRegistration { foundViolatingFederalChildLabor := true } == true
#guard mayActAgainstRegistration { registrationUnder1308_2or3 := false, violatedRegistrationLaw := true } == false
#guard mayActAgainstRegistration { violatedRegistrationLaw := true, misrepresentedInApplication := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no grounds (P01): none of the grounds occurred
#guard (mayActAgainstRegistration {} == false)

-- violated 1308.2 or 1308.3 (P01 P02): ground (a)
#guard (mayActAgainstRegistration {violatedRegistrationLaw := true} == true)

-- misrepresentation in application (P01 P03): ground (b)
#guard (mayActAgainstRegistration {misrepresentedInApplication := true} == true)

-- operated differently (P01 P04): ground (c)
#guard (mayActAgainstRegistration {operatedDifferentlyFromApplication := true} == true)

-- state minor law violation (P01 P05): ground (d)
#guard (mayActAgainstRegistration {foundViolatingStateMinorLaw := true} == true)

-- federal child labor violation (P01 P06 P07): ground (e)
#guard (mayActAgainstRegistration {foundViolatingFederalChildLabor := true} == true)

-- two grounds (P01 P03 P05): any ground suffices
#guard (mayActAgainstRegistration {misrepresentedInApplication := true, foundViolatingStateMinorLaw := true} == true)

-- all grounds (P01 P02 P03 P04 P05 P06): grounds present
#guard (mayActAgainstRegistration {violatedRegistrationLaw := true, misrepresentedInApplication := true, operatedDifferentlyFromApplication := true, foundViolatingStateMinorLaw := true, foundViolatingFederalChildLabor := true} == true)

-- other registration with ground (P01 P02): power covers only registrations under 1308.2 or 1308.3
#guard (mayActAgainstRegistration {registrationUnder1308_2or3 := false, violatedRegistrationLaw := true} == false)

-- other registration federal ground (P01 P06): power covers only registrations under 1308.2 or 1308.3
#guard (mayActAgainstRegistration {registrationUnder1308_2or3 := false, foundViolatingFederalChildLabor := true} == false)

-- other registration no ground (P01): no registration covered and no ground
#guard (mayActAgainstRegistration {registrationUnder1308_2or3 := false} == false)

-- operated differently and federal (P04 P06): any ground suffices
#guard (mayActAgainstRegistration {operatedDifferentlyFromApplication := true, foundViolatingFederalChildLabor := true} == true)

end CaliforniaLaw.LAB.S1308_4
