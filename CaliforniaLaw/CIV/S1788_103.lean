/-!
# Civil Code § 1788.103

Status: **passed**

## The law

Stats. 2022, Ch. 452, Sec. 21 (SB 1498, 2021-22 session). In force from 2023-01-01.

**P01** (a) A student loan servicer shall do both of the following:

**P02** (1) Comply with this title.

**P03** (2) Comply with all applicable federal laws relating to student loan servicing, as from time to time amended, and the regulations promulgated thereunder.

**P04** (b) Any consumer who suffers damage as a result of the failure of a student loan servicer to comply with paragraph (1) or (2) of subdivision (a) may, subject to the requirements of subdivisions (d) to (g), inclusive, bring an action on that consumer’s behalf and on behalf of a similarly situated class of consumers against that student loan servicer to recover or obtain any of the following:

**P05** (1) Actual damages, but in no case, shall the total award of damages be less than five hundred dollars ($500) per plaintiff, per violation.

**P06** (2) An order enjoining the methods, acts, or practices.

**P07** (3) Restitution of property.

**P08** (4) Punitive damages.
(5) Attorney’s fees.

**P09** (6) Any other relief that the court deems proper.

**P10** (c) In addition to any other remedies provided by this subdivision or otherwise provided by law, whenever it is proven by a preponderance of the evidence that a student loan servicer has engaged in conduct that substantially interferes with a borrower’s
right to an alternative payment arrangement; loan forgiveness, cancellation, or discharge; or any other financial benefit as established under the terms of a borrower’s promissory note or under the Higher Education Act of 1965 (20 U.S.C.

**P11** Sec. 1070a et seq.), as from time to time amended, and the regulations promulgated thereunder, the court shall award treble actual damages to the plaintiff, but in no case shall the award of damages be less than one thousand five hundred dollars ($1,500) per plaintiff, per violation.

**P12** (d) (1) At least 45 days before bringing an action for damages or injunctive relief pursuant to this chapter, a consumer shall do all of the following:

**P13** (A) Provide written notice to the person alleged to have violated subdivision (a) regarding the nature of the alleged violations.

**P14** (B) Demand that the person correct and remedy the method, acts, or practices to which the notice required by subparagraph (A) refers.

**P15** (2) The notice required by this subdivision shall be sent by certified or registered mail, return receipt requested, to the person’s address on file with the Department of Financial Protection and Innovation or to the person’s principal place of business within California.

**P16** (e) An action for damages or injunctive relief brought by a consumer only on that consumer’s behalf may not be maintained under subdivision (b) upon a showing by a person that an appropriate correction and remedy is given, or agreed to be given within a reasonable time, to the consumer within 30 days after receipt of the notice.

**P17** (f) An action for damages brought by a consumer on both the consumer’s
behalf and on behalf of a similarly situated class of consumers may not be maintained under subdivision (b) upon a showing by a person alleged to have employed or committed methods, acts, or practices declared unlawful that all of the following are true:

**P18** (1) All consumers similarly situated have been identified, or a reasonable effort to identify those other consumers has been made.

**P19** (2) All consumers so identified have been notified that, upon their request, the person shall make the appropriate correction and remedy.

**P20** (3) The correction and remedy requested by the consumers has been, or, in a reasonable time, will be, given.

**P21** (4) The person has ceased from engaging, or if immediate cessation is impossible or unreasonably expensive under the
circumstances, the person will, within a reasonable time, cease to engage, in the methods, act, or practices.

**P22** (g) Attempts to comply with a demand described in paragraph (2) of subdivision (d) by a person receiving that demand shall be construed to be an offer to compromise and shall be inadmissible as evidence pursuant to Section 1152 of the Evidence Code.

**P23** Furthermore, these attempts to comply with a demand shall not be considered an admission of engaging in an act or practice declared unlawful by subdivision (a).

**P24** Evidence of compliance or attempts to comply with this section may be introduced by a defendant for the purpose of establishing good faith or to show compliance with subdivision (a).

**P25** (h) An award of damages shall not be given in an action based on a method, act, or practice in violation of subdivision (a) if the person alleged to have employed or committed that method,
act, or practice does both of the following:

**P26** (1) Proves by a preponderance of the evidence that the violation was not intentional and resulted from a bona fide error notwithstanding the use of reasonable procedures adopted to avoid that error.

