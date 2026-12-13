/-!
# Code of Civil Procedure § 425.11

Status: **passed**

## The law

Stats. 2006, Ch. 538, Sec. 63.5 (SB 1852, 2005-06 session). In force from 2007-01-01.

**P01** (a) As used in this section:

**P02** (1) “Complaint” includes a cross-complaint.

**P03** (2) “Plaintiff” includes a cross-complainant.

**P04** (3) “Defendant” includes a cross-defendant.

**P05** (b) When a complaint is filed in an action to recover damages for personal injury or wrongful death, the defendant
may at any time request a statement setting forth the nature and amount of damages being sought.

**P06** The request shall be served upon the plaintiff, who shall serve a responsive statement as to the damages within 15 days.

**P07** In the event that a response is not served, the defendant, on notice to the plaintiff, may petition the court in which the action is pending to order the plaintiff to serve a responsive statement.

**P08** (c) If no request is made for the statement referred to in subdivision (b), the plaintiff shall serve the statement on the defendant before a default may be taken.

**P09** (d) The statement referred to in subdivision (b) shall be served in the following manner:

**P10** (1) If a party has not appeared in the action, the statement shall be served in the same manner as a summons.

**P11** (2) If a party has appeared in the action, the statement shall be served upon the party’s attorney, or upon the party if the party has appeared without an attorney, in the manner provided for service of a summons or in the manner provided by Chapter 5 (commencing with Section 1010) of Title 14 of Part 2.

**P12** (e) The statement referred to in subdivision (b) may be combined with the statement described in Section 425.115.
-/

/-!
## Choices made where the text is open

- The 15 days are counted from service of the request (as the header says); the text says only "within 15 days". Confirm the start and how days are counted.
- (c) says the statement must be served "before a default may be taken" when no request was made; I treat any properly served statement as enough, whenever served relative to the default.
- If a request was made but the plaintiff did not respond, default is treated as allowed under this section (the remedy is the P07 petition), as the header states.
- For a party who has not appeared, only service like a summons counts; a Chapter 5 method counts only after appearance.
- Whether service "in the manner provided by Chapter 5" is a fact the court decides; it is taken from one field (serviceManner).
- Whether the statement served by the plaintiff before the request is made counts is not stated; I count it.
- When the party has not appeared and the statement is served like a summons but `servedOnCorrectPerson` is false: P10 names only the manner, not the recipient.
-/

/-!
## Points a checker marked as unclear or missing

- P08 only states the default bar when no request was made. The code allows default as far as this section goes when a request was made but no statement was served. That is the literal reading.
- Timing ('before a default may be taken', 'within 15 days') is not checked against actual dates. The petition remedy (P07) and combining with the 425.115 statement (P12) are not modelled.
-/

namespace CaliforniaLaw.CCP.S425_11

/-- How the statement of damages was served. -/
inductive ServiceManner where
  /-- Served in the same manner as a summons (P10, P11). -/
  | likeSummons
  /-- Served by a method in Chapter 5 (commencing with Section 1010) of Title 14 of Part 2 (P11). -/
  | chapter5Method
  /-- Any other method, e.g. ordinary mail not within those. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one action (CCP 425.11). "Complaint", "plaintiff", "defendant" include cross-complaint, cross-complainant, cross-defendant (P02 to P04). -/
structure Case where
  /-- The action is one to recover damages for personal injury or wrongful death (P05). -/
  isPersonalInjuryOrWrongfulDeath : Bool := false
  /-- The defendant has requested a statement of the nature and amount of damages sought (P05). -/
  defendantRequestedStatement : Bool := false
  /-- The plaintiff has served any statement of damages on the defendant (P06, P08). -/
  plaintiffServedStatement : Bool := false
  /-- The party to be served has appeared in the action (P10, P11). -/
  partyHasAppeared : Bool := false
  /-- The party to be served is represented by an attorney in the action (P11). -/
  partyHasAttorney : Bool := false
  /-- The manner in which the statement was served (P10, P11). -/
  serviceManner : ServiceManner := ServiceManner.other
  /-- The statement was served on the right person: the attorney if the party appeared with one, otherwise the party (P10, P11). -/
  servedOnCorrectPerson : Bool := false
  deriving DecidableEq, Repr

/-- Number of days the plaintiff has to serve a responsive statement after the request is served (P06). -/
/- "The request shall be served upon the plaintiff, who shall serve a responsive statement as to
   the damages within 15 days." -/
def responseDays (c : Case) : Nat := 15

/-- True if the statement was served as (d) requires: if the party has not appeared, like a summons; if the party has appeared, on the attorney (or the unrepresented party) like a summons or by a Chapter 5 method (P10, P11). False if none was served. -/
/- (d)(1) "If a party has not appeared in the action, the statement shall be served in the same
   manner as a summons." (2) "If a party has appeared in the action, the statement shall be served
   upon the party's attorney, or upon the party if the party has appeared without an attorney, in
   the manner provided for service of a summons or in the manner provided by Chapter 5 ..." -/
def statementProperlyServed (c : Case) : Bool :=
  c.plaintiffServedStatement
    && (if c.partyHasAppeared then
          c.servedOnCorrectPerson
            && (c.serviceManner == ServiceManner.likeSummons
                || c.serviceManner == ServiceManner.chapter5Method)
        else
          c.serviceManner == ServiceManner.likeSummons)

/-- True if a default may be taken as far as this section is concerned (P08). Barred only in a personal injury or wrongful death action where no request was made and no properly served statement exists. If a request was made, (c) does not bar the default (the remedy is the petition under P07). Does NOT cover any other requirement for default. -/
/- (c) "If no request is made for the statement referred to in subdivision (b), the plaintiff shall
   serve the statement on the defendant before a default may be taken." -/
