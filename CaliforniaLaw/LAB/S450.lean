/-!
# Labor Code § 450

Status: **passed**

## The law

Stats. 1998, Ch. 442, Sec. 1 (AB 1570, 1997-98 session). In force from 1999-01-01.

**P01** (a) No employer, or agent or officer thereof, or other person, may compel or coerce any employee, or applicant for employment, to patronize his or her employer, or any other person, in the purchase of any thing of value.

**P02** (b) For purposes of this section, to compel or coerce the purchase of any thing of value includes, but is not limited to, instances where an employer requires the payment of a fee or consideration of any type from an applicant for employment for any of the following purposes:

**P03** (1) For an individual to apply for employment orally or in writing.

**P04** (2) For an individual to receive, obtain, complete, or submit an application for employment.

**P05** (3) For an employer to provide, accept, or process an application for employment.
-/

/-!
## Choices made where the text is open

- Whether a listed applicant fee (P02-P05) counts as coercion without separate proof of compulsion: read as yes ("includes ... instances where an employer requires the payment"). A court might still require coercion.
- "Includes, but is not limited to": other fees or demands may also be coercion; only the listed ones and the general demand-plus-coercion case are modelled.
- "Compelled or coerced" is a question of fact for the court; it is taken as the given fact compelledOrCoerced.
- The header has no fact telling whether the victim is an applicant rather than an employee. The fee branch (P02-P05) speaks only of applicants, but victimIsEmployeeOrApplicant cannot tell them apart, so an employee charged a listed fee is treated as covered. A person should decide whether a separate "is applicant" fact is needed.
- The header has no fact for whether the one requiring the fee is an "employer" (P02 says "an employer"); the actor fact is not used because "or other person" in P01 covers anyone.
- A required applicant fee for some other purpose (not listed in (b)(1)-(3)) without a finding of compulsion: the list is "not limited to", so the words do not settle it.
-/

/-!
## Points a checker marked as unclear or missing

- whether a fee for an unlisted purpose amounts to coercion is left to the compelledOrCoerced fact.
-/

namespace CaliforniaLaw.LAB.S450

/-- What an applicant is charged a fee for (P02-P05). -/
inductive FeePurpose where
  /-- No fee required. -/
  | noFee
  /-- Fee to apply for employment orally or in writing (P03). -/
  | toApply
  /-- Fee to receive, obtain, complete or submit an application (P04). -/
  | toHandleApplication
  /-- Fee for the employer to provide, accept or process an application (P05). -/
  | toProcessApplication
  /-- Fee for some other purpose. -/
  | otherPurpose
  deriving DecidableEq, Repr

/-- Facts about one demand (LAB 450). -/
structure Case where
  /-- The one acting is an employer, its agent or officer, or another person (P01). -/
  actorIsEmployerAgentOrOther : Bool := true
  /-- The person affected is an employee or an applicant for employment (P01). -/
  victimIsEmployeeOrApplicant : Bool := false
  /-- The demand is to patronize the employer or any other person in purchasing a thing of value (P01). -/
  demandIsToPurchaseThingOfValue : Bool := false
  /-- The employee or applicant was compelled or coerced (a question of fact for the court) (P01). -/
  compelledOrCoerced : Bool := false
  /-- The employer required an applicant to pay a fee or consideration (P02). -/
  feeRequiredFromApplicant : Bool := false
  /-- The purpose of that fee (P03-P05). -/
  feePurpose : FeePurpose := .noFee
  deriving DecidableEq, Repr

/-- Helper: the fee purpose is one of the three listed in (b)(1)-(3). -/
def listedFeePurpose (p : FeePurpose) : Bool :=
  match p with
  | FeePurpose.toApply => true
  | FeePurpose.toHandleApplication => true
  | FeePurpose.toProcessApplication => true
  | _ => false

/-- Whether the conduct is prohibited (P01-P05): true if the victim is an employee or applicant and either (purchase of a thing of value demanded and compelled or coerced) or the employer required an applicant fee for apply/obtain-submit-application/process-application purposes. Does NOT cover penalties. -/
-- P01: "No employer, or agent or officer thereof, or other person, may compel or coerce any employee,
-- or applicant for employment, to patronize his or her employer, or any other person, in the purchase
-- of any thing of value."
-- P02: "to compel or coerce the purchase of any thing of value includes, but is not limited to,
-- instances where an employer requires the payment of a fee or consideration of any type from an
-- applicant for employment for any of the following purposes:" P03-P05: apply; receive/obtain/complete/submit
-- an application; provide/accept/process an application.
-- The listed fee cases count as compulsion without separate proof of coercion. "Or other person"
-- covers everyone, so the actor fact does not change the answer.
def isProhibited (c : Case) : Bool :=
  c.victimIsEmployeeOrApplicant
  && ((c.demandIsToPurchaseThingOfValue && c.compelledOrCoerced)
      || (c.feeRequiredFromApplicant && listedFeePurpose c.feePurpose))

