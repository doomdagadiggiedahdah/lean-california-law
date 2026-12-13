/-!
# Labor Code § 1192

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** For any occupation in which a minimum wage has been established, the commission may issue to an apprentice or learner a special license authorizing the employment of such apprentice or learner for the time and under the conditions which the commission determines and at a wage less than the legal minimum wage.

**P02** The commission shall fix a special wage for such apprentice or learner.
-/

/-!
## Choices made where the text is open

- "may issue" is discretionary; I model only the power to license, as the header says, not whether the commission will.
- "the commission" is not defined in this section; I do not check who it is.
- P02 requires a special wage to be fixed; that duty and the amount are not modelled.
- "apprentice or learner" and "legal minimum wage" are taken as given facts.
-/

/-!
## Points a checker marked as unclear or missing

- Case cannot express whether the proposed wage is below the legal minimum or whether employment stays within the time and conditions the commission determined (P01). This does not change the answer to 'may the commission license', because a license may be issued without either fact. It would matter for whether particular below-minimum employment is authorized.
- P02 (the commission shall fix a special wage) is not modeled. There is no output for the special wage. This is a duty attached to a license, not a condition of the power to issue one.
-/

namespace CaliforniaLaw.LAB.S1192

structure Case where
  /-- A minimum wage has been established for the occupation (P01). -/
  minimumWageEstablished : Bool := false
  /-- The worker is an apprentice or learner (P01). -/
  isApprenticeOrLearner : Bool := false
  deriving DecidableEq, Repr

/-- Whether the commission has power to issue a special license authorizing employment of this worker at less than the
legal minimum wage (P01). `true` means it may. Does NOT say whether it will, nor the amount of the special wage (P02). -/
/- P01: "For any occupation in which a minimum wage has been established, the commission may issue to
   an apprentice or learner a special license authorizing the employment of such apprentice or
   learner for the time and under the conditions which the commission determines and at a wage less
   than the legal minimum wage." Both conditions must hold. -/
def commissionMayLicense (c : Case) : Bool :=
  c.minimumWageEstablished && c.isApprenticeOrLearner

#guard commissionMayLicense { minimumWageEstablished := true, isApprenticeOrLearner := true } == true
#guard commissionMayLicense { minimumWageEstablished := true, isApprenticeOrLearner := false } == false
#guard commissionMayLicense { minimumWageEstablished := false, isApprenticeOrLearner := true } == false
#guard commissionMayLicense { minimumWageEstablished := false, isApprenticeOrLearner := false } == false
#guard commissionMayLicense {} == false
#guard commissionMayLicense { isApprenticeOrLearner := true } == false
#guard commissionMayLicense { minimumWageEstablished := true } == false
#guard (commissionMayLicense { minimumWageEstablished := true, isApprenticeOrLearner := true }) = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- both conditions met (P01): minimum wage occupation and apprentice/learner: commission may issue special license
#guard (commissionMayLicense { minimumWageEstablished := true, isApprenticeOrLearner := true } == true)

-- no minimum wage established (P01): power exists only for occupations in which a minimum wage has been established
#guard (commissionMayLicense { minimumWageEstablished := false, isApprenticeOrLearner := true } == false)

-- not apprentice or learner (P01): license may be issued only to an apprentice or learner
#guard (commissionMayLicense { minimumWageEstablished := true, isApprenticeOrLearner := false } == false)

-- neither condition (P01): neither requirement met
#guard (commissionMayLicense { minimumWageEstablished := false, isApprenticeOrLearner := false } == false)

-- default case (P01): defaults are no minimum wage and not an apprentice
#guard (commissionMayLicense {} == false)

-- only minimum wage field set (P01): worker defaults to not an apprentice or learner
#guard (commissionMayLicense { minimumWageEstablished := true } == false)

-- only apprentice field set (P01): occupation defaults to no minimum wage established
#guard (commissionMayLicense { isApprenticeOrLearner := true } == false)

-- both met, decide form (P01): both requirements of P01 satisfied
#guard (decide (commissionMayLicense { isApprenticeOrLearner := true, minimumWageEstablished := true } = true))

-- learner without minimum wage, negated (P01): no minimum wage, so no special license power
#guard (!(commissionMayLicense { minimumWageEstablished := false, isApprenticeOrLearner := true }))

-- non-learner in minimum wage occupation, negated (P01): ordinary worker not covered by P01
#guard (!(commissionMayLicense { minimumWageEstablished := true, isApprenticeOrLearner := false }))

-- special wage duty does not remove license power (P01 P02): P02 fixes a special wage but P01 power still exists
#guard (commissionMayLicense ({ minimumWageEstablished := true, isApprenticeOrLearner := true } : Case) == true)

-- neither, decide form (P01): no requirement of P01 met
#guard (decide (commissionMayLicense ({ minimumWageEstablished := false, isApprenticeOrLearner := false } : Case) = false))

end CaliforniaLaw.LAB.S1192
