/-!
# Civil Code § 1940.4

Status: **passed**

## The law

Stats. 2011, Ch. 383, Sec. 1 (SB 337, 2011-12 session). In force from 2012-01-01.

**P01** (a) Except as provided in subdivision (c), a landlord shall not prohibit a tenant from posting or displaying political signs relating to any of the following:

**P02** (1) An election or legislative vote, including an election of a candidate to public office.

**P03** (2) The initiative, referendum, or recall process.

**P04** (3) Issues that are before a public commission, public board, or elected local body for a vote.

**P05** (b) Political signs may be posted or displayed in the window or on the door of the premises leased by the tenant in a multifamily dwelling, or from the yard, window, door, balcony, or outside wall of the premises leased by a tenant of a single-family dwelling.

**P06** (c) A landlord may prohibit a tenant from posting or displaying political signs in the following circumstances:

**P07** (1) The political sign is more than six square feet in size.

**P08** (2) The posting or displaying would violate a local, state, or federal law.

**P09** (3) The posting or displaying
would violate a lawful provision in a common interest development governing a document that satisfies the criteria of Section 1353.6.

**P10** (d) A tenant shall post and remove political signs in compliance with the time limits set by the ordinance for the jurisdiction where the premises are located.

**P11** A tenant shall be solely responsible for any violation of a local ordinance.

**P12** If no local ordinance exists or if the local ordinance does not include a time limit for posting and removing political signs on private property, the landlord may establish a reasonable time period for the posting and removal of political signs.

**P13** A reasonable time period for this purpose shall begin at least 90 days prior to the date of the election or vote to which the sign relates and end at least 15 days following the date of the election or vote.

**P14** (e) Notwithstanding any other provision of law, any changes in the
terms of a tenancy that are made to implement the provisions of this section and are noticed pursuant to Section 827 shall not be deemed to cause a diminution in housing services, and may be enforced in accordance with Section 1161 of the Code of Civil Procedure.
-/

/-!
## Choices made where the text is open

- P05: a protected sign posted somewhere not listed for the dwelling type (e.g. a yard in a multifamily dwelling) is treated as outside the protection, so the landlord may prohibit it. Confirm.
- P10: the time-limit duty is on the tenant and is not listed in (c) as a ground for prohibiting; it is nevertheless treated as letting the landlord prohibit a sign posted too early or removed too late. Confirm.
- P12-P13: "begin at least 90 days prior ... and end at least 15 days following" is read as a minimum width; a narrower landlord window is not reasonable and is ignored (no time restriction). It is unclear whether a wider window is also acceptable and whether a court decides reasonableness.
- P10: whether a local ordinance that sets only part of a limit (only start or only end) counts as having "a time limit" is not modelled.
- P07: "more than six square feet" is read as strictly above 864 square inches.
- P09: whether the CID document actually satisfies Section 1353.6 and is lawful is supplied as one yes/no fact.
- P01: an unprotected subject (other) is read as not restricted by this section, so the landlord may prohibit.
- Sign whose subject is not one of the three listed (Subject.other): the section only limits the landlord for listed political signs; it does not itself say the landlord may prohibit others.
- Sign in a place not listed in (b) (e.g., balcony of a multifamily unit, or "elsewhere"): (b) says where signs "may" be posted but does not expressly say the landlord may prohibit other places.
-/

/-!
## Points a checker marked as unclear or missing

- P10 makes the tenant comply with the ordinance time limits, and P11 makes the tenant solely responsible for ordinance violations. The code lets the landlord prohibit signs outside the ordinance window. The text does not expressly give the landlord that power, but this is a defensible reading.
- a landlord window narrower than 90/15 is ignored, so there is no time restriction, rather than being rewritten to 90/15. This is a fair choice.
-/

namespace CaliforniaLaw.CIV.S1940_4

