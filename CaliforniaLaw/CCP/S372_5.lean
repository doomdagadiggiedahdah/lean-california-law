/-!
# Code of Civil Procedure § 372.5

Status: **passed**

## The law

Stats. 2018, Ch. 817, Sec. 1 (AB 2185, 2017-18 session). In force from 2019-01-01.

**P01** (a) The court may appoint a guardian ad litem under a pseudonym pursuant to the requirements of this section.

**P02** (b) A person who applies for appointment as a guardian ad litem under a pseudonym shall, at the same time that the application is filed, file an ex parte request for leave to appear under a pseudonym.

**P03** The ex parte request shall allege facts and circumstances establishing the guardian ad litem’s overriding
interest in preserving his or her anonymity.

**P04** (c) To permit an applicant for appointment as a guardian ad litem to appear under pseudonym, the court shall make each of the following findings:

**P05** (1) That the applicant has an overriding interest in preserving anonymity that supports permitting the applicant to appear under a pseudonym.

**P06** (2) That there is a substantial probability that the applicant’s interest in preserving anonymity will be prejudiced if the applicant is not permitted to appear under a pseudonym.

**P07** (3) That permitting the applicant to appear under a pseudonym is narrowly tailored to serve the applicant’s interest in preserving anonymity without unduly prejudicing the public’s right of access or the ability of the other parties to prosecute,
defend, or resolve the action.

**P08** (4) That there are no less restrictive means of protecting the applicant’s interest in preserving his or her anonymity.

**P09** (d) (1) The court may make any further orders necessary to preserve the applicant’s anonymity or to allow the other parties or financial institutions to know the applicant’s identity to the extent necessary to prosecute, defend, or resolve the action.

**P10** (2) In addition to any other orders, the court may require a guardian ad litem who is permitted to appear under a pseudonym and is not represented by counsel to designate a mailing or electronic address for service of process and to consent to accept service of process under the pseudonym at that address for purposes of the action.

**P11** (e) (1) If a guardian ad litem is permitted to appear under a pseudonym, all court decisions, orders, petitions, and any documents filed with the court shall be written in a manner that protects the name and personal identifying information of the guardian ad litem from public disclosure, except to the extent the information is necessary for the parties to prosecute, defend, or resolve the action.

**P12** (2) For purposes of this subdivision, “personal identifying information” includes the guardian ad litem’s name or any part thereof, his or her address or any part thereof, and the city or unincorporated area of the guardian ad litem’s residence.

**P13** (f) The responsibility for excluding the name and personal identifying information of the guardian ad litem from documents filed with the court rests solely with the parties and their attorneys.

**P14** This section
does not require the court to review pleadings or other papers for compliance with this subdivision.

**P15** (g) After granting permission for a guardian ad litem to appear under a pseudonym pursuant to this section, the court shall retain discretion to reconsider its decision.

**P16** (h) This section does not affect the right of a plaintiff or petitioner to pursue litigation under a pseudonym in appropriate circumstances.
-/

/-!
## Choices made where the text is open

- P02 and P03 are treated as conditions of the court being able to permit the pseudonym. The section does not say what follows if the request is filed late or lacks the allegations. A person should decide if those are strict preconditions.
- "may permit" is modelled as a necessary condition: all four findings plus a proper request. The court keeps discretion, so the function does not say it must permit.
- mayRequireServiceAddress: "In addition to any other orders" is read as an extra power. It needs only that a pseudonym was permitted and no counsel represents the guardian.
-/

/-!
## Points a checker marked as unclear or missing

