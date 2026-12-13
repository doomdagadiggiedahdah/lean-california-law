/-!
# Commercial Code § 5108

Status: **passed**

## The law

Stats. 1996, Ch. 176, Sec. 7 (SB 1599, 1995-96 session). In force from 1997-01-01.

**P01** (a) Except as otherwise provided in Section 5109, an issuer shall honor a presentation that, as determined by the standard practice referred to in subdivision (e), appears on its face strictly to comply with the terms and conditions of the letter of credit.

**P02** Except as otherwise provided in Section 5113 and unless otherwise agreed with the applicant, an issuer shall dishonor a presentation that does not appear so to comply.

**P03** (b) An issuer has a reasonable time after presentation, but not beyond the end of the seventh business day of the issuer after the day of its receipt of documents:

**P04** (1) to honor,
(2) if the letter of credit provides for honor to be completed more than seven business days after presentation, to accept a draft or incur a deferred obligation, or

**P05** (3) to give notice to the presenter of discrepancies in the presentation.

**P06** (c) Except as otherwise provided in subdivision (d), an issuer is precluded from asserting as a basis for dishonor any discrepancy if timely notice is not given, or any discrepancy not stated in the notice if timely notice is given.

**P07** (d) Failure to give the notice specified in subdivision (b) or to mention fraud, forgery, or expiration in the notice does not preclude the issuer from asserting as a basis for dishonor fraud or forgery as described in subdivision (a) of Section 5109 or expiration of the letter of credit before presentation.

**P08** (e) An issuer shall observe standard practice of financial institutions that regularly issue letters of credit.

**P09** Determination of the issuer’s observance of the standard practice is a matter of interpretation for the court.

**P10** The court shall offer the parties a reasonable opportunity to present evidence of the standard practice.

**P11** (f) An issuer is not responsible for:

**P12** (1) the performance or nonperformance of the underlying contract, arrangement, or transaction,

**P13** (2) an act or omission of others, or

**P14** (3) observance or knowledge of the usage of a particular trade other than the standard practice referred to in subdivision (e).

**P15** (g) If an undertaking constituting a letter of credit under paragraph (10) of subdivision (a) of Section 5102 contains nondocumentary conditions, an issuer shall disregard the nondocumentary conditions and treat them as if they were not stated.

**P16** (h) An issuer that has dishonored a presentation shall return the documents or hold them at the disposal of, and send advice to that effect to, the presenter.

**P17** (i) An issuer that has honored a presentation as permitted or required by this division:

**P18** (1) is entitled to be reimbursed by the applicant in immediately
available funds not later than the date of its payment of funds;

**P19** (2) takes the documents free of claims of the beneficiary or presenter;

**P20** (3) is precluded from asserting a right of recourse on a draft under Sections 3414 and 3415;

**P21** (4) except as otherwise provided in Sections 5110 and 5117, is precluded from restitution of money paid or other value given by mistake to the extent the mistake concerns discrepancies in the documents or tender which are apparent on the face of the presentation; and

**P22** (5) is discharged to the extent of its performance under the letter of credit unless the issuer honored a presentation in which a required signature of a beneficiary was forged.
-/

/-!
## Choices made where the text is open

- P03 says "seventh business day ... after the day of its receipt of documents"; P04 says "more than seven business days after presentation". These may or may not count from the same day. I used the header's count (business days after receipt, deadline day 7) and did not model P04.
- "not beyond the end of the seventh business day": I take day 7 as timely and day 8 as late.
- Notice must also be within a reasonable time (the header flag); I require both the day limit and the flag for timely notice.
- Whether a presentation "appears on its face strictly to comply" is for the court (P09); I take the header flag as given.
- When the presentation complies but Section 5109 applies, or does not comply but Section 5113 or agreement applies, I return notDetermined.
- A presentation that does not appear to comply where only Section 5109 applies: the dishonor duty (P02) names only 5113 and agreement as exceptions, but the header describes notDetermined as covering any 5109 exception, so it could be mustDishonor or notDetermined.
- Notice given on business day 0 (the day of receipt itself): the seven days run "after the day of its receipt", and the section does not say whether day 0 counts.
-/

/-!
## Points a checker marked as unclear or missing

- The Discrepancy.expiration value is documented as expiration before presentation, matching P07. Expiration after presentation has no separate value, so a user would have to code it as ordinary. That gives the right result.
- Subdivisions (f)-(i), covering non-responsibility, nondocumentary conditions, return of documents and the consequences of honor including the forged-signature carve-out, are not modelled.
-/

namespace CaliforniaLaw.COM.S5108

