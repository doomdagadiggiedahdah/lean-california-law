/-!
# Vehicle Code § 23602

Status: **passed**

## The law

Stats. 1999, Ch. 22, Sec. 41 (SB 24, 1999-00 session). In force from 1999-07-01.

**P01** Except as otherwise expressly provided in this code, if a person has been convicted of a violation of Section 23152 or 23153 and the court has suspended execution of the sentence for that conviction and has granted probation, and during the time of that probation, the person is found by the court to have violated a required term or condition of that probation, the court shall revoke the suspension of sentence, revoke or terminate probation, and shall proceed in the manner provided in subdivision (c) of Section 1203.2 of the Penal
Code.
-/

/-!
## Points a checker marked as unclear or missing

- the model has a single sentenceSuspended flag. It cannot tell suspended execution apart from suspended imposition of sentence, and P01 covers only suspended execution.
-/

namespace CaliforniaLaw.VEH.S23602

/-- Facts about probation after a conviction under Vehicle Code 23152 or 23153 (VEH 23602). -/
structure Case where
  /-- The person was convicted of a violation of Section 23152 or 23153 (P01). -/
  convicted : Bool := false
  /-- The court suspended execution of the sentence for that conviction (P01). -/
  sentenceSuspended : Bool := false
  /-- The court granted probation (P01). -/
  probationGranted : Bool := false
  /-- The court found the violation of a required term or condition of probation, made during the probation period (P01). -/
  violationFoundDuringProbation : Bool := false
  /-- Another provision of the Vehicle Code expressly provides otherwise (P01, "Except as otherwise expressly provided"). -/
  otherwiseExpresslyProvided : Bool := false
  deriving DecidableEq, Repr

/-- Whether the court is required to revoke the suspension of sentence, revoke or terminate probation, and proceed under Penal Code 1203.2(c) (P01). Does NOT cover what happens under 1203.2(c). -/
-- "Except as otherwise expressly provided in this code, if a person has been convicted of a
-- violation of Section 23152 or 23153 and the court has suspended execution of the sentence ...
-- and has granted probation, and during the time of that probation, the person is found by the
-- court to have violated a required term or condition of that probation, the court shall revoke
-- the suspension of sentence, revoke or terminate probation, and shall proceed ..."
-- All conditions are conjunctive; the "Except" negates the whole rule.
def courtMustRevoke (c : Case) : Bool :=
  c.convicted && c.sentenceSuspended && c.probationGranted && c.violationFoundDuringProbation
    && !c.otherwiseExpresslyProvided

#guard courtMustRevoke { convicted := true, sentenceSuspended := true, probationGranted := true, violationFoundDuringProbation := true } = true
#guard courtMustRevoke { convicted := true, sentenceSuspended := true, probationGranted := true, violationFoundDuringProbation := true, otherwiseExpresslyProvided := true } = false
#guard courtMustRevoke { sentenceSuspended := true, probationGranted := true, violationFoundDuringProbation := true } = false
#guard courtMustRevoke { convicted := true, probationGranted := true, violationFoundDuringProbation := true } = false
#guard courtMustRevoke { convicted := true, sentenceSuspended := true, violationFoundDuringProbation := true } = false
#guard courtMustRevoke { convicted := true, sentenceSuspended := true, probationGranted := true } = false
#guard courtMustRevoke { } = false
#guard courtMustRevoke { otherwiseExpresslyProvided := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): court shall revoke
#guard (courtMustRevoke {convicted := true, sentenceSuspended := true, probationGranted := true, violationFoundDuringProbation := true} == true)

-- nothing (P01): no conviction
#guard (courtMustRevoke {} == false)

-- not convicted (P01): requires conviction of 23152 or 23153
#guard (courtMustRevoke {convicted := false, sentenceSuspended := true, probationGranted := true, violationFoundDuringProbation := true} == false)

-- sentence not suspended (P01): requires suspended execution
#guard (courtMustRevoke {convicted := true, sentenceSuspended := false, probationGranted := true, violationFoundDuringProbation := true} == false)

-- no probation (P01): requires probation granted
#guard (courtMustRevoke {convicted := true, sentenceSuspended := true, probationGranted := false, violationFoundDuringProbation := true} == false)

-- no violation found (P01): requires violation found
#guard (courtMustRevoke {convicted := true, sentenceSuspended := true, probationGranted := true, violationFoundDuringProbation := false} == false)

-- otherwise expressly provided (P01): except as otherwise expressly provided
#guard (courtMustRevoke {convicted := true, sentenceSuspended := true, probationGranted := true, violationFoundDuringProbation := true, otherwiseExpresslyProvided := true} == false)

-- otherwise provided and missing condition (P01): both reasons fail
#guard (courtMustRevoke {convicted := true, sentenceSuspended := false, probationGranted := true, violationFoundDuringProbation := true, otherwiseExpresslyProvided := true} == false)

-- only violation found (P01): other conditions missing
#guard (courtMustRevoke {violationFoundDuringProbation := true} == false)

-- suspended but no probation, no violation (P01): probation and violation required
#guard (courtMustRevoke {convicted := true, sentenceSuspended := true} == false)

-- probation, no suspension, no violation (P01): suspension and violation required
#guard (courtMustRevoke {convicted := true, probationGranted := true} == false)

-- otherwise provided alone (P01): no conditions met
#guard (courtMustRevoke {otherwiseExpresslyProvided := true} == false)

-- no conviction but otherwise all met (P01): requires conviction
#guard (courtMustRevoke {sentenceSuspended := true, probationGranted := true, violationFoundDuringProbation := true, otherwiseExpresslyProvided := false} == false)

end CaliforniaLaw.VEH.S23602
