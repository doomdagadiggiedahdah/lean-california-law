/-!
# Labor Code § 1182.7

Status: **passed**

## The law

Stats. 1987, Ch. 460, Sec. 1. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** (a) The Legislature finds that the time permitted the Industrial Welfare Commission to consider petitions, including, but not limited to, daily overtime compensation petitions that are to be given priority attention by the commission pursuant to Section 20 of Chapter 1083 of the Statutes of 1980, has created unanticipated and unwarranted delays in the review and possible modification of applicable commission orders.

**P02** The Legislature finds further that legislation is necessary to provide redress of hardships resulting from these delays by the enactment of special commission review procedures that augment, and do not limit in any way, the rights and privileges of parties before the Industrial Welfare Commission under this chapter.

**P03** (b) Notwithstanding any other provisions of this chapter to the contrary, if a labor organization or a trade association recognized in the health care industry files or has filed a petition with the commission that requests an amendment to an order of the commission that would directly regulate only the health care industry, the petitioner may request that the ordinary procedure established by this chapter for the review of petitions of this nature not be used and that the procedure specified in subdivisions (c) and (d) be followed instead.

**P04** If the request is made by the petitioner, the commission shall be required to follow the procedure specified in subdivisions (c) and (d).

**P05** (c) Upon the filing of a request under subdivision (b), the procedure to revise an order of the commission provided in Sections 1178 to 1182, inclusive, shall be waived.

**P06** In lieu of that procedure, the commission shall propose the adoption of or may reject the petition, in whole or in part, without appointing a wage board.

**P07** The commission shall act on the petition within 45 days of the date the petition is originally filed.

**P08** If the commission rejects the petition, it shall state its reasons for rejection.

**P09** The commission shall thereafter conduct hearings on any proposal to adopt the petition in whole or in part in the manner specified in subdivision (c) of Section 1178.5 and publish the proposed action in the manner provided in Section 1181.

**P10** However, the hearings shall be conducted within 90 days of the date the petition is originally filed.

**P11** (d) Not more than 30 days following the hearings specified in subdivision (c), the commission shall take final action with respect to its proposal.

**P12** No later than 15 days following final action, notice of the action taken shall be given in the manner provided for in Sections 1182.1 and 1183.

**P13** Any action adopting, amending, or repealing an order of the commission pursuant to this section shall take effect 60 days following the date of this notice.

**P14** (e) Notwithstanding any other provisions of this chapter, the commission shall not adopt, amend, or repeal a proposal which has been changed from that which has originally been made available to the public, unless the change is nonsubstantive in nature and the commission complies with the procedure specified in this subdivision.

**P15** If a substantive change is made to the original proposal after the close of the public hearing, the full text of the resulting change shall be noticed within five days and made available to the public for comments for at least 10 days before the commission adopts, amends, or repeals the regulation.

**P16** No later than 10 days following the close of the public comment period, the commission shall take final action with respect to its modified proposal, and give notice of that action within 10 days in the manner provided in Sections 1182.1 and 1183.

**P17** In no case shall any action adopting, amending, or repealing an order take effect more than 60 days following the close of the public comment period.
-/

/-!
## Choices made where the text is open

- P16 "give notice of that action within 10 days": counted from the final action (my reading) or from the close of the comment period?
- When a substantive change is made after the hearing, do the P11 deadline (30 days after hearings) and the P16 deadline (10 days after comment close) both apply? I used only the P16 deadline.
- Deadlines are computed as filing/hearing/etc. day plus N, so day N itself is in time. Please confirm how days are counted.
- Whether a change is "substantive" is a judgment (P14); the header supplies it as a fact.
- P12 notice deadline applies "following final action"; I use finalActionDay, which is the actual day, not the deadline.
- The effective-date rules (60 days, P13 and P17), the five-day notice and 10-day comment period (P15) are not modelled because no header function covers them.
- If the commission acts or holds hearings late, the section does not say the consequence; I only compute deadlines.
- Whether "within 45/90 days" and "not more than 30 days" are measured as filed day + N (inclusive of day N) or exclude the final day; only the header's +N reading is tested.
- Whether a petition filed before the section took effect ("files or has filed") changes any deadline computation; not tested.
- Whether, with a substantive change after the hearing, the P11 30-day limit after hearings still applies alongside the P16 10-day limit; only the header's replacement reading is tested.
-/

