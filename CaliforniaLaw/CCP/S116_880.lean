/-!
# Code of Civil Procedure § 116.880

Status: **passed**

## The law

Stats. 2015, Ch. 451, Sec. 4 (SB 491, 2015-16 session). In force from 2017-01-01.

**P01** (a) If the judgment (1) was for one thousand dollars ($1,000) or less, (2) resulted from a motor vehicle accident occurring on a California highway caused by the defendant’s operation of a motor vehicle, and (3) has remained unsatisfied for more than 90 days after the judgment became final, the judgment creditor may file with the Department of Motor Vehicles a notice requesting a suspension of the
judgment debtor’s privilege to operate a motor vehicle.

**P02** (b) The notice shall state that the judgment has not been satisfied, and shall be accompanied by (1) a fee set by the department, (2) the judgment of the court determining that the judgment resulted from a motor vehicle accident occurring on a California highway caused by the judgment debtor’s operation of a motor vehicle, and (3) a declaration that the judgment has not been satisfied.

**P03** The fee shall be used by the department to finance the costs of administering this section and shall not exceed the department’s actual costs.

**P04** (c) Upon receipt of a notice, the department shall attempt to notify the judgment debtor by telephone, if possible, otherwise by certified mail, that the judgment debtor’s privilege to operate a motor vehicle will be suspended for a period of 90 days, beginning 20 days after receipt of notice by the
department from the judgment creditor, unless satisfactory proof, as provided in subdivision (e), is provided to the department before that date.

**P05** (d) At the time the notice is filed, the department shall give the judgment creditor a copy of the notice that indicates the filing fee paid by the judgment creditor, and includes a space to be signed by the judgment creditor acknowledging payment of the judgment by the judgment debtor.

**P06** The judgment creditor shall mail or deliver a signed copy of the acknowledgment to the judgment debtor once the judgment is satisfied.

**P07** (e) The department shall terminate the suspension, or the suspension proceedings, upon the occurrence of one or more of the following:

**P08** (1) Receipt of proof that the judgment has been satisfied, either (A) by a copy of the notice required by this section
signed by the judgment creditor acknowledging satisfaction of the judgment, or (B) by a declaration of the judgment debtor stating that the judgment has been satisfied.

**P09** (2) Receipt of proof that the judgment debtor is complying with a court-ordered payment schedule.

**P10** (3) Proof that the judgment debtor had insurance covering the accident sufficient to satisfy the judgment.

**P11** (4) A deposit with the department of the amount of the unsatisfied judgment, if the judgment debtor presents proof, satisfactory to the department, of inability to locate the judgment creditor.

**P12** (5) At the end of 90 days.

**P13** (f) If the suspension has been terminated under subdivision (e), the action is final and shall not be
reinstituted.

**P14** If the suspension is terminated, Section 14904 of the Vehicle Code shall apply.

**P15** Money deposited with the department under this section shall be handled in the same manner as money deposited under paragraph (4) of subdivision (a) of Section 16377 of the Vehicle Code.

**P16** (g) A public agency is not liable for an injury caused by the suspension, termination of suspension, or the failure to suspend a person’s privilege to operate a motor vehicle as authorized by this section.

**P17** (h) This section shall become operative on January 1, 2017.
-/

/-!
## Choices made where the text is open

- Day counting for the suspension: I took "beginning 20 days after receipt" as day 20 and proof arriving on day 20 or later as ending the suspension after (day - 20) days served; proof on day 20 gives 0 days. Please confirm whether the boundary should be inclusive.
- P13 says a terminated suspension means the action "shall not be reinstituted"; it is unclear whether this bars a new notice only for the same judgment (assumed, per header) and whether a termination at the end of 90 days (e)(5) also counts. I treated any prior termination as a bar via the header flag.
- Whether a deposit or proof is "satisfactory to the department" is for the department; the header supplies qualifyingProofDay.
- P01 does not say when a judgment "became final" if appealed; taken as a given number of days.
- The header has no field for the fee being the amount the department set, or for the notice stating the judgment is unsatisfied separately from the fee; I treat noticeWithFee as covering both (as its comment says).
- Proof received exactly on day 20 (the day the suspension begins) or on days near the end (e.g. 109, 110): whether the start/end day counts as a day served is not fixed by the words.
- Judgment of 0 cents.
-/

/-!
## Points a checker marked as unclear or missing

- proof received exactly on day 20 yields 0 days served; P04 says 'before that date', but immediate termination under (e) also gives 0. Equivalent outcome.
- (e)(4) needs both a deposit and proof of inability to locate the creditor; the single qualifyingProofDay field relies on the caller to require both.
-/

namespace CaliforniaLaw.CCP.S116_880

