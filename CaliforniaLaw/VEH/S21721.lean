/-!
# Vehicle Code § 21721

Status: **passed**

## The law

Stats. 2005, Ch. 323, Sec. 4 (AB 1051, 2005-06 session). In force from 2006-01-01.

**P01** (a) A peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, may cause the removal and seizure of a pocket bike, upon the notice to appear for a violation of Section 21720.

**P02** A pocket bike so seized shall be held for a minimum of 48 hours.

**P03** (b) A violator of this section shall be responsible for all costs associated with the removal, seizure, and storage of the pocket bike.

**P04** (c) A city, county, or city and county may adopt a regulation, ordinance, or resolution imposing charges equal to its administrative costs relating to the removal, seizure, and storage costs of a pocket bike.

**P05** The charges shall not exceed the actual costs incurred for the expenses directly related to removing, seizing, and storing a pocket bike.

**P06** (d) An agency shall release a seized pocket bike to the owner, violator, or the violator’s agent after 48 hours, if all of the following conditions are met:

**P07** (1) The violator or authorized agent’s request is made during normal business hours.

**P08** (2) The applicable removal, seizure, and storage costs have been paid by the owner, or any other responsible party.
-/

/-!
## Choices made where the text is open

- P06 "after 48 hours" versus P02 "minimum of 48 hours": read as release required once at least 48 hours have been held (exactly 48 counts).
- P06 "if all of the following conditions are met" is read as requiring P07 and P08 both, plus the requester being owner, violator or agent.
- Whether the P01 seizure authority is a condition of release was left out, as the header says; a person should decide whether release duty needs a valid seizure.
- Charge cap is the lesser of administrative costs and actual direct costs; the text does not say what happens if the ordinance sets charges below both.
- Release at exactly 48 hours: "held for a minimum of 48 hours" suggests 48 suffices, but "release ... after 48 hours" can be read as strictly more than 48.
- Whether the local charge cap is 0 when the bike was not seized by a peace officer upon a notice to appear for a violation of Section 21720; P04-P05 speak of "a pocket bike" without tying the charge to a P01 seizure.
-/

/-!
## Points a checker marked as unclear or missing

- P06 'after 48 hours' could mean strictly more than 48 hours. The code treats exactly 48 hours as enough, which is consistent with P02's 'minimum of 48 hours'.
- P07 refers to 'the violator or authorized agent's request', but P06 also lists the owner as a release recipient. The code accepts a request from any of owner, violator or agent.
-/

namespace CaliforniaLaw.VEH.S21721

/-- A pocket bike seizure (P01-P08). -/
structure Case where
  /-- True if a peace officer (Penal Code ch. 4.5, Title 3, Part 2) removed/seized the bike (P01). -/
  seizedByPeaceOfficer : Bool := false
  /-- True if the seizure was made upon a notice to appear for a violation of Section 21720 (P01). -/
  noticeToAppearForViolation21720 : Bool := false
  /-- Hours the pocket bike has been held since seizure (P02, P06). -/
  hoursHeld : Nat := 0
  /-- True if the person asking for release is the owner, the violator, or the violator's agent (P06). -/
  requesterIsOwnerViolatorOrAgent : Bool := false
  /-- True if the release request was made during normal business hours (P07). -/
  requestDuringBusinessHours : Bool := false
  /-- True if the applicable removal, seizure and storage costs have been paid by the owner or another responsible party (P08). -/
  costsPaid : Bool := false
  /-- True if the city, county, or city and county has adopted a regulation, ordinance or resolution imposing charges (P04). -/
  localChargeOrdinanceAdopted : Bool := false
  /-- The agency's administrative costs relating to removal, seizure and storage, in cents (P04). -/
  administrativeCostsCents : Nat := 0
  /-- Actual costs incurred for expenses directly related to removing, seizing and storing the bike, in cents (P05). -/
  actualDirectCostsCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the agency must release the seized bike now under P06-P08: held at least 48 hours, requester is owner/violator/agent, request in business hours, and costs paid.
