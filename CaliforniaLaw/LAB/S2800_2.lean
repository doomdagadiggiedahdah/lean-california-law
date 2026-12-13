/-!
# Labor Code § 2800.2

Status: **passed**

## The law

Stats. 2005, Ch. 526, Sec. 8 (AB 356, 2005-06 session). In force from 2006-01-01.

**P01** (a) Any employer, employee association, or other entity otherwise providing hospital, surgical, or major medical benefits to its employees or members is solely responsible for notification of its employees or members of the conversion coverage made available pursuant to Part 6.1 (commencing with Section 12670) of Division 2 of the Insurance Code or Section 1373.6 of the Health and Safety Code.

**P02** (b) Any employer, employee association, or other entity, whether private or public, that provides hospital, medical, or surgical expense coverage that a former employee may continue under Section 4980B of Title 26 of the United States Code, Section 1161 et seq. of Title 29 of the United States Code, or Section 300bb of Title 42 of the United States Code, as added by the Consolidated Omnibus Budget Reconciliation Act of 1985 (Public Law 99-272), and as may be later amended (hereafter “COBRA”), shall, in conjunction with the notification required by COBRA that COBRA continuation coverage will cease and conversion coverage is available, and as a part of the notification required by subdivision (a), also notify the former employee, spouse, or former spouse of the availability of the continuation coverage under Section 1373.621 of the Health and Safety Code, and Sections 10116.5 and 11512.03 of the Insurance Code.

**P03** (c) On or after July 1, 2006, notification provided to employees, members, former employees, spouses, or former spouses under subdivisions (a) and (b) shall also include the following notification:
“Please examine your options carefully before declining this coverage.

**P04** You should be aware that companies selling individual health insurance typically require a review of your medical history that could result in a higher premium or you could be denied coverage entirely.”
-/

/-!
## Choices made where the text is open

- Does the (a) conversion notice also go to former employees, spouses and former spouses? (a) names only "employees or members", but (b) says the continuation notice is given "as a part of the notification required by subdivision (a)" to former employees etc. I read (a) as current employees and members only, so mustNotifyConversion is false for former recipients.
- Does (c)'s "under subdivisions (a) and (b)" mean a notice under either one, or only a notice that falls under both? I read it as either.
- Must the entity also "provide benefits" (the providesBenefits flag) for the (b) duty? I used only coverageContinuableUnderCobra and cobraCeaseNoticeRequired, as (b) has its own coverage condition.
- Does (b) apply when the COBRA cease notice is required but no conversion coverage is actually available? I did not require conversionCoverageAvailable for (b).
- "Solely responsible" in (a) (that no one else, such as the insurer, owes the notice) is not modelled, since the header has no fact for who else might owe it.
- Header gap: no field says whether a notice was actually given or its content; the rules only say what is owed.
- Whether (a) "its employees or members" includes former employees, spouses, or former spouses. (b) calls its notice "a part of the notification required by subdivision (a)", which hints that (a) reaches them, but (a) does not say so. Cases about mustNotifyConversion for those recipients, and warning cases for them that rely only on (a), are left out.
- Whether the (b) duty applies when COBRA does not require a cease-of-coverage notice (cobraCeaseNoticeRequired = false). "In conjunction with the notification required by COBRA" may be a condition or only a statement of timing.
- Whether the (b) duty depends on an (a) duty existing (providesBenefits and conversionCoverageAvailable true), since (b) says "as a part of the notification required by subdivision (a)". Positive (b) cases set both to true.
-/

/-!
## Points a checker marked as unclear or missing

