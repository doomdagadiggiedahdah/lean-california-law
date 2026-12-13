/-!
# Labor Code § 1393

Status: **passed**

## The law

Stats. 2017, Ch. 561, Sec. 166 (AB 1516, 2017-18 session). In force from 2018-01-01.

**P01** (a) Notwithstanding any other provision of this chapter and Article 2 (commencing with Section 49110) of Chapter 7 of Part 27 of Division 4 of Title 2 of the Education Code, the Labor Commissioner may issue an exemption from laws regulating the employment of minors to employers operating agricultural packing plants that employ minors 16 and 17 years of age during any day during which school is not in session, for up to 10 hours per day during the peak harvest season.

**P02** These exemptions shall only be granted if they do not materially affect the safety and welfare of minor employees and will prevent undue hardship on the employer.

**P03** The Labor Commissioner may require an inspection of an agricultural packing plant prior to issuing an exemption.

**P04** (b) Any exemption granted pursuant to subdivision (a) shall be in writing to be effective, and may be revoked after reasonable notice is given, in writing, by the Labor Commissioner.

**P05** Any notice of revocation shall include the reason for the revocation.

**P06** (c) An application for an exemption under subdivision (a) shall be made by an employer on a form provided by the Labor Commissioner, and a copy of the application shall be posted at the employer’s place of employment at the time the application is filed with the division.
-/

/-!
## Choices made where the text is open

- P06 says an application "shall be made" on the Commissioner's form with a copy posted. I treat both as conditions for any exemption (otherwise maxExemptionMinutes is 0). Is that right, or are they only procedural duties that do not limit the Commissioner's power?
- P02 conditions are applied as written ("only if ... and ..."): both safety/welfare and undue hardship must hold.
- "Minors 16 and 17 years of age" is read as age 16 or 17, not both.
- "Up to 10 hours per day" is the cap; it is 600 minutes whenever the exemption is allowed, with no per-case lower limit.
- "Reasonable notice" in revocation: the header gives one yes/no (revocationNoticeWritten) for both reasonableness and writing; I use it as is.
- The header has no field for the application date versus the posting time (P06 "at the time the application is filed"); I use applicationCopyPosted as given.
- Whether an exemption may be issued (maxExemptionMinutes) when the employer did not apply on the Commissioner's form or did not post a copy of the application (P06 states how to apply but not that issuance depends on it).
- Whether a written exemption is effective (exemptionEffective) when the P01/P02 grant conditions were not actually met; P04 makes writing necessary but does not say it is sufficient.
-/

/-!
## Points a checker marked as unclear or missing

