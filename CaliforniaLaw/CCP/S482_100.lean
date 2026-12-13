/-!
# Code of Civil Procedure § 482.100

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 26. In force from 1983-07-01.

**P01** (a) The defendant may claim an exemption provided in Section 487.020 for property levied upon pursuant to a writ issued under this title if the right to the exemption is the result of a change in circumstances occurring after (1) the denial of a claim of exemption for the property earlier in the action or (2) the expiration of the time for claiming the exemption earlier in the action.

**P02** (b) A claim of exemption under this section shall follow the procedure provided in Article 2 (commencing with Section 703.510) of Chapter 4
of Division 2 of Title 9 except that, subject to subdivision (a), the defendant may claim the exemption at any time.

**P03** For this purpose, references in Article 2 (commencing with Section 703.510) of Chapter 4 of Division 2 of Title 9 to the “judgment debtor” shall be deemed references to the defendant, and references to the “judgment creditor” shall be deemed references to the plaintiff.

**P04** (c) The exemption provided by subdivision (b) of Section 487.020 may be claimed at the defendant’s option either pursuant to subdivision (b) of this section or by following the procedure provided in this subdivision.

**P05** The claim shall be made by filing with the court and serving on the plaintiff a notice of motion.

**P06** Service on the plaintiff shall be made not less than three days prior to the date set for the hearing.

**P07** The hearing shall be held not more than five days after the filing of the notice of motion unless, for good cause shown, the court orders otherwise.

**P08** The
notice of motion shall state the relief requested and shall be accompanied by an affidavit supporting any factual issues raised and points and authorities supporting any legal issues raised.

**P09** At the hearing on the motion, the defendant has the burden of showing that the property is exempt pursuant to subdivision (b) of Section 487.020.

**P10** Upon this showing and the showing required by subdivision (a), the court shall order the release of the property.
-/

/-!
## Choices made where the text is open

- Does a failure of the 3-day service or 5-day hearing timing stop the court from ordering release? The text does not say. I do not require motionTimingOk for courtMustReleaseProperty.
- "Unless, for good cause shown, the court orders otherwise" is attached only to the 5-day hearing limit, not to the 3-day service rule.
- "Not less than three days" read as 3 days is enough; "not more than five days" read as 5 is enough.
- P01 requires either a denial or an expiry (the "or" between (1) and (2)) AND a change in circumstances after it; I treated "after" as already captured by changeInCircumstancesAfter.
- Release requires the exemption to be the one in 487.020(b), since subdivision (c) applies only to that exemption.
- Header may be missing a fact: whether the filing and service actually happened (P05) and whether the affidavit was attached (P08).
- Whether `motionTimingOk` should be false (or irrelevant) when the defendant does not use the motion procedure.
- Whether the court must release the property when the motion timing rules (P06, P07) were not met.
- Whether release under (c) is possible when the exemption is not the one in 487.020(b) but `defendantShowedExempt` is true (inconsistent facts).
-/

/-!
## Points a checker marked as unclear or missing

- P10 — release depends only on the P09 and P01 showings. Meeting the P06/P07 timing is not made a condition, which fits the words.
- P07 — an order made by the court 'otherwise' is accepted without separately checking good cause. The flag's description includes good cause.
- P02/P03 procedure under 703.510 for exemptions other than 487.020(b) is not modelled, and neither are the P08 notice contents.
-/

namespace CaliforniaLaw.CCP.S482_100

/-- Facts about a defendant's later claim of exemption for levied property. -/
structure Case where
  /-- The property was levied on under a writ issued under this title and the exemption is one provided in Section 487.020 (P01). -/
  leviedAndExemptUnder487_020 : Bool := false
  /-- An earlier claim of exemption for the property was denied earlier in the action (P01). -/
  earlierClaimDenied : Bool := false
  /-- The time for claiming the exemption expired earlier in the action (P01). -/
  timeForClaimExpired : Bool := false
  /-- The right to the exemption results from a change in circumstances occurring after the denial or expiration (P01). -/
  changeInCircumstancesAfter : Bool := false
  /-- The exemption claimed is the one in subdivision (b) of Section 487.020 (P04). -/
  isExemption487_020b : Bool := false
  /-- The defendant chose the motion procedure of subdivision (c) rather than subdivision (b) (P04). -/
  usesMotionProcedure : Bool := false
  /-- Days before the hearing date that the notice of motion was served on the plaintiff (P06). -/
  serviceDaysBeforeHearing : Nat := 0
  /-- Days from filing of the notice of motion to the hearing (P07). -/
  hearingDaysAfterFiling : Nat := 0
  /-- The court, for good cause shown, ordered a different hearing timing (P07). -/
  courtOrderedOtherwise : Bool := false
  /-- At the hearing the defendant showed the property is exempt under subdivision (b) of Section 487.020 (P09). -/
  defendantShowedExempt : Bool := false
  deriving DecidableEq, Repr

