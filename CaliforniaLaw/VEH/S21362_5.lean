/-!
# Vehicle Code § 21362.5

Status: **passed**

## The law

Stats. 2021, Ch. 615, Sec. 425 (AB 474, 2021-22 session). In force from 2023-01-01.

**P01** (a) (1) Railroad and rail transit grade crossings may be equipped with an automated rail crossing enforcement system if the system is identified by signs clearly indicating the system’s presence and visible to traffic approaching from each direction.

**P02** (2) Only a governmental agency, in cooperation with a law enforcement agency, may operate an automated rail crossing enforcement system.

**P03** (b) Notwithstanding Article 1 (commencing with Section 7922.500) and Article 2 (commencing with Section 7922.525) of Chapter 1 of Part 3 of Division 10 of Title 1 of the Government Code,
or any other provision of law, photographic records made by an automated rail crossing enforcement system shall be confidential, and shall be made available only to governmental agencies and law enforcement agencies for the purposes of this section.
-/

/-!
## Choices made where the text is open

- "Operate ... in cooperation with a law enforcement agency": read as both operator-is-government-agency and cooperation required; whether the cooperation must be formal is for a person to decide.
- Whether a request by a law enforcement agency also needs the "purposes of this section" test (read as yes for both requester types).
- A system somewhere other than a railroad or rail transit grade crossing: the section only authorizes systems at grade crossings and says nothing about other locations.
- Whether records may be released when the system itself was not lawfully equipped or operated.
-/

/-!
## Points a checker marked as unclear or missing

- P02 could be read so that a law enforcement agency, being itself a governmental agency, satisfies the cooperation requirement on its own. The code uses two independent booleans, which handles either reading as long as the facts are entered correctly.
-/

namespace CaliforniaLaw.VEH.S21362_5

/-- Who is asking for photographic records (P03). -/
inductive Requester where
  /-- A governmental agency. -/
  | governmentAgency
  /-- A law enforcement agency. -/
  | lawEnforcementAgency
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about an automated rail crossing enforcement system. -/
structure Case where
  /-- The system is at a railroad or rail transit grade crossing (P01). -/
  atGradeCrossing : Bool := true
  /-- Signs clearly indicate the system's presence (P01). -/
  signsClearlyIndicate : Bool := false
  /-- Signs are visible to traffic approaching from each direction (P01). -/
  signsVisibleFromEachDirection : Bool := false
  /-- The operator is a governmental agency (P02). -/
  operatorIsGovernmentAgency : Bool := false
  /-- The operator operates in cooperation with a law enforcement agency (P02). -/
  operatesWithLawEnforcement : Bool := false
  /-- Who requests the photographic records (P03). -/
  requester : Requester := Requester.other
  /-- The request is for the purposes of this section (P03). -/
  requestForPurposesOfSection : Bool := false
  deriving DecidableEq, Repr

/- "Railroad and rail transit grade crossings may be equipped with an automated rail crossing
enforcement system if the system is identified by signs clearly indicating the system's presence
and visible to traffic approaching from each direction." / "Only a governmental agency, in
cooperation with a law enforcement agency, may operate an automated rail crossing enforcement system."
Plainest reading: all conditions must hold. -/
/-- Whether the system may lawfully be equipped and operated: signs condition (P01) and operator condition (P02). Does NOT cover enforcement or fines. -/
def systemPermitted (c : Case) : Bool :=
  c.atGradeCrossing && c.signsClearlyIndicate && c.signsVisibleFromEachDirection
    && c.operatorIsGovernmentAgency && c.operatesWithLawEnforcement

/- "photographic records ... shall be confidential, and shall be made available only to governmental
agencies and law enforcement agencies for the purposes of this section." -/
/-- Whether the photographic records may be made available to the requester (P03). Does NOT cover other uses. -/
def recordsMayBeReleased (c : Case) : Bool :=
  (match c.requester with
    | Requester.governmentAgency => true
    | Requester.lawEnforcementAgency => true
    | Requester.other => false) && c.requestForPurposesOfSection