- P01/P02 - mustNotifyConversion limits (a) to current employees and members. P02 says the (b) notice to the former employee, spouse, or former spouse is given 'as a part of the notification required by subdivision (a)'. That suggests the (a) conversion notice also reaches former employees and their spouses. Still, P01 itself names only 'employees or members', so the code's reading is fair. The answer only changes the (c) warning if a former employee is owed an (a) notice when (b) does not apply.
- P02 - mustNotifyContinuation needs cobraCeaseNoticeRequired. 'In conjunction with the notification required by COBRA' could be read as only a timing/packaging instruction, not a condition. But if no COBRA cease notice exists, there is nothing to pair the (b) notice with, so treating it as a condition is fair.
- P03 - 'under subdivisions (a) and (b)' is read as (a) OR (b), meaning a notice under either one must carry the warning. The list of recipients in P03 (employees and members, who get only (a) notices) supports this reading.
- Header 'In force from 2006-01-01' - none of the functions checks the date for the (a)/(b) duties. mustNotifyConversion returns true even when noticeDate is in 2005, before the section took effect. This only matters if the model is meant to answer questions about dates before 2006. It is not a numbered piece, so it is not raised as a counterexample.
- P02 - the model does not tie the (b) duty to (a). P02 requires the (b) notice to be part of the (a) notification, but mustNotifyContinuation does not depend on providesBenefits or conversionCoverageAvailable. No Case field can express whether the (b) notice was actually combined with the (a) and COBRA notices.
- P02 - Recipient.spouse / formerSpouse do not record whose spouse it is. The section means the spouse of the former employee, and the facts cannot express that.
-/

namespace CaliforniaLaw.LAB.S2800_2

/-- A calendar date (Gregorian). -/
structure Date where
  /-- Four-digit year, e.g. 2006. -/
  year : Nat := 2006
  /-- Month number 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Who the notice is addressed to (P01-P03). -/
inductive Recipient where
  /-- A current employee of the entity (P01). -/
  | employee
  /-- A member of an employee association or other entity (P01). -/
  | member
  /-- A former employee (P02). -/
  | formerEmployee
  /-- The spouse of a former employee (P02). -/
  | spouse
  /-- The former spouse of a former employee (P02). -/
  | formerSpouse
  deriving DecidableEq, Repr

/-- One entity and one recipient to be notified. The questions ask about the
notice owed by the entity to that single recipient. -/
structure Case where
  /-- The recipient the notice is addressed to (P01, P02). -/
  recipient : Recipient := Recipient.employee
  /-- True if the entity (employer, employee association, or other entity, private or
  public) provides hospital, surgical, or major medical benefits to its employees or
  members (P01). -/
  providesBenefits : Bool := false
  /-- True if conversion coverage is made available under Part 6.1 (commencing with
  Insurance Code Section 12670) of Division 2 of the Insurance Code or Health and Safety
  Code Section 1373.6 for the recipient's coverage (P01). -/
  conversionCoverageAvailable : Bool := false
  /-- True if the entity provides hospital, medical, or surgical expense coverage that a
  former employee may continue under COBRA (26 U.S.C. 4980B, 29 U.S.C. 1161 et seq., or
  42 U.S.C. 300bb) (P02). -/
  coverageContinuableUnderCobra : Bool := false
  /-- True if COBRA requires the entity to notify the recipient that COBRA continuation
  coverage will cease and that conversion coverage is available (P02). -/
  cobraCeaseNoticeRequired : Bool := false
  /-- The date on which the notification is (to be) provided to the recipient (P03). -/
  noticeDate : Date := {}
  deriving DecidableEq, Repr

/-- Is the entity responsible for notifying this recipient of the conversion coverage
under subdivision (a) (P01)? True means it is solely responsible for that notice. It does
NOT cover the content of the notice beyond that, the continuation-coverage notice of (b),
or the warning text of (c). -/
-- P01: "Any employer, employee association, or other entity otherwise providing hospital,
-- surgical, or major medical benefits to its employees or members is solely responsible for
-- notification of its employees or members of the conversion coverage made available pursuant
-- to Part 6.1 ... or Section 1373.6 of the Health and Safety Code."
-- Plainest reading: (a) runs to current employees and members only, and only when conversion
-- coverage is made available. Former employees/spouses are not named in (a); see the open points above.
def mustNotifyConversion (c : Case) : Bool :=
  c.providesBenefits && c.conversionCoverageAvailable &&
    (c.recipient == Recipient.employee || c.recipient == Recipient.member)