#guard isProhibited { victimIsEmployeeOrApplicant := true, demandIsToPurchaseThingOfValue := true, compelledOrCoerced := true } == true
#guard isProhibited { victimIsEmployeeOrApplicant := true, demandIsToPurchaseThingOfValue := true, compelledOrCoerced := false } == false
#guard isProhibited { victimIsEmployeeOrApplicant := true, demandIsToPurchaseThingOfValue := false, compelledOrCoerced := true } == false
#guard isProhibited { victimIsEmployeeOrApplicant := false, demandIsToPurchaseThingOfValue := true, compelledOrCoerced := true } == false
#guard isProhibited { victimIsEmployeeOrApplicant := true, feeRequiredFromApplicant := true, feePurpose := .toApply } == true
#guard isProhibited { victimIsEmployeeOrApplicant := true, feeRequiredFromApplicant := true, feePurpose := .toHandleApplication } == true
#guard isProhibited { victimIsEmployeeOrApplicant := true, feeRequiredFromApplicant := true, feePurpose := .toProcessApplication } == true
#guard isProhibited { victimIsEmployeeOrApplicant := true, feeRequiredFromApplicant := true, feePurpose := .otherPurpose } == false
#guard isProhibited { victimIsEmployeeOrApplicant := true, feeRequiredFromApplicant := true, feePurpose := .noFee } == false
#guard isProhibited { victimIsEmployeeOrApplicant := true, feeRequiredFromApplicant := false, feePurpose := .toApply } == false
#guard isProhibited { victimIsEmployeeOrApplicant := false, feeRequiredFromApplicant := true, feePurpose := .toApply } == false
#guard isProhibited {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- coerced purchase (P01): compelled patronage
#guard (isProhibited {victimIsEmployeeOrApplicant := true, demandIsToPurchaseThingOfValue := true, compelledOrCoerced := true} == true)

-- purchase not coerced (P01): no compulsion
#guard (isProhibited {victimIsEmployeeOrApplicant := true, demandIsToPurchaseThingOfValue := true, compelledOrCoerced := false} == false)

-- coerced but not a purchase (P01): must be a purchase of a thing of value
#guard (isProhibited {victimIsEmployeeOrApplicant := true, demandIsToPurchaseThingOfValue := false, compelledOrCoerced := true} == false)

-- fee to apply (P02 P03): (b)(1)
#guard (isProhibited {victimIsEmployeeOrApplicant := true, feeRequiredFromApplicant := true, feePurpose := .toApply} == true)

-- fee to obtain application (P02 P04): (b)(2)
#guard (isProhibited {victimIsEmployeeOrApplicant := true, feeRequiredFromApplicant := true, feePurpose := .toHandleApplication} == true)

-- fee to process application (P02 P05): (b)(3)
#guard (isProhibited {victimIsEmployeeOrApplicant := true, feeRequiredFromApplicant := true, feePurpose := .toProcessApplication} == true)

-- no fee no demand (P01 P02): nothing demanded
#guard (isProhibited {victimIsEmployeeOrApplicant := true} == false)

-- victim not employee or applicant, coerced purchase (P01): protects employees and applicants
#guard (isProhibited {victimIsEmployeeOrApplicant := false, demandIsToPurchaseThingOfValue := true, compelledOrCoerced := true} == false)

-- victim not applicant, fee (P02): fee from applicant
#guard (isProhibited {victimIsEmployeeOrApplicant := false, feeRequiredFromApplicant := true, feePurpose := .toApply} == false)

-- coerced purchase and fee both (P01 P03): either suffices
#guard (isProhibited {victimIsEmployeeOrApplicant := true, demandIsToPurchaseThingOfValue := true, compelledOrCoerced := true, feeRequiredFromApplicant := true, feePurpose := .toApply} == true)

-- other-purpose fee plus coerced purchase (P01): coerced purchase still prohibited
#guard (isProhibited {victimIsEmployeeOrApplicant := true, demandIsToPurchaseThingOfValue := true, compelledOrCoerced := true, feeRequiredFromApplicant := true, feePurpose := .otherPurpose} == true)

-- all defaults (P01): no facts
#guard (isProhibited ({} : Case) == false)

end CaliforniaLaw.LAB.S450
