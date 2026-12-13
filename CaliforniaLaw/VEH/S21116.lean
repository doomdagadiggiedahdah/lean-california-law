/-!
# Vehicle Code § 21116

Status: **passed**

## The law

Stats. 1971, Ch. 1361. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** (a) No person shall drive any motor vehicle upon a roadway located on a levee, canal bank, natural watercourse bank, or pipeline right-of-way if the responsibility for maintenance of the levee, canal bank, natural watercourse bank, or pipeline right-of-way is vested in the state or in a reclamation, levee, drainage, water or irrigation district, or other local agency, unless such person has received permission to drive upon such roadway from the agency responsible for such maintenance, or unless such roadway has been dedicated as a public right-of-way.

**P02** (b) For this section to be applicable to a particular levee, canal bank, natural watercourse bank, or pipeline right-of-way, the state or other agency having responsibility for maintenance of the levee, canal bank, natural watercourse bank, or pipeline right-of-way shall erect or place appropriate signs giving notice that permission is required to be obtained to drive a motor vehicle thereon and giving notice of any special conditions or regulations that are imposed pursuant to this section and shall prepare and keep available at the principal office of the state agency or other agency affected or of the board of such agency, for examination by all interested persons, a written statement, in conformity with the existing rights of such agency to control access to the roadway, describing the nature of the vehicles, if any, to which such permission might be granted and the conditions, regulations, and procedure for the acquisition of such permission adopted pursuant to this section.

**P03** (c) Nothing in this section prohibits the establishment of bicycle paths or routes (as prescribed by Article 6.5 (commencing with Section 5078) of Chapter 1 of Division 5 of the Public Resources Code) on levees, canal banks, natural watercourse banks, or pipeline rights-of-way.
-/

/-!
## Choices made where the text is open

- P02 says the agency "shall erect or place appropriate signs" and "prepare and keep available" a statement. I required both for the section to apply; the text could be read as requiring only signs. Confirm.
- Whether signs are "appropriate" and the statement is "in conformity with the existing rights of such agency" is left to a court; I take the Boolean facts as given.
- "Permission" and "dedicated as a public right-of-way" are read as two independent exceptions (either one lifts the prohibition).
-/

/-!
## Points a checker marked as unclear or missing

- whether the vehicle is a motor vehicle is not an input; it is assumed by the Case description. P03 (bicycle paths) creates no prohibition.
-/

namespace CaliforniaLaw.VEH.S21116