- The code also makes a timely ex parte request with the required allegations (P02-P03) a precondition to permission. The words put this as a duty on the applicant, not expressly as a condition on the court; treating it as a precondition is a fair reading.
- P09, P11-P16 (further orders, PII redaction, responsibility for redaction, reconsideration, the plaintiff's own pseudonym right) are not modelled.
-/

namespace CaliforniaLaw.CCP.S372_5

/-- Facts about an application to appear as guardian ad litem under a pseudonym (CCP 372.5). -/
structure Case where
  /-- P02: the ex parte request for leave to appear under a pseudonym was filed at the same time as the application. -/
  requestFiledWithApplication : Bool := false
  /-- P03: the request alleges facts establishing the applicant's overriding interest in anonymity. -/
  requestAllegesOverridingInterest : Bool := false
  /-- P05: court finds the applicant has an overriding interest in anonymity. -/
  findsOverridingInterest : Bool := false
  /-- P06: court finds substantial probability the interest will be prejudiced without a pseudonym. -/
  findsSubstantialProbability : Bool := false
  /-- P07: court finds pseudonym is narrowly tailored without unduly prejudicing public access or other parties. -/
  findsNarrowlyTailored : Bool := false
  /-- P08: court finds no less restrictive means exist. -/
  findsNoLessRestrictiveMeans : Bool := false
  /-- P10: the guardian ad litem is permitted to use a pseudonym. -/
  permittedPseudonym : Bool := false
  /-- P10: the guardian ad litem is represented by counsel. -/
  representedByCounsel : Bool := false
  deriving DecidableEq, Repr

/-- True if the court may permit the applicant to appear under a pseudonym (P02-P08):
the request was properly filed and all four findings are made. Does NOT cover further orders or later reconsideration. -/
/- P02: "shall, at the same time that the application is filed, file an ex parte request"
   P03: "The ex parte request shall allege facts and circumstances establishing ... overriding interest"
   P04: "the court shall make each of the following findings:" P05-P08 four findings. -/
def mayPermitPseudonym (c : Case) : Bool :=
  c.requestFiledWithApplication && c.requestAllegesOverridingInterest &&
  c.findsOverridingInterest && c.findsSubstantialProbability &&
  c.findsNarrowlyTailored && c.findsNoLessRestrictiveMeans

/-- True if the court may require the guardian to designate an address for service and consent to service under the pseudonym (P10). -/
/- P10: "the court may require a guardian ad litem who is permitted to appear under a pseudonym and
   is not represented by counsel to designate a mailing or electronic address ..." -/
def mayRequireServiceAddress (c : Case) : Bool :=
  c.permittedPseudonym && !c.representedByCounsel

#guard mayPermitPseudonym {} == false
#guard mayPermitPseudonym { requestFiledWithApplication := true, requestAllegesOverridingInterest := true, findsOverridingInterest := true, findsSubstantialProbability := true, findsNarrowlyTailored := true, findsNoLessRestrictiveMeans := true } == true
#guard mayPermitPseudonym { requestFiledWithApplication := true, requestAllegesOverridingInterest := true, findsOverridingInterest := true, findsSubstantialProbability := true, findsNarrowlyTailored := true } == false
#guard mayPermitPseudonym { requestFiledWithApplication := true, requestAllegesOverridingInterest := true, findsOverridingInterest := true, findsSubstantialProbability := true, findsNoLessRestrictiveMeans := true } == false
#guard mayPermitPseudonym { requestAllegesOverridingInterest := true, findsOverridingInterest := true, findsSubstantialProbability := true, findsNarrowlyTailored := true, findsNoLessRestrictiveMeans := true } == false
#guard mayPermitPseudonym { requestFiledWithApplication := true, findsOverridingInterest := true, findsSubstantialProbability := true, findsNarrowlyTailored := true, findsNoLessRestrictiveMeans := true } == false
#guard mayRequireServiceAddress { permittedPseudonym := true } == true
#guard mayRequireServiceAddress { permittedPseudonym := true, representedByCounsel := true } == false
#guard mayRequireServiceAddress { representedByCounsel := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met (P02 P03 P04 P05 P06 P07 P08): all requirements
#guard (mayPermitPseudonym {requestFiledWithApplication := true, requestAllegesOverridingInterest := true, findsOverridingInterest := true, findsSubstantialProbability := true, findsNarrowlyTailored := true, findsNoLessRestrictiveMeans := true} == true)

-- request not filed with application (P02): must file at same time
#guard (mayPermitPseudonym {requestFiledWithApplication := false, requestAllegesOverridingInterest := true, findsOverridingInterest := true, findsSubstantialProbability := true, findsNarrowlyTailored := true, findsNoLessRestrictiveMeans := true} == false)

-- request lacks allegations (P03): must allege facts
#guard (mayPermitPseudonym {requestFiledWithApplication := true, requestAllegesOverridingInterest := false, findsOverridingInterest := true, findsSubstantialProbability := true, findsNarrowlyTailored := true, findsNoLessRestrictiveMeans := true} == false)

-- no overriding interest finding (P05): finding 1
#guard (mayPermitPseudonym {requestFiledWithApplication := true, requestAllegesOverridingInterest := true, findsOverridingInterest := false, findsSubstantialProbability := true, findsNarrowlyTailored := true, findsNoLessRestrictiveMeans := true} == false)

-- no substantial probability (P06): finding 2
#guard (mayPermitPseudonym {requestFiledWithApplication := true, requestAllegesOverridingInterest := true, findsOverridingInterest := true, findsSubstantialProbability := false, findsNarrowlyTailored := true, findsNoLessRestrictiveMeans := true} == false)

-- not narrowly tailored (P07): finding 3
#guard (mayPermitPseudonym {requestFiledWithApplication := true, requestAllegesOverridingInterest := true, findsOverridingInterest := true, findsSubstantialProbability := true, findsNarrowlyTailored := false, findsNoLessRestrictiveMeans := true} == false)

-- less restrictive means exist (P08): finding 4
#guard (mayPermitPseudonym {requestFiledWithApplication := true, requestAllegesOverridingInterest := true, findsOverridingInterest := true, findsSubstantialProbability := true, findsNarrowlyTailored := true, findsNoLessRestrictiveMeans := false} == false)

-- nothing (P04): no findings
#guard (mayPermitPseudonym {} == false)

-- findings only, no request (P02 P04): request required
#guard (mayPermitPseudonym {findsOverridingInterest := true, findsSubstantialProbability := true, findsNarrowlyTailored := true, findsNoLessRestrictiveMeans := true} == false)

-- service address unrepresented (P10): permitted and unrepresented
#guard (mayRequireServiceAddress {permittedPseudonym := true, representedByCounsel := false} == true)

-- service address represented (P10): represented by counsel
#guard (mayRequireServiceAddress {permittedPseudonym := true, representedByCounsel := true} == false)

-- service address not permitted (P10): not permitted pseudonym
#guard (mayRequireServiceAddress {permittedPseudonym := false, representedByCounsel := false} == false)

-- service address neither (P10): neither condition
#guard (mayRequireServiceAddress {permittedPseudonym := false, representedByCounsel := true} == false)

end CaliforniaLaw.CCP.S372_5
