/-!
# Code of Civil Procedure § 425.115

Status: **passed**

## The law

Stats. 2005, Ch. 706, Sec. 12 (AB 1742, 2005-06 session). In force from 2006-01-01.

**P01** (a) As used in this section:

**P02** (1) “Complaint” includes a cross-complaint.

**P03** (2) “Plaintiff” includes a cross-complainant.

**P04** (3) “Defendant” includes a cross-defendant.

**P05** (b) The plaintiff preserves the right to seek punitive damages pursuant to Section 3294 of the Civil Code on a
default judgment by serving upon the defendant the following statement, or its substantial equivalent:

**P06** NOTICE TO :
|
(Insert name of defendant or cross-defendant)
|
reserves the right to seek
|
(Insert name of plaintiff or cross-complainant)
|
$ in punitive damages
|
(Insert dollar amount)
|
when seeks a judgment in the
|
(Insert name of plaintiff or
cross-complainant)
|
suit filed against you.
|
|
|
(Insert name of attorney or
party appearing in propria persona)
| (Date)
|

**P07** (c) If the plaintiff seeks punitive damages pursuant to Section 3294 of the Civil Code, and if the defendant appears in the action, the
plaintiff shall not be limited to the amount set forth in the statement served on the defendant pursuant to this section.

**P08** (d) A plaintiff who serves a statement on the defendant pursuant to this section shall be deemed to have complied with Sections 425.10 and 580 of this code and Section 3295 of the Civil Code.

**P09** (e) The plaintiff may serve a statement upon the defendant pursuant to this section, and may serve the statement as part of the statement required by Section 425.11.

**P10** (f) The plaintiff shall serve the statement upon the defendant pursuant to this section before a default may be taken, if the motion for default judgment includes a request for punitive damages.

**P11** (g) The statement referred to in subdivision (b) shall be served by one of the following
methods:

**P12** (1) If the party has not appeared in the action, the statement shall be served in the same manner as a summons pursuant to Article 3 (commencing with Section 415.10) of Chapter 4 of Title 5 of Part 2 of the Code of Civil Procedure.

**P13** (2) If the party has appeared in the action, the statement shall be served upon his or her attorney, or upon the party if he or she has appeared without an attorney, either in the same manner as a summons pursuant to Article 3 (commencing with Section 415.10) of Chapter 4 or in the manner provided by Chapter 5 (commencing with Section 1010) of Title 14.
-/

/-!
## Choices made where the text is open

- What counts as "substantial equivalent" of the statement is left to a court. I take the header boolean as already decided.
- I read "seeks punitive damages on default" as seeksPunitive and motionRequestsPunitive both true. If only one is true I return notLimited. Please confirm.
- Under P07 the plaintiff is not limited if the defendant appears. I return notLimited whenever the defendant has appeared, even if a statement was served. Does appearing after default is taken matter? The header has no timing fact for appearance.
- If the defendant has not appeared I require service on the defendant in the manner of a summons. I did not model service on an agent or others who may receive a summons, since the header only has defendant, attorney or someone else.
- Plaintiff does not seek punitive damages at all (seeksPunitive false): the section says nothing about a "limit" then; the header's notLimited is a convention, not forced by the words.
- seeksPunitive true but motionRequestsPunitive false, defendant not appeared, no statement served: whether punitive damages are "not preserved" or unlimited is not settled by P05/P10.
- Defendant not appeared, statement served in summons manner but on the defendant's attorney: P12 says only "in the same manner as a summons" without naming the recipient.
-/

/-!
## Points a checker marked as unclear or missing

- The section does not say directly that the stated amount caps the award on default. The code infers the cap from P07 when the defendant has not appeared, which is a fair reading.
- The facts do not separate seeking punitive damages from asking for them in the default motion. When seeksPunitive is true but motionRequestsPunitive is false, the result is notLimited. That fits because P10 only requires the statement when the motion asks for punitive damages.
-/

namespace CaliforniaLaw.CCP.S425_115