/-!
## Points a checker marked as unclear or missing

- P16 'give notice of that action within 10 days' could run from the close of the comment period (the same anchor as final action in that sentence) or from final action. The code measures from finalActionDay, which is a fair reading.
- P14 seems to bar adopting any substantively changed proposal, yet P15 gives a procedure for substantive changes made after the hearing. The code models the P15/P16 timeline and does not enforce a P14 bar.
- In P03, whether 'recognized in the health care industry' also qualifies 'labor organization' is collapsed into the single input petitionerEligible.
- Effective dates are not modelled: P13 (60 days after notice) and P17 (no later than 60 days after the comment period closes). There are no notice-day or effective-day fields, so these limits cannot be checked.
- P15's 5-day notice and minimum 10-day comment period, P08 (stated reasons for rejection) and P06 (no wage board) are not expressible with these facts.
-/

namespace CaliforniaLaw.LAB.S1182_7

/-- An expedited health-care petition before the Industrial Welfare Commission. All days are day numbers on one common calendar count (larger = later). -/
structure Case where
  /-- True if the petitioner is a labor organization or a trade association recognized in the health care industry (P03). -/
  petitionerEligible : Bool := true
  /-- True if the requested amendment would directly regulate only the health care industry (P03). -/
  regulatesOnlyHealthCare : Bool := true
  /-- True if the petitioner requested the expedited procedure of subdivisions (c) and (d) (P03). -/
  expeditedRequested : Bool := true
  /-- Day the petition was originally filed (P07, P10). -/
  filedDay : Nat := 0
  /-- Day the hearings were held (P11). -/
  hearingDay : Nat := 0
  /-- True if a substantive change was made to the proposal after the close of the public hearing (P15). -/
  substantiveChangeAfterHearing : Bool := false
  /-- Day the public comment period on the modified proposal closed (P15-P17). -/
  commentCloseDay : Nat := 0
  /-- Day the commission took final action (P11, P16). -/
  finalActionDay : Nat := 0
  deriving DecidableEq, Repr

-- Helper. "if a labor organization or a trade association recognized in the health care industry
-- files ... a petition ... that requests an amendment ... that would directly regulate only the
-- health care industry, the petitioner may request that the ordinary procedure ... not be used
-- ... If the request is made by the petitioner, the commission shall be required to follow the
-- procedure specified in subdivisions (c) and (d)."
def expedited (c : Case) : Bool :=
  c.petitionerEligible && c.regulatesOnlyHealthCare && c.expeditedRequested

/-- Last day the commission must act on the petition (propose adoption or reject): 45 days after filing (P07). None if the expedited procedure does not apply. -/
-- "The commission shall act on the petition within 45 days of the date the petition is originally
-- filed." The 45th day itself is in time.
def actOnPetitionDeadline (c : Case) : Option Nat :=
  if expedited c then some (c.filedDay + 45) else none

/-- Last day for the hearings: 90 days after the petition was originally filed (P10). None if the expedited procedure does not apply. -/
-- "the hearings shall be conducted within 90 days of the date the petition is originally filed."
def hearingDeadline (c : Case) : Option Nat :=
  if expedited c then some (c.filedDay + 90) else none

/-- Last day for final action: 30 days after the hearings (P11), or, if a substantive change was made after the hearing, 10 days after the close of the comment period (P16). None if the expedited procedure does not apply. -/
-- "Not more than 30 days following the hearings ..., the commission shall take final action";
-- "No later than 10 days following the close of the public comment period, the commission shall
-- take final action with respect to its modified proposal".
def finalActionDeadline (c : Case) : Option Nat :=
  if expedited c then
    (if c.substantiveChangeAfterHearing then some (c.commentCloseDay + 10)
     else some (c.hearingDay + 30))
  else none

/-- Last day to give notice of the final action: 15 days after final action (P12), or 10 days after (P16) if a substantive change was made. None if the expedited procedure does not apply. -/
-- "No later than 15 days following final action, notice of the action taken shall be given";
-- "and give notice of that action within 10 days" (read as 10 days from the final action).
def noticeDeadline (c : Case) : Option Nat :=
  if expedited c then
    (if c.substantiveChangeAfterHearing then some (c.finalActionDay + 10)
     else some (c.finalActionDay + 15))
  else none