/-- Must the entity, together with the COBRA cease-of-coverage notice and as part of the
(a) notice, also notify this former employee, spouse, or former spouse of the availability
of continuation coverage under Health and Safety Code 1373.621 and Insurance Code 10116.5
and 11512.03 (P02)? It does NOT cover the warning text of (c) or whether COBRA itself
requires a notice. -/
-- P02: "...that provides hospital, medical, or surgical expense coverage that a former employee
-- may continue under [COBRA] ... shall, in conjunction with the notification required by COBRA
-- that COBRA continuation coverage will cease and conversion coverage is available ... also
-- notify the former employee, spouse, or former spouse of the availability of the continuation
-- coverage under ... 1373.621 ... 10116.5 and 11512.03."
-- Plainest reading: the duty arises only when a COBRA cease notice is required, and only for
-- former employee, spouse, former spouse.
def mustNotifyContinuation (c : Case) : Bool :=
  c.coverageContinuableUnderCobra && c.cobraCeaseNoticeRequired &&
    (c.recipient == Recipient.formerEmployee || c.recipient == Recipient.spouse ||
      c.recipient == Recipient.formerSpouse)

/-- Helper: is the date on or after July 1, 2006? -/
def dateOnOrAfterJuly2006 (d : Date) : Bool :=
  d.year > 2006 || (d.year == 2006 && (d.month > 7 || (d.month == 7 && d.day >= 1)))

/-- Must the notification given to this recipient under (a) and/or (b) also include the
quoted statement "Please examine your options carefully before declining this coverage.
You should be aware that companies selling individual health insurance typically require
a review of your medical history that could result in a higher premium or you could be
denied coverage entirely." (P03, P04)? True only if some notice is required under (a) or
(b) and it is provided on or after 2006-07-01. It does NOT cover any other content. -/
-- P03: "On or after July 1, 2006, notification provided to employees, members, former
-- employees, spouses, or former spouses under subdivisions (a) and (b) shall also include the
-- following notification: 'Please examine your options carefully before declining this coverage.'"
-- P04: "You should be aware that companies selling individual health insurance typically
-- require a review of your medical history that could result in a higher premium or you could
-- be denied coverage entirely."
-- "(a) and (b)" is read as "(a) or (b)": a notice under either carries the warning.
def mustIncludeDecliningWarning (c : Case) : Bool :=
  (mustNotifyConversion c || mustNotifyContinuation c) && dateOnOrAfterJuly2006 c.noticeDate

-- Tests
-- conversion notice to employee, on the first day: warning required
#guard mustIncludeDecliningWarning
  { providesBenefits := true, conversionCoverageAvailable := true,
    noticeDate := { year := 2006, month := 7, day := 1 } } == true
-- one day before: no warning
#guard mustIncludeDecliningWarning
  { providesBenefits := true, conversionCoverageAvailable := true,
    noticeDate := { year := 2006, month := 6, day := 30 } } == false
-- one day after
#guard mustIncludeDecliningWarning
  { providesBenefits := true, conversionCoverageAvailable := true,
    noticeDate := { year := 2006, month := 7, day := 2 } } == true
-- later year, earlier month
#guard mustIncludeDecliningWarning
  { providesBenefits := true, conversionCoverageAvailable := true,
    noticeDate := { year := 2007, month := 1, day := 1 } } == true
-- earlier year, later month
#guard mustIncludeDecliningWarning
  { providesBenefits := true, conversionCoverageAvailable := true,
    noticeDate := { year := 2005, month := 12, day := 31 } } == false
-- no benefits provided: no duty
#guard mustNotifyConversion { conversionCoverageAvailable := true } == false
-- no conversion coverage available: no duty
#guard mustNotifyConversion { providesBenefits := true } == false
-- member is covered by (a)
#guard mustNotifyConversion
  { recipient := Recipient.member, providesBenefits := true,
    conversionCoverageAvailable := true } == true
