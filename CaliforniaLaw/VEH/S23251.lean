/-!
# Vehicle Code § 23251

Status: **passed**

## The law

Stats. 1992, Ch. 1241, Sec. 23 (SB 1615, 1991-92 session). In force from 1993-01-01.

**P01** (a) The Department of the California Highway Patrol shall provide for proper and adequate policing of all toll highways and all vehicular crossings to ensure the enforcement thereon of this code and of any other law relating to the use and operation of vehicles upon toll highways, highways or vehicular crossings, and of the rules and regulations of the Department of Transportation in respect thereto, and to cooperate with the Department of Transportation to the end that vehicular crossings be operated at all times in a manner as to carry traffic efficiently.

**P02** The authority of the Department of the California Highway Patrol is exclusive except as to the authority conferred by law upon the Department of Transportation in respect to vehicular crossings.

**P03** (b) Notwithstanding subdivision (a), a private operator of a toll highway may make temporary arrangements, not to exceed 30 days, for traffic law enforcement services with an agency that employs peace officers as described in Section 830.1 of the Penal Code, if the Department of the California Highway Patrol cannot fulfill its responsibilities as described in this section, as determined by the Secretary of the Business, Transportation and Housing Agency.

**P04** (c) The services provided by the Department of the California Highway Patrol for all toll highways that are operated by a private entity shall be reimbursed pursuant to Section 30809.1 of the Streets and Highways Code.

**P05** If the private operator of a toll highway and the Department of the California Highway Patrol reach an impasse in negotiating an agreement for reimbursement, the Secretary of the Business, Transportation and Housing Agency shall assist in resolving the impasse.
-/

/-!
## Choices made where the text is open

- "not to exceed 30 days" read as: 30 days is allowed, 31 is not.
- The Secretary's determination is treated as a required fact; the text does not say when it must be made or whether it can be retroactive.
- none other
- An arrangement of 0 days: not meaningful as an arrangement; the section does not address it.
-/

/-!
## Points a checker marked as unclear or missing