/-- Facts about a person driving a motor vehicle on a roadway (VEH 21116). -/
structure Case where
  /-- P01: the roadway is located on a levee, canal bank, natural watercourse bank, or pipeline right-of-way. -/
  roadwayOnListedBank : Bool := false
  /-- P01: responsibility for maintenance of that levee, bank or right-of-way is vested in the state or in a reclamation, levee, drainage, water or irrigation district, or other local agency. -/
  maintainedByPublicAgency : Bool := false
  /-- P02: the responsible agency has erected or placed appropriate signs giving notice that permission is required and of any special conditions. -/
  signsPosted : Bool := false
  /-- P02: the responsible agency has prepared and keeps available at its principal office (or its board's) the required written statement describing vehicles, conditions and procedure for permission. -/
  writtenStatementAvailable : Bool := false
  /-- P01: the driver has received permission to drive on the roadway from the agency responsible for maintenance. -/
  driverHasPermission : Bool := false
  /-- P01: the roadway has been dedicated as a public right-of-way. -/
  dedicatedPublicRightOfWay : Bool := false
  deriving DecidableEq, Repr

/- P01: "No person shall drive any motor vehicle upon a roadway located on a levee, canal bank, natural watercourse bank, or pipeline right-of-way if the responsibility for maintenance ... is vested in the state or in a ... district, or other local agency, unless such person has received permission ... or unless such roadway has been dedicated as a public right-of-way."
   P02: "For this section to be applicable ... the state or other agency ... shall erect or place appropriate signs ... and shall prepare and keep available ... a written statement".
   Both "unless" clauses are alternative exceptions (either lifts the prohibition). Signs AND statement are both required for applicability. -/
/-- True when driving the motor vehicle on this roadway is prohibited by this section (P01, with P02 as a condition of applicability). False when the section does not prohibit it. Does NOT cover other laws or penalties; bicycle paths (P03) are not addressed. -/
def prohibited (c : Case) : Bool :=
  c.roadwayOnListedBank && c.maintainedByPublicAgency && c.signsPosted && c.writtenStatementAvailable
    && !(c.driverHasPermission || c.dedicatedPublicRightOfWay)

#guard prohibited { roadwayOnListedBank := true, maintainedByPublicAgency := true, signsPosted := true, writtenStatementAvailable := true } = true
#guard prohibited { roadwayOnListedBank := true, maintainedByPublicAgency := true, signsPosted := true, writtenStatementAvailable := true, driverHasPermission := true } = false
#guard prohibited { roadwayOnListedBank := true, maintainedByPublicAgency := true, signsPosted := true, writtenStatementAvailable := true, dedicatedPublicRightOfWay := true } = false
#guard prohibited { roadwayOnListedBank := true, maintainedByPublicAgency := true, signsPosted := true, writtenStatementAvailable := true, driverHasPermission := true, dedicatedPublicRightOfWay := true } = false
#guard prohibited { roadwayOnListedBank := true, maintainedByPublicAgency := true, signsPosted := false, writtenStatementAvailable := true } = false
#guard prohibited { roadwayOnListedBank := true, maintainedByPublicAgency := true, signsPosted := true, writtenStatementAvailable := false } = false
#guard prohibited { roadwayOnListedBank := false, maintainedByPublicAgency := true, signsPosted := true, writtenStatementAvailable := true } = false
#guard prohibited { roadwayOnListedBank := true, maintainedByPublicAgency := false, signsPosted := true, writtenStatementAvailable := true } = false
#guard prohibited {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions, no permission (P01 P02): prohibited
#guard (prohibited {roadwayOnListedBank := true, maintainedByPublicAgency := true, signsPosted := true, writtenStatementAvailable := true} == true)

-- not on listed bank (P01): not a listed roadway
#guard (prohibited {roadwayOnListedBank := false, maintainedByPublicAgency := true, signsPosted := true, writtenStatementAvailable := true} == false)

-- not public maintenance (P01): maintenance not vested in agency
#guard (prohibited {roadwayOnListedBank := true, maintainedByPublicAgency := false, signsPosted := true, writtenStatementAvailable := true} == false)

-- no signs (P02): signs condition of applicability
#guard (prohibited {roadwayOnListedBank := true, maintainedByPublicAgency := true, signsPosted := false, writtenStatementAvailable := true} == false)

-- no written statement (P02): statement condition of applicability
#guard (prohibited {roadwayOnListedBank := true, maintainedByPublicAgency := true, signsPosted := true, writtenStatementAvailable := false} == false)

-- has permission (P01): permission exception
#guard (prohibited {roadwayOnListedBank := true, maintainedByPublicAgency := true, signsPosted := true, writtenStatementAvailable := true, driverHasPermission := true} == false)

-- dedicated right-of-way (P01): dedication exception
#guard (prohibited {roadwayOnListedBank := true, maintainedByPublicAgency := true, signsPosted := true, writtenStatementAvailable := true, dedicatedPublicRightOfWay := true} == false)

-- permission and dedicated (P01): both exceptions
#guard (prohibited {roadwayOnListedBank := true, maintainedByPublicAgency := true, signsPosted := true, writtenStatementAvailable := true, driverHasPermission := true, dedicatedPublicRightOfWay := true} == false)

-- permission, no signs (P01 P02): not prohibited either way
#guard (prohibited {roadwayOnListedBank := true, maintainedByPublicAgency := true, signsPosted := false, writtenStatementAvailable := true, driverHasPermission := true} == false)

-- nothing (P01): no facts
#guard (prohibited {} == false)

-- not maintained, no signs (P01 P02): two failures
#guard (prohibited {roadwayOnListedBank := true, maintainedByPublicAgency := false, signsPosted := false, writtenStatementAvailable := true} == false)

-- dedicated, not on bank (P01): not applicable
#guard (prohibited {roadwayOnListedBank := false, maintainedByPublicAgency := true, signsPosted := true, writtenStatementAvailable := true, dedicatedPublicRightOfWay := true} == false)

end CaliforniaLaw.VEH.S21116