#guard actOnPetitionDeadline { filedDay := 100 } = some 145
#guard actOnPetitionDeadline { filedDay := 0 } = some 45
#guard actOnPetitionDeadline { expeditedRequested := false } = none
#guard actOnPetitionDeadline { petitionerEligible := false } = none
#guard actOnPetitionDeadline { regulatesOnlyHealthCare := false } = none
#guard hearingDeadline { filedDay := 100 } = some 190
#guard hearingDeadline { expeditedRequested := false } = none
#guard finalActionDeadline { hearingDay := 200 } = some 230
#guard finalActionDeadline { hearingDay := 200, substantiveChangeAfterHearing := true, commentCloseDay := 250 } = some 260
#guard finalActionDeadline { expeditedRequested := false } = none
#guard noticeDeadline { finalActionDay := 230 } = some 245
#guard noticeDeadline { finalActionDay := 260, substantiveChangeAfterHearing := true } = some 270
#guard noticeDeadline { petitionerEligible := false } = none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- act on petition 45 days after filing (P03 P04 P07): commission shall act within 45 days of original filing
#guard (actOnPetitionDeadline {filedDay := 100} == some 145)

-- act deadline filed day 0 (P07): 45 days from day 0
#guard (actOnPetitionDeadline {filedDay := 0} == some 45)

-- hearing deadline 90 days after filing (P10): hearings within 90 days of original filing
#guard (hearingDeadline {filedDay := 100} == some 190)

-- hearing deadline not changed by hearing or substantive change (P10 P15): hearing deadline depends only on filing date
#guard (hearingDeadline {filedDay := 10, hearingDay := 50, substantiveChangeAfterHearing := true, commentCloseDay := 80} == some 100)

-- petitioner not eligible - act (P03): only labor org or recognized trade association may use the procedure
#guard (actOnPetitionDeadline {petitionerEligible := false, filedDay := 100} == (none : Option Nat))

-- not only health care - hearing (P03): amendment must directly regulate only health care industry
#guard (hearingDeadline {regulatesOnlyHealthCare := false, filedDay := 100} == (none : Option Nat))

-- not requested - final action (P03 P04): procedure applies only if petitioner requests it
#guard (finalActionDeadline {expeditedRequested := false, hearingDay := 150} == (none : Option Nat))

-- not requested - notice (P03 P04): procedure applies only if petitioner requests it
#guard (noticeDeadline {expeditedRequested := false, finalActionDay := 170} == (none : Option Nat))

-- ineligible and not requested (P03): two conditions fail
#guard (actOnPetitionDeadline {petitionerEligible := false, expeditedRequested := false, filedDay := 5} == (none : Option Nat))

-- final action 30 days after hearings (P11): not more than 30 days following the hearings
#guard (finalActionDeadline {filedDay := 100, hearingDay := 150} == some 180)

-- final action ignores comment close when no substantive change (P11): no substantive change so P11 rule governs
#guard (finalActionDeadline {hearingDay := 150, commentCloseDay := 300} == some 180)

-- final action 10 days after comment close with substantive change (P15 P16): no later than 10 days following close of comment period
#guard (finalActionDeadline {hearingDay := 150, substantiveChangeAfterHearing := true, commentCloseDay := 170} == some 180)

-- final action substantive change later comment close (P16): 200 + 10
#guard (finalActionDeadline {hearingDay := 150, substantiveChangeAfterHearing := true, commentCloseDay := 200} == some 210)

-- notice 15 days after final action (P12): no later than 15 days following final action
#guard (noticeDeadline {finalActionDay := 175} == some 190)

-- notice 10 days after final action with substantive change (P16): give notice within 10 days on modified proposal
#guard (noticeDeadline {substantiveChangeAfterHearing := true, commentCloseDay := 170, finalActionDay := 175} == some 185)

-- not health care only and substantive change - notice (P03 P16): expedited procedure does not apply at all
#guard (noticeDeadline {regulatesOnlyHealthCare := false, substantiveChangeAfterHearing := true, finalActionDay := 175} == (none : Option Nat))

end CaliforniaLaw.LAB.S1182_7