/-- The kind of discrepancy the issuer relies on (P06-P07). -/
inductive Discrepancy where
  /-- An ordinary discrepancy in the documents. -/
  | ordinary
  /-- Fraud or forgery as described in Section 5109(a). -/
  | fraudOrForgery
  /-- Expiration of the letter of credit before presentation. -/
  | expiration
  deriving DecidableEq, Repr

/-- What the issuer must do with a presentation (P01-P02). -/
inductive Duty where
  /-- Issuer shall honor. -/
  | mustHonor
  /-- Issuer shall dishonor. -/
  | mustDishonor
  /-- This section does not decide (an exception in Section 5109 or 5113, or agreement with the applicant, applies). -/
  | notDetermined
  deriving DecidableEq, Repr

/-- One presentation under a letter of credit (COM 5108). -/
structure Case where
  /-- P01-P02, P09: the court finds that, under standard practice, the presentation appears on its face strictly to comply. -/
  appearsStrictlyCompliant : Bool := true
  /-- P01: Section 5109 provides otherwise for this presentation (such as fraud or forgery). -/
  section5109Applies : Bool := false
  /-- P02: Section 5113 provides otherwise, or the issuer and applicant agreed otherwise. -/
  section5113OrAgreementApplies : Bool := false
  /-- P03, P06: business days of the issuer after receipt of documents on which notice of discrepancies was given. None if no notice was given. -/
  noticeGivenOnBusinessDay : Option Nat := none
  /-- P03: the notice was given within a reasonable time after presentation. -/
  noticeWithinReasonableTime : Bool := true
  /-- P06: the discrepancy at issue was stated in the notice. -/
  discrepancyStatedInNotice : Bool := false
  /-- P06-P07: the kind of discrepancy at issue. -/
  discrepancy : Discrepancy := Discrepancy.ordinary
  deriving DecidableEq, Repr

/-- What the issuer must do with the presentation (P01-P02). Does not cover timing. -/
/- P01: "Except as otherwise provided in Section 5109, an issuer shall honor a presentation that, as
determined by the standard practice referred to in subdivision (e), appears on its face strictly to
comply with the terms and conditions of the letter of credit."
P02: "Except as otherwise provided in Section 5113 and unless otherwise agreed with the applicant, an
issuer shall dishonor a presentation that does not appear so to comply."
Reading: the 5109 exception attaches to the honor duty; the 5113 / agreement exception attaches to
the dishonor duty. -/
def issuerDuty (c : Case) : Duty :=
  if c.appearsStrictlyCompliant then
    (if c.section5109Applies then Duty.notDetermined else Duty.mustHonor)
  else
    (if c.section5113OrAgreementApplies then Duty.notDetermined else Duty.mustDishonor)

/-- True if the issuer may rely on the discrepancy as a basis for dishonor (P06-P07). Notice is timely if given on or before the seventh business day and within a reasonable time. Fraud, forgery and expiration are never precluded. -/
/- P03: "An issuer has a reasonable time after presentation, but not beyond the end of the seventh
business day of the issuer after the day of its receipt of documents ... (3) to give notice to the
presenter of discrepancies in the presentation."
P06: "... an issuer is precluded from asserting as a basis for dishonor any discrepancy if timely
notice is not given, or any discrepancy not stated in the notice if timely notice is given."
P07: "Failure to give the notice ... does not preclude the issuer from asserting as a basis for
dishonor fraud or forgery ... or expiration of the letter of credit before presentation."
Reading: "not beyond the end of the seventh business day" means day number <= 7. -/
def mayAssertDiscrepancy (c : Case) : Bool :=
  match c.discrepancy with
  | Discrepancy.fraudOrForgery => true
  | Discrepancy.expiration => true
  | Discrepancy.ordinary =>
    let timely :=
      match c.noticeGivenOnBusinessDay with
      | none => false
      | some n => decide (n ≤ 7) && c.noticeWithinReasonableTime
    timely && c.discrepancyStatedInNotice

