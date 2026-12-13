/-!
# Code of Civil Procedure § 116.530

Status: **passed**

## The law

Stats. 2003, Ch. 449, Sec. 5 (AB 1712, 2003-04 session). In force from 2004-01-01.

**P01** (a) Except as permitted by this section, no attorney may take part in the conduct or defense of a small claims action.

**P02** (b) Subdivision (a) does not apply if the attorney is appearing to maintain or defend an action in any of the following capacities:

**P03** (1) By or against himself or herself.

**P04** (2) By or against a partnership in which he or she is a
general partner and in which all the partners are attorneys.

**P05** (3) By or against a professional corporation of which he or she is an officer or director and of which all other officers and directors are attorneys.

**P06** (c) Nothing in this section shall prevent an attorney from doing any of the following:

**P07** (1) Providing advice to a party to a small claims action, either before or after the commencement of the action.

**P08** (2) Testifying to facts of which he or she has personal knowledge and about which he or she is competent to testify.

**P09** (3) Representing a party in an appeal to the superior court.

**P10** (4) Representing a party in connection with
the enforcement of a judgment.
-/

/-!
## Choices made where the text is open

- Reading chosen: the three capacities in (b) are alternatives (any one is enough), and "by or against" covers appearing on either side of the action.
- Reading chosen: the (c) carve-outs (advice, appeal, enforcement) are always allowed. Only testifying depends on personal knowledge and competence.
- Attorney testifying without personal knowledge or competence: P08 does not shelter it, but it is unclear whether testifying is "taking part in the conduct or defense" barred by P01.
-/

/-!
## Points a checker marked as unclear or missing

- Testifying is permitted only with personal knowledge AND competence, even for an attorney who also appears in a (b) capacity (for example, for themself). The text does not clearly say whether a (b)-capacity attorney may testify more broadly.
- officerOrDirectorOfProfCorp folds 'professional' corporation into the flag. A non-professional corporation must be entered as false.
-/

namespace CaliforniaLaw.CCP.S116_530

/-- What the attorney does in or about the small claims action (P01, P07-P10). -/
inductive Activity where
  /-- Taking part in the conduct or defense of the action (appearing, representing in the action). -/
  | conductOrDefense
  /-- Advising a party, before or after the action starts. -/
  | advice
  /-- Testifying as a witness. -/
  | testifying
  /-- Representing a party in an appeal to the superior court. -/
  | appealToSuperiorCourt
  /-- Representing a party in enforcing a judgment. -/
  | enforcementOfJudgment
  deriving DecidableEq, Repr

/-- Facts about an attorney's involvement in a small claims action (CCP 116.530). -/
structure Case where
  /-- What the attorney is doing (P01, P07-P10). -/
  activity : Activity := Activity.conductOrDefense
  /-- Attorney is appearing by or against himself or herself (P03). -/
  appearingForSelf : Bool := false
  /-- Attorney appears by or against a partnership in which they are a general partner (P04). -/
  generalPartnerOfPartnership : Bool := false
  /-- All partners of that partnership are attorneys (P04). -/
  allPartnersAttorneys : Bool := false
  /-- Attorney appears by or against a professional corporation of which they are an officer or director (P05). -/
  officerOrDirectorOfProfCorp : Bool := false
  /-- All other officers and directors of that corporation are attorneys (P05). -/
  allOtherOfficersDirectorsAttorneys : Bool := false
  /-- For testifying: the facts are ones of which the attorney has personal knowledge and about which
      the attorney is competent to testify (P08). -/
  testimonyPersonalKnowledgeAndCompetent : Bool := false
  deriving DecidableEq, Repr

/-- True if the attorney's described activity is permitted in the small claims action under this
    section. Does NOT cover other rules on small claims procedure or the attorney's ethics. -/
/- "(a) Except as permitted by this section, no attorney may take part in the conduct or defense of a small claims action."
   "(b) Subdivision (a) does not apply if the attorney is appearing ... (1) By or against himself or herself.
   (2) By or against a partnership in which he or she is a general partner and in which all the partners are attorneys.
   (3) By or against a professional corporation of which he or she is an officer or director and of which all other officers and directors are attorneys."
   "(c) Nothing in this section shall prevent an attorney from ... (1) Providing advice ... (2) Testifying to facts of which he or she has
   personal knowledge and about which he or she is competent to testify. (3) Representing a party in an appeal to the superior court.
   (4) Representing a party in connection with the enforcement of a judgment."
   Reading: the three (b) capacities are alternatives; testifying is allowed only with personal knowledge AND competence. -/