/-- How a punitive-damages statement was served (P11-P13). -/
inductive ServiceManner where
  /-- Served in the same manner as a summons under CCP Article 3 (415.10 and following) (P12, P13). -/
  | summonsManner
  /-- Served in the manner of CCP Chapter 5 (1010 and following) (P13). -/
  | chapter5Manner
  /-- Any other manner. -/
  | otherManner
  deriving DecidableEq, Repr

/-- Whom the statement was served upon (P12, P13). -/
inductive ServedOn where
  /-- Served on the defendant (or cross-defendant) personally or as for a summons. -/
  | defendant
  /-- Served on the defendant's attorney. -/
  | attorney
  /-- Served on someone else. -/
  | someoneElse
  deriving DecidableEq, Repr

/-- The limit on punitive damages in a default or appearance scenario. -/
inductive PunitiveLimit where
  /-- Punitive damages cannot be sought on default judgment (statement required but not properly served in time). -/
  | notPreserved
  /-- Punitive damages are limited to this many cents (the amount in the statement). -/
  | cappedAt (cents : Nat)
  /-- Not limited to the amount in the statement. -/
  | notLimited
  deriving DecidableEq, Repr

/-- Punitive damages sought against a defendant (cross-complaints and cross-defendants are treated the same, P02-P04). -/
structure Case where
  /-- The plaintiff seeks punitive damages under Civil Code 3294 (P05, P07). -/
  seeksPunitive : Bool := false
  /-- The motion for default judgment includes a request for punitive damages (P10). -/
  motionRequestsPunitive : Bool := false
  /-- A statement was served on the defendant (P05). -/
  statementServed : Bool := false
  /-- The statement is in the form shown or its substantial equivalent (P05). -/
  statementSubstantialEquivalent : Bool := false
  /-- Dollar amount of punitive damages named in the statement, in cents (P06). -/
  statementAmountCents : Nat := 0
  /-- The statement was served before the default was taken (P10). -/
  servedBeforeDefault : Bool := false
  /-- The defendant has appeared in the action (P07, P12, P13). -/
  defendantAppeared : Bool := false
  /-- The appeared defendant is represented by an attorney (P13). -/
  defendantHasAttorney : Bool := false
  /-- Manner of service of the statement (P12, P13). -/
  manner : ServiceManner := ServiceManner.summonsManner
  /-- Whom the statement was served on (P12, P13). -/
  servedOn : ServedOn := ServedOn.defendant
  deriving DecidableEq, Repr

/-- 1 if the statement was served by a permitted method (P11-P13): if the defendant has not appeared, in the manner of a summons (on the defendant); if appeared, on the attorney (or on the party if no attorney), in the manner of a summons or of Chapter 5. 0 if not served or served wrongly. Does NOT cover timing or form. -/
-- P12: "If the party has not appeared in the action, the statement shall be served in the same
-- manner as a summons"
-- P13: "If the party has appeared in the action, the statement shall be served upon his or her
-- attorney, or upon the party if he or she has appeared without an attorney, either in the same
-- manner as a summons ... or in the manner provided by Chapter 5"
def statementProperlyServed (c : Case) : Nat :=
  if !c.statementServed then 0
  else if !c.defendantAppeared then
    (if c.manner == ServiceManner.summonsManner && c.servedOn == ServedOn.defendant then 1 else 0)
  else
    let rightPerson : Bool :=
      if c.defendantHasAttorney then c.servedOn == ServedOn.attorney
      else c.servedOn == ServedOn.defendant
    let rightManner : Bool :=
      c.manner == ServiceManner.summonsManner || c.manner == ServiceManner.chapter5Manner
    if rightPerson && rightManner then 1 else 0