- an arrangement of 0 days is allowed. That is harmless under 'not to exceed 30 days'.
- P01, P02, P04 and P05 (CHP's exclusive authority, the Caltrans exception for vehicular crossings, reimbursement, the Secretary helping resolve an impasse) are not modelled.
-/

namespace CaliforniaLaw.VEH.S23251

/-- Facts about a private toll highway operator's temporary traffic-enforcement arrangement. -/
structure Case where
  /-- The requester is a private operator of a toll highway (P03). -/
  isPrivateTollHighwayOperator : Bool := false
  /-- The other party is an agency that employs peace officers described in Penal Code Section 830.1 (P03). -/
  agencyEmploysPeaceOfficers830_1 : Bool := false
  /-- The Secretary of the Business, Transportation and Housing Agency determined that the CHP cannot fulfill its responsibilities under this section (P03). -/
  secretaryDeterminedChpCannotFulfill : Bool := false
  /-- Length of the arrangement in days (P03). -/
  arrangementDays : Nat := 0
  deriving DecidableEq, Repr

/-- May the operator make this temporary traffic law enforcement arrangement notwithstanding subdivision (a)? (P03). Does not cover reimbursement. -/
/- "(b) Notwithstanding subdivision (a), a private operator of a toll highway may make temporary arrangements,
   not to exceed 30 days, for traffic law enforcement services with an agency that employs peace officers as
   described in Section 830.1 of the Penal Code, if the Department of the California Highway Patrol cannot
   fulfill its responsibilities as described in this section, as determined by the Secretary ..." -/
def temporaryArrangementAllowed (c : Case) : Bool :=
  c.isPrivateTollHighwayOperator && c.agencyEmploysPeaceOfficers830_1
    && c.secretaryDeterminedChpCannotFulfill && decide (c.arrangementDays ≤ 30)

#guard temporaryArrangementAllowed { isPrivateTollHighwayOperator := true, agencyEmploysPeaceOfficers830_1 := true, secretaryDeterminedChpCannotFulfill := true, arrangementDays := 30 } = true
#guard temporaryArrangementAllowed { isPrivateTollHighwayOperator := true, agencyEmploysPeaceOfficers830_1 := true, secretaryDeterminedChpCannotFulfill := true, arrangementDays := 31 } = false
#guard temporaryArrangementAllowed { isPrivateTollHighwayOperator := true, agencyEmploysPeaceOfficers830_1 := true, secretaryDeterminedChpCannotFulfill := true, arrangementDays := 29 } = true
#guard temporaryArrangementAllowed { isPrivateTollHighwayOperator := true, agencyEmploysPeaceOfficers830_1 := true, secretaryDeterminedChpCannotFulfill := true, arrangementDays := 0 } = true
#guard temporaryArrangementAllowed { agencyEmploysPeaceOfficers830_1 := true, secretaryDeterminedChpCannotFulfill := true, arrangementDays := 10 } = false
#guard temporaryArrangementAllowed { isPrivateTollHighwayOperator := true, secretaryDeterminedChpCannotFulfill := true, arrangementDays := 10 } = false
#guard temporaryArrangementAllowed { isPrivateTollHighwayOperator := true, agencyEmploysPeaceOfficers830_1 := true, arrangementDays := 10 } = false
#guard temporaryArrangementAllowed {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions, 30 days (P03): not to exceed 30 days; exactly 30 allowed
#guard (temporaryArrangementAllowed {isPrivateTollHighwayOperator := true, agencyEmploysPeaceOfficers830_1 := true, secretaryDeterminedChpCannotFulfill := true, arrangementDays := 30} == true)

-- all conditions, 29 days (P03): under 30 days
#guard (temporaryArrangementAllowed {isPrivateTollHighwayOperator := true, agencyEmploysPeaceOfficers830_1 := true, secretaryDeterminedChpCannotFulfill := true, arrangementDays := 29} == true)

-- all conditions, 31 days (P03): exceeds 30 days
#guard (temporaryArrangementAllowed {isPrivateTollHighwayOperator := true, agencyEmploysPeaceOfficers830_1 := true, secretaryDeterminedChpCannotFulfill := true, arrangementDays := 31} == false)

-- all conditions, 1 day (P03): short temporary arrangement
#guard (temporaryArrangementAllowed {isPrivateTollHighwayOperator := true, agencyEmploysPeaceOfficers830_1 := true, secretaryDeterminedChpCannotFulfill := true, arrangementDays := 1} == true)

-- all conditions, 90 days (P03): exceeds 30 days
#guard (temporaryArrangementAllowed {isPrivateTollHighwayOperator := true, agencyEmploysPeaceOfficers830_1 := true, secretaryDeterminedChpCannotFulfill := true, arrangementDays := 90} == false)

-- not a private operator (P03): only a private operator of a toll highway
#guard (temporaryArrangementAllowed {isPrivateTollHighwayOperator := false, agencyEmploysPeaceOfficers830_1 := true, secretaryDeterminedChpCannotFulfill := true, arrangementDays := 10} == false)

-- agency without 830.1 officers (P03): must be agency employing 830.1 peace officers
#guard (temporaryArrangementAllowed {isPrivateTollHighwayOperator := true, agencyEmploysPeaceOfficers830_1 := false, secretaryDeterminedChpCannotFulfill := true, arrangementDays := 10} == false)

-- no Secretary determination (P03): requires determination by the Secretary
#guard (temporaryArrangementAllowed {isPrivateTollHighwayOperator := true, agencyEmploysPeaceOfficers830_1 := true, secretaryDeterminedChpCannotFulfill := false, arrangementDays := 10} == false)

-- no determination and too long (P03): two conditions fail
#guard (temporaryArrangementAllowed {isPrivateTollHighwayOperator := true, agencyEmploysPeaceOfficers830_1 := true, secretaryDeterminedChpCannotFulfill := false, arrangementDays := 31} == false)

-- nothing met (P02 P03): CHP authority exclusive otherwise
#guard (temporaryArrangementAllowed {arrangementDays := 10} == false)

-- private operator only (P03): other conditions missing
#guard (temporaryArrangementAllowed {isPrivateTollHighwayOperator := true, arrangementDays := 30} == false)

-- all but operator, 30 days (P03): not a private operator
#guard (temporaryArrangementAllowed {agencyEmploysPeaceOfficers830_1 := true, secretaryDeterminedChpCannotFulfill := true, arrangementDays := 30} == false)

end CaliforniaLaw.VEH.S23251
