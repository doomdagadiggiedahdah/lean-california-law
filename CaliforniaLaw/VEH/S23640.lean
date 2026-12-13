/-!
# Vehicle Code § 23640

Status: **passed**

## The law

Stats. 1999, Ch. 22, Sec. 42 (SB 24, 1999-00 session). In force from 1999-07-01.

**P01** (a) In any case in which a person is charged with a violation of Section 23152 or 23153, prior to acquittal or conviction, the court shall neither suspend nor stay the proceedings for the purpose of allowing the accused person to attend or participate, nor shall the court consider dismissal of or entertain a motion to dismiss the proceedings because the accused person attends or participates during that suspension, in any one or more education, training, or treatment programs, including, but not limited to, a
driver improvement program, a treatment program for persons who are habitual users of alcohol or other alcoholism program, a program designed to offer alcohol services to problem drinkers, an alcohol or drug education program, or a treatment program for persons who are habitual users of drugs or other drug-related program.

**P02** (b) This section shall not apply to any attendance or participation in any education, training, or treatment programs after conviction and sentencing, including attendance or participation in any of those programs as a condition of probation granted after conviction when permitted.
-/

/-!
## Choices made where the text is open

- Convicted but not yet sentenced: P01 covers "prior to acquittal or conviction" and P02 covers "after conviction and sentencing", so this stage is in neither. I return false (not prohibited by this section). Confirm.
- P01: the dismissal clause says "because the accused person attends or participates during that suspension"; I treat a dismissal request based on program participation as prohibited whenever it is made before verdict, without checking that a suspension actually occurred.
- P01 "the court shall not ... consider dismissal" is read as a separate prohibition, not dependent on the stay prohibition.
- Convicted but not yet sentenced: P01 covers only "prior to acquittal or conviction" and P02 excludes only "after conviction and sentencing", so the in-between stage is not clearly addressed.
-/

/-!
## Points a checker marked as unclear or missing

- P01/P02 - the convicted-but-not-sentenced stage is outside P01 ('prior to acquittal or conviction') and not expressly within P02; the code returns not-prohibited, which is a fair reading.
- P01 - 'any one or more education, training, or treatment programs, including, but not limited to' is folded into the Request enum; any such program counts, which the code allows.
-/

namespace CaliforniaLaw.VEH.S23640

/-- Stage of the criminal case (P01-P02). -/
inductive Stage where
  /-- Before acquittal or conviction. -/
  | beforeVerdict
  /-- Convicted but not yet sentenced (the section does not say). -/
  | convictedNotSentenced
  /-- After conviction and sentencing, including probation conditions. -/
  | afterSentencing
  deriving DecidableEq, Repr

/-- What is being asked of the court. -/
inductive Request where
  /-- P01: suspending or staying proceedings to let the accused attend or participate in an education, training or treatment program (driver improvement, alcohol/drug programs, etc.). -/
  | suspendOrStayForProgram
  /-- P01: considering or entertaining a motion to dismiss because the accused attends or participates during that suspension in such a program. -/
  | dismissalBecauseOfProgram
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a case under VEH 23640. -/
structure Case where
  /-- P01: the person is charged with a violation of Vehicle Code 23152 or 23153. -/
  chargedUnder23152Or23153 : Bool := false
  /-- P01-P02: stage of the case. -/
  stage : Stage := Stage.beforeVerdict
  /-- P01: what the court is asked to do. -/
  request : Request := Request.other
  deriving DecidableEq, Repr

/-- Whether the court is prohibited by P01 from granting the request (true = prohibited). False when the section does not apply (e.g. after conviction and sentencing under P02, or not charged under 23152/23153); the convicted-not-sentenced stage is not addressed by the section. Does not cover other law. -/
/- P01: "In any case in which a person is charged with a violation of Section 23152 or 23153, prior to acquittal or conviction, the court shall neither
   suspend nor stay the proceedings for the purpose of allowing the accused person to attend or participate ... in any one or more education, training, or treatment programs,
   nor shall the court consider dismissal of or entertain a motion to dismiss the proceedings because the accused person attends or participates during that suspension".
   P02: "This section shall not apply to any attendance or participation ... after conviction and sentencing".
   Only the stage before acquittal or conviction is prohibited; the convicted-not-sentenced stage is outside P01 ("prior to ... conviction"), so false. -/