- The P06 application requirements (the Commissioner's form, and a copy posted when filed) are treated as conditions of issuing. P06 says 'shall' but does not say an exemption fails without them. Treating them as conditions is a fair reading.
- exemptionEffective checks only that the exemption is in writing (P04). It assumes the exemption was granted and does not re-check the grant conditions in P01/P02.
- The discretionary pre-issuance inspection (P03) is not modeled. Because it is discretionary, it does not change whether an exemption may be issued.
-/

namespace CaliforniaLaw.LAB.S1393

/-- One agricultural packing plant employer's exemption request or exemption (P01-P06). -/
structure Case where
  /-- True if the employer operates an agricultural packing plant (P01). -/
  employerIsAgPackingPlant : Bool := false
  /-- Age in years of the minor employed (P01). -/
  minorAge : Nat := 16
  /-- True if the day is one on which school is not in session (P01). -/
  schoolNotInSession : Bool := false
  /-- True if the day is during the peak harvest season (P01). -/
  peakHarvestSeason : Bool := false
  /-- True if the exemption would not materially affect the safety and welfare of minor employees (P02). -/
  noMaterialEffectOnSafety : Bool := false
  /-- True if the exemption will prevent undue hardship on the employer (P02). -/
  preventsUndueHardship : Bool := false
  /-- True if the employer applied on the Commissioner's form (P06). -/
  appliedOnCommissionerForm : Bool := false
  /-- True if a copy of the application was posted at the place of employment when filed (P06). -/
  applicationCopyPosted : Bool := false
  /-- True if the exemption was granted in writing (P04). -/
  exemptionInWriting : Bool := false
  /-- True if the Commissioner gave reasonable written notice of revocation (P04). -/
  revocationNoticeWritten : Bool := false
  /-- True if the revocation notice states the reason (P05). -/
  revocationNoticeStatesReason : Bool := false
  deriving DecidableEq, Repr

/-- Maximum minutes per day the Commissioner may exempt for this case (P01: up to 10 hours = 600), or 0 if no exemption may be issued. Does NOT cover whether the Commissioner chooses to grant it. -/
-- P01: "the Labor Commissioner may issue an exemption ... to employers operating agricultural packing
-- plants that employ minors 16 and 17 years of age during any day during which school is not in
-- session, for up to 10 hours per day during the peak harvest season."
-- P02: "These exemptions shall only be granted if they do not materially affect the safety and welfare
-- of minor employees and will prevent undue hardship on the employer."
-- P06: "An application ... shall be made by an employer on a form provided by the Labor Commissioner,
-- and a copy ... shall be posted" -- read as a condition of issuing (see the open points above).
def maxExemptionMinutes (c : Case) : Nat :=
  if c.employerIsAgPackingPlant && (decide (c.minorAge = 16) || decide (c.minorAge = 17))
      && c.schoolNotInSession && c.peakHarvestSeason
      && c.noMaterialEffectOnSafety && c.preventsUndueHardship
      && c.appliedOnCommissionerForm && c.applicationCopyPosted
  then 600 else 0

/-- 1 if a granted exemption is effective (it must be in writing, P04), else 0. -/
-- P04: "Any exemption granted ... shall be in writing to be effective"
def exemptionEffective (c : Case) : Nat :=
  if c.exemptionInWriting then 1 else 0

/-- 1 if the Commissioner's revocation is validly made (written reasonable notice including the reason, P04, P05), else 0. -/
-- P04: "may be revoked after reasonable notice is given, in writing"; P05: "Any notice of
-- revocation shall include the reason for the revocation."
def revocationValid (c : Case) : Nat :=
  if c.revocationNoticeWritten && c.revocationNoticeStatesReason then 1 else 0

def allOk : Case :=
  { employerIsAgPackingPlant := true, schoolNotInSession := true, peakHarvestSeason := true,
    noMaterialEffectOnSafety := true, preventsUndueHardship := true,
    appliedOnCommissionerForm := true, applicationCopyPosted := true }

#guard maxExemptionMinutes allOk == 600
#guard maxExemptionMinutes { allOk with minorAge := 17 } == 600
#guard maxExemptionMinutes { allOk with minorAge := 15 } == 0
#guard maxExemptionMinutes { allOk with minorAge := 18 } == 0
#guard maxExemptionMinutes { allOk with schoolNotInSession := false } == 0
#guard maxExemptionMinutes { allOk with peakHarvestSeason := false } == 0
#guard maxExemptionMinutes { allOk with employerIsAgPackingPlant := false } == 0
#guard maxExemptionMinutes { allOk with noMaterialEffectOnSafety := false } == 0
#guard maxExemptionMinutes { allOk with preventsUndueHardship := false } == 0
#guard maxExemptionMinutes { allOk with applicationCopyPosted := false } == 0
#guard exemptionEffective { exemptionInWriting := true } == 1
#guard exemptionEffective {} == 0
#guard revocationValid { revocationNoticeWritten := true, revocationNoticeStatesReason := true } == 1
#guard revocationValid { revocationNoticeWritten := true } == 0
#guard revocationValid { revocationNoticeStatesReason := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions, age 16 (P01 P02): up to 10 hours per day
#guard (maxExemptionMinutes {employerIsAgPackingPlant := true, minorAge := 16, schoolNotInSession := true, peakHarvestSeason := true, noMaterialEffectOnSafety := true, preventsUndueHardship := true, appliedOnCommissionerForm := true, applicationCopyPosted := true} == 600)

-- all conditions, age 17 (P01 P02): minors 16 and 17
#guard (maxExemptionMinutes {employerIsAgPackingPlant := true, minorAge := 17, schoolNotInSession := true, peakHarvestSeason := true, noMaterialEffectOnSafety := true, preventsUndueHardship := true, appliedOnCommissionerForm := true, applicationCopyPosted := true} == 600)

-- age 15 (P01): only 16 and 17 year olds
#guard (maxExemptionMinutes {employerIsAgPackingPlant := true, minorAge := 15, schoolNotInSession := true, peakHarvestSeason := true, noMaterialEffectOnSafety := true, preventsUndueHardship := true, appliedOnCommissionerForm := true, applicationCopyPosted := true} == 0)

-- age 18 (P01): only 16 and 17 year olds
#guard (maxExemptionMinutes {employerIsAgPackingPlant := true, minorAge := 18, schoolNotInSession := true, peakHarvestSeason := true, noMaterialEffectOnSafety := true, preventsUndueHardship := true, appliedOnCommissionerForm := true, applicationCopyPosted := true} == 0)

-- not ag packing plant (P01): only agricultural packing plants
#guard (maxExemptionMinutes {employerIsAgPackingPlant := false, minorAge := 16, schoolNotInSession := true, peakHarvestSeason := true, noMaterialEffectOnSafety := true, preventsUndueHardship := true, appliedOnCommissionerForm := true, applicationCopyPosted := true} == 0)

-- school in session (P01): only days school not in session
#guard (maxExemptionMinutes {employerIsAgPackingPlant := true, minorAge := 16, schoolNotInSession := false, peakHarvestSeason := true, noMaterialEffectOnSafety := true, preventsUndueHardship := true, appliedOnCommissionerForm := true, applicationCopyPosted := true} == 0)

-- not peak harvest (P01): only during peak harvest season
#guard (maxExemptionMinutes {employerIsAgPackingPlant := true, minorAge := 17, schoolNotInSession := true, peakHarvestSeason := false, noMaterialEffectOnSafety := true, preventsUndueHardship := true, appliedOnCommissionerForm := true, applicationCopyPosted := true} == 0)

-- affects safety (P02): shall only be granted if no material effect on safety
#guard (maxExemptionMinutes {employerIsAgPackingPlant := true, minorAge := 16, schoolNotInSession := true, peakHarvestSeason := true, noMaterialEffectOnSafety := false, preventsUndueHardship := true, appliedOnCommissionerForm := true, applicationCopyPosted := true} == 0)

-- no undue hardship (P02): must prevent undue hardship
#guard (maxExemptionMinutes {employerIsAgPackingPlant := true, minorAge := 16, schoolNotInSession := true, peakHarvestSeason := true, noMaterialEffectOnSafety := true, preventsUndueHardship := false, appliedOnCommissionerForm := true, applicationCopyPosted := true} == 0)

-- default case (P01): no conditions met
#guard (maxExemptionMinutes {} == 0)

-- granted in writing (P04): in writing to be effective
#guard (exemptionEffective {employerIsAgPackingPlant := true, minorAge := 16, schoolNotInSession := true, peakHarvestSeason := true, noMaterialEffectOnSafety := true, preventsUndueHardship := true, appliedOnCommissionerForm := true, applicationCopyPosted := true, exemptionInWriting := true} == 1)

-- granted not in writing (P04): must be in writing
#guard (exemptionEffective {employerIsAgPackingPlant := true, minorAge := 16, schoolNotInSession := true, peakHarvestSeason := true, noMaterialEffectOnSafety := true, preventsUndueHardship := true, appliedOnCommissionerForm := true, applicationCopyPosted := true, exemptionInWriting := false} == 0)

-- revocation written with reason (P04 P05): written notice including reason
#guard (revocationValid {revocationNoticeWritten := true, revocationNoticeStatesReason := true} == 1)

-- revocation without reason (P05): notice shall include reason
#guard (revocationValid {revocationNoticeWritten := true, revocationNoticeStatesReason := false} == 0)

-- revocation not written (P04): notice must be in writing
#guard (revocationValid {revocationNoticeWritten := false, revocationNoticeStatesReason := true} == 0)

-- revocation nothing (P04): no notice
#guard (revocationValid {} == 0)

end CaliforniaLaw.LAB.S1393