**P27** (2) Makes an appropriate correction, repair, replacement, or other remedy according to the provisions of subdivisions (d) and (e) as required by law.

**P28** (i) The commissioner shall administer and enforce the provisions of this title and may promulgate rules and regulations and issue orders consistent with that authority.

**P29** (1) The commissioner shall have the authority to carry over any regulations issued pursuant to the Student Loan Servicing Act in order to implement equivalent provisions of this act.

**P30** (2) Any rules issued pursuant to the Student Loan Servicing Act in effect at the time of enactment of this act shall remain in effect until the commissioner repeals or reissues those regulations.
-/

/-!
## Choices made where the text is open

- Subdivision (b)(1) "actual damages, but ... not less than $500 per plaintiff, per violation": I read it as the larger of actual damages and the minimum, not actual plus a minimum.
- Subdivision (c) says treble damages are "in addition to any other remedies": I read it as one award, the larger of treble actual damages and $1,500 per plaintiff per violation (replacing the $500 floor), not stacked on top of (b).
- Whether the (h) bona fide error bar also removes the treble award under (c) is not stated. I applied it to every award of damages.
- The 45-day notice in (d) is applied to both individual and class actions for damages.
- The 30-day period in (e) runs from receipt of the notice; the header gives only a yes/no fact, so I take it as given.
- "Reasonable time" in (e) and (f) is left to the court; the header facts are taken as already decided.
- (e) and (f) bars apply only "upon a showing by" the servicer; I assume the fact flags are true only when so shown.
- Header gap: no fact says whether the consumer's notice reached the servicer's correct address, apart from noticeSentProperly. Nothing more is needed.
- Whether, under (c), treble actual damages replace actual damages or are added on top of the (b) award.
- Whether the 45-day notice requirement and (h) apply to class members other than the named consumer.
-/

/-!
## Points a checker marked as unclear or missing

- (c) says 'in addition to any other remedies'. That could mean treble damages are added on top of the (b) actual damages, giving 4x. The code uses max(3 x actual, $1,500 x plaintiffs x violations) instead of the (b) award. 'Award treble actual damages' replacing the single actual damages is a fair reading.
- The code requires notice, a failure to comply, and damage suffered before it awards the (c) treble damages. (c) is triggered by proof of substantial interference. Applying the (b)/(d) gate to it is a fair reading, because the action is still brought under this chapter.
- Injunctive-only actions are not modelled. The same is true of punitive damages, attorney's fees, restitution, other relief, the evidence rules in (g), and the commissioner's powers in (i). (d) and (e) also apply to injunctive actions, and (f) does not; none of that can be expressed.
- The 30-day window in (e) is a single Bool, so the day-30 and day-31 boundary cannot be tested. The same goes for the 'reasonable time' parts of (e) and (f)(3)-(4).
- actualDamagesCents is one total. The $500 and $1,500 floors are applied to the aggregate (floor x plaintiffs x violations). They are not applied per plaintiff per violation, so one plaintiff's damages above the floor can hide another plaintiff's shortfall. Example: plaintiff A has $0 and plaintiff B has $1,000. A per-plaintiff floor gives $1,500. The aggregate gives max($1,000, $1,000) = $1,000. The facts cannot split damages by plaintiff, so this cannot be written as a test.
-/

namespace CaliforniaLaw.CIV.S1788_103

