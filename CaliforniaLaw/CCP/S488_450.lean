/-!
# Code of Civil Procedure § 488.450

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 1.5 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** To attach a security, the levying officer shall comply with Section 8112 of the Commercial Code.

**P02** The legal process referred to in Section 8112 of the Commercial Code means the legal process required by the state in which the chief executive office of the issuer of the security is located and, where that state is California, means personal service by the levying officer of a copy of the writ of attachment and notice of attachment on the person who is to be served.
-/

/-!
## Choices made where the text is open

- Where the issuer's chief executive office is outside California (including outside the United States), the process is whatever that place requires; the section says "state", and I used the header's otherState for every non-California case.
- Which person is "the person who is to be served" for a security is not stated here (it comes from Commercial Code 8112, which is not in the source).
- If the issuer's chief executive office cannot be determined, the section gives no rule; the header has no fact for this.
-/

/-!
## Points a checker marked as unclear or missing

- The code names the required process but cannot check whether a given service complied (e.g. mail instead of personal service, only one of writ/notice served, or service by someone other than the levying officer).
-/

namespace CaliforniaLaw.CCP.S488_450

/-- Where the issuer's chief executive office is. (P02) -/
inductive IssuerState where
  /-- The chief executive office of the issuer of the security is in California. -/
  | california
  /-- It is in another state. -/
  | otherState
  deriving DecidableEq, Repr

/-- What legal process is required. -/
inductive Process where
  /-- Personal service by the levying officer of a copy of the writ of attachment and notice of attachment on the person to be served. -/
  | personalServiceByLevyingOfficer
  /-- Whatever legal process the other state requires. -/
  | otherStateProcess
  deriving DecidableEq, Repr

/-- Facts about attaching a security. -/
structure Case where
  /-- State where the issuer's chief executive office is located. (P02) -/
  issuerState : IssuerState := IssuerState.california
  deriving DecidableEq, Repr

/-- The legal process the levying officer must use under Commercial Code 8112 to attach the security. Does not cover the content of other states' rules. (P01, P02) -/
/- "To attach a security, the levying officer shall comply with Section 8112 of the Commercial Code. The legal process referred to in Section 8112 of the Commercial Code means the legal process required by the state in which the chief executive office of the issuer of the security is located and, where that state is California, means personal service by the levying officer of a copy of the writ of attachment and notice of attachment on the person who is to be served." -/
def requiredProcess (c : Case) : Process :=
  match c.issuerState with
  | IssuerState.california => Process.personalServiceByLevyingOfficer
  | IssuerState.otherState => Process.otherStateProcess

#guard requiredProcess { } == Process.personalServiceByLevyingOfficer
#guard requiredProcess { issuerState := IssuerState.california } == Process.personalServiceByLevyingOfficer
#guard requiredProcess { issuerState := IssuerState.otherState } == Process.otherStateProcess
#guard requiredProcess { issuerState := IssuerState.california } != Process.otherStateProcess
#guard requiredProcess { issuerState := IssuerState.otherState } != Process.personalServiceByLevyingOfficer
#guard (requiredProcess { issuerState := IssuerState.california } == requiredProcess { }) == true
#guard (requiredProcess { issuerState := IssuerState.otherState } == requiredProcess { }) == false
#guard requiredProcess ({ issuerState := IssuerState.otherState } : Case) == Process.otherStateProcess

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- issuer in California (P01 P02): California means personal service by levying officer
#guard (requiredProcess {issuerState := IssuerState.california} == Process.personalServiceByLevyingOfficer)

-- issuer in other state (P01 P02): process required by that state
#guard (requiredProcess {issuerState := IssuerState.otherState} == Process.otherStateProcess)

-- default case is California (P02): default issuer state is California
#guard (decide (requiredProcess {} = Process.personalServiceByLevyingOfficer))

-- California not other-state process (P02): California rule is personal service
#guard (requiredProcess {issuerState := IssuerState.california} != Process.otherStateProcess)

-- other state not personal service (P02): other state's process governs
#guard (requiredProcess {issuerState := IssuerState.otherState} != Process.personalServiceByLevyingOfficer)

-- California via decide (P01 P02): personal service in California
#guard (decide (requiredProcess {issuerState := IssuerState.california} = Process.personalServiceByLevyingOfficer))

-- other state via decide (P01 P02): state of chief executive office
#guard (decide (requiredProcess {issuerState := IssuerState.otherState} = Process.otherStateProcess))

-- other state not equal default-case (P02): different states give different processes
#guard (requiredProcess {issuerState := IssuerState.otherState} != requiredProcess {})

-- California equals default (P02): default is California
#guard (requiredProcess {issuerState := IssuerState.california} == requiredProcess {})

-- other state via decide not personal (P02): not California
#guard (decide (requiredProcess {issuerState := IssuerState.otherState} ≠ Process.personalServiceByLevyingOfficer))

-- California via decide not other (P02): California
#guard (decide (requiredProcess {issuerState := IssuerState.california} ≠ Process.otherStateProcess))

-- both cases together (P01 P02): both rules
#guard (requiredProcess {issuerState := IssuerState.california} == Process.personalServiceByLevyingOfficer && requiredProcess {issuerState := IssuerState.otherState} == Process.otherStateProcess)

end CaliforniaLaw.CCP.S488_450
