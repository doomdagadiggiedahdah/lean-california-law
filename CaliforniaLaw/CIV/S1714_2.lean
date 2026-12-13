/-!
# Civil Code § 1714.2

Status: **passed**

## The law

Stats. 1977, Ch. 595. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** (a) In order to encourage citizens to participate in emergency medical services training programs and to render emergency medical services to fellow citizens, no person who has completed a basic cardiopulmonary resuscitation course which complies with the standards adopted by the American Heart Association or the American Red Cross for cardiopulmonary resuscitation and emergency cardiac care, and who, in good faith, renders emergency cardiopulmonary resuscitation at the scene of an emergency shall be liable for any civil damages as a result of any acts or omissions by such person rendering the emergency care.

**P02** (b) This section shall not be construed to grant immunity from civil damages to any person whose conduct in rendering such emergency care constitutes gross negligence.

**P03** (c) In order to encourage local agencies and other organizations to train citizens in cardiopulmonary resuscitation techniques, no local agency, entity of state or local government, or other public or private organization which sponsors, authorizes, supports, finances, or supervises the training of citizens in cardiopulmonary resuscitation shall be liable for any civil damages alleged to result from such training programs.

**P04** (d) In order to encourage qualified individuals to instruct citizens in cardiopulmonary resuscitation, no person who is certified to instruct in cardiopulmonary resuscitation by either the American Heart Association or the American Red
Cross shall be liable for any civil damages alleged to result from the acts or omissions of an individual who received instruction on cardiopulmonary resuscitation by that certified instructor.

**P05** (e) This section shall not be construed to grant immunity from civil damages to any person who renders such emergency care to an individual with the expectation of receiving compensation from the individual for providing the emergency care.
-/

/-!
## Choices made where the text is open

- Do the gross-negligence exception (P02) and the compensation exception (P05) also remove protection from sponsors and instructors? The model applies them to the rescuer only.
- Whether a CPR course "complies with the standards" of the American Heart Association or Red Cross is taken as given in the Bool fact.
- "Gross negligence" is left to a court; taken as given in the Bool fact.
- Whether the gross-negligence (P02) or compensation (P05) exceptions affect a sponsor or instructor when those flags are set: the exceptions speak of the person rendering care, but the fields are shared.
-/

/-!
## Points a checker marked as unclear or missing

- The code applies the P02 (gross negligence) and P05 (expected compensation) exceptions to the rescuer only. Both speak of the person 'rendering such emergency care', so this is a fair reading.
- P05 covers only an expectation of compensation 'from the individual'. The code follows that wording, so a rescuer expecting pay from an employer or other third party keeps immunity.
- For the sponsor role, the code does not check that the entity actually sponsors, authorizes, supports, finances or supervises citizen CPR training. That is assumed from the role.
-/

namespace CaliforniaLaw.CIV.S1714_2

/-- Role of the person whose immunity is asked about. -/
inductive Role where
  /-- Person who rendered emergency CPR (P01). -/
  | rescuer
  /-- Agency or organization that sponsors, authorizes, supports, finances or supervises CPR training of citizens (P03). -/
  | sponsor
  /-- Person certified to instruct CPR by the American Heart Association or American Red Cross (P04). -/
  | instructor
  deriving DecidableEq, Repr

/-- A person and the circumstances of a civil damages claim (CIV 1714.2). -/
structure Case where
  /-- Which role the person asked about has. -/
  role : Role := Role.rescuer
  /-- Rescuer: completed a basic CPR course complying with American Heart Association or American Red Cross standards (P01). -/
  completedCompliantCprCourse : Bool := false
  /-- Rescuer: rendered emergency CPR at the scene of an emergency (P01). -/
  rendersCprAtEmergencyScene : Bool := false
  /-- Rescuer: acted in good faith (P01). -/
  goodFaith : Bool := false
  /-- Rescuer: conduct in rendering the care was gross negligence (P02). -/
  grossNegligence : Bool := false
  /-- Rescuer: rendered the care expecting to receive compensation from the individual helped (P05). -/
  expectedCompensationFromIndividual : Bool := false
  /-- Sponsor: the claim is alleged to result from the CPR training program it sponsored, authorized, supported, financed or supervised (P03). -/
  claimResultsFromTrainingProgram : Bool := false
  /-- Instructor: certified to instruct CPR by the American Heart Association or American Red Cross (P04). -/
  instructorCertified : Bool := false
  /-- Instructor: the claim is alleged to result from acts or omissions of an individual who was instructed in CPR by this instructor (P04). -/
  claimFromActsOfPersonTaught : Bool := false
  deriving DecidableEq, Repr

/-- True if the person is immune from civil damages for the claim under this section, by role. Does not cover other immunities or liability under other law. -/
/- Rescuer (P01): "no person who has completed a basic cardiopulmonary resuscitation course ... and who, in good faith, renders emergency cardiopulmonary resuscitation at the scene of an emergency shall be liable for any civil damages"
   (P02): "shall not be construed to grant immunity ... to any person whose conduct ... constitutes gross negligence."
   (P05): "shall not be construed to grant immunity ... to any person who renders such emergency care ... with the expectation of receiving compensation".
   Sponsor (P03): "no local agency ... or other ... organization which sponsors, authorizes, supports, finances, or supervises the training ... shall be liable for any civil damages alleged to result from such training programs."
   Instructor (P04): "no person who is certified to instruct ... shall be liable for any civil damages alleged to result from the acts or omissions of an individual who received instruction ... by that certified instructor."
   The gross-negligence and compensation exceptions are read as applying to the rescuer only, since they speak of the person rendering care. -/