/-- Facts about a consumer's damages action against a student loan servicer (CIV 1788.103). -/
structure Case where
  /-- The servicer failed to comply with this title or with applicable federal student loan servicing laws or regulations (P01-P03). -/
  servicerFailedToComply : Bool := true
  /-- The consumer suffered damage as a result of that failure (P04). -/
  consumerSufferedDamage : Bool := true
  /-- Number of plaintiffs (P05, P11). Unit: persons. -/
  numberOfPlaintiffs : Nat := 1
  /-- Number of violations (P05, P11). -/
  numberOfViolations : Nat := 1
  /-- Total actual damages in cents across all plaintiffs and violations (P05). -/
  actualDamagesCents : Nat := 0
  /-- It is proven by a preponderance of the evidence that the servicer substantially interfered with the borrower's right to an alternative payment arrangement, loan forgiveness, cancellation or discharge, or other financial benefit under the promissory note or the Higher Education Act (P10). -/
  substantialInterference : Bool := false
  /-- Consumer gave written notice of the alleged violations to the servicer AND demanded correction (P13, P14). -/
  noticeWithDemandGiven : Bool := false
  /-- Whole days between the notice and the bringing of the action (P12: at least 45). -/
  noticeDaysBeforeAction : Nat := 0
  /-- Notice was sent by certified or registered mail, return receipt requested, to the servicer's address on file with the Department of Financial Protection and Innovation or its California principal place of business (P15). -/
  noticeSentProperly : Bool := false
  /-- The action is brought on behalf of a similarly situated class as well (P17); false = only on the consumer's own behalf (P16). -/
  isClassAction : Bool := false
  /-- Individual action: an appropriate correction and remedy was given, or agreed to be given within a reasonable time, to the consumer within 30 days after receipt of the notice (P16). -/
  remedyGivenToConsumerWithin30Days : Bool := false
  /-- Class action: all similarly situated consumers have been identified or a reasonable effort made (P18). -/
  classIdentified : Bool := false
  /-- Class action: all identified consumers have been notified that on request the servicer will correct and remedy (P19). -/
  classNotified : Bool := false
  /-- Class action: the correction and remedy requested has been or in a reasonable time will be given (P20). -/
  classRemedyGiven : Bool := false
  /-- Class action: the servicer has ceased (or will within a reasonable time, if immediate cessation is impossible or unreasonably expensive) the methods, acts or practices (P21). -/
  practicesCeased : Bool := false
  /-- The servicer proves by a preponderance of the evidence that the violation was not intentional and resulted from a bona fide error despite reasonable procedures to avoid it (P26). -/
  bonaFideError : Bool := false
  /-- The servicer made an appropriate correction, repair, replacement or other remedy according to subdivisions (d) and (e) as required by law (P27). -/
  appropriateCorrectionMade : Bool := false
  deriving DecidableEq, Repr

/-- Helper: notice requirements of (d) are met. -/
-- "At least 45 days before bringing an action ... a consumer shall ... (A) Provide written notice ...
--  (B) Demand that the person correct ... (2) ... sent by certified or registered mail, return receipt requested ..."
def noticeOk (c : Case) : Bool :=
  c.noticeWithDemandGiven && c.noticeDaysBeforeAction >= 45 && c.noticeSentProperly

/-- Helper: the action is barred by (e) (individual) or (f) (class). -/
-- (e) "may not be maintained ... upon a showing ... that an appropriate correction and remedy is given ... within 30 days"
-- (f) "may not be maintained ... upon a showing ... that all of the following are true" (1)-(4)
def barred (c : Case) : Bool :=
  if c.isClassAction then
    c.classIdentified && c.classNotified && c.classRemedyGiven && c.practicesCeased
  else
    c.remedyGivenToConsumerWithin30Days

/-- 1 if the consumer's action for damages under (b) may be maintained: servicer violated, consumer damaged, notice with demand given properly at least 45 days before, and not barred by (e) (individual action: remedy within 30 days) or (f) (class action: all four conditions shown); 0 otherwise. Does NOT cover injunctive-only actions or the bona fide error bar. -/
-- "Any consumer who suffers damage as a result of the failure of a student loan servicer to comply ...
--  may, subject to the requirements of subdivisions (d) to (g) ... bring an action"
def damagesActionMaintainable (c : Case) : Nat :=
  if c.servicerFailedToComply && c.consumerSufferedDamage && noticeOk c && !barred c then 1 else 0

/-- The minimum total damages award in cents when damages are awarded: 500 dollars per plaintiff per violation, or 1500 dollars per plaintiff per violation if substantialInterference applies. Ignores whether the action is maintainable or barred. -/
-- "in no case, shall the total award of damages be less than five hundred dollars ($500) per plaintiff, per violation"
-- "in no case shall the award of damages be less than one thousand five hundred dollars ($1,500) per plaintiff, per violation"
def minimumDamagesCents (c : Case) : Nat :=
  (if c.substantialInterference then 150000 else 50000) * c.numberOfPlaintiffs * c.numberOfViolations