/-- The limit on punitive damages: notLimited if the plaintiff does not seek punitive damages on default or the defendant has appeared (P07); otherwise notPreserved unless a statement in substantially the required form was properly served before default (P10, P11), in which case cappedAt the amount in the statement. Does NOT cover whether punitive damages are actually warranted under Civil Code 3294. -/
-- P05: "The plaintiff preserves the right to seek punitive damages ... on a default judgment by
-- serving upon the defendant the following statement, or its substantial equivalent"
-- P07: "If the plaintiff seeks punitive damages ... and if the defendant appears in the action, the
-- plaintiff shall not be limited to the amount set forth in the statement"
-- P10: "The plaintiff shall serve the statement upon the defendant ... before a default may be
-- taken, if the motion for default judgment includes a request for punitive damages."
-- Reading: "seeks punitive damages on default" means seeksPunitive and the motion requests them.
def punitiveLimit (c : Case) : PunitiveLimit :=
  if !(c.seeksPunitive && c.motionRequestsPunitive) then PunitiveLimit.notLimited
  else if c.defendantAppeared then PunitiveLimit.notLimited
  else if c.statementServed && c.statementSubstantialEquivalent
          && decide (statementProperlyServed c = 1) && c.servedBeforeDefault then
    PunitiveLimit.cappedAt c.statementAmountCents
  else PunitiveLimit.notPreserved

def dflt : Case :=
  { seeksPunitive := true, motionRequestsPunitive := true, statementServed := true,
    statementSubstantialEquivalent := true, statementAmountCents := 500000,
    servedBeforeDefault := true }

#guard punitiveLimit dflt = PunitiveLimit.cappedAt 500000
#guard punitiveLimit { dflt with seeksPunitive := false } = PunitiveLimit.notLimited
#guard punitiveLimit { dflt with motionRequestsPunitive := false } = PunitiveLimit.notLimited
#guard punitiveLimit { dflt with statementServed := false } = PunitiveLimit.notPreserved
#guard punitiveLimit { dflt with servedBeforeDefault := false } = PunitiveLimit.notPreserved
#guard punitiveLimit { dflt with statementSubstantialEquivalent := false } = PunitiveLimit.notPreserved
#guard punitiveLimit { dflt with manner := ServiceManner.chapter5Manner } = PunitiveLimit.notPreserved
#guard punitiveLimit { dflt with defendantAppeared := true } = PunitiveLimit.notLimited
#guard punitiveLimit { dflt with statementAmountCents := 0 } = PunitiveLimit.cappedAt 0
#guard statementProperlyServed dflt = 1
#guard statementProperlyServed { dflt with statementServed := false } = 0
#guard statementProperlyServed { dflt with servedOn := ServedOn.attorney } = 0
#guard statementProperlyServed { dflt with manner := ServiceManner.otherManner } = 0
#guard statementProperlyServed { dflt with
  defendantAppeared := true, defendantHasAttorney := true,
  servedOn := ServedOn.attorney, manner := ServiceManner.chapter5Manner } = 1
#guard statementProperlyServed { dflt with
  defendantAppeared := true, defendantHasAttorney := true,
  servedOn := ServedOn.defendant } = 0
#guard statementProperlyServed { dflt with
  defendantAppeared := true, defendantHasAttorney := false,
  servedOn := ServedOn.defendant, manner := ServiceManner.chapter5Manner } = 1
#guard statementProperlyServed { dflt with
  defendantAppeared := true,
  manner := ServiceManner.otherManner } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not appeared, summons manner on defendant (P11 P12): unappeared party served in the same manner as a summons
#guard (statementProperlyServed {statementServed := true, defendantAppeared := false, manner := ServiceManner.summonsManner, servedOn := ServedOn.defendant} == 1)

-- not appeared, chapter 5 manner (P11 P12): chapter 5 manner only allowed once the party has appeared
#guard (statementProperlyServed {statementServed := true, defendantAppeared := false, manner := ServiceManner.chapter5Manner, servedOn := ServedOn.defendant} == 0)

-- not served at all (P11): no statement served
#guard (statementProperlyServed {statementServed := false} == 0)

-- appeared with attorney, chapter 5 on attorney (P13): appeared party: serve attorney by chapter 5
#guard (statementProperlyServed {statementServed := true, defendantAppeared := true, defendantHasAttorney := true, manner := ServiceManner.chapter5Manner, servedOn := ServedOn.attorney} == 1)

-- appeared with attorney, summons manner on attorney (P13): appeared party: serve attorney in manner of summons
#guard (statementProperlyServed {statementServed := true, defendantAppeared := true, defendantHasAttorney := true, manner := ServiceManner.summonsManner, servedOn := ServedOn.attorney} == 1)