Does NOT cover whether the seizure was authorized or other grounds to hold the bike. -/
/- P02: "A pocket bike so seized shall be held for a minimum of 48 hours."
   P06: "An agency shall release a seized pocket bike to the owner, violator, or the violator's agent after 48 hours, if all of the following conditions are met:"
   P07: "The violator or authorized agent's request is made during normal business hours."
   P08: "The applicable removal, seizure, and storage costs have been paid".
   Reading: "after 48 hours" taken as 48 hours or more (matches "minimum of 48 hours"). -/
def mustRelease (c : Case) : Bool :=
  decide (c.hoursHeld ≥ 48) && c.requesterIsOwnerViolatorOrAgent
    && c.requestDuringBusinessHours && c.costsPaid

/-- The maximum charge, in cents, a local government may impose under P04-P05: its administrative costs, but not more than actual direct costs; 0 if no ordinance adopted or no seizure under P01.
Does NOT cover the violator's own liability for costs under P03. -/
/- P04: "may adopt a regulation, ordinance, or resolution imposing charges equal to its administrative costs"
   P05: "The charges shall not exceed the actual costs incurred for the expenses directly related to removing, seizing, and storing a pocket bike." -/
def maxLocalChargeCents (c : Case) : Nat :=
  if c.localChargeOrdinanceAdopted && c.seizedByPeaceOfficer && c.noticeToAppearForViolation21720 then
    min c.administrativeCostsCents c.actualDirectCostsCents
  else 0

#guard mustRelease { hoursHeld := 48, requesterIsOwnerViolatorOrAgent := true, requestDuringBusinessHours := true, costsPaid := true } = true
#guard mustRelease { hoursHeld := 47, requesterIsOwnerViolatorOrAgent := true, requestDuringBusinessHours := true, costsPaid := true } = false
#guard mustRelease { hoursHeld := 100, requesterIsOwnerViolatorOrAgent := true, requestDuringBusinessHours := true, costsPaid := true } = true
#guard mustRelease { hoursHeld := 48, requesterIsOwnerViolatorOrAgent := false, requestDuringBusinessHours := true, costsPaid := true } = false
#guard mustRelease { hoursHeld := 48, requesterIsOwnerViolatorOrAgent := true, requestDuringBusinessHours := false, costsPaid := true } = false
#guard mustRelease { hoursHeld := 48, requesterIsOwnerViolatorOrAgent := true, requestDuringBusinessHours := true, costsPaid := false } = false
#guard maxLocalChargeCents { seizedByPeaceOfficer := true, noticeToAppearForViolation21720 := true, localChargeOrdinanceAdopted := true, administrativeCostsCents := 5000, actualDirectCostsCents := 4000 } = 4000
#guard maxLocalChargeCents { seizedByPeaceOfficer := true, noticeToAppearForViolation21720 := true, localChargeOrdinanceAdopted := true, administrativeCostsCents := 3000, actualDirectCostsCents := 4000 } = 3000
#guard maxLocalChargeCents { seizedByPeaceOfficer := true, noticeToAppearForViolation21720 := true, localChargeOrdinanceAdopted := true, administrativeCostsCents := 4000, actualDirectCostsCents := 4000 } = 4000
#guard maxLocalChargeCents { seizedByPeaceOfficer := true, noticeToAppearForViolation21720 := true, localChargeOrdinanceAdopted := false, administrativeCostsCents := 4000, actualDirectCostsCents := 4000 } = 0
#guard maxLocalChargeCents { seizedByPeaceOfficer := false, noticeToAppearForViolation21720 := true, localChargeOrdinanceAdopted := true, administrativeCostsCents := 4000, actualDirectCostsCents := 4000 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- release at 49 hours, all met (P06 P07 P08): after 48 hours and all conditions met
#guard (mustRelease {seizedByPeaceOfficer := true, noticeToAppearForViolation21720 := true, hoursHeld := 49, requesterIsOwnerViolatorOrAgent := true, requestDuringBusinessHours := true, costsPaid := true} == true)

-- 47 hours (P02 P06): held minimum of 48 hours
#guard (mustRelease {seizedByPeaceOfficer := true, noticeToAppearForViolation21720 := true, hoursHeld := 47, requesterIsOwnerViolatorOrAgent := true, requestDuringBusinessHours := true, costsPaid := true} == false)