def isImmune (c : Case) : Bool :=
  match c.role with
  | Role.rescuer =>
      c.completedCompliantCprCourse && c.rendersCprAtEmergencyScene && c.goodFaith &&
        !c.grossNegligence && !c.expectedCompensationFromIndividual
  | Role.sponsor => c.claimResultsFromTrainingProgram
  | Role.instructor => c.instructorCertified && c.claimFromActsOfPersonTaught

#guard isImmune { completedCompliantCprCourse := true, rendersCprAtEmergencyScene := true, goodFaith := true }
#guard !isImmune {}
#guard !isImmune { completedCompliantCprCourse := false, rendersCprAtEmergencyScene := true, goodFaith := true }
#guard !isImmune { completedCompliantCprCourse := true, rendersCprAtEmergencyScene := false, goodFaith := true }
#guard !isImmune { completedCompliantCprCourse := true, rendersCprAtEmergencyScene := true, goodFaith := false }
#guard !isImmune { completedCompliantCprCourse := true, rendersCprAtEmergencyScene := true, goodFaith := true, grossNegligence := true }
#guard !isImmune { completedCompliantCprCourse := true, rendersCprAtEmergencyScene := true, goodFaith := true, expectedCompensationFromIndividual := true }
#guard isImmune { role := Role.sponsor, claimResultsFromTrainingProgram := true }
#guard !isImmune { role := Role.sponsor, claimResultsFromTrainingProgram := false }
#guard isImmune { role := Role.instructor, instructorCertified := true, claimFromActsOfPersonTaught := true }
#guard !isImmune { role := Role.instructor, instructorCertified := false, claimFromActsOfPersonTaught := true }
#guard !isImmune { role := Role.instructor, instructorCertified := true, claimFromActsOfPersonTaught := false }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- trained good-faith rescuer at scene (P01): all P01 conditions met
#guard (isImmune {role := Role.rescuer, completedCompliantCprCourse := true, rendersCprAtEmergencyScene := true, goodFaith := true} == true)

-- rescuer without compliant course (P01): must have completed a compliant basic CPR course
#guard (isImmune {role := Role.rescuer, rendersCprAtEmergencyScene := true, goodFaith := true} == false)

-- rescuer not at emergency scene (P01): must render CPR at scene of emergency
#guard (isImmune {role := Role.rescuer, completedCompliantCprCourse := true, goodFaith := true} == false)

-- rescuer not in good faith (P01): good faith required
#guard (isImmune {role := Role.rescuer, completedCompliantCprCourse := true, rendersCprAtEmergencyScene := true} == false)

-- rescuer grossly negligent (P02): no immunity for gross negligence
#guard (isImmune {role := Role.rescuer, completedCompliantCprCourse := true, rendersCprAtEmergencyScene := true, goodFaith := true, grossNegligence := true} == false)

-- rescuer expecting compensation (P05): no immunity when expecting compensation from the individual
#guard (isImmune {role := Role.rescuer, completedCompliantCprCourse := true, rendersCprAtEmergencyScene := true, goodFaith := true, expectedCompensationFromIndividual := true} == false)

-- rescuer gross negligence and compensation (P02 P05): both exceptions
#guard (isImmune {role := Role.rescuer, completedCompliantCprCourse := true, rendersCprAtEmergencyScene := true, goodFaith := true, grossNegligence := true, expectedCompensationFromIndividual := true} == false)

-- sponsor, claim from training (P03): sponsor immune for claims from training programs
#guard (isImmune {role := Role.sponsor, claimResultsFromTrainingProgram := true} == true)

-- sponsor, claim not from training (P03): immunity limited to damages alleged to result from training
#guard (isImmune {role := Role.sponsor} == false)

-- certified instructor, claim from person taught (P04): P04 met
#guard (isImmune {role := Role.instructor, instructorCertified := true, claimFromActsOfPersonTaught := true} == true)

-- uncertified instructor (P04): must be AHA or Red Cross certified
#guard (isImmune {role := Role.instructor, claimFromActsOfPersonTaught := true} == false)

-- certified instructor, other claim (P04): immunity only for acts of the person taught
#guard (isImmune {role := Role.instructor, instructorCertified := true} == false)

-- sponsor with only rescuer facts (P03): sponsor test is the training-program claim, not rescuer facts
#guard (isImmune {role := Role.sponsor, completedCompliantCprCourse := true, rendersCprAtEmergencyScene := true, goodFaith := true} == false)

-- instructor with only rescuer facts (P04): instructor needs certification and claim from person taught
#guard (isImmune {role := Role.instructor, completedCompliantCprCourse := true, rendersCprAtEmergencyScene := true, goodFaith := true} == false)

-- rescuer with only instructor/sponsor facts (P01): rescuer test not met
#guard (isImmune {role := Role.rescuer, instructorCertified := true, claimFromActsOfPersonTaught := true, claimResultsFromTrainingProgram := true} == false)

end CaliforniaLaw.CIV.S1714_2