#guard systemPermitted { signsClearlyIndicate := true, signsVisibleFromEachDirection := true, operatorIsGovernmentAgency := true, operatesWithLawEnforcement := true } = true
#guard systemPermitted { signsClearlyIndicate := true, signsVisibleFromEachDirection := false, operatorIsGovernmentAgency := true, operatesWithLawEnforcement := true } = false
#guard systemPermitted { signsClearlyIndicate := false, signsVisibleFromEachDirection := true, operatorIsGovernmentAgency := true, operatesWithLawEnforcement := true } = false
#guard systemPermitted { signsClearlyIndicate := true, signsVisibleFromEachDirection := true, operatorIsGovernmentAgency := false, operatesWithLawEnforcement := true } = false
#guard systemPermitted { signsClearlyIndicate := true, signsVisibleFromEachDirection := true, operatorIsGovernmentAgency := true, operatesWithLawEnforcement := false } = false
#guard systemPermitted { atGradeCrossing := false, signsClearlyIndicate := true, signsVisibleFromEachDirection := true, operatorIsGovernmentAgency := true, operatesWithLawEnforcement := true } = false
#guard recordsMayBeReleased { requester := Requester.governmentAgency, requestForPurposesOfSection := true } = true
#guard recordsMayBeReleased { requester := Requester.lawEnforcementAgency, requestForPurposesOfSection := true } = true
#guard recordsMayBeReleased { requester := Requester.other, requestForPurposesOfSection := true } = false
#guard recordsMayBeReleased { requester := Requester.governmentAgency, requestForPurposesOfSection := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01 P02): signs and operator conditions met
#guard (systemPermitted {signsClearlyIndicate := true, signsVisibleFromEachDirection := true, operatorIsGovernmentAgency := true, operatesWithLawEnforcement := true} == true)

-- defaults (P01 P02): no signs, no operator
#guard (systemPermitted {} == false)

-- signs not clear (P01): signs must clearly indicate
#guard (systemPermitted {signsClearlyIndicate := false, signsVisibleFromEachDirection := true, operatorIsGovernmentAgency := true, operatesWithLawEnforcement := true} == false)

-- signs not visible each direction (P01): visible from each direction
#guard (systemPermitted {signsClearlyIndicate := true, signsVisibleFromEachDirection := false, operatorIsGovernmentAgency := true, operatesWithLawEnforcement := true} == false)

-- private operator (P02): only a governmental agency
#guard (systemPermitted {signsClearlyIndicate := true, signsVisibleFromEachDirection := true, operatorIsGovernmentAgency := false, operatesWithLawEnforcement := true} == false)

-- agency without law enforcement (P02): in cooperation with law enforcement
#guard (systemPermitted {signsClearlyIndicate := true, signsVisibleFromEachDirection := true, operatorIsGovernmentAgency := true, operatesWithLawEnforcement := false} == false)

-- signs ok, no operator conditions (P01 P02): operator conditions fail
#guard (systemPermitted {signsClearlyIndicate := true, signsVisibleFromEachDirection := true} == false)

-- government agency, purpose (P03): available to governmental agencies for section purposes
#guard (recordsMayBeReleased {signsClearlyIndicate := true, signsVisibleFromEachDirection := true, operatorIsGovernmentAgency := true, operatesWithLawEnforcement := true, requester := Requester.governmentAgency, requestForPurposesOfSection := true} == true)

-- law enforcement, purpose (P03): available to law enforcement for section purposes
#guard (recordsMayBeReleased {signsClearlyIndicate := true, signsVisibleFromEachDirection := true, operatorIsGovernmentAgency := true, operatesWithLawEnforcement := true, requester := Requester.lawEnforcementAgency, requestForPurposesOfSection := true} == true)

-- other, purpose (P03): confidential; only agencies
#guard (recordsMayBeReleased {signsClearlyIndicate := true, signsVisibleFromEachDirection := true, operatorIsGovernmentAgency := true, operatesWithLawEnforcement := true, requester := Requester.other, requestForPurposesOfSection := true} == false)

-- government agency, other purpose (P03): only for purposes of this section
#guard (recordsMayBeReleased {signsClearlyIndicate := true, signsVisibleFromEachDirection := true, operatorIsGovernmentAgency := true, operatesWithLawEnforcement := true, requester := Requester.governmentAgency, requestForPurposesOfSection := false} == false)

-- law enforcement, other purpose (P03): only for purposes of this section
#guard (recordsMayBeReleased {signsClearlyIndicate := true, signsVisibleFromEachDirection := true, operatorIsGovernmentAgency := true, operatesWithLawEnforcement := true, requester := Requester.lawEnforcementAgency, requestForPurposesOfSection := false} == false)

-- other, other purpose (P03): neither
#guard (recordsMayBeReleased {signsClearlyIndicate := true, signsVisibleFromEachDirection := true, operatorIsGovernmentAgency := true, operatesWithLawEnforcement := true, requester := Requester.other, requestForPurposesOfSection := false} == false)

end CaliforniaLaw.VEH.S21362_5
