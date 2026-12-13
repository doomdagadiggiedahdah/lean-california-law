/-!
# Code of Civil Procedure § 391.6

Status: **passed**

## The law

Stats. 2012, Ch. 417, Sec. 4 (AB 2274, 2011-12 session). In force from 2013-01-01.

**P01** Except as provided in subdivision (b) of Section 391.3, when a motion pursuant to Section 391.1 is filed prior to trial the litigation is stayed, and the moving defendant need not plead, until 10 days after the motion shall have been denied, or if granted, until 10 days after the required security has been furnished and the moving defendant given written notice thereof.

**P02** When a motion pursuant to Section 391.1 is made at any
time thereafter, the litigation shall be stayed for such period after the denial of the motion or the furnishing of the required security as the court shall determine.
-/

/-!
## Choices made where the text is open

- Does the "Except as provided in subdivision (b) of Section 391.3" in P01 also cut off the court-set stay for a later motion in P02? Modelled: no, it attaches only to the P01 (pre-trial) sentence. Subdivision (b) is not in the file.
- For a later motion (P02), "thereafter" is read as any time after trial starts; the section does not say what happens before the court decides.
- For a granted motion, does the 10 days run from whichever of security or notice comes later? Modelled as: both must have happened, then 10 days.
- Whether the 391.3(b) exception also displaces the rule for motions made after trial begins (P02); the exception is written only into the P01 sentence.
- A later (non-pre-trial) motion still pending, or granted with security not yet furnished: whether that is notYetRunning or courtDetermines.
-/

/-!
## Points a checker marked as unclear or missing

- whether the 'Except as provided in subdivision (b) of Section 391.3' also limits P02. The code applies it only to P01, which follows the sentence structure; a fair reading.
- the content of 391.3(b) is not in the file; it is a single Bool.
-/

namespace CaliforniaLaw.CCP.S391_6

/-- What the court did with the vexatious-litigant security motion (Section 391.1) (P01). -/
inductive Outcome where
  /-- Motion not yet decided. -/
  | pending
  /-- Motion denied. -/
  | denied
  /-- Motion granted, security required. -/
  | granted
  deriving DecidableEq, Repr

/-- When the stay of the litigation ends. -/
inductive StayEnd where
  /-- The stay rule of this section does not apply (exception in 391.3(b)). -/
  | notApplicable
  /-- Stay has not yet started to run out: motion undecided, or security not yet furnished and notice not yet given. -/
  | notYetRunning
  /-- The stay ends and the moving defendant must plead this many days after the trigger (denial; or security furnished and written notice given) (P01). -/
  | days (n : Nat)
  /-- The court determines the period; nothing fixed by the section (P02). -/
  | courtDetermines
  deriving DecidableEq, Repr

/-- A Section 391.1 motion by a defendant. -/
structure Case where
  /-- True if the exception in subdivision (b) of Section 391.3 applies (P01). That subdivision is not in the file; one yes/no. -/
  exceptionApplies : Bool := false
  /-- True if the motion was filed before trial; false if made at any time thereafter, during trial (P01, P02). -/
  filedBeforeTrial : Bool := true
  /-- What the court has done with the motion (P01). -/
  outcome : Outcome := Outcome.pending
  /-- True if the required security has been furnished (P01). -/
  securityFurnished : Bool := false
  /-- True if the moving defendant has been given written notice that security was furnished (P01). -/
  writtenNoticeGiven : Bool := false
  deriving DecidableEq, Repr

