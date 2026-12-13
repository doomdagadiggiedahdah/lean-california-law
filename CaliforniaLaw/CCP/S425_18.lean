/-!
# Code of Civil Procedure § 425.18

Status: **passed**

## The law

Stats. 2005, Ch. 535, Sec. 2 (AB 1158, 2005-06 session). In force from 2005-10-05.

**P01** (a) The Legislature finds and declares that a SLAPPback is distinguishable in character and origin from the ordinary malicious prosecution action.

**P02** The Legislature further finds and declares that a SLAPPback cause of action should be treated differently, as provided in this section, from an ordinary malicious prosecution action because a SLAPPback is consistent with the Legislature’s intent to protect the valid exercise of the constitutional rights of free speech and petition by its deterrent effect on SLAPP (strategic lawsuit against public participation)
litigation and by its restoration of public confidence in participatory democracy.

**P03** (b) For purposes of this section, the following terms have the following meanings:

**P04** (1) “SLAPPback” means any cause of action for malicious prosecution or abuse of process arising from the filing or maintenance of a prior cause of action that has been dismissed pursuant to a special motion to strike under Section 425.16.

**P05** (2) “Special motion to strike” means a motion made pursuant to Section 425.16.

**P06** (c) The provisions of subdivisions (c), (f), (g), and (i) of Section 425.16, and paragraph (13) of subdivision (a) of Section 904.1, shall not apply to a special motion to strike a SLAPPback.

**P07** (d) (1) A special motion to strike a SLAPPback shall be filed within any one of the following periods of time, as follows:

**P08** (A) Within 120 days of the service of the complaint.

**P09** (B) At the court’s discretion, within six months of the service of the complaint.

**P10** (C) At the court’s discretion, at any later time in extraordinary cases due to no fault of the defendant and upon written findings of the court stating the extraordinary case and circumstance.

**P11** (2) The motion shall be scheduled by the clerk of the court for a hearing not more than 30 days after the service of the motion unless the docket conditions of the court require a later hearing.

**P12** (e) A party opposing a special motion to
strike a SLAPPback may file an ex parte application for a continuance to obtain necessary discovery.

**P13** If it appears that facts essential to justify opposition to that motion may exist, but cannot then be presented, the court shall grant a reasonable continuance to permit the party to obtain affidavits or conduct discovery or may make any other order as may be just.

**P14** (f) If the court finds that a special motion to strike a SLAPPback is frivolous or solely intended to cause unnecessary delay, the court shall award costs and reasonable attorney’s fees to a plaintiff prevailing on the motion, pursuant to Section 128.5.

**P15** (g) Upon entry of an order denying a special motion to strike a SLAPPback claim, or granting the special motion to strike as to some but less than all causes of action alleged in a complaint containing a SLAPPback claim, an aggrieved party may, within 20 days after
service of a written notice of the entry of the order, petition an appropriate reviewing court for a peremptory writ.

**P16** (h) A special motion to strike may not be filed against a SLAPPback by a party whose filing or maintenance of the prior cause of action from which the SLAPPback arises was illegal as a matter of law.

**P17** (i) This section does not apply to a SLAPPback filed by a public entity.
-/

/-!
## Choices made where the text is open

- "Within 120 days" is read as including day 120. "Within six months" is read as the same day-of-month six months later, counted from the dates. The 120-day test uses the days field and the six-month test uses the two dates, which the header says agree.
- Subdivision (d)(1) says "any one of" the periods, and (B) and (C) are "at the court's discretion". The model only reports which period applies. Whether the court grants leave is for a judge, so the model returns "court discretion" and never allowed or refused.
- Whether an extraordinary case "due to no fault of the defendant" exists, and whether the written findings were made, is one header yes/no field decided by the court.
- Whether the prior action was "illegal as a matter of law" (P16) is a header flag and needs a person to decide.
- For the writ time limit I count 20 days inclusive, and I did not check whether the section applies, following the header's description. Please confirm.
- When the section does not apply and the claim is also barred, I report "section does not apply" first.
- Filing exactly on the six-month calendar anniversary of service (e.g. served 2020-01-15, filed 2020-07-15): whether "within six months" includes that day.
- Six months from a date with no matching day (e.g. served Aug 31): end date not stated.
- Whether writPetitionAllowed depends on the section applying (public entity / not a SLAPPback) or on the motion being barred under P16.
- Fee award where the motion was barred under P16 but still filed.
-/