/-- What the political sign relates to (P01-P04). -/
inductive Subject where
  /-- P02: an election or legislative vote, including election of a candidate. -/
  | electionOrVote
  /-- P03: the initiative, referendum, or recall process. -/
  | initiativeReferendumRecall
  /-- P04: an issue before a public commission, board, or elected local body for a vote. -/
  | issueBeforePublicBody
  /-- Anything else (not a protected political sign). -/
  | other
  deriving DecidableEq, Repr

/-- Kind of leased dwelling (P05). -/
inductive Dwelling where
  | multifamily
  | singleFamily
  deriving DecidableEq, Repr

/-- Where the sign is posted (P05). -/
inductive Place where
  | window
  | door
  | yard
  | balcony
  | outsideWall
  | elsewhere
  deriving DecidableEq, Repr

/-- A posting period: days before the vote it starts and days after the vote it ends. -/
structure Window where
  /-- Days before the election or vote at which the period begins. -/
  daysBefore : Nat := 0
  /-- Days after the election or vote at which the period ends. -/
  daysAfter : Nat := 0
  deriving DecidableEq, Repr

/-- Facts about a tenant's political sign (CIV 1940.4). -/
structure Case where
  /-- P01-P04: subject of the sign. -/
  subject : Subject := Subject.other
  /-- P05: type of dwelling leased. -/
  dwelling : Dwelling := Dwelling.multifamily
  /-- P05: where the sign is posted or displayed. -/
  place : Place := Place.window
  /-- P07: size of the sign in square inches (six square feet = 864). -/
  sizeSquareInches : Nat := 0
  /-- P08: posting or displaying would violate a local, state, or federal law. -/
  violatesLaw : Bool := false
  /-- P09: would violate a lawful provision in a common interest development governing document that satisfies Section 1353.6. -/
  violatesCidDocument : Bool := false
  /-- P10: a local ordinance sets time limits for posting and removing political signs on private property. -/
  ordinanceHasTimeLimit : Bool := false
  /-- P10: the ordinance's time limit, if it has one. -/
  ordinanceWindow : Window := {}
  /-- P12-P13: the landlord's own time period (used only when no ordinance time limit exists); none if not set. -/
  landlordWindow : Option Window := none
  /-- P10: days before the vote when the tenant began posting. -/
  postedDaysBefore : Nat := 0
  /-- P10: days after the vote when the sign was removed (0 if removed on or before the vote day). -/
  removedDaysAfter : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the landlord may prohibit the tenant from posting or displaying this sign (P01, P05-P13). Timing: the ordinance window governs if it exists, otherwise a landlord window counts only if it begins at least 90 days before and ends at least 15 days after the vote.
It does NOT cover notice of tenancy changes (P14) or who is liable for ordinance violations. -/
/- P01: "a landlord shall not prohibit a tenant from posting or displaying political signs relating to" an election/vote, initiative/referendum/recall, or issues before a public body.
   P05: places: multifamily - window or door; single-family - yard, window, door, balcony, outside wall.
   P06-P09: "A landlord may prohibit ... (1) more than six square feet (2) would violate a local, state, or federal law (3) would violate a lawful [CID] provision".
   P10-P13: time limits per ordinance; otherwise a landlord period that begins at least 90 days before and ends at least 15 days after.
   Choices: a sign not protected (other subject, or a place not listed in P05) may be prohibited; a post/removal outside the governing time window may be prohibited;
   a landlord window narrower than 90/15 is not "reasonable" and is ignored; with no effective window there is no time restriction. -/
def landlordMayProhibit (c : Case) : Bool :=
  let subjectOk : Bool := (match c.subject with
    | Subject.other => false
    | _ => true)
  let placeOk : Bool := (match c.dwelling with
    | Dwelling.multifamily =>
        (match c.place with
         | Place.window => true
         | Place.door => true
         | _ => false)
    | Dwelling.singleFamily =>
        (match c.place with
         | Place.elsewhere => false
         | _ => true))
  let tooBig : Bool := decide (c.sizeSquareInches > 864)
  let win : Option Window :=
    (if c.ordinanceHasTimeLimit then some c.ordinanceWindow
     else
       (match c.landlordWindow with
        | some w =>
            (if decide (w.daysBefore ≥ 90) && decide (w.daysAfter ≥ 15) then some w else none)
        | none => none))
  let timeViolation : Bool := (match win with
    | some w => decide (c.postedDaysBefore > w.daysBefore) || decide (c.removedDaysAfter > w.daysAfter)
    | none => false)
  !(subjectOk && placeOk) || tooBig || c.violatesLaw || c.violatesCidDocument || timeViolation