-- former employee with COBRA cease notice: continuation notice owed
#guard mustNotifyContinuation
  { recipient := Recipient.formerEmployee, coverageContinuableUnderCobra := true,
    cobraCeaseNoticeRequired := true } == true
-- spouse, but COBRA requires no cease notice
#guard mustNotifyContinuation
  { recipient := Recipient.spouse, coverageContinuableUnderCobra := true } == false
-- current employee is not owed the (b) notice
#guard mustNotifyContinuation
  { coverageContinuableUnderCobra := true, cobraCeaseNoticeRequired := true } == false
-- (b) notice on 2006-07-01 to former spouse carries the warning
#guard mustIncludeDecliningWarning
  { recipient := Recipient.formerSpouse, coverageContinuableUnderCobra := true,
    cobraCeaseNoticeRequired := true,
    noticeDate := { year := 2006, month := 7, day := 1 } } == true
-- no notice required at all: no warning
#guard mustIncludeDecliningWarning { noticeDate := { year := 2010, month := 1, day := 1 } } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- conversion: employee, benefits and conversion available (P01): entity providing benefits is solely responsible for notifying its employees of conversion coverage
#guard (mustNotifyConversion {recipient := Recipient.employee, providesBenefits := true, conversionCoverageAvailable := true} == true)

-- conversion: member, benefits and conversion available (P01): (a) covers employees or members
#guard (mustNotifyConversion {recipient := Recipient.member, providesBenefits := true, conversionCoverageAvailable := true} == true)

-- conversion: employee, all facts true (P01 P02): COBRA facts do not remove the (a) duty
#guard (mustNotifyConversion {recipient := Recipient.employee, providesBenefits := true, conversionCoverageAvailable := true, coverageContinuableUnderCobra := true, cobraCeaseNoticeRequired := true} == true)

-- conversion: entity provides no benefits (P01): (a) applies only to an entity providing hospital, surgical, or major medical benefits
#guard (mustNotifyConversion {recipient := Recipient.employee, providesBenefits := false, conversionCoverageAvailable := true} == false)

-- conversion: no conversion coverage available (P01): the notice is of conversion coverage made available under the named laws; none is available
#guard (mustNotifyConversion {recipient := Recipient.member, providesBenefits := true, conversionCoverageAvailable := false} == false)

-- conversion: all facts false (P01): no benefits, no conversion coverage
#guard (mustNotifyConversion {recipient := Recipient.employee} == false)

-- continuation: former employee, all facts true (P02): (b) requires notice to the former employee of continuation coverage
#guard (mustNotifyContinuation {recipient := Recipient.formerEmployee, providesBenefits := true, conversionCoverageAvailable := true, coverageContinuableUnderCobra := true, cobraCeaseNoticeRequired := true} == true)

-- continuation: spouse, all facts true (P02): (b) names the spouse
#guard (mustNotifyContinuation {recipient := Recipient.spouse, providesBenefits := true, conversionCoverageAvailable := true, coverageContinuableUnderCobra := true, cobraCeaseNoticeRequired := true} == true)

-- continuation: former spouse, all facts true (P02): (b) names the former spouse
#guard (mustNotifyContinuation {recipient := Recipient.formerSpouse, providesBenefits := true, conversionCoverageAvailable := true, coverageContinuableUnderCobra := true, cobraCeaseNoticeRequired := true} == true)

-- continuation: coverage not continuable under COBRA (P02): (b) applies only to an entity whose coverage a former employee may continue under COBRA
#guard (mustNotifyContinuation {recipient := Recipient.formerEmployee, providesBenefits := true, conversionCoverageAvailable := true, coverageContinuableUnderCobra := false, cobraCeaseNoticeRequired := true} == false)

-- continuation: current employee (P02): (b) notice goes only to former employee, spouse, or former spouse
#guard (mustNotifyContinuation {recipient := Recipient.employee, providesBenefits := true, conversionCoverageAvailable := true, coverageContinuableUnderCobra := true, cobraCeaseNoticeRequired := true} == false)

