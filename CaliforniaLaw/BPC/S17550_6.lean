/-!
# Business and Professions Code § 17550.6

Status: **passed**

## The law

Stats. 1994, Ch. 1123, Sec. 2 (AB 918, 1993-94 session). In force from 1995-01-01.

**P01** “Officially appointed agent” means an agent expressly appointed as such, without reservation, for a specified time period, in a written instrument executed by the principal or an authorized representative of the principal.

**P02** The written instrument shall identify the current name, address, and telephone numbers of the principal and agent.
-/

/-!
## Choices made where the text is open

- Is the P02 identification (current name, address, phone of principal and agent) a condition of being an "officially appointed agent"? Read as NOT: P01 defines the term and P02 is a separate requirement, as the header splits them.
- "Current" in P02 (current as of when?) is not modelled; the header facts only say whether items are stated.
- Whether the P02 telephone numbers are required for both parties is read as yes.
-/

/-!
## Points a checker marked as unclear or missing

- P02 — the code treats the identification of the principal's and agent's name, address and telephone numbers as a separate content requirement (instrumentIdentifiesParties), not as an element of the P01 definition. 'Shall identify' on the instrument supports either reading; separating them is fair.
-/

namespace CaliforniaLaw.BPC.S17550_6

/-- Facts about one written instrument claimed to appoint an agent (BPC 17550.6). -/
structure Case where
  /-- The appointment is made in a written instrument (P01). -/
  isWritten : Bool := false
  /-- The instrument was executed by the principal or an authorized representative of the principal (P01). -/
  executedByPrincipalOrRep : Bool := false
  /-- The agent is expressly appointed as an agent (P01). -/
  expresslyAppointed : Bool := false
  /-- The appointment is made with some reservation; true means a reservation exists (P01). -/
  hasReservation : Bool := false
  /-- The instrument specifies a time period for the appointment (P01). -/
  specifiesTimePeriod : Bool := false
  /-- The instrument states the principal's current name (P02). -/
  principalNameStated : Bool := false
  /-- The instrument states the principal's current address (P02). -/
  principalAddressStated : Bool := false
  /-- The instrument states the principal's current telephone numbers (P02). -/
  principalPhonesStated : Bool := false
  /-- The instrument states the agent's current name (P02). -/
  agentNameStated : Bool := false
  /-- The instrument states the agent's current address (P02). -/
  agentAddressStated : Bool := false
  /-- The instrument states the agent's current telephone numbers (P02). -/
  agentPhonesStated : Bool := false
  deriving DecidableEq, Repr

/-- True if the agent is an "officially appointed agent" under P01 (express, no reservation, specified time period, written, executed by principal or authorized rep). Does NOT cover the identification contents required by P02. -/
-- "'Officially appointed agent' means an agent expressly appointed as such, without
-- reservation, for a specified time period, in a written instrument executed by the
-- principal or an authorized representative of the principal."
def isOfficiallyAppointedAgent (c : Case) : Bool :=
  c.isWritten && c.executedByPrincipalOrRep && c.expresslyAppointed
    && !c.hasReservation && c.specifiesTimePeriod

/-- True if the instrument identifies the current name, address and telephone numbers of both principal and agent (P02). Does NOT decide whether the agent is officially appointed. -/
-- "The written instrument shall identify the current name, address, and telephone
-- numbers of the principal and agent." Both parties need all three items.
def instrumentIdentifiesParties (c : Case) : Bool :=
  c.principalNameStated && c.principalAddressStated && c.principalPhonesStated
    && c.agentNameStated && c.agentAddressStated && c.agentPhonesStated

def appointedCase : Case :=
  { isWritten := true, executedByPrincipalOrRep := true, expresslyAppointed := true,
    specifiesTimePeriod := true }

def identifiedCase : Case :=
  { principalNameStated := true, principalAddressStated := true, principalPhonesStated := true,
    agentNameStated := true, agentAddressStated := true, agentPhonesStated := true }