/-- May the defendant claim the exemption under this section (requires prior denial or expiry plus change in circumstances)? (P01, P02). Does not decide whether the exemption is proven. -/
/- "(a) The defendant may claim an exemption provided in Section 487.020 for property levied upon pursuant to a
   writ issued under this title if the right to the exemption is the result of a change in circumstances
   occurring after (1) the denial of a claim of exemption ... or (2) the expiration of the time for claiming
   the exemption earlier in the action." -/
def mayClaimExemption (c : Case) : Bool :=
  c.leviedAndExemptUnder487_020 && (c.earlierClaimDenied || c.timeForClaimExpired)
    && c.changeInCircumstancesAfter

/-- Does the motion procedure meet timing rules: service at least 3 days before hearing and hearing within 5 days of filing unless court ordered otherwise? (P06, P07). -/
/- "Service on the plaintiff shall be made not less than three days prior to the date set for the hearing.
   The hearing shall be held not more than five days after the filing of the notice of motion unless, for good
   cause shown, the court orders otherwise." -/
def motionTimingOk (c : Case) : Bool :=
  decide (3 ≤ c.serviceDaysBeforeHearing)
    && (decide (c.hearingDaysAfterFiling ≤ 5) || c.courtOrderedOtherwise)

/-- Must the court order release of the property under subdivision (c)? (P09, P10). Requires the motion procedure, a permitted claim and the showing of exemption. -/
/- "At the hearing on the motion, the defendant has the burden of showing that the property is exempt pursuant to
   subdivision (b) of Section 487.020. Upon this showing and the showing required by subdivision (a), the court
   shall order the release of the property." Timing is not made a condition (see the open points above). -/
def courtMustReleaseProperty (c : Case) : Bool :=
  c.usesMotionProcedure && c.isExemption487_020b && mayClaimExemption c && c.defendantShowedExempt

#guard mayClaimExemption { leviedAndExemptUnder487_020 := true, earlierClaimDenied := true, changeInCircumstancesAfter := true } = true
#guard mayClaimExemption { leviedAndExemptUnder487_020 := true, timeForClaimExpired := true, changeInCircumstancesAfter := true } = true
#guard mayClaimExemption { leviedAndExemptUnder487_020 := true, changeInCircumstancesAfter := true } = false
#guard mayClaimExemption { leviedAndExemptUnder487_020 := true, earlierClaimDenied := true } = false
#guard mayClaimExemption { earlierClaimDenied := true, changeInCircumstancesAfter := true } = false
#guard motionTimingOk { serviceDaysBeforeHearing := 3, hearingDaysAfterFiling := 5 } = true
#guard motionTimingOk { serviceDaysBeforeHearing := 2, hearingDaysAfterFiling := 5 } = false
#guard motionTimingOk { serviceDaysBeforeHearing := 3, hearingDaysAfterFiling := 6 } = false
#guard motionTimingOk { serviceDaysBeforeHearing := 3, hearingDaysAfterFiling := 6, courtOrderedOtherwise := true } = true
#guard motionTimingOk { serviceDaysBeforeHearing := 2, hearingDaysAfterFiling := 6, courtOrderedOtherwise := true } = false
#guard courtMustReleaseProperty { leviedAndExemptUnder487_020 := true, earlierClaimDenied := true, changeInCircumstancesAfter := true, isExemption487_020b := true, usesMotionProcedure := true, defendantShowedExempt := true } = true
#guard courtMustReleaseProperty { leviedAndExemptUnder487_020 := true, earlierClaimDenied := true, changeInCircumstancesAfter := true, isExemption487_020b := true, usesMotionProcedure := true } = false
#guard courtMustReleaseProperty { leviedAndExemptUnder487_020 := true, earlierClaimDenied := true, changeInCircumstancesAfter := true, isExemption487_020b := true, defendantShowedExempt := true } = false
#guard courtMustReleaseProperty { leviedAndExemptUnder487_020 := true, isExemption487_020b := true, usesMotionProcedure := true, defendantShowedExempt := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- denial then change in circumstances (P01 P02): earlier claim denied and right results from later change in circumstances
#guard (mayClaimExemption {leviedAndExemptUnder487_020 := true, earlierClaimDenied := true, changeInCircumstancesAfter := true} == true)

-- time expired then change in circumstances (P01 P02): alternative (2): time for claiming expired, then change
#guard (mayClaimExemption {leviedAndExemptUnder487_020 := true, timeForClaimExpired := true, changeInCircumstancesAfter := true} == true)