/-- How long the litigation stays stayed, i.e. the end of the stay measured from its trigger: for a pre-trial motion, 10 days after denial, or after security is furnished and written notice is given; for a later motion, the court sets the period. Does NOT say what the court's period is. -/
-- P01: "Except as provided in subdivision (b) of Section 391.3, when a motion pursuant to Section 391.1 is filed prior to trial the litigation is stayed, and the moving defendant need not plead, until 10 days after the motion shall have been denied, or if granted, until 10 days after the required security has been furnished and the moving defendant given written notice thereof."
-- P02: "When a motion pursuant to Section 391.1 is made at any time thereafter, the litigation shall be stayed for such period after the denial of the motion or the furnishing of the required security as the court shall determine."
-- Reading: the "Except" opens only the P01 sentence, so for a later motion the court determines the period even if the exception applies.
def stayEnd (c : Case) : StayEnd :=
  if c.filedBeforeTrial then
    if c.exceptionApplies then StayEnd.notApplicable
    else
      match c.outcome with
      | Outcome.pending => StayEnd.notYetRunning
      | Outcome.denied => StayEnd.days 10
      | Outcome.granted =>
        if c.securityFurnished && c.writtenNoticeGiven then StayEnd.days 10
        else StayEnd.notYetRunning
  else StayEnd.courtDetermines

#guard stayEnd {} == StayEnd.notYetRunning
#guard stayEnd { outcome := Outcome.denied } == StayEnd.days 10
#guard stayEnd { outcome := Outcome.granted } == StayEnd.notYetRunning
#guard stayEnd { outcome := Outcome.granted, securityFurnished := true } == StayEnd.notYetRunning
#guard stayEnd { outcome := Outcome.granted, writtenNoticeGiven := true } == StayEnd.notYetRunning
#guard stayEnd { outcome := Outcome.granted, securityFurnished := true, writtenNoticeGiven := true } == StayEnd.days 10
#guard stayEnd { exceptionApplies := true, outcome := Outcome.denied } == StayEnd.notApplicable
#guard stayEnd { filedBeforeTrial := false } == StayEnd.courtDetermines
#guard stayEnd { filedBeforeTrial := false, outcome := Outcome.denied } == StayEnd.courtDetermines
#guard stayEnd { filedBeforeTrial := false, exceptionApplies := true } == StayEnd.courtDetermines

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- pre-trial, pending (P01): motion not decided yet
#guard (stayEnd {} == StayEnd.notYetRunning)

-- pre-trial, denied (P01): stayed until 10 days after denial
#guard (stayEnd { outcome := Outcome.denied } == StayEnd.days 10)

-- pre-trial, granted, security furnished and notice given (P01): 10 days after security furnished and written notice given
#guard (stayEnd { outcome := Outcome.granted, securityFurnished := true, writtenNoticeGiven := true } == StayEnd.days 10)

-- pre-trial, granted, furnished but no notice (P01): the defendant must also be given written notice
#guard (stayEnd { outcome := Outcome.granted, securityFurnished := true } == StayEnd.notYetRunning)

-- pre-trial, granted, no security (P01): security not yet furnished
#guard (stayEnd { outcome := Outcome.granted } == StayEnd.notYetRunning)

-- pre-trial, denied, exception applies (P01): except as provided in 391.3(b)
#guard (stayEnd { outcome := Outcome.denied, exceptionApplies := true } == StayEnd.notApplicable)

-- pre-trial, pending, exception applies (P01): exception displaces the pre-trial stay rule
#guard (stayEnd { exceptionApplies := true } == StayEnd.notApplicable)

-- during trial, denied (P02): later motion: period after denial set by court
#guard (stayEnd { filedBeforeTrial := false, outcome := Outcome.denied } == StayEnd.courtDetermines)

-- during trial, granted, security furnished (P02): later motion: period after furnishing security set by court
#guard (stayEnd { filedBeforeTrial := false, outcome := Outcome.granted, securityFurnished := true, writtenNoticeGiven := true } == StayEnd.courtDetermines)

-- pre-trial, granted, notice but security not furnished (P01): security has not been furnished
#guard (stayEnd { outcome := Outcome.granted, writtenNoticeGiven := true } == StayEnd.notYetRunning)

-- pre-trial, pending with security flags (P01): motion neither denied nor granted
#guard (stayEnd { securityFurnished := true, writtenNoticeGiven := true } == StayEnd.notYetRunning)

-- denied not affected by notice flags (P01): denial alone triggers the 10 days
#guard (stayEnd { outcome := Outcome.denied, writtenNoticeGiven := false, securityFurnished := false } == StayEnd.days 10)

end CaliforniaLaw.CCP.S391_6