/-!
## Points a checker marked as unclear or missing

- The 120-day window is counted in days, while the six-month window is counted by calendar date, with month-end overflow treated as the last day of the shorter month. Both are fair readings.
- P09 'within six months' is computed as the same day of the month six months later, with no clamping for short months. Comparing dates this way gives the same result as clamping to the end of the month (for example, Aug 31 runs to Feb 28/29). This is a fair reading.
- Day 120 (P08) and day 20 (P15) are counted as inside the period. That is a fair reading of 'within'.
- P10's 'extraordinary case due to no fault of the defendant' and 'written findings' are combined into one Bool. The code only gives this status after six months have passed, which matches 'at any later time'.
- P15 writ review is limited to cases where the section applies, so a public entity's SLAPPback (P17) gets no writ under this section. That is consistent with P17.
- Several parts are not modeled at all: P06 (which parts of 425.16 and 904.1 do not apply), P11 (hearing within 30 days unless docket conditions require later), and P12-P13 (continuance for discovery). Those answers cannot be checked.
-/

namespace CaliforniaLaw.CCP.S425_18

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2000
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Kind of order on a special motion to strike (P15). -/
inductive OrderKind where
  /-- Motion to strike a SLAPPback claim denied (P15). -/
  | denied
  /-- Motion granted as to some but less than all causes of action in a complaint containing a SLAPPback claim (P15). -/
  | grantedInPart
  /-- Any other order. -/
  | other
  deriving DecidableEq, Repr

/-- Whether and how a special motion to strike may be filed (P07-P10, P16-P17). -/
inductive FilingStatus where
  /-- This section does not apply: not a SLAPPback, or filed by a public entity (P04, P17). -/
  | sectionDoesNotApply
  /-- Barred because the movant's filing or maintenance of the prior action was illegal as a matter of law (P16). -/
  | barred
  /-- Timely as of right: within 120 days of service (P08). -/
  | timely
  /-- Late for 120 days, within six months: allowed only at the court's discretion (P09). -/
  | courtDiscretionSixMonths
  /-- After six months: allowed only at the court's discretion in an extraordinary case, no fault of the defendant, with written findings (P10). -/
  | courtDiscretionExtraordinary
  /-- Not allowed: later than six months and no extraordinary case with findings (P10). -/
  | tooLate
  deriving DecidableEq, Repr

/-- A special motion to strike a possible SLAPPback (CCP 425.18). -/
structure Case where
  /-- The claim is a cause of action for malicious prosecution or abuse of process (P04). -/
  claimIsMaliciousProsecutionOrAbuseOfProcess : Bool := true
  /-- The claim arises from filing or maintaining a prior cause of action that was dismissed under a special motion to strike under Section 425.16 (P04). -/
  priorActionDismissedUnder425_16 : Bool := true
  /-- The SLAPPback was filed by a public entity (P17). -/
  filedByPublicEntity : Bool := false
  /-- The movant's filing or maintenance of the prior cause of action was illegal as a matter of law (P16). -/
  priorActionIllegalAsMatterOfLaw : Bool := false
  /-- Date the complaint was served (P08, P09). -/
  serviceDate : Date := {}
  /-- Date the special motion to strike was filed (P08, P09). -/
  filingDate : Date := {}
  /-- Calendar days from service of the complaint to filing of the motion; 0 if same day. Consistent with the two dates (P08). -/
  daysFromServiceToFiling : Nat := 0
  /-- This is an extraordinary case due to no fault of the defendant and the court made written findings stating the extraordinary case and circumstance (P10). -/
  extraordinaryCaseWithWrittenFindings : Bool := false
  /-- Kind of order entered on the motion (P15). -/
  orderKind : OrderKind := OrderKind.other
  /-- Calendar days since service of written notice of entry of the order (P15). -/
  daysSinceNoticeOfEntryServed : Nat := 0
  /-- The court finds the motion frivolous or solely intended to cause unnecessary delay (P14). -/
  courtFindsMotionFrivolousOrDelay : Bool := false
  /-- The plaintiff prevailed on the motion (P14). -/
  plaintiffPrevailedOnMotion : Bool := false
  deriving DecidableEq, Repr

-- (b)(1): "'SLAPPback' means any cause of action for malicious prosecution or abuse of process
-- arising from the filing or maintenance of a prior cause of action that has been dismissed
-- pursuant to a special motion to strike under Section 425.16."
-- (i): "This section does not apply to a SLAPPback filed by a public entity."
def isSlappback (c : Case) : Bool :=
  c.claimIsMaliciousProsecutionOrAbuseOfProcess && c.priorActionDismissedUnder425_16