#guard issuerDuty {} == Duty.mustHonor
#guard issuerDuty { section5109Applies := true } == Duty.notDetermined
#guard issuerDuty { section5113OrAgreementApplies := true } == Duty.mustHonor
#guard issuerDuty { appearsStrictlyCompliant := false } == Duty.mustDishonor
#guard issuerDuty { appearsStrictlyCompliant := false, section5113OrAgreementApplies := true } == Duty.notDetermined
#guard issuerDuty { appearsStrictlyCompliant := false, section5109Applies := true } == Duty.mustDishonor
#guard mayAssertDiscrepancy { noticeGivenOnBusinessDay := some 7, discrepancyStatedInNotice := true } == true
#guard mayAssertDiscrepancy { noticeGivenOnBusinessDay := some 6, discrepancyStatedInNotice := true } == true
#guard mayAssertDiscrepancy { noticeGivenOnBusinessDay := some 8, discrepancyStatedInNotice := true } == false
#guard mayAssertDiscrepancy { noticeGivenOnBusinessDay := none, discrepancyStatedInNotice := true } == false
#guard mayAssertDiscrepancy { noticeGivenOnBusinessDay := some 7, discrepancyStatedInNotice := false } == false
#guard mayAssertDiscrepancy { noticeGivenOnBusinessDay := some 3, noticeWithinReasonableTime := false, discrepancyStatedInNotice := true } == false
#guard mayAssertDiscrepancy { discrepancy := Discrepancy.fraudOrForgery } == true
#guard mayAssertDiscrepancy { discrepancy := Discrepancy.expiration, noticeGivenOnBusinessDay := some 9 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- compliant, no exception: honor (P01): appears strictly to comply, so issuer shall honor
#guard (decide (issuerDuty {appearsStrictlyCompliant := true} = Duty.mustHonor))

-- compliant, 5109 applies: not determined (P01): honor duty is subject to Section 5109
#guard (decide (issuerDuty {appearsStrictlyCompliant := true, section5109Applies := true} = Duty.notDetermined))

-- not compliant, no exception: dishonor (P02): does not appear to comply, so issuer shall dishonor
#guard (decide (issuerDuty {appearsStrictlyCompliant := false} = Duty.mustDishonor))

-- not compliant, 5113 or agreement: not determined (P02): dishonor duty is subject to 5113 and agreement with applicant
#guard (decide (issuerDuty {appearsStrictlyCompliant := false, section5113OrAgreementApplies := true} = Duty.notDetermined))

-- compliant, 5113 only: still honor (P01 P02): the 5113/agreement exception qualifies only the dishonor duty; honor duty excepts only 5109
#guard (decide (issuerDuty {appearsStrictlyCompliant := true, section5113OrAgreementApplies := true} = Duty.mustHonor))

-- ordinary discrepancy, no notice (P06): precluded if timely notice not given
#guard (mayAssertDiscrepancy {noticeGivenOnBusinessDay := none, discrepancyStatedInNotice := false} == false)

-- ordinary, stated, notice on day 7 (P03 P05 P06): end of seventh business day is the limit; timely and stated
#guard (mayAssertDiscrepancy {noticeGivenOnBusinessDay := some 7, discrepancyStatedInNotice := true} == true)

-- ordinary, stated, notice on day 6 (P03 P06): before the limit
#guard (mayAssertDiscrepancy {noticeGivenOnBusinessDay := some 6, discrepancyStatedInNotice := true} == true)

-- ordinary, stated, notice on day 8 (P03 P06): beyond the seventh business day, not timely
#guard (mayAssertDiscrepancy {noticeGivenOnBusinessDay := some 8, discrepancyStatedInNotice := true} == false)

-- ordinary, timely notice but discrepancy not stated (P06): discrepancy not stated in timely notice is precluded
#guard (mayAssertDiscrepancy {noticeGivenOnBusinessDay := some 3, discrepancyStatedInNotice := false} == false)

-- ordinary, day 3 but not within reasonable time (P03 P06): issuer has only a reasonable time, so notice is untimely
#guard (mayAssertDiscrepancy {noticeGivenOnBusinessDay := some 3, noticeWithinReasonableTime := false, discrepancyStatedInNotice := true} == false)

-- fraud, no notice (P07): failure to give notice does not preclude fraud or forgery
#guard (mayAssertDiscrepancy {noticeGivenOnBusinessDay := none, discrepancy := Discrepancy.fraudOrForgery} == true)

-- fraud, timely notice not mentioning it (P07): failure to mention fraud in notice does not preclude
#guard (mayAssertDiscrepancy {noticeGivenOnBusinessDay := some 2, discrepancyStatedInNotice := false, discrepancy := Discrepancy.fraudOrForgery} == true)

-- expiration, late notice not mentioning it (P07): expiration before presentation never precluded
#guard (mayAssertDiscrepancy {noticeGivenOnBusinessDay := some 9, discrepancyStatedInNotice := false, discrepancy := Discrepancy.expiration} == true)

-- expiration, no notice (P07): failure to give notice does not preclude expiration
#guard (mayAssertDiscrepancy {discrepancy := Discrepancy.expiration} == true)

-- ordinary, day 8, unreasonable, not stated (P06): untimely notice precludes ordinary discrepancy
#guard (mayAssertDiscrepancy {noticeGivenOnBusinessDay := some 8, noticeWithinReasonableTime := false, discrepancyStatedInNotice := false} == false)

end CaliforniaLaw.COM.S5108