def defaultAllowedUnderSection (c : Case) : Bool :=
  !(c.isPersonalInjuryOrWrongfulDeath && !c.defendantRequestedStatement
      && !statementProperlyServed c)

#guard responseDays {} == 15
#guard defaultAllowedUnderSection {} == true
#guard defaultAllowedUnderSection { isPersonalInjuryOrWrongfulDeath := true } == false
#guard defaultAllowedUnderSection { isPersonalInjuryOrWrongfulDeath := true, defendantRequestedStatement := true } == true
#guard defaultAllowedUnderSection { isPersonalInjuryOrWrongfulDeath := true, plaintiffServedStatement := true, serviceManner := ServiceManner.likeSummons } == true
#guard defaultAllowedUnderSection { isPersonalInjuryOrWrongfulDeath := true, plaintiffServedStatement := true, serviceManner := ServiceManner.chapter5Method } == false
#guard statementProperlyServed { plaintiffServedStatement := true, serviceManner := ServiceManner.likeSummons } == true
#guard statementProperlyServed { serviceManner := ServiceManner.likeSummons } == false
#guard statementProperlyServed { plaintiffServedStatement := true, partyHasAppeared := true, partyHasAttorney := true, servedOnCorrectPerson := true, serviceManner := ServiceManner.chapter5Method } == true
#guard statementProperlyServed { plaintiffServedStatement := true, partyHasAppeared := true, partyHasAttorney := true, servedOnCorrectPerson := false, serviceManner := ServiceManner.likeSummons } == false
#guard statementProperlyServed { plaintiffServedStatement := true, partyHasAppeared := true, servedOnCorrectPerson := true, serviceManner := ServiceManner.other } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- response days default (P06): responsive statement within 15 days
#guard (responseDays {} == 15)

-- response days in PI action with request (P06): responsive statement within 15 days
#guard (responseDays { isPersonalInjuryOrWrongfulDeath := true, defendantRequestedStatement := true } == 15)

-- not appeared, served like summons (P10): party not appeared: same manner as a summons
#guard (statementProperlyServed { plaintiffServedStatement := true, partyHasAppeared := false, serviceManner := ServiceManner.likeSummons, servedOnCorrectPerson := true } == true)

-- not appeared, served by chapter 5 method (P10): chapter 5 methods allowed only once the party has appeared
#guard (statementProperlyServed { plaintiffServedStatement := true, partyHasAppeared := false, serviceManner := ServiceManner.chapter5Method, servedOnCorrectPerson := true } == false)

-- not appeared, other method (P10): must be served like a summons
#guard (statementProperlyServed { plaintiffServedStatement := true, partyHasAppeared := false, serviceManner := ServiceManner.other, servedOnCorrectPerson := true } == false)

-- appeared with attorney, chapter 5 on attorney (P11): served on attorney by chapter 5 method
#guard (statementProperlyServed { plaintiffServedStatement := true, partyHasAppeared := true, partyHasAttorney := true, serviceManner := ServiceManner.chapter5Method, servedOnCorrectPerson := true } == true)

-- appeared with attorney, like summons on attorney (P11): manner of summons allowed
#guard (statementProperlyServed { plaintiffServedStatement := true, partyHasAppeared := true, partyHasAttorney := true, serviceManner := ServiceManner.likeSummons, servedOnCorrectPerson := true } == true)

-- appeared without attorney, chapter 5 on party (P11): self-represented party served by chapter 5 method
#guard (statementProperlyServed { plaintiffServedStatement := true, partyHasAppeared := true, partyHasAttorney := false, serviceManner := ServiceManner.chapter5Method, servedOnCorrectPerson := true } == true)

-- appeared, other method (P11): not a summons or chapter 5 method
#guard (statementProperlyServed { plaintiffServedStatement := true, partyHasAppeared := true, partyHasAttorney := true, serviceManner := ServiceManner.other, servedOnCorrectPerson := true } == false)

-- appeared with attorney, served on wrong person (P11): must be served on the attorney
#guard (statementProperlyServed { plaintiffServedStatement := true, partyHasAppeared := true, partyHasAttorney := true, serviceManner := ServiceManner.chapter5Method, servedOnCorrectPerson := false } == false)

-- nothing served (P09): no statement was served
#guard (statementProperlyServed { plaintiffServedStatement := false, partyHasAppeared := true, partyHasAttorney := true, serviceManner := ServiceManner.chapter5Method, servedOnCorrectPerson := true } == false)

-- PI, no request, no statement: default barred (P08): plaintiff must serve statement before default
#guard (defaultAllowedUnderSection { isPersonalInjuryOrWrongfulDeath := true } == false)

-- PI, no request, statement properly served (P08 P10): statement served properly before default
#guard (defaultAllowedUnderSection { isPersonalInjuryOrWrongfulDeath := true, plaintiffServedStatement := true, partyHasAppeared := false, serviceManner := ServiceManner.likeSummons, servedOnCorrectPerson := true } == true)

-- PI, no request, statement served by wrong method (P08 P10): statement not served in the manner (d) requires
#guard (defaultAllowedUnderSection { isPersonalInjuryOrWrongfulDeath := true, plaintiffServedStatement := true, partyHasAppeared := false, serviceManner := ServiceManner.other, servedOnCorrectPerson := true } == false)

-- PI, request made, no statement (P07 P08): (c) applies only if no request was made
#guard (defaultAllowedUnderSection { isPersonalInjuryOrWrongfulDeath := true, defendantRequestedStatement := true } == true)

-- not PI action (P05 P08): section concerns personal injury or wrongful death actions only
#guard (defaultAllowedUnderSection { isPersonalInjuryOrWrongfulDeath := false } == true)

end CaliforniaLaw.CCP.S425_11