/-- The damages award in cents: 0 if the action is not maintainable or if damages are barred by (h) (bona fide error AND appropriate correction made); otherwise the larger of actual damages and the minimum, or, if substantialInterference, the larger of treble actual damages and the 1500-dollar minimum. Does NOT include punitive damages, fees, restitution or injunction. -/
-- "(h) An award of damages shall not be given ... if the person ... does both of the following: (1) Proves ...
--  bona fide error ... (2) Makes an appropriate correction"
-- "the court shall award treble actual damages to the plaintiff, but in no case ... less than $1,500"
-- Reading: "actual damages, but not less than $500" = max(actual, minimum).
def damagesAwardCents (c : Case) : Nat :=
  if damagesActionMaintainable c == 0 || (c.bonaFideError && c.appropriateCorrectionMade) then 0
  else if c.substantialInterference then Nat.max (3 * c.actualDamagesCents) (minimumDamagesCents c)
  else Nat.max c.actualDamagesCents (minimumDamagesCents c)

/-- Test base: proper notice. -/
def okCase : Case :=
  { noticeWithDemandGiven := true, noticeDaysBeforeAction := 45, noticeSentProperly := true }

#guard damagesActionMaintainable okCase == 1
#guard damagesActionMaintainable { okCase with noticeDaysBeforeAction := 44 } == 0
#guard damagesActionMaintainable { okCase with noticeSentProperly := false } == 0
#guard damagesActionMaintainable { okCase with remedyGivenToConsumerWithin30Days := true } == 0
#guard damagesActionMaintainable { okCase with isClassAction := true, classIdentified := true, classNotified := true, classRemedyGiven := true } == 1
#guard damagesActionMaintainable { okCase with isClassAction := true, classIdentified := true, classNotified := true, classRemedyGiven := true, practicesCeased := true } == 0
#guard minimumDamagesCents { numberOfPlaintiffs := 2, numberOfViolations := 3 } == 300000
#guard minimumDamagesCents { substantialInterference := true } == 150000
#guard damagesAwardCents okCase == 50000
#guard damagesAwardCents { okCase with actualDamagesCents := 50001 } == 50001
#guard damagesAwardCents { okCase with actualDamagesCents := 49999 } == 50000
#guard damagesAwardCents { okCase with substantialInterference := true, actualDamagesCents := 50000 } == 150000
#guard damagesAwardCents { okCase with substantialInterference := true, actualDamagesCents := 50001 } == 150003
#guard damagesAwardCents { okCase with bonaFideError := true, appropriateCorrectionMade := true } == 0
#guard damagesAwardCents { okCase with bonaFideError := true } == 50000
#guard damagesAwardCents {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- proper notice exactly 45 days (P04 P12 P15): at least 45 days
#guard (damagesActionMaintainable {noticeWithDemandGiven := true, noticeDaysBeforeAction := 45, noticeSentProperly := true} == 1)

-- notice 44 days (P12): under 45 days
#guard (damagesActionMaintainable {noticeWithDemandGiven := true, noticeDaysBeforeAction := 44, noticeSentProperly := true} == 0)

-- notice 46 days (P12): over 45 days
#guard (damagesActionMaintainable {noticeWithDemandGiven := true, noticeDaysBeforeAction := 46, noticeSentProperly := true} == 1)

-- no notice (P12): notice and demand required
#guard (damagesActionMaintainable {noticeDaysBeforeAction := 60, noticeSentProperly := true} == 0)

-- notice not by certified mail (P15): notice must be sent by certified or registered mail to proper address
#guard (damagesActionMaintainable {noticeWithDemandGiven := true, noticeDaysBeforeAction := 60} == 0)

-- no damage (P04): consumer must suffer damage
#guard (damagesActionMaintainable {consumerSufferedDamage := false, noticeWithDemandGiven := true, noticeDaysBeforeAction := 60, noticeSentProperly := true} == 0)

-- no violation (P04): must be a failure to comply
#guard (damagesActionMaintainable {servicerFailedToComply := false, noticeWithDemandGiven := true, noticeDaysBeforeAction := 60, noticeSentProperly := true} == 0)

-- individual, remedied within 30 days (P16): (e) bars individual action
#guard (damagesActionMaintainable {noticeWithDemandGiven := true, noticeDaysBeforeAction := 60, noticeSentProperly := true, remedyGivenToConsumerWithin30Days := true} == 0)