/-- This section applies: a SLAPPback not filed by a public entity. -/
def sectionApplies (c : Case) : Bool :=
  isSlappback c && !c.filedByPublicEntity

-- (d)(1)(B): "within six months of the service of the complaint." Plainest reading: the same
-- day-of-month six calendar months later (a filing on or before that date is within six months).
-- Day is not clamped; comparing (year, month, day) in order gives the same result as clamping
-- to the end of a shorter month.
def sixMonthLimit (d : Date) : Date :=
  if d.month + 6 > 12 then { d with year := d.year + 1, month := d.month - 6 }
  else { d with month := d.month + 6 }

/-- a ≤ b as calendar dates. -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year) ||
    (a.year == b.year && (decide (a.month < b.month) ||
      (a.month == b.month && decide (a.day ≤ b.day))))

/-- Whether, and on what footing, the special motion to strike may be filed. Does NOT cover the merits of the motion or the hearing date. -/
-- (d)(1): "A special motion to strike a SLAPPback shall be filed within any one of the following
-- periods of time: (A) Within 120 days of the service of the complaint. (B) At the court's
-- discretion, within six months of the service of the complaint. (C) At the court's discretion,
-- at any later time in extraordinary cases due to no fault of the defendant and upon written
-- findings of the court stating the extraordinary case and circumstance."
-- (h): "A special motion to strike may not be filed against a SLAPPback by a party whose filing
-- or maintenance of the prior cause of action from which the SLAPPback arises was illegal as a
-- matter of law."  (i): section does not apply to a public entity's SLAPPback.
-- Day 120 counts as within 120 days. The barred check comes before timing.
def filingStatus (c : Case) : FilingStatus :=
  if !sectionApplies c then FilingStatus.sectionDoesNotApply
  else if c.priorActionIllegalAsMatterOfLaw then FilingStatus.barred
  else if c.daysFromServiceToFiling ≤ 120 then FilingStatus.timely
  else if dateLe c.filingDate (sixMonthLimit c.serviceDate) then FilingStatus.courtDiscretionSixMonths
  else if c.extraordinaryCaseWithWrittenFindings then FilingStatus.courtDiscretionExtraordinary
  else FilingStatus.tooLate

/-- Whether the court must award costs and reasonable attorney's fees to the plaintiff under Section 128.5 (true = must), per P14. Does NOT cover the amount. Only for a SLAPPback to which this section applies. -/
-- (f): "If the court finds that a special motion to strike a SLAPPback is frivolous or solely
-- intended to cause unnecessary delay, the court shall award costs and reasonable attorney's
-- fees to a plaintiff prevailing on the motion, pursuant to Section 128.5."
def mustAwardCostsAndFees (c : Case) : Bool :=
  sectionApplies c && c.courtFindsMotionFrivolousOrDelay && c.plaintiffPrevailedOnMotion

/-- Whether an aggrieved party may still petition the reviewing court for a peremptory writ (true = within time and the order is of a kind allowed): order denies the motion or grants it in part, and no more than 20 days since notice of entry was served (P15). -/
-- (g): "Upon entry of an order denying a special motion to strike a SLAPPback claim, or granting
-- the special motion to strike as to some but less than all causes of action alleged in a
-- complaint containing a SLAPPback claim, an aggrieved party may, within 20 days after service of
-- a written notice of the entry of the order, petition an appropriate reviewing court for a
-- peremptory writ."  Day 20 is allowed. Only where the section applies (see the open points above).
def writPetitionAllowed (c : Case) : Bool :=
  sectionApplies c &&
    (c.orderKind == OrderKind.denied || c.orderKind == OrderKind.grantedInPart) &&
    decide (c.daysSinceNoticeOfEntryServed ≤ 20)