/-- One unsatisfied small judgment and a creditor's request to the DMV. Money in cents, time in days. -/
structure Case where
  /-- Amount of the judgment, in cents (P01; limit $1,000 = 100,000 cents). -/
  judgmentCents : Nat := 0
  /-- The judgment resulted from a motor vehicle accident on a California highway caused by the defendant's operation of a motor vehicle (P01). -/
  fromCaliforniaHighwayAccident : Bool := true
  /-- Days the judgment has remained unsatisfied since it became final (P01). -/
  daysUnsatisfiedSinceFinal : Nat := 0
  /-- The notice states the judgment is unsatisfied and is accompanied by the DMV fee (P02). -/
  noticeWithFee : Bool := true
  /-- The notice is accompanied by the court judgment determining the accident and causation (P02). -/
  noticeWithJudgment : Bool := true
  /-- The notice is accompanied by a declaration that the judgment is unsatisfied (P02). -/
  noticeWithDeclaration : Bool := true
  /-- A suspension for this judgment was earlier terminated under subdivision (e), so the action is final (P13). -/
  priorSuspensionTerminated : Bool := false
  /-- Day, counted in days after the DMV received the creditor's notice, on which the DMV first received qualifying proof under (e)(1)-(4): proof of satisfaction (creditor acknowledgment or debtor declaration), proof of compliance with a court-ordered payment schedule, proof of insurance sufficient to satisfy the judgment, or a deposit of the judgment amount with satisfactory proof the creditor cannot be located. none if no such proof ever (P07-P11). -/
  qualifyingProofDay : Option Nat := none
  deriving DecidableEq, Repr

/-- Whether the judgment creditor may file a notice requesting suspension of the debtor's driving privilege (P01, P02, P13). `true` means the filing conditions are all met. -/
-- P01: "(1) was for one thousand dollars ($1,000) or less, (2) resulted from a motor vehicle
-- accident occurring on a California highway ..., and (3) has remained unsatisfied for more
-- than 90 days after the judgment became final" -- all three are required (the "and").
-- P02: "The notice shall state that the judgment has not been satisfied, and shall be
-- accompanied by (1) a fee ..., (2) the judgment of the court ..., and (3) a declaration" --
-- all required.
-- P13: "If the suspension has been terminated under subdivision (e), the action is final and
-- shall not be reinstituted."
-- $1,000 = 100000 cents, "or less" is inclusive; "more than 90 days" is strict.
def mayFileNotice (c : Case) : Bool :=
  decide (c.judgmentCents ≤ 100000)
    && c.fromCaliforniaHighwayAccident
    && decide (c.daysUnsatisfiedSinceFinal > 90)
    && c.noticeWithFee
    && c.noticeWithJudgment
    && c.noticeWithDeclaration
    && !c.priorSuspensionTerminated

/-- Number of days of suspension the debtor actually serves after a proper notice. The suspension is 90 days, beginning 20 days after the DMV receives the notice, unless qualifying proof arrives before that date (then 0), and it ends early on qualifying proof (P04, P07-P12). Returns 0 if the notice may not be filed. Does NOT cover liability of public agencies. -/
-- P04: "suspended for a period of 90 days, beginning 20 days after receipt of notice by the
-- department ..., unless satisfactory proof ... is provided to the department before that date."
-- P07-P11: the department "shall terminate the suspension, or the suspension proceedings"
-- on qualifying proof. P12: "(5) At the end of 90 days."
-- Proof on a day before day 20 stops it (0 days). Proof on day p >= 20 ends the suspension
-- then, after p - 20 days served, capped at 90. Day counting at the boundary is flagged.
def suspensionDaysServed (c : Case) : Nat :=
  if !mayFileNotice c then 0
  else
    match c.qualifyingProofDay with
    | none => 90
    | some p => if p < 20 then 0 else min 90 (p - 20)

#guard mayFileNotice { judgmentCents := 100000, daysUnsatisfiedSinceFinal := 91 } == true
#guard mayFileNotice { judgmentCents := 100001, daysUnsatisfiedSinceFinal := 91 } == false
#guard mayFileNotice { judgmentCents := 99999, daysUnsatisfiedSinceFinal := 91 } == true
#guard mayFileNotice { judgmentCents := 5000, daysUnsatisfiedSinceFinal := 90 } == false
#guard mayFileNotice { judgmentCents := 5000, daysUnsatisfiedSinceFinal := 91 } == true
#guard mayFileNotice { daysUnsatisfiedSinceFinal := 91, noticeWithFee := false } == false
#guard mayFileNotice { daysUnsatisfiedSinceFinal := 91, fromCaliforniaHighwayAccident := false } == false
#guard mayFileNotice { daysUnsatisfiedSinceFinal := 91, priorSuspensionTerminated := true } == false
#guard suspensionDaysServed { daysUnsatisfiedSinceFinal := 91 } == 90
#guard suspensionDaysServed { daysUnsatisfiedSinceFinal := 91, qualifyingProofDay := some 19 } == 0
#guard suspensionDaysServed { daysUnsatisfiedSinceFinal := 91, qualifyingProofDay := some 20 } == 0
#guard suspensionDaysServed { daysUnsatisfiedSinceFinal := 91, qualifyingProofDay := some 50 } == 30
#guard suspensionDaysServed { daysUnsatisfiedSinceFinal := 91, qualifyingProofDay := some 110 } == 90
#guard suspensionDaysServed { daysUnsatisfiedSinceFinal := 91, qualifyingProofDay := some 200 } == 90
#guard suspensionDaysServed { daysUnsatisfiedSinceFinal := 50 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- $500 judgment, 120 days (P01 P02): all conditions met
#guard (mayFileNotice {judgmentCents := 50000, daysUnsatisfiedSinceFinal := 120} == true)