-- class, individual remedy given (P16 P17): (e) only for actions on consumer's own behalf; (f) conditions not shown
#guard (damagesActionMaintainable {noticeWithDemandGiven := true, noticeDaysBeforeAction := 60, noticeSentProperly := true, isClassAction := true, remedyGivenToConsumerWithin30Days := true} == 1)

-- class, three of four conditions (P17 P18 P19 P20 P21): all four must be shown
#guard (damagesActionMaintainable {noticeWithDemandGiven := true, noticeDaysBeforeAction := 60, noticeSentProperly := true, isClassAction := true, classIdentified := true, classNotified := true, classRemedyGiven := true} == 1)

-- class, all four conditions (P17 P18 P19 P20 P21): (f) bars class action
#guard (damagesActionMaintainable {noticeWithDemandGiven := true, noticeDaysBeforeAction := 60, noticeSentProperly := true, isClassAction := true, classIdentified := true, classNotified := true, classRemedyGiven := true, practicesCeased := true} == 0)

-- individual, class conditions shown (P16 P17): (f) applies to class actions only
#guard (damagesActionMaintainable {noticeWithDemandGiven := true, noticeDaysBeforeAction := 60, noticeSentProperly := true, classIdentified := true, classNotified := true, classRemedyGiven := true, practicesCeased := true} == 1)

-- minimum, 2 plaintiffs 3 violations (P05): 2*3*$500 = $3,000
#guard (minimumDamagesCents {numberOfPlaintiffs := 2, numberOfViolations := 3} == 300000)

-- minimum with interference, 2 plaintiffs 3 violations (P11): 2*3*$1,500 = $9,000
#guard (minimumDamagesCents {numberOfPlaintiffs := 2, numberOfViolations := 3, substantialInterference := true} == 900000)

-- minimum single (P05): $500
#guard (minimumDamagesCents {} == 50000)

-- award: actual below minimum (P05): no less than $500
#guard (damagesAwardCents {noticeWithDemandGiven := true, noticeDaysBeforeAction := 60, noticeSentProperly := true, actualDamagesCents := 30000} == 50000)

-- award: actual above minimum (P05): actual damages
#guard (damagesAwardCents {noticeWithDemandGiven := true, noticeDaysBeforeAction := 60, noticeSentProperly := true, actualDamagesCents := 80000} == 80000)

-- award: treble below 1500 minimum (P10 P11): 3*$400 = $1,200 < $1,500
#guard (damagesAwardCents {noticeWithDemandGiven := true, noticeDaysBeforeAction := 60, noticeSentProperly := true, actualDamagesCents := 40000, substantialInterference := true} == 150000)

-- award: treble above 1500 (P10 P11): 3*$600 = $1,800
#guard (damagesAwardCents {noticeWithDemandGiven := true, noticeDaysBeforeAction := 60, noticeSentProperly := true, actualDamagesCents := 60000, substantialInterference := true} == 180000)

-- award: treble equals minimum, 2 plaintiffs (P11): 3*$1,000 = $3,000 = 2*$1,500
#guard (damagesAwardCents {noticeWithDemandGiven := true, noticeDaysBeforeAction := 60, noticeSentProperly := true, numberOfPlaintiffs := 2, actualDamagesCents := 100000, substantialInterference := true} == 300000)

-- award: bona fide error and correction (P25 P26 P27): (h) both shown
#guard (damagesAwardCents {noticeWithDemandGiven := true, noticeDaysBeforeAction := 60, noticeSentProperly := true, actualDamagesCents := 80000, bonaFideError := true, appropriateCorrectionMade := true} == 0)

-- award: bona fide error only (P25 P26): (h) needs both
#guard (damagesAwardCents {noticeWithDemandGiven := true, noticeDaysBeforeAction := 60, noticeSentProperly := true, actualDamagesCents := 80000, bonaFideError := true} == 80000)

-- award: correction only (P25 P27): (h) needs both
#guard (damagesAwardCents {noticeWithDemandGiven := true, noticeDaysBeforeAction := 60, noticeSentProperly := true, actualDamagesCents := 80000, appropriateCorrectionMade := true} == 80000)

-- award: not maintainable (P12): notice too late
#guard (damagesAwardCents {noticeWithDemandGiven := true, noticeDaysBeforeAction := 44, noticeSentProperly := true, actualDamagesCents := 80000} == 0)

end CaliforniaLaw.CIV.S1788_103