-- denial but no change in circumstances (P01): right must result from a later change in circumstances
#guard (mayClaimExemption {leviedAndExemptUnder487_020 := true, earlierClaimDenied := true, timeForClaimExpired := true} == false)

-- change but no prior denial or expiry (P01): change must occur after a denial or expiration
#guard (mayClaimExemption {leviedAndExemptUnder487_020 := true, changeInCircumstancesAfter := true} == false)

-- not levied property under 487.020 (P01): only for a 487.020 exemption for property levied upon under a writ
#guard (mayClaimExemption {earlierClaimDenied := true, changeInCircumstancesAfter := true} == false)

-- service exactly 3 days, hearing exactly 5 days (P06 P07): not less than three days; not more than five days
#guard (motionTimingOk {usesMotionProcedure := true, isExemption487_020b := true, serviceDaysBeforeHearing := 3, hearingDaysAfterFiling := 5} == true)

-- service 2 days before hearing (P06): less than three days
#guard (motionTimingOk {usesMotionProcedure := true, isExemption487_020b := true, serviceDaysBeforeHearing := 2, hearingDaysAfterFiling := 5} == false)

-- service 4 days, hearing 4 days (P06 P07): both limits satisfied
#guard (motionTimingOk {usesMotionProcedure := true, isExemption487_020b := true, serviceDaysBeforeHearing := 4, hearingDaysAfterFiling := 4} == true)

-- hearing 6 days after filing (P07): more than five days without court order
#guard (motionTimingOk {usesMotionProcedure := true, isExemption487_020b := true, serviceDaysBeforeHearing := 3, hearingDaysAfterFiling := 6} == false)

-- hearing 6 days with good-cause order (P07): court ordered otherwise for good cause
#guard (motionTimingOk {usesMotionProcedure := true, isExemption487_020b := true, serviceDaysBeforeHearing := 3, hearingDaysAfterFiling := 6, courtOrderedOtherwise := true} == true)

-- court order does not cure short service (P06 P07): the good-cause exception is only in the hearing-timing sentence
#guard (motionTimingOk {usesMotionProcedure := true, isExemption487_020b := true, serviceDaysBeforeHearing := 2, hearingDaysAfterFiling := 6, courtOrderedOtherwise := true} == false)

-- release: all showings made (P01 P04 P09 P10): showing of exemption plus showing required by (a): court shall order release
#guard (courtMustReleaseProperty {leviedAndExemptUnder487_020 := true, earlierClaimDenied := true, changeInCircumstancesAfter := true, isExemption487_020b := true, usesMotionProcedure := true, serviceDaysBeforeHearing := 3, hearingDaysAfterFiling := 5, defendantShowedExempt := true} == true)

-- release: expiry path (P01 P10): (a) satisfied by expiry plus change
#guard (courtMustReleaseProperty {leviedAndExemptUnder487_020 := true, timeForClaimExpired := true, changeInCircumstancesAfter := true, isExemption487_020b := true, usesMotionProcedure := true, serviceDaysBeforeHearing := 3, hearingDaysAfterFiling := 5, defendantShowedExempt := true} == true)

-- release: no showing of exemption (P09 P10): defendant bears burden and did not show exemption
#guard (courtMustReleaseProperty {leviedAndExemptUnder487_020 := true, earlierClaimDenied := true, changeInCircumstancesAfter := true, isExemption487_020b := true, usesMotionProcedure := true, serviceDaysBeforeHearing := 3, hearingDaysAfterFiling := 5} == false)

-- release: no change in circumstances (P01 P10): showing required by (a) not made
#guard (courtMustReleaseProperty {leviedAndExemptUnder487_020 := true, earlierClaimDenied := true, isExemption487_020b := true, usesMotionProcedure := true, serviceDaysBeforeHearing := 3, hearingDaysAfterFiling := 5, defendantShowedExempt := true} == false)

-- release: no prior denial or expiry (P01 P10): showing required by (a) not made
#guard (courtMustReleaseProperty {leviedAndExemptUnder487_020 := true, changeInCircumstancesAfter := true, isExemption487_020b := true, usesMotionProcedure := true, serviceDaysBeforeHearing := 3, hearingDaysAfterFiling := 5, defendantShowedExempt := true} == false)

-- release: motion procedure not used (P04 P10): subdivision (c) release order applies only to the motion procedure
#guard (courtMustReleaseProperty {leviedAndExemptUnder487_020 := true, earlierClaimDenied := true, changeInCircumstancesAfter := true, isExemption487_020b := true, serviceDaysBeforeHearing := 3, hearingDaysAfterFiling := 5, defendantShowedExempt := true} == false)

end CaliforniaLaw.CCP.S482_100
