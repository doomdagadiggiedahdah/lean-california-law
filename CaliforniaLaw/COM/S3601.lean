/-!
# Commercial Code § 3601

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) The obligation of a party to pay the instrument is discharged as stated in this division or by an act or agreement with the party which would discharge an obligation to pay money under a simple contract.

**P02** (b) Discharge of the obligation of a party is not effective against a person acquiring rights of a holder in due course of the instrument without notice of the discharge.
-/

/-!
## Choices made where the text is open

- Whether a person "acquired rights of a holder in due course" and whether they had "notice" of the discharge are legal conclusions given by other law; taken as given in the Bool facts.
- The text of (a) refers to "this division" for the statutory discharge rules; those rules are not in the files, so that route is a single Bool fact.
-/

/-!
## Points a checker marked as unclear or missing

- P02 applies to a person 'acquiring rights of a holder in due course'. The code takes this as a given fact about the claimant and assumes notice is judged at the time of acquisition. Both are fair readings.
-/

namespace CaliforniaLaw.COM.S3601

/-- Facts about one party's obligation to pay an instrument and one claimant against that party. -/
structure Case where
  /-- The obligation was discharged as stated in this division (P01). -/
  dischargedUnderThisDivision : Bool := false
  /-- There was an act or agreement with the party that would discharge an obligation to pay money under a simple contract (P01). -/
  dischargedByActOrAgreement : Bool := false
  /-- The person seeking payment acquired the rights of a holder in due course of the instrument (P02). -/
  claimantAcquiredHolderInDueCourseRights : Bool := false
  /-- When acquiring those rights, the claimant had notice of the discharge (P02). -/
  claimantHadNoticeOfDischarge : Bool := false
  deriving DecidableEq, Repr

/-- True if the party's obligation is discharged as against this claimant. True when the obligation was discharged by either route, unless the claimant acquired holder-in-due-course rights without notice of the discharge. False means the party is not discharged against this claimant; it does not decide other defenses (P01, P02). -/
/- (a) "The obligation of a party to pay the instrument is discharged as stated in this division or by an act or agreement with the party which would discharge an obligation to pay money under a simple contract."
   (b) "Discharge of the obligation of a party is not effective against a person acquiring rights of a holder in due course of the instrument without notice of the discharge."
   The "or" in (a) joins two routes; the exception in (b) needs both holder-in-due-course rights and no notice. -/
def dischargeEffectiveAgainstClaimant (c : Case) : Bool :=
  (c.dischargedUnderThisDivision || c.dischargedByActOrAgreement) &&
    !(c.claimantAcquiredHolderInDueCourseRights && !c.claimantHadNoticeOfDischarge)

#guard !dischargeEffectiveAgainstClaimant {}
#guard dischargeEffectiveAgainstClaimant { dischargedUnderThisDivision := true }
#guard dischargeEffectiveAgainstClaimant { dischargedByActOrAgreement := true }
#guard dischargeEffectiveAgainstClaimant { dischargedUnderThisDivision := true, dischargedByActOrAgreement := true }
#guard !dischargeEffectiveAgainstClaimant { dischargedUnderThisDivision := true, claimantAcquiredHolderInDueCourseRights := true }
#guard dischargeEffectiveAgainstClaimant { dischargedUnderThisDivision := true, claimantAcquiredHolderInDueCourseRights := true, claimantHadNoticeOfDischarge := true }
#guard dischargeEffectiveAgainstClaimant { dischargedByActOrAgreement := true, claimantHadNoticeOfDischarge := true }
#guard !dischargeEffectiveAgainstClaimant { dischargedByActOrAgreement := true, claimantAcquiredHolderInDueCourseRights := true, claimantHadNoticeOfDischarge := false }
#guard !dischargeEffectiveAgainstClaimant { claimantAcquiredHolderInDueCourseRights := true, claimantHadNoticeOfDischarge := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no discharge (P01): nothing discharged
#guard (dischargeEffectiveAgainstClaimant {} == false)

-- discharged under division (P01): discharged as stated in division
#guard (dischargeEffectiveAgainstClaimant {dischargedUnderThisDivision := true} == true)

-- discharged by act or agreement (P01): simple contract discharge
#guard (dischargeEffectiveAgainstClaimant {dischargedByActOrAgreement := true} == true)

-- both routes (P01): discharged
#guard (dischargeEffectiveAgainstClaimant {dischargedUnderThisDivision := true, dischargedByActOrAgreement := true} == true)

-- division, HDC without notice (P02): not effective against HDC without notice
#guard (dischargeEffectiveAgainstClaimant {dischargedUnderThisDivision := true, claimantAcquiredHolderInDueCourseRights := true} == false)

-- division, HDC with notice (P02): notice defeats P02 protection
#guard (dischargeEffectiveAgainstClaimant {dischargedUnderThisDivision := true, claimantAcquiredHolderInDueCourseRights := true, claimantHadNoticeOfDischarge := true} == true)

-- act, HDC without notice (P02): not effective against HDC without notice
#guard (dischargeEffectiveAgainstClaimant {dischargedByActOrAgreement := true, claimantAcquiredHolderInDueCourseRights := true} == false)

-- act, HDC with notice (P02): notice
#guard (dischargeEffectiveAgainstClaimant {dischargedByActOrAgreement := true, claimantAcquiredHolderInDueCourseRights := true, claimantHadNoticeOfDischarge := true} == true)

-- both routes, HDC without notice (P02): not effective against HDC without notice
#guard (dischargeEffectiveAgainstClaimant {dischargedUnderThisDivision := true, dischargedByActOrAgreement := true, claimantAcquiredHolderInDueCourseRights := true} == false)

-- non-HDC with notice (P01 P02): not an HDC; discharge effective
#guard (dischargeEffectiveAgainstClaimant {dischargedUnderThisDivision := true, claimantHadNoticeOfDischarge := true} == true)

-- no discharge, HDC with notice (P01): never discharged
#guard (dischargeEffectiveAgainstClaimant {claimantAcquiredHolderInDueCourseRights := true, claimantHadNoticeOfDischarge := true} == false)

-- no discharge, HDC without notice (P01): never discharged
#guard (dischargeEffectiveAgainstClaimant {claimantAcquiredHolderInDueCourseRights := true} == false)

end CaliforniaLaw.COM.S3601
