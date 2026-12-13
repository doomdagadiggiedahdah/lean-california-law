/-!
# Labor Code § 1402.5

Status: **passed**

## The law

Stats. 2002, Ch. 780, Sec. 1 (AB 2957, 2001-02 session). In force from 2003-01-01.

**P01** (a) An employer is not required to comply with the notice requirement contained in subdivision (a) of Section 1401 if the department determines that all of the following conditions exist:

**P02** (1) As of the time that notice would have been required, the employer was actively seeking capital or business.

**P03** (2) The capital or business sought, if obtained, would have enabled the employer to avoid or postpone the relocation or
termination.

**P04** (3) The employer reasonably and in good faith believed that giving the notice required by subdivision (a) of Section 1401 would have precluded the employer from obtaining the needed capital or business.

**P05** (b) The department may not determine that the employer was actively seeking capital or business under subdivision (a) unless the employer provides the department with both of the following:

**P06** (1) A written record consisting of all documents relevant to the determination of whether the employer was actively seeking capital or business, as specified by the department.

**P07** (2) An affidavit verifying the contents of the documents contained in the record.

**P08** (c) The affidavit provided to the
department pursuant to paragraph (2) of subdivision (b) shall contain a declaration signed under penalty of perjury stating that the affidavit and the contents of the documents contained in the record submitted pursuant to paragraph (1) of subdivision (b) are true and correct.

**P09** (d) This section does not apply to notice of a mass layoff as defined by subdivision (d) of Section 1400.
-/

/-!
## Choices made where the text is open

- The department must "determine" the conditions exist; I treat the Bool facts as the department's findings. Is that right?
- Subdivisions (b) and (c) are read as limiting only condition (1) (actively seeking), not (2) or (3).
- Is a missing perjury declaration (c) fatal to the record, or only a defect the employer can cure? I treat it as required.
- Section 1401(a) and the 1400(d) mass layoff definition are not in this section; mass layoff is taken from the header flag.
-/

/-!
## Points a checker marked as unclear or missing

- P01 - the exemption depends on the department actually making a determination. The code treats the conditions being met as equivalent to that determination.
-/

namespace CaliforniaLaw.LAB.S1402_5

/-- Facts about an employer seeking relief from the Section 1401(a) notice requirement. -/
structure Case where
  /-- P01(1): as of when notice would have been required, the employer was actively seeking capital or business (as the department determines). -/
  activelySeekingCapital : Bool := false
  /-- P01(2): the capital or business sought, if obtained, would have enabled avoiding or postponing the relocation or termination. -/
  wouldHaveAvoidedOrPostponed : Bool := false
  /-- P01(3): the employer reasonably and in good faith believed notice would have precluded obtaining the capital or business. -/
  reasonableGoodFaithBelief : Bool := false
  /-- P05(1): employer gave the department a written record of all relevant documents, as the department specified. -/
  providedWrittenRecord : Bool := false
  /-- P05(2): employer gave the department an affidavit verifying the contents of the documents. -/
  providedAffidavit : Bool := false
  /-- P08: the affidavit contains a declaration signed under penalty of perjury that the affidavit and the documents are true and correct. -/
  affidavitHasPerjuryDeclaration : Bool := false
  /-- P09: the notice concerns a mass layoff as defined in Section 1400(d). -/
  isMassLayoff : Bool := false
  deriving DecidableEq, Repr

/-- True when the department may find the employer was actively seeking capital or business. -/
/- (b) "The department may not determine that the employer was actively seeking capital or business under
   subdivision (a) unless the employer provides the department with both of the following: (1) A written record ...
   (2) An affidavit ..."  (c) the affidavit "shall contain a declaration signed under penalty of perjury".
   Reading: the record, the affidavit and the declaration are all needed for condition (1) only. -/
def seekingCapitalProven (c : Case) : Bool :=
  c.activelySeekingCapital && c.providedWrittenRecord && c.providedAffidavit && c.affidavitHasPerjuryDeclaration

/-- 1 if the employer is not required to comply with the Section 1401(a) notice requirement under this section; 0 if it is still required. -/
/- (a) "An employer is not required to comply with the notice requirement ... if the department determines that
   all of the following conditions exist: (1) ... actively seeking capital or business. (2) The capital or business
   sought, if obtained, would have enabled the employer to avoid or postpone the relocation or termination.
   (3) The employer reasonably and in good faith believed that giving the notice ... would have precluded ..."
   (d) "This section does not apply to notice of a mass layoff". -/