-- 0 hours (P02 P06): held minimum of 48 hours
#guard (mustRelease {seizedByPeaceOfficer := true, noticeToAppearForViolation21720 := true, hoursHeld := 0, requesterIsOwnerViolatorOrAgent := true, requestDuringBusinessHours := true, costsPaid := true} == false)

-- 200 hours (P06): well after 48 hours
#guard (mustRelease {seizedByPeaceOfficer := true, noticeToAppearForViolation21720 := true, hoursHeld := 200, requesterIsOwnerViolatorOrAgent := true, requestDuringBusinessHours := true, costsPaid := true} == true)

-- outside business hours (P06 P07): request must be during normal business hours
#guard (mustRelease {seizedByPeaceOfficer := true, noticeToAppearForViolation21720 := true, hoursHeld := 49, requesterIsOwnerViolatorOrAgent := true, requestDuringBusinessHours := false, costsPaid := true} == false)

-- costs not paid (P06 P08): costs must be paid
#guard (mustRelease {seizedByPeaceOfficer := true, noticeToAppearForViolation21720 := true, hoursHeld := 49, requesterIsOwnerViolatorOrAgent := true, requestDuringBusinessHours := true, costsPaid := false} == false)

-- requester not owner/violator/agent (P06): release only to owner, violator, or agent
#guard (mustRelease {seizedByPeaceOfficer := true, noticeToAppearForViolation21720 := true, hoursHeld := 49, requesterIsOwnerViolatorOrAgent := false, requestDuringBusinessHours := true, costsPaid := true} == false)

-- early and unpaid (P06 P08): two conditions fail
#guard (mustRelease {seizedByPeaceOfficer := true, noticeToAppearForViolation21720 := true, hoursHeld := 10, requesterIsOwnerViolatorOrAgent := true, requestDuringBusinessHours := true, costsPaid := false} == false)

-- charge: admin below actual (P04 P05): charges equal administrative costs, under actual
#guard (maxLocalChargeCents {seizedByPeaceOfficer := true, noticeToAppearForViolation21720 := true, localChargeOrdinanceAdopted := true, administrativeCostsCents := 5000, actualDirectCostsCents := 7000} == 5000)

-- charge: admin above actual (P04 P05): shall not exceed actual costs
#guard (maxLocalChargeCents {seizedByPeaceOfficer := true, noticeToAppearForViolation21720 := true, localChargeOrdinanceAdopted := true, administrativeCostsCents := 7000, actualDirectCostsCents := 5000} == 5000)

-- charge: admin equals actual (P04 P05): at the cap
#guard (maxLocalChargeCents {seizedByPeaceOfficer := true, noticeToAppearForViolation21720 := true, localChargeOrdinanceAdopted := true, administrativeCostsCents := 5000, actualDirectCostsCents := 5000} == 5000)

-- charge: admin one over actual (P04 P05): capped at actual
#guard (maxLocalChargeCents {seizedByPeaceOfficer := true, noticeToAppearForViolation21720 := true, localChargeOrdinanceAdopted := true, administrativeCostsCents := 5001, actualDirectCostsCents := 5000} == 5000)

-- charge: admin one under actual (P04 P05): administrative costs under cap
#guard (maxLocalChargeCents {seizedByPeaceOfficer := true, noticeToAppearForViolation21720 := true, localChargeOrdinanceAdopted := true, administrativeCostsCents := 4999, actualDirectCostsCents := 5000} == 4999)

-- charge: no ordinance (P04): charges imposed only by adopted regulation, ordinance or resolution
#guard (maxLocalChargeCents {seizedByPeaceOfficer := true, noticeToAppearForViolation21720 := true, localChargeOrdinanceAdopted := false, administrativeCostsCents := 5000, actualDirectCostsCents := 7000} == 0)

-- charge: zero actual costs (P05): cannot exceed actual costs of 0
#guard (maxLocalChargeCents {seizedByPeaceOfficer := true, noticeToAppearForViolation21720 := true, localChargeOrdinanceAdopted := true, administrativeCostsCents := 5000, actualDirectCostsCents := 0} == 0)

end CaliforniaLaw.VEH.S21721