-- continuation: member (P02): (b) notice goes only to former employee, spouse, or former spouse
#guard (mustNotifyContinuation {recipient := Recipient.member, providesBenefits := true, conversionCoverageAvailable := true, coverageContinuableUnderCobra := true, cobraCeaseNoticeRequired := true} == false)

-- warning: employee (a) notice on 2006-07-01 (P01 P03 P04): on or after July 1, 2006 includes the day itself
#guard (mustIncludeDecliningWarning {recipient := Recipient.employee, providesBenefits := true, conversionCoverageAvailable := true, noticeDate := {year := 2006, month := 7, day := 1}} == true)

-- warning: employee (a) notice on 2006-06-30 (P01 P03): one day before July 1, 2006
#guard (mustIncludeDecliningWarning {recipient := Recipient.employee, providesBenefits := true, conversionCoverageAvailable := true, noticeDate := {year := 2006, month := 6, day := 30}} == false)

-- warning: member (a) notice on 2006-07-02 (P01 P03 P04): one day after July 1, 2006
#guard (mustIncludeDecliningWarning {recipient := Recipient.member, providesBenefits := true, conversionCoverageAvailable := true, noticeDate := {year := 2006, month := 7, day := 2}} == true)

-- warning: employee (a) notice on 2007-01-01 (P01 P03 P04): later year, after July 1, 2006
#guard (mustIncludeDecliningWarning {recipient := Recipient.employee, providesBenefits := true, conversionCoverageAvailable := true, noticeDate := {year := 2007, month := 1, day := 1}} == true)

-- warning: employee (a) notice on 2006-01-01 (P01 P03): before July 1, 2006 (later day number, earlier month)
#guard (mustIncludeDecliningWarning {recipient := Recipient.employee, providesBenefits := true, conversionCoverageAvailable := true, noticeDate := {year := 2006, month := 1, day := 1}} == false)

-- warning: employee (a) notice on 2005-12-31 (P01 P03): earlier year with high month and day
#guard (mustIncludeDecliningWarning {recipient := Recipient.employee, providesBenefits := true, conversionCoverageAvailable := true, noticeDate := {year := 2005, month := 12, day := 31}} == false)

-- warning: no notice required, late date (P01 P02 P03): no (a) duty (no benefits) and (b) does not reach current employees, so no notification to add the warning to
#guard (mustIncludeDecliningWarning {recipient := Recipient.employee, providesBenefits := false, conversionCoverageAvailable := true, noticeDate := {year := 2008, month := 3, day := 1}} == false)

-- warning: all facts false (P01 P02 P03): no notice required under (a) or (b)
#guard (mustIncludeDecliningWarning {recipient := Recipient.member, noticeDate := {year := 2010, month := 8, day := 15}} == false)

-- warning: former employee (b) notice on 2006-07-01 (P02 P03 P04): (b) notice to former employee on the start date
#guard (mustIncludeDecliningWarning {recipient := Recipient.formerEmployee, providesBenefits := true, conversionCoverageAvailable := true, coverageContinuableUnderCobra := true, cobraCeaseNoticeRequired := true, noticeDate := {year := 2006, month := 7, day := 1}} == true)

-- warning: former spouse (b) notice on 2006-06-30 (P02 P03): one day before July 1, 2006
#guard (mustIncludeDecliningWarning {recipient := Recipient.formerSpouse, providesBenefits := true, conversionCoverageAvailable := true, coverageContinuableUnderCobra := true, cobraCeaseNoticeRequired := true, noticeDate := {year := 2006, month := 6, day := 30}} == false)

-- warning: spouse (b) notice on 2006-12-31 (P02 P03 P04): after July 1, 2006
#guard (mustIncludeDecliningWarning {recipient := Recipient.spouse, providesBenefits := true, conversionCoverageAvailable := true, coverageContinuableUnderCobra := true, cobraCeaseNoticeRequired := true, noticeDate := {year := 2006, month := 12, day := 31}} == true)

end CaliforniaLaw.LAB.S2800_2