def base1940 : Case :=
  { subject := Subject.electionOrVote, dwelling := Dwelling.multifamily, place := Place.window,
    sizeSquareInches := 100 }

#guard landlordMayProhibit base1940 == false
#guard landlordMayProhibit { base1940 with sizeSquareInches := 864 } == false
#guard landlordMayProhibit { base1940 with sizeSquareInches := 865 } == true
#guard landlordMayProhibit { base1940 with violatesLaw := true } == true
#guard landlordMayProhibit { base1940 with violatesCidDocument := true } == true
#guard landlordMayProhibit { base1940 with subject := Subject.other } == true
#guard landlordMayProhibit { base1940 with place := Place.yard } == true
#guard landlordMayProhibit { base1940 with dwelling := Dwelling.singleFamily, place := Place.yard } == false
#guard landlordMayProhibit { base1940 with dwelling := Dwelling.singleFamily, place := Place.elsewhere } == true
#guard landlordMayProhibit { base1940 with ordinanceHasTimeLimit := true, ordinanceWindow := { daysBefore := 30, daysAfter := 5 }, postedDaysBefore := 30, removedDaysAfter := 5 } == false
#guard landlordMayProhibit { base1940 with ordinanceHasTimeLimit := true, ordinanceWindow := { daysBefore := 30, daysAfter := 5 }, postedDaysBefore := 31 } == true
#guard landlordMayProhibit { base1940 with landlordWindow := some { daysBefore := 90, daysAfter := 15 }, postedDaysBefore := 90, removedDaysAfter := 15 } == false
#guard landlordMayProhibit { base1940 with landlordWindow := some { daysBefore := 90, daysAfter := 15 }, postedDaysBefore := 91 } == true
#guard landlordMayProhibit { base1940 with landlordWindow := some { daysBefore := 89, daysAfter := 15 }, postedDaysBefore := 120 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- election sign in multifamily window (P01 P02 P05): protected subject, permitted place, no exception
#guard (landlordMayProhibit {subject := Subject.electionOrVote, dwelling := Dwelling.multifamily, place := Place.window} == false)

-- recall sign on multifamily door (P01 P03 P05): initiative/referendum/recall is protected; door allowed in multifamily
#guard (landlordMayProhibit {subject := Subject.initiativeReferendumRecall, dwelling := Dwelling.multifamily, place := Place.door} == false)

-- public body issue sign in single-family yard (P01 P04 P05): protected subject; yard allowed for single-family
#guard (landlordMayProhibit {subject := Subject.issueBeforePublicBody, dwelling := Dwelling.singleFamily, place := Place.yard} == false)

-- single-family balcony (P01 P02 P05): balcony allowed for single-family
#guard (landlordMayProhibit {subject := Subject.electionOrVote, dwelling := Dwelling.singleFamily, place := Place.balcony} == false)

-- single-family outside wall (P01 P02 P05): outside wall allowed for single-family
#guard (landlordMayProhibit {subject := Subject.electionOrVote, dwelling := Dwelling.singleFamily, place := Place.outsideWall} == false)

-- exactly six square feet (P06 P07): 864 sq in is not more than six square feet
#guard (landlordMayProhibit {subject := Subject.electionOrVote, sizeSquareInches := 864} == false)

-- one under six square feet (P06 P07): under the size limit
#guard (landlordMayProhibit {subject := Subject.electionOrVote, sizeSquareInches := 863} == false)

-- one over six square feet (P06 P07): more than six square feet
#guard (landlordMayProhibit {subject := Subject.electionOrVote, sizeSquareInches := 865} == true)