def attorneyMayAct (c : Case) : Bool :=
  match c.activity with
  | Activity.conductOrDefense =>
      c.appearingForSelf
      || (c.generalPartnerOfPartnership && c.allPartnersAttorneys)
      || (c.officerOrDirectorOfProfCorp && c.allOtherOfficersDirectorsAttorneys)
  | Activity.advice => true
  | Activity.testifying => c.testimonyPersonalKnowledgeAndCompetent
  | Activity.appealToSuperiorCourt => true
  | Activity.enforcementOfJudgment => true

#guard attorneyMayAct { } = false
#guard attorneyMayAct { appearingForSelf := true } = true
#guard attorneyMayAct { generalPartnerOfPartnership := true, allPartnersAttorneys := true } = true
#guard attorneyMayAct { generalPartnerOfPartnership := true, allPartnersAttorneys := false } = false
#guard attorneyMayAct { allPartnersAttorneys := true } = false
#guard attorneyMayAct { officerOrDirectorOfProfCorp := true, allOtherOfficersDirectorsAttorneys := true } = true
#guard attorneyMayAct { officerOrDirectorOfProfCorp := true } = false
#guard attorneyMayAct { activity := Activity.advice } = true
#guard attorneyMayAct { activity := Activity.testifying } = false
#guard attorneyMayAct { activity := Activity.testifying, testimonyPersonalKnowledgeAndCompetent := true } = true
#guard attorneyMayAct { activity := Activity.appealToSuperiorCourt } = true
#guard attorneyMayAct { activity := Activity.enforcementOfJudgment } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- attorney conducting for client (P01): no attorney may take part
#guard (attorneyMayAct {activity := Activity.conductOrDefense} == false)

-- attorney for self (P02 P03): by or against himself or herself
#guard (attorneyMayAct {activity := Activity.conductOrDefense, appearingForSelf := true} == true)

-- all-attorney partnership, general partner (P04): P04
#guard (attorneyMayAct {activity := Activity.conductOrDefense, generalPartnerOfPartnership := true, allPartnersAttorneys := true} == true)

-- partnership with non-attorney partner (P04): all partners must be attorneys
#guard (attorneyMayAct {activity := Activity.conductOrDefense, generalPartnerOfPartnership := true, allPartnersAttorneys := false} == false)

-- all-attorney partnership but not general partner (P04): must be a general partner
#guard (attorneyMayAct {activity := Activity.conductOrDefense, generalPartnerOfPartnership := false, allPartnersAttorneys := true} == false)

-- prof corp officer, all attorneys (P05): P05
#guard (attorneyMayAct {activity := Activity.conductOrDefense, officerOrDirectorOfProfCorp := true, allOtherOfficersDirectorsAttorneys := true} == true)

-- prof corp officer, non-attorney director (P05): all others must be attorneys
#guard (attorneyMayAct {activity := Activity.conductOrDefense, officerOrDirectorOfProfCorp := true, allOtherOfficersDirectorsAttorneys := false} == false)

-- partnership qualifies, corp does not (P04 P05): any one capacity suffices
#guard (attorneyMayAct {activity := Activity.conductOrDefense, generalPartnerOfPartnership := true, allPartnersAttorneys := true, officerOrDirectorOfProfCorp := true, allOtherOfficersDirectorsAttorneys := false} == true)

-- advice (P07): advice permitted
#guard (attorneyMayAct {activity := Activity.advice} == true)

-- testifying from personal knowledge (P08): P08
#guard (attorneyMayAct {activity := Activity.testifying, testimonyPersonalKnowledgeAndCompetent := true} == true)

-- appeal to superior court (P09): P09
#guard (attorneyMayAct {activity := Activity.appealToSuperiorCourt} == true)

-- enforcement of judgment (P10): P10
#guard (attorneyMayAct {activity := Activity.enforcementOfJudgment} == true)

-- advice while also self flag (P07): advice always permitted
#guard (attorneyMayAct {activity := Activity.advice, appearingForSelf := true} == true)

end CaliforniaLaw.CCP.S116_530