-- appeared with attorney, served on party (P13): party served only if appeared without an attorney
#guard (statementProperlyServed {statementServed := true, defendantAppeared := true, defendantHasAttorney := true, manner := ServiceManner.chapter5Manner, servedOn := ServedOn.defendant} == 0)

-- appeared without attorney, chapter 5 on party (P13): self-represented party served directly
#guard (statementProperlyServed {statementServed := true, defendantAppeared := true, defendantHasAttorney := false, manner := ServiceManner.chapter5Manner, servedOn := ServedOn.defendant} == 1)

-- appeared, other manner (P13): only summons or chapter 5 manner allowed
#guard (statementProperlyServed {statementServed := true, defendantAppeared := true, defendantHasAttorney := true, manner := ServiceManner.otherManner, servedOn := ServedOn.attorney} == 0)

-- served on someone else (P12 P13): must be attorney or party
#guard (statementProperlyServed {statementServed := true, defendantAppeared := true, defendantHasAttorney := true, manner := ServiceManner.chapter5Manner, servedOn := ServedOn.someoneElse} == 0)

-- default, all proper, capped at amount (P05 P10 P11 P12): preserved, limited to stated amount on default
#guard (punitiveLimit {seeksPunitive := true, motionRequestsPunitive := true, statementServed := true, statementSubstantialEquivalent := true, statementAmountCents := 5000000, servedBeforeDefault := true, defendantAppeared := false, manner := ServiceManner.summonsManner, servedOn := ServedOn.defendant} == PunitiveLimit.cappedAt 5000000)

-- default, amount zero (P05 P10): cap equals amount stated
#guard (punitiveLimit {seeksPunitive := true, motionRequestsPunitive := true, statementServed := true, statementSubstantialEquivalent := true, statementAmountCents := 0, servedBeforeDefault := true, defendantAppeared := false, manner := ServiceManner.summonsManner, servedOn := ServedOn.defendant} == PunitiveLimit.cappedAt 0)

-- served after default (P10): must be served before default taken
#guard (punitiveLimit {seeksPunitive := true, motionRequestsPunitive := true, statementServed := true, statementSubstantialEquivalent := true, statementAmountCents := 5000000, servedBeforeDefault := false, defendantAppeared := false, manner := ServiceManner.summonsManner, servedOn := ServedOn.defendant} == PunitiveLimit.notPreserved)

-- not substantial equivalent (P05): statement form not met
#guard (punitiveLimit {seeksPunitive := true, motionRequestsPunitive := true, statementServed := true, statementSubstantialEquivalent := false, statementAmountCents := 5000000, servedBeforeDefault := true, defendantAppeared := false, manner := ServiceManner.summonsManner, servedOn := ServedOn.defendant} == PunitiveLimit.notPreserved)

-- default, wrong manner (P11 P12): unappeared defendant must be served as for summons
#guard (punitiveLimit {seeksPunitive := true, motionRequestsPunitive := true, statementServed := true, statementSubstantialEquivalent := true, statementAmountCents := 5000000, servedBeforeDefault := true, defendantAppeared := false, manner := ServiceManner.chapter5Manner, servedOn := ServedOn.defendant} == PunitiveLimit.notPreserved)

-- default, no statement (P10): statement required before default with punitive request
#guard (punitiveLimit {seeksPunitive := true, motionRequestsPunitive := true, statementServed := false, defendantAppeared := false} == PunitiveLimit.notPreserved)

-- appeared, statement served (P07): appeared defendant: not limited to stated amount
#guard (punitiveLimit {seeksPunitive := true, statementServed := true, statementSubstantialEquivalent := true, statementAmountCents := 5000000, servedBeforeDefault := true, defendantAppeared := true, defendantHasAttorney := true, manner := ServiceManner.chapter5Manner, servedOn := ServedOn.attorney} == PunitiveLimit.notLimited)

-- appeared, no statement (P07 P10): appearance removes the limit; no default
#guard (punitiveLimit {seeksPunitive := true, motionRequestsPunitive := false, statementServed := false, defendantAppeared := true} == PunitiveLimit.notLimited)

end CaliforniaLaw.CCP.S425_115