-- oversize sign in single-family yard (P05 P06 P07): permitted place does not save an oversize sign
#guard (landlordMayProhibit {subject := Subject.issueBeforePublicBody, dwelling := Dwelling.singleFamily, place := Place.yard, sizeSquareInches := 1000} == true)

-- violates law (P06 P08): posting would violate a law
#guard (landlordMayProhibit {subject := Subject.electionOrVote, violatesLaw := true} == true)

-- violates CID document (P06 P09): posting would violate CID governing document provision
#guard (landlordMayProhibit {subject := Subject.electionOrVote, violatesCidDocument := true} == true)

-- landlord window 90/15, posted and removed at limits (P12 P13): within a reasonable landlord period
#guard (landlordMayProhibit {subject := Subject.electionOrVote, landlordWindow := some ({daysBefore := 90, daysAfter := 15} : Window), postedDaysBefore := 90, removedDaysAfter := 15} == false)

-- landlord window 90/15, posted 91 days before (P12 P13): posted before the reasonable landlord period begins
#guard (landlordMayProhibit {subject := Subject.electionOrVote, landlordWindow := some ({daysBefore := 90, daysAfter := 15} : Window), postedDaysBefore := 91, removedDaysAfter := 0} == true)

-- landlord window 90/15, removed 16 days after (P12 P13): kept past the end of the reasonable landlord period
#guard (landlordMayProhibit {subject := Subject.electionOrVote, landlordWindow := some ({daysBefore := 90, daysAfter := 15} : Window), postedDaysBefore := 30, removedDaysAfter := 16} == true)

-- landlord window starts only 89 days before (P12 P13): period not beginning at least 90 days before is not reasonable, so it cannot be relied on
#guard (landlordMayProhibit {subject := Subject.electionOrVote, landlordWindow := some ({daysBefore := 89, daysAfter := 15} : Window), postedDaysBefore := 100, removedDaysAfter := 0} == false)

-- landlord window ends only 14 days after (P12 P13): period not ending at least 15 days after is not reasonable
#guard (landlordMayProhibit {subject := Subject.electionOrVote, landlordWindow := some ({daysBefore := 90, daysAfter := 14} : Window), postedDaysBefore := 10, removedDaysAfter := 20} == false)

-- landlord window 120/30 longer than minimum (P12 P13): within a reasonable longer period
#guard (landlordMayProhibit {subject := Subject.electionOrVote, landlordWindow := some ({daysBefore := 120, daysAfter := 30} : Window), postedDaysBefore := 100, removedDaysAfter := 20} == false)

-- no time limit at all (P10 P12): no ordinance and no landlord period, so timing gives no ground
#guard (landlordMayProhibit {subject := Subject.electionOrVote, postedDaysBefore := 400, removedDaysAfter := 100} == false)

-- within ordinance limits (P10): posting complies with ordinance time limits
#guard (landlordMayProhibit {subject := Subject.electionOrVote, ordinanceHasTimeLimit := true, ordinanceWindow := {daysBefore := 30, daysAfter := 10}, postedDaysBefore := 30, removedDaysAfter := 10} == false)

-- posted earlier than ordinance allows (P08 P10): posting outside ordinance limits violates local law
#guard (landlordMayProhibit {subject := Subject.electionOrVote, ordinanceHasTimeLimit := true, ordinanceWindow := {daysBefore := 30, daysAfter := 10}, postedDaysBefore := 31, removedDaysAfter := 0} == true)

-- ordinance governs over landlord window (P10 P12): landlord may set a period only if no ordinance time limit exists; ordinance permits this
#guard (landlordMayProhibit {subject := Subject.electionOrVote, ordinanceHasTimeLimit := true, ordinanceWindow := {daysBefore := 120, daysAfter := 20}, landlordWindow := some ({daysBefore := 90, daysAfter := 15} : Window), postedDaysBefore := 100, removedDaysAfter := 18} == false)

end CaliforniaLaw.CIV.S1940_4