#guard filingStatus { daysFromServiceToFiling := 120 } == FilingStatus.timely
#guard filingStatus { daysFromServiceToFiling := 0 } == FilingStatus.timely
#guard filingStatus { daysFromServiceToFiling := 121 } == FilingStatus.courtDiscretionSixMonths
#guard filingStatus { serviceDate := { year := 2020, month := 1, day := 1 }, filingDate := { year := 2020, month := 7, day := 1 }, daysFromServiceToFiling := 182 } == FilingStatus.courtDiscretionSixMonths
#guard filingStatus { serviceDate := { year := 2020, month := 1, day := 1 }, filingDate := { year := 2020, month := 7, day := 2 }, daysFromServiceToFiling := 183 } == FilingStatus.tooLate
#guard filingStatus { serviceDate := { year := 2020, month := 8, day := 31 }, filingDate := { year := 2021, month := 2, day := 28 }, daysFromServiceToFiling := 181 } == FilingStatus.courtDiscretionSixMonths
#guard filingStatus { serviceDate := { year := 2020, month := 8, day := 31 }, filingDate := { year := 2021, month := 3, day := 1 }, daysFromServiceToFiling := 182 } == FilingStatus.tooLate
#guard filingStatus { serviceDate := { year := 2020, month := 1, day := 1 }, filingDate := { year := 2021, month := 1, day := 1 }, daysFromServiceToFiling := 366, extraordinaryCaseWithWrittenFindings := true } == FilingStatus.courtDiscretionExtraordinary
#guard filingStatus { priorActionIllegalAsMatterOfLaw := true } == FilingStatus.barred
#guard filingStatus { filedByPublicEntity := true, priorActionIllegalAsMatterOfLaw := true } == FilingStatus.sectionDoesNotApply
#guard filingStatus { priorActionDismissedUnder425_16 := false } == FilingStatus.sectionDoesNotApply
#guard filingStatus { claimIsMaliciousProsecutionOrAbuseOfProcess := false } == FilingStatus.sectionDoesNotApply
#guard mustAwardCostsAndFees { courtFindsMotionFrivolousOrDelay := true, plaintiffPrevailedOnMotion := true } == true
#guard mustAwardCostsAndFees { courtFindsMotionFrivolousOrDelay := true } == false
#guard mustAwardCostsAndFees { plaintiffPrevailedOnMotion := true } == false
#guard mustAwardCostsAndFees { courtFindsMotionFrivolousOrDelay := true, plaintiffPrevailedOnMotion := true, filedByPublicEntity := true } == false
#guard writPetitionAllowed { orderKind := OrderKind.denied, daysSinceNoticeOfEntryServed := 20 } == true
#guard writPetitionAllowed { orderKind := OrderKind.denied, daysSinceNoticeOfEntryServed := 21 } == false
#guard writPetitionAllowed { orderKind := OrderKind.grantedInPart, daysSinceNoticeOfEntryServed := 19 } == true
#guard writPetitionAllowed { orderKind := OrderKind.other, daysSinceNoticeOfEntryServed := 1 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- same day filing (P08): 0 days is within 120 days
#guard (filingStatus {} == FilingStatus.timely)

-- exactly 120 days (P08): within 120 days includes day 120
#guard (filingStatus {serviceDate := {year := 2020, month := 1, day := 15}, filingDate := {year := 2020, month := 5, day := 14}, daysFromServiceToFiling := 120} == FilingStatus.timely)

-- 121 days (P08 P09): past 120 days, within six months: court discretion
#guard (filingStatus {serviceDate := {year := 2020, month := 1, day := 15}, filingDate := {year := 2020, month := 5, day := 15}, daysFromServiceToFiling := 121} == FilingStatus.courtDiscretionSixMonths)

-- 177 days, inside six months (P09): before 2020-07-15
#guard (filingStatus {serviceDate := {year := 2020, month := 1, day := 15}, filingDate := {year := 2020, month := 7, day := 10}, daysFromServiceToFiling := 177} == FilingStatus.courtDiscretionSixMonths)

-- past six months, no extraordinary case (P10): P10 needs extraordinary case with written findings
#guard (filingStatus {serviceDate := {year := 2020, month := 1, day := 15}, filingDate := {year := 2020, month := 8, day := 1}, daysFromServiceToFiling := 199} == FilingStatus.tooLate)

-- past six months, extraordinary case (P10): P10
#guard (filingStatus {serviceDate := {year := 2020, month := 1, day := 15}, filingDate := {year := 2020, month := 8, day := 1}, daysFromServiceToFiling := 199, extraordinaryCaseWithWrittenFindings := true} == FilingStatus.courtDiscretionExtraordinary)

-- extraordinary but within 120 days (P08): within 120 days is timely as of right
#guard (filingStatus {serviceDate := {year := 2020, month := 1, day := 15}, filingDate := {year := 2020, month := 4, day := 24}, daysFromServiceToFiling := 100, extraordinaryCaseWithWrittenFindings := true} == FilingStatus.timely)