def courtProhibited (c : Case) : Bool :=
  c.chargedUnder23152Or23153
  && c.stage == Stage.beforeVerdict
  && (c.request == Request.suspendOrStayForProgram || c.request == Request.dismissalBecauseOfProgram)

#guard courtProhibited { chargedUnder23152Or23153 := true, request := Request.suspendOrStayForProgram } == true
#guard courtProhibited { chargedUnder23152Or23153 := true, request := Request.dismissalBecauseOfProgram } == true
#guard courtProhibited { chargedUnder23152Or23153 := true, request := Request.other } == false
#guard courtProhibited { chargedUnder23152Or23153 := false, request := Request.suspendOrStayForProgram } == false
#guard courtProhibited { chargedUnder23152Or23153 := true, stage := Stage.afterSentencing, request := Request.suspendOrStayForProgram } == false
#guard courtProhibited { chargedUnder23152Or23153 := true, stage := Stage.afterSentencing, request := Request.dismissalBecauseOfProgram } == false
#guard courtProhibited { chargedUnder23152Or23153 := true, stage := Stage.convictedNotSentenced, request := Request.suspendOrStayForProgram } == false
#guard courtProhibited { chargedUnder23152Or23153 := true, stage := Stage.convictedNotSentenced, request := Request.dismissalBecauseOfProgram } == false
#guard courtProhibited ({} : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- stay for program before verdict (P01): shall neither suspend nor stay
#guard (courtProhibited {chargedUnder23152Or23153 := true, stage := Stage.beforeVerdict, request := Request.suspendOrStayForProgram} == true)

-- dismissal because of program before verdict (P01): shall not consider dismissal
#guard (courtProhibited {chargedUnder23152Or23153 := true, stage := Stage.beforeVerdict, request := Request.dismissalBecauseOfProgram} == true)

-- other request before verdict (P01): not a covered request
#guard (courtProhibited {chargedUnder23152Or23153 := true, stage := Stage.beforeVerdict, request := Request.other} == false)

-- not charged, stay before verdict (P01): section applies only to those charges
#guard (courtProhibited {chargedUnder23152Or23153 := false, stage := Stage.beforeVerdict, request := Request.suspendOrStayForProgram} == false)

-- not charged, dismissal before verdict (P01): section applies only to those charges
#guard (courtProhibited {chargedUnder23152Or23153 := false, stage := Stage.beforeVerdict, request := Request.dismissalBecauseOfProgram} == false)

-- not charged, other before verdict (P01): not covered
#guard (courtProhibited {chargedUnder23152Or23153 := false, stage := Stage.beforeVerdict, request := Request.other} == false)

-- after sentencing, stay for program (P02): P02 does not apply after conviction and sentencing
#guard (courtProhibited {chargedUnder23152Or23153 := true, stage := Stage.afterSentencing, request := Request.suspendOrStayForProgram} == false)

-- after sentencing, dismissal (P02): P02
#guard (courtProhibited {chargedUnder23152Or23153 := true, stage := Stage.afterSentencing, request := Request.dismissalBecauseOfProgram} == false)

-- after sentencing, other (P02): not covered
#guard (courtProhibited {chargedUnder23152Or23153 := true, stage := Stage.afterSentencing, request := Request.other} == false)

-- not charged, after sentencing, stay (P01 P02): neither condition met
#guard (courtProhibited {chargedUnder23152Or23153 := false, stage := Stage.afterSentencing, request := Request.suspendOrStayForProgram} == false)

-- not charged, after sentencing, dismissal (P01 P02): neither condition met
#guard (courtProhibited {chargedUnder23152Or23153 := false, stage := Stage.afterSentencing, request := Request.dismissalBecauseOfProgram} == false)

-- not charged, after sentencing, other (P01 P02): nothing covered
#guard (courtProhibited {chargedUnder23152Or23153 := false, stage := Stage.afterSentencing, request := Request.other} == false)

end CaliforniaLaw.VEH.S23640