def exemptFromNotice (c : Case) : Nat :=
  if seekingCapitalProven c && c.wouldHaveAvoidedOrPostponed && c.reasonableGoodFaithBelief && !c.isMassLayoff then 1 else 0

/-- Helper for tests: every condition met. -/
def fullCase : Case :=
  { activelySeekingCapital := true, wouldHaveAvoidedOrPostponed := true, reasonableGoodFaithBelief := true,
    providedWrittenRecord := true, providedAffidavit := true, affidavitHasPerjuryDeclaration := true,
    isMassLayoff := false }

#guard exemptFromNotice fullCase == 1
#guard exemptFromNotice { fullCase with activelySeekingCapital := false } == 0
#guard exemptFromNotice { fullCase with wouldHaveAvoidedOrPostponed := false } == 0
#guard exemptFromNotice { fullCase with reasonableGoodFaithBelief := false } == 0
#guard exemptFromNotice { fullCase with providedWrittenRecord := false } == 0
#guard exemptFromNotice { fullCase with providedAffidavit := false } == 0
#guard exemptFromNotice { fullCase with affidavitHasPerjuryDeclaration := false } == 0
#guard exemptFromNotice { fullCase with isMassLayoff := true } == 0
#guard exemptFromNotice {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01-P08): all three conditions and documentation
#guard (exemptFromNotice {activelySeekingCapital := true, wouldHaveAvoidedOrPostponed := true, reasonableGoodFaithBelief := true, providedWrittenRecord := true, providedAffidavit := true, affidavitHasPerjuryDeclaration := true} == 1)

-- default (P01): nothing met
#guard (exemptFromNotice {} == 0)

-- not seeking capital (P02): (a)(1) fails
#guard (exemptFromNotice {wouldHaveAvoidedOrPostponed := true, reasonableGoodFaithBelief := true, providedWrittenRecord := true, providedAffidavit := true, affidavitHasPerjuryDeclaration := true} == 0)

-- would not have avoided (P03): (a)(2) fails
#guard (exemptFromNotice {activelySeekingCapital := true, reasonableGoodFaithBelief := true, providedWrittenRecord := true, providedAffidavit := true, affidavitHasPerjuryDeclaration := true} == 0)

-- no good faith belief (P04): (a)(3) fails
#guard (exemptFromNotice {activelySeekingCapital := true, wouldHaveAvoidedOrPostponed := true, providedWrittenRecord := true, providedAffidavit := true, affidavitHasPerjuryDeclaration := true} == 0)

-- no written record (P05 P06): (b)(1) required
#guard (exemptFromNotice {activelySeekingCapital := true, wouldHaveAvoidedOrPostponed := true, reasonableGoodFaithBelief := true, providedAffidavit := true, affidavitHasPerjuryDeclaration := true} == 0)

-- no affidavit (P05 P07): (b)(2) required
#guard (exemptFromNotice {activelySeekingCapital := true, wouldHaveAvoidedOrPostponed := true, reasonableGoodFaithBelief := true, providedWrittenRecord := true} == 0)

-- affidavit lacks perjury declaration (P08): affidavit shall contain the declaration
#guard (exemptFromNotice {activelySeekingCapital := true, wouldHaveAvoidedOrPostponed := true, reasonableGoodFaithBelief := true, providedWrittenRecord := true, providedAffidavit := true} == 0)

-- mass layoff (P09): section does not apply to mass layoff
#guard (exemptFromNotice {activelySeekingCapital := true, wouldHaveAvoidedOrPostponed := true, reasonableGoodFaithBelief := true, providedWrittenRecord := true, providedAffidavit := true, affidavitHasPerjuryDeclaration := true, isMassLayoff := true} == 0)

-- conditions met but no documentation (P05): department may not find active seeking without record and affidavit
#guard (exemptFromNotice {activelySeekingCapital := true, wouldHaveAvoidedOrPostponed := true, reasonableGoodFaithBelief := true} == 0)

-- documents only (P01 P05): conditions of (a) not met
#guard (exemptFromNotice {providedWrittenRecord := true, providedAffidavit := true, affidavitHasPerjuryDeclaration := true} == 0)

-- mass layoff, nothing else (P09): no relief
#guard (exemptFromNotice {isMassLayoff := true} == 0)

end CaliforniaLaw.LAB.S1402_5