-- not malicious prosecution or abuse of process (P04): not a SLAPPback
#guard (filingStatus {claimIsMaliciousProsecutionOrAbuseOfProcess := false} == FilingStatus.sectionDoesNotApply)

-- prior action not dismissed under 425.16 (P04): not a SLAPPback
#guard (filingStatus {priorActionDismissedUnder425_16 := false} == FilingStatus.sectionDoesNotApply)

-- public entity (P17): P17
#guard (filingStatus {filedByPublicEntity := true} == FilingStatus.sectionDoesNotApply)

-- illegal prior action (P16): P16 may not be filed
#guard (filingStatus {serviceDate := {year := 2020, month := 1, day := 15}, filingDate := {year := 2020, month := 1, day := 25}, daysFromServiceToFiling := 10, priorActionIllegalAsMatterOfLaw := true} == FilingStatus.barred)

-- illegal and public entity (P16 P17): P17: whole section, including P16, does not apply
#guard (filingStatus {priorActionIllegalAsMatterOfLaw := true, filedByPublicEntity := true} == FilingStatus.sectionDoesNotApply)

-- illegal and late (P10 P16): P16 bars filing at any time
#guard (filingStatus {serviceDate := {year := 2020, month := 1, day := 15}, filingDate := {year := 2020, month := 8, day := 1}, daysFromServiceToFiling := 199, priorActionIllegalAsMatterOfLaw := true, extraordinaryCaseWithWrittenFindings := true} == FilingStatus.barred)

-- fees: frivolous and plaintiff prevailed (P14): P14 shall award
#guard (mustAwardCostsAndFees {courtFindsMotionFrivolousOrDelay := true, plaintiffPrevailedOnMotion := true} == true)

-- fees: frivolous, plaintiff lost (P14): award only to prevailing plaintiff
#guard (mustAwardCostsAndFees {courtFindsMotionFrivolousOrDelay := true, plaintiffPrevailedOnMotion := false} == false)

-- fees: plaintiff prevailed, not frivolous (P14): needs frivolous/delay finding
#guard (mustAwardCostsAndFees {courtFindsMotionFrivolousOrDelay := false, plaintiffPrevailedOnMotion := true} == false)

-- fees: public entity SLAPPback (P14 P17): section does not apply
#guard (mustAwardCostsAndFees {filedByPublicEntity := true, courtFindsMotionFrivolousOrDelay := true, plaintiffPrevailedOnMotion := true} == false)

-- writ: denied, 20 days (P15): within 20 days
#guard (writPetitionAllowed {orderKind := OrderKind.denied, daysSinceNoticeOfEntryServed := 20} == true)

-- writ: denied, 21 days (P15): past 20 days
#guard (writPetitionAllowed {orderKind := OrderKind.denied, daysSinceNoticeOfEntryServed := 21} == false)

-- writ: granted in part, 0 days (P15): P15
#guard (writPetitionAllowed {orderKind := OrderKind.grantedInPart, daysSinceNoticeOfEntryServed := 0} == true)

-- writ: granted in part, 21 days (P15): past 20 days
#guard (writPetitionAllowed {orderKind := OrderKind.grantedInPart, daysSinceNoticeOfEntryServed := 21} == false)

-- writ: other order (P15): only denial or partial grant
#guard (writPetitionAllowed {orderKind := OrderKind.other, daysSinceNoticeOfEntryServed := 5} == false)

-- audit 1 case 0 (whole section): The writ petition right in subdivision (g) is part of this section, so it does not apply when a public entity filed the SLAPPback. The other side could say the general section 425.16 appeal route still exists, but this function covers only the P15 writ, and P15 is shut off by P17.
#guard (writPetitionAllowed { filedByPublicEntity := true, orderKind := OrderKind.denied, daysSinceNoticeOfEntryServed := 5 } == false)

-- audit 1 case 1 (whole section): The prior action was not dismissed under 425.16, so the claim is not a SLAPPback. Subdivision (g)'s writ applies only to orders on a motion to strike a SLAPPback claim, so no writ petition is allowed under this section.
#guard (writPetitionAllowed { priorActionDismissedUnder425_16 := false, orderKind := OrderKind.denied, daysSinceNoticeOfEntryServed := 5 } == false)

end CaliforniaLaw.CCP.S425_18