-- judgment exactly $1,000 (P01): $1,000 or less
#guard (mayFileNotice {judgmentCents := 100000, daysUnsatisfiedSinceFinal := 120} == true)

-- judgment $1,000.01 (P01): over $1,000
#guard (mayFileNotice {judgmentCents := 100001, daysUnsatisfiedSinceFinal := 120} == false)

-- unsatisfied exactly 90 days (P01): must be more than 90 days
#guard (mayFileNotice {judgmentCents := 50000, daysUnsatisfiedSinceFinal := 90} == false)

-- unsatisfied 91 days (P01): more than 90 days
#guard (mayFileNotice {judgmentCents := 50000, daysUnsatisfiedSinceFinal := 91} == true)

-- not highway accident (P01): must result from CA highway accident
#guard (mayFileNotice {judgmentCents := 50000, daysUnsatisfiedSinceFinal := 120, fromCaliforniaHighwayAccident := false} == false)

-- no fee (P02): notice shall be accompanied by fee
#guard (mayFileNotice {judgmentCents := 50000, daysUnsatisfiedSinceFinal := 120, noticeWithFee := false} == false)

-- no judgment attached (P02): notice shall be accompanied by the judgment
#guard (mayFileNotice {judgmentCents := 50000, daysUnsatisfiedSinceFinal := 120, noticeWithJudgment := false} == false)

-- no declaration (P02): notice shall be accompanied by declaration
#guard (mayFileNotice {judgmentCents := 50000, daysUnsatisfiedSinceFinal := 120, noticeWithDeclaration := false} == false)

-- prior suspension terminated (P13): action final, not reinstituted
#guard (mayFileNotice {judgmentCents := 50000, daysUnsatisfiedSinceFinal := 120, priorSuspensionTerminated := true} == false)

-- full suspension, no proof (P04 P12): 90 day suspension ends at 90 days
#guard (suspensionDaysServed {judgmentCents := 50000, daysUnsatisfiedSinceFinal := 120} == 90)

-- proof on day 19 (P04 P07): proof before suspension begins on day 20
#guard (suspensionDaysServed {judgmentCents := 50000, daysUnsatisfiedSinceFinal := 120, qualifyingProofDay := some 19} == 0)

-- proof on day 5 (P04 P08): proof well before start
#guard (suspensionDaysServed {judgmentCents := 50000, daysUnsatisfiedSinceFinal := 120, qualifyingProofDay := some 5} == 0)

-- proof on day 50 (P04 P07): suspension from day 20 terminated on day 50: 30 days
#guard (suspensionDaysServed {judgmentCents := 50000, daysUnsatisfiedSinceFinal := 120, qualifyingProofDay := some 50} == 30)

-- proof on day 200 (P04 P12): suspension already ended at 90 days
#guard (suspensionDaysServed {judgmentCents := 50000, daysUnsatisfiedSinceFinal := 120, qualifyingProofDay := some 200} == 90)

-- no suspension when notice improper (too large) (P01): notice may not be filed
#guard (suspensionDaysServed {judgmentCents := 100001, daysUnsatisfiedSinceFinal := 120} == 0)

-- no suspension when only 90 days (P01): notice may not be filed
#guard (suspensionDaysServed {judgmentCents := 50000, daysUnsatisfiedSinceFinal := 90} == 0)

-- no suspension after prior termination (P13): shall not be reinstituted
#guard (suspensionDaysServed {judgmentCents := 50000, daysUnsatisfiedSinceFinal := 120, priorSuspensionTerminated := true} == 0)

-- $1,000 judgment, 91 days, full suspension (P01 P04 P12): both limits met at edge
#guard (suspensionDaysServed {judgmentCents := 100000, daysUnsatisfiedSinceFinal := 91} == 90)

end CaliforniaLaw.CCP.S116_880