#guard isOfficiallyAppointedAgent appointedCase
#guard !(isOfficiallyAppointedAgent {})
#guard !(isOfficiallyAppointedAgent { appointedCase with hasReservation := true })
#guard !(isOfficiallyAppointedAgent { appointedCase with isWritten := false })
#guard !(isOfficiallyAppointedAgent { appointedCase with executedByPrincipalOrRep := false })
#guard !(isOfficiallyAppointedAgent { appointedCase with expresslyAppointed := false })
#guard !(isOfficiallyAppointedAgent { appointedCase with specifiesTimePeriod := false })
#guard instrumentIdentifiesParties identifiedCase
#guard !(instrumentIdentifiesParties { identifiedCase with agentPhonesStated := false })
#guard !(instrumentIdentifiesParties { identifiedCase with principalAddressStated := false })
#guard !(instrumentIdentifiesParties appointedCase)

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all P01 elements (P01): express, no reservation, specified period, written, executed by principal
#guard (isOfficiallyAppointedAgent {isWritten := true, executedByPrincipalOrRep := true, expresslyAppointed := true, hasReservation := false, specifiesTimePeriod := true} == true)

-- not written (P01): must be in a written instrument
#guard (isOfficiallyAppointedAgent {isWritten := false, executedByPrincipalOrRep := true, expresslyAppointed := true, specifiesTimePeriod := true} == false)

-- not executed by principal or rep (P01): instrument must be executed by principal or authorized representative
#guard (isOfficiallyAppointedAgent {isWritten := true, executedByPrincipalOrRep := false, expresslyAppointed := true, specifiesTimePeriod := true} == false)

-- not express (P01): must be expressly appointed
#guard (isOfficiallyAppointedAgent {isWritten := true, executedByPrincipalOrRep := true, expresslyAppointed := false, specifiesTimePeriod := true} == false)

-- with reservation (P01): must be without reservation
#guard (isOfficiallyAppointedAgent {isWritten := true, executedByPrincipalOrRep := true, expresslyAppointed := true, hasReservation := true, specifiesTimePeriod := true} == false)

-- no time period (P01): must be for a specified time period
#guard (isOfficiallyAppointedAgent {isWritten := true, executedByPrincipalOrRep := true, expresslyAppointed := true, specifiesTimePeriod := false} == false)

-- appointed but no identification details (P01 P02): P01 definition does not include P02 contents
#guard (isOfficiallyAppointedAgent {isWritten := true, executedByPrincipalOrRep := true, expresslyAppointed := true, specifiesTimePeriod := true} == true)

-- nothing (P01): no elements met
#guard (isOfficiallyAppointedAgent {} == false)

-- all six identification items (P02): name, address and phones of both principal and agent
#guard (instrumentIdentifiesParties {principalNameStated := true, principalAddressStated := true, principalPhonesStated := true, agentNameStated := true, agentAddressStated := true, agentPhonesStated := true} == true)

-- missing principal name (P02): principal name required
#guard (instrumentIdentifiesParties {principalNameStated := false, principalAddressStated := true, principalPhonesStated := true, agentNameStated := true, agentAddressStated := true, agentPhonesStated := true} == false)

-- missing principal address (P02): principal address required
#guard (instrumentIdentifiesParties {principalNameStated := true, principalAddressStated := false, principalPhonesStated := true, agentNameStated := true, agentAddressStated := true, agentPhonesStated := true} == false)

-- missing principal phones (P02): principal telephone numbers required
#guard (instrumentIdentifiesParties {principalNameStated := true, principalAddressStated := true, principalPhonesStated := false, agentNameStated := true, agentAddressStated := true, agentPhonesStated := true} == false)

-- missing agent name (P02): agent name required
#guard (instrumentIdentifiesParties {principalNameStated := true, principalAddressStated := true, principalPhonesStated := true, agentNameStated := false, agentAddressStated := true, agentPhonesStated := true} == false)

-- missing agent address (P02): agent address required
#guard (instrumentIdentifiesParties {principalNameStated := true, principalAddressStated := true, principalPhonesStated := true, agentNameStated := true, agentAddressStated := false, agentPhonesStated := true} == false)

-- missing agent phones (P02): agent telephone numbers required
#guard (instrumentIdentifiesParties {principalNameStated := true, principalAddressStated := true, principalPhonesStated := true, agentNameStated := true, agentAddressStated := true, agentPhonesStated := false} == false)

-- identification complete with no appointment (P02): identification check does not depend on P01
#guard (instrumentIdentifiesParties {isWritten := false, principalNameStated := true, principalAddressStated := true, principalPhonesStated := true, agentNameStated := true, agentAddressStated := true, agentPhonesStated := true} == true)

end CaliforniaLaw.BPC.S17550_6
