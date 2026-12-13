/-!
# Civil Code § 1714.27

Status: **passed**

## The law

Stats. 2025, Ch. 33, Sec. 1 (AB 369, 2025-26 session). In force from 2026-01-01.

**P01** (a) Notwithstanding any other law, and except as provided in subdivision (b), a person not otherwise licensed to administer anti-seizure rescue medication, but who administers anti-seizure rescue medication at the scene of an emergency, in good faith and not for compensation, to a person who is experiencing, or is suspected of experiencing, a seizure shall not be subject to professional review, be liable in a civil action, or be subject to criminal prosecution for this administration so long as the person’s conduct is not grossly negligent
and does not constitute willful or wanton misconduct.

**P02** (b) Subdivision (a) shall not apply to administration of anti-seizure rescue medication to a pupil on a school site which shall, instead, comply with Article 4.6 (commencing with Section 49468) of Chapter 9 of Part 27 of Division 4 of Title 2 of the Education Code.
-/

/-!
## Choices made where the text is open

- "Good faith", "grossly negligent" and "willful or wanton misconduct" are left to a court; they are yes/no inputs.
- "Not otherwise licensed" is read as: any person licensed to administer such medication is outside this protection (not immune under this section).
- The protection is all-or-nothing: one yes/no covers professional review, civil liability and criminal prosecution alike.
- For a pupil on a school site the result is false here, because the Education Code article governs instead; whether that article gives its own protection is not decided.
-/

namespace CaliforniaLaw.CIV.S1714_27

/-- Facts about one person who administered anti-seizure rescue medication (CIV 1714.27). -/
structure Case where
  /-- The person is otherwise licensed to administer anti-seizure rescue medication (P01). -/
  licensedToAdminister : Bool := false
  /-- Administered at the scene of an emergency (P01). -/
  atEmergencyScene : Bool := false
  /-- Administered in good faith (P01). -/
  goodFaith : Bool := false
  /-- Administered for compensation (P01). -/
  forCompensation : Bool := false
  /-- Recipient was experiencing, or suspected of experiencing, a seizure (P01). -/
  recipientSeizureOrSuspected : Bool := false
  /-- Conduct was grossly negligent (P01). -/
  grossNegligence : Bool := false
  /-- Conduct was willful or wanton misconduct (P01). -/
  willfulOrWanton : Bool := false
  /-- Recipient is a pupil on a school site (P02). -/
  pupilOnSchoolSite : Bool := false
  deriving DecidableEq, Repr

/-- True if the person is protected from professional review, civil liability and criminal prosecution for the administration under this section (P01, P02). Does NOT cover liability for anything other than the administration, or the school-site rules in the Education Code. -/
-- "(a) ... a person not otherwise licensed to administer anti-seizure rescue medication, but who administers ...
-- at the scene of an emergency, in good faith and not for compensation, to a person who is experiencing, or is
-- suspected of experiencing, a seizure shall not be subject to professional review, be liable in a civil action,
-- or be subject to criminal prosecution ... so long as the person's conduct is not grossly negligent and does not
-- constitute willful or wanton misconduct."
-- "(b) Subdivision (a) shall not apply to administration ... to a pupil on a school site"
def isImmune (c : Case) : Bool :=
  !c.licensedToAdminister && c.atEmergencyScene && c.goodFaith && !c.forCompensation
    && c.recipientSeizureOrSuspected && !c.grossNegligence && !c.willfulOrWanton && !c.pupilOnSchoolSite

#guard isImmune { atEmergencyScene := true, goodFaith := true, recipientSeizureOrSuspected := true } == true
#guard isImmune { licensedToAdminister := true, atEmergencyScene := true, goodFaith := true, recipientSeizureOrSuspected := true } == false
#guard isImmune { atEmergencyScene := false, goodFaith := true, recipientSeizureOrSuspected := true } == false
#guard isImmune { atEmergencyScene := true, goodFaith := false, recipientSeizureOrSuspected := true } == false
#guard isImmune { atEmergencyScene := true, goodFaith := true, forCompensation := true, recipientSeizureOrSuspected := true } == false
#guard isImmune { atEmergencyScene := true, goodFaith := true, recipientSeizureOrSuspected := false } == false
#guard isImmune { atEmergencyScene := true, goodFaith := true, recipientSeizureOrSuspected := true, grossNegligence := true } == false
#guard isImmune { atEmergencyScene := true, goodFaith := true, recipientSeizureOrSuspected := true, willfulOrWanton := true } == false
#guard isImmune { atEmergencyScene := true, goodFaith := true, recipientSeizureOrSuspected := true, pupilOnSchoolSite := true } == false
#guard isImmune {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): unlicensed good-faith uncompensated emergency administration
#guard (isImmune {atEmergencyScene := true, goodFaith := true, recipientSeizureOrSuspected := true} == true)

-- licensed person (P01): only persons not otherwise licensed
#guard (isImmune {licensedToAdminister := true, atEmergencyScene := true, goodFaith := true, recipientSeizureOrSuspected := true} == false)

-- not at emergency scene (P01): must be at scene of emergency
#guard (isImmune {goodFaith := true, recipientSeizureOrSuspected := true} == false)

-- bad faith (P01): must be in good faith
#guard (isImmune {atEmergencyScene := true, recipientSeizureOrSuspected := true} == false)

-- for compensation (P01): must not be for compensation
#guard (isImmune {atEmergencyScene := true, goodFaith := true, forCompensation := true, recipientSeizureOrSuspected := true} == false)

-- no seizure (P01): recipient must be having or suspected of a seizure
#guard (isImmune {atEmergencyScene := true, goodFaith := true} == false)

-- grossly negligent (P01): gross negligence excluded
#guard (isImmune {atEmergencyScene := true, goodFaith := true, recipientSeizureOrSuspected := true, grossNegligence := true} == false)

-- willful or wanton (P01): willful or wanton misconduct excluded
#guard (isImmune {atEmergencyScene := true, goodFaith := true, recipientSeizureOrSuspected := true, willfulOrWanton := true} == false)

-- pupil on school site (P01 P02): subdivision (a) does not apply
#guard (isImmune {atEmergencyScene := true, goodFaith := true, recipientSeizureOrSuspected := true, pupilOnSchoolSite := true} == false)

-- pupil and licensed (P01 P02): both exclusions
#guard (isImmune {licensedToAdminister := true, atEmergencyScene := true, goodFaith := true, recipientSeizureOrSuspected := true, pupilOnSchoolSite := true} == false)

-- gross negligence and willful (P01): misconduct excluded
#guard (isImmune {atEmergencyScene := true, goodFaith := true, recipientSeizureOrSuspected := true, grossNegligence := true, willfulOrWanton := true} == false)

-- nothing set (P01): no qualifying administration
#guard (isImmune {} == false)

end CaliforniaLaw.CIV.S1714_27
