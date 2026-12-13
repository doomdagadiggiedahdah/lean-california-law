/-!
# Labor Code § 1139

Status: **passed**

## The law

Stats. 2022, Ch. 829, Sec. 1 (SB 1044, 2021-22 session). In force from 2023-01-01.

**P01** (a) As used in this chapter:

**P02** (1) (A) “Emergency condition” means the existence of either of the following:

**P03** (i) Conditions of disaster or extreme peril to the safety of persons or property at the workplace or worksite caused by natural forces or a criminal act.

**P04** (ii) An order to evacuate a workplace, a worksite,
a worker’s home, or the school of a worker’s child due to natural disaster or a criminal act.

**P05** (B) “Emergency condition” does not include a health pandemic.

**P06** (2) “A reasonable belief that the workplace or worksite is unsafe” means that a reasonable person, under the circumstances
known to the employee at the time, would conclude there is a real danger of death or serious injury if that person enters or remains on the premises.

**P07** The existence of any health and safety regulations specific to the emergency condition and an employer’s compliance or noncompliance with those regulations shall be a relevant factor if this information is known to the employee at the time of the emergency condition or the employee received training on the health and safety regulations mandated by law specific to the emergency condition.

**P08** (b) In the event of an emergency condition, an employer shall not do either of the following:

**P09** (1) Take or threaten adverse action against any employee for refusing to report to, or
leaving, a workplace or worksite
within the affected area because the employee has a reasonable belief that the workplace or worksite is unsafe.

**P10** This paragraph does not apply to the following:

**P11** (A) A first responder, as defined in Section 8562 of the Government Code.

**P12** (B) A disaster service worker, as defined in Section 3101 of the Government Code.

**P13** (C) An employee required by law to render aid or remain on the premises in case of an emergency.

**P14** (D) An employee or contractor of a health care facility who provides
direct patient care, provides services supporting patient care operations during an emergency, or is required by law or policy to participate in emergency response or evacuation.

**P15** (E) An employee of a private entity that contracts with the state or any city, county, or political subdivision of the state, including a special district, for purposes of providing or aiding in emergency services.

**P16** (F) An employee working on a military base or in the defense industrial base sector.

**P17** (G) An employee performing essential work on nuclear reactors or
nuclear materials or waste.

**P18** (H) An employee of a company providing utility, communications, energy, or roadside assistance while the employee is actively engaged in or is being called upon to aid in emergency response, including maintaining public access to services such as energy and water during the emergency.

**P19** (I) An employee of a licensed residential care facility.

**P20** (J) An employee of a depository institution, as defined in Section 1420 of the Financial Code.

**P21** (K) A transportation
employee participating directly in emergency evacuations during an active evacuation.

**P22** (L) An employee of a privately contracted private fire prevention resource, that is subject to the regulations developed pursuant to Part 4.5 (commencing with Section 14865) of Division 12 of the Health and Safety Code and operating as a qualified insurance resource. “Qualified insurance resource” means personnel and equipment working for, or contracted by, an insurance company with a mission to mitigate risk to insured structures and operating in compliance with instruction and oversight of the incident management team of the authority having jurisdiction.

**P23** (M) An employee whose primary duties include assisting members of the public to
evacuate in case of an emergency.

**P24** (2) (A) Prevent any employee from accessing the employee’s mobile device or other communications device for seeking emergency assistance, assessing the safety of the situation, or communicating with a person to verify their safety.

**P25** (B) In addition to employees of private entities, this paragraph applies to any employee of the state or any city, county, or political subdivision of the state, including a special district.

**P26** (C) This paragraph shall not apply to the following:

**P27** (i) An employee of a depository institution as defined in Section
1420 of the Financial Code.

**P28** (ii) An employee of any correctional facility.

**P29** (iii) An employee who is actively operating equipment permitted under Chapter 4 (commencing with Section 7340) of Part 3 of Division 5, Part 8 (commencing with Section 7900) of Division 5, and Part 8.1 (commencing with Section 7920) of Division 5.

**P30** (c) (1) When feasible, an employee shall notify the employer of the emergency condition requiring the employee to leave or refuse to report to the workplace or worksite prior to leaving or refusing to report.

**P31** (2) When prior notice described by paragraph (1) is not feasible, the employee shall notify the employer of the emergency condition that required the employee to leave or refuse to report to the workplace or worksite after leaving or refusing to report as soon as possible.

**P32** (d) This section is not intended to apply when
emergency conditions that pose an imminent and ongoing risk of harm to the workplace, the worksite,
the worker, or the worker’s home have ceased.

**P33** (e) In any action by a current or former employee that could be brought pursuant to the Labor Code Private Attorneys General Act of 2004 (Part 13 (commencing with Section 2698)) for violations of this chapter, the employer shall have the right to cure alleged violations as set forth in Section 2699.3.
-/

/-!
## Choices made where the text is open

- Does an employee's failure to give the employer notice under subdivision (c) remove the protection of (b)? The text does not say; I ignore notice.
- Subdivision (d) says the section is "not intended to apply" once the emergency has ceased; I treat that as binding.
- How much weight do the emergency-specific health and safety regulations and the employer's compliance carry in the reasonable-belief test (P07)? Left to the fact finder; not modelled.
- Exemption (H) applies only while the employee is actively engaged in or called on for emergency response, and (K) only during an active evacuation; the header folds these into one exempt-employee fact, so the caller must apply those conditions.
- Header may be missing facts: that the workplace is "within the affected area" (P09) and that the adverse action was taken because of the refusal (causation); both are folded into existing facts.
- The device rule (b)(2) is applied to every employee, public or private (P25), with only the (C) exemptions.
- Whether the workplace was "within the affected area" (P09): there is no fact for it, so no situation depends on it.
- Whether failing to give the employee notice under P30-P31 affects protection under (b)(1): the section does not say.
-/

/-!
## Points a checker marked as unclear or missing

- P32 says the section 'is not intended to apply' once the emergency conditions have ceased. The code treats this as a binding cutoff, which is a fair reading.
- P25 states coverage of public employees only for (b)(2). The model does not distinguish public from private employers for (b)(1), so a public employee is covered by (b)(1) unless exempt. This is a fair reading, because the text does not exclude public employees from (b)(1).
- the (b)(1) exemptions in P11-P23 are folded into one flag, exemptEmployee. The time limits on some of them (H: only while actively engaged in emergency response; K: only during an active evacuation; L: both the Part 4.5 and the qualified-insurance-resource conditions) must be applied by whoever sets the flag.
- 'within the affected area' and 'because the employee has a reasonable belief' (a causal link) are folded into the employeeRefusedOrLeft and reasonableBeliefUnsafe flags. There is no separate fact for whether the belief actually caused the refusal.
-/

namespace CaliforniaLaw.LAB.S1139

structure Case where
  /-- True if there is an emergency condition: disaster or extreme peril at the workplace/worksite from natural forces or a criminal act, or an evacuation order for the workplace, worksite, worker's home or child's school due to natural disaster or criminal act (P03-P04). -/
  emergencyCondition : Bool := false
  /-- True if the emergency is a health pandemic, which is excluded (P05). -/
  isHealthPandemic : Bool := false
  /-- True if the emergency's imminent and ongoing risk of harm has ceased (P32). -/
  emergencyCeased : Bool := false
  /-- True if the employee refused to report to, or left, a workplace within the affected area (P09). -/
  employeeRefusedOrLeft : Bool := false
  /-- True if a reasonable person, under circumstances known to the employee at the time, would conclude there is a real danger of death or serious injury on the premises (P06). -/
  reasonableBeliefUnsafe : Bool := false
  /-- True if the employer took or threatened adverse action against the employee for that refusal or departure (P09). -/
  employerAdverseAction : Bool := false
  /-- True if the employee is within an exempt category in P11-P23: first responder, disaster service worker, employee required by law to render aid, health care direct care/emergency staff, emergency-services contractor employee, military/defense base worker, nuclear worker, utility/communications/energy/roadside employee engaged in emergency response, residential care facility employee, depository institution employee, transportation evacuation employee, qualified insurance fire resource employee, or employee whose primary duties include assisting public evacuation. -/
  exemptEmployee : Bool := false
  /-- True if the employer prevented the employee from accessing a mobile or communications device for seeking emergency assistance, assessing safety, or verifying others' safety (P24). -/
  employerPreventedDeviceAccess : Bool := false
  /-- True if the employee is a depository institution employee, correctional facility employee, or actively operating equipment permitted under the cited Division 5 chapters (P27-P29). -/
  deviceRuleExemptEmployee : Bool := false
  deriving DecidableEq, Repr

/-- True if the employer violated subdivision (b)(1) by taking or threatening adverse action over the refusal or departure (P08-P23, P32). Does NOT cover employee notice duties or PAGA cure rights. -/
/- "In the event of an emergency condition, an employer shall not ... (1) Take or threaten
   adverse action against any employee for refusing to report to, or leaving, a workplace or
   worksite within the affected area because the employee has a reasonable belief that the
   workplace or worksite is unsafe. This paragraph does not apply to the following: (A)-(M)..."
   "'Emergency condition' does not include a health pandemic." "(d) This section is not intended
   to apply when emergency conditions ... have ceased." (d) is read as binding.
   All of: active emergency, refusal or leaving, reasonable belief, adverse action, and the
   employee is not in an exempt category. -/
def adverseActionViolation (c : Case) : Bool :=
  (c.emergencyCondition && !c.isHealthPandemic && !c.emergencyCeased) &&
    c.employeeRefusedOrLeft && c.reasonableBeliefUnsafe && c.employerAdverseAction &&
    !c.exemptEmployee

/-- True if the employer violated subdivision (b)(2) by preventing device access during an emergency condition (P24-P29, P32). -/
/- "In the event of an emergency condition, an employer shall not ... (2)(A) Prevent any employee
   from accessing the employee's mobile device or other communications device for seeking
   emergency assistance, assessing the safety of the situation, or communicating with a person to
   verify their safety. (B) ... applies to any employee of the state or any city, county ...
   (C) This paragraph shall not apply to the following: (i) depository institution employee
   (ii) correctional facility employee (iii) employee actively operating [listed] equipment."
   The exemptions of (b)(1) do not apply here; only the (C) exemptions do. -/
def deviceAccessViolation (c : Case) : Bool :=
  (c.emergencyCondition && !c.isHealthPandemic && !c.emergencyCeased) &&
    c.employerPreventedDeviceAccess && !c.deviceRuleExemptEmployee

#guard adverseActionViolation ({} : Case) == false
#guard adverseActionViolation ({ emergencyCondition := true, employeeRefusedOrLeft := true, reasonableBeliefUnsafe := true, employerAdverseAction := true } : Case) == true
#guard adverseActionViolation ({ emergencyCondition := true, isHealthPandemic := true, employeeRefusedOrLeft := true, reasonableBeliefUnsafe := true, employerAdverseAction := true } : Case) == false
#guard adverseActionViolation ({ emergencyCondition := true, emergencyCeased := true, employeeRefusedOrLeft := true, reasonableBeliefUnsafe := true, employerAdverseAction := true } : Case) == false
#guard adverseActionViolation ({ emergencyCondition := true, employeeRefusedOrLeft := true, reasonableBeliefUnsafe := false, employerAdverseAction := true } : Case) == false
#guard adverseActionViolation ({ emergencyCondition := true, employeeRefusedOrLeft := true, reasonableBeliefUnsafe := true, employerAdverseAction := false } : Case) == false
#guard adverseActionViolation ({ emergencyCondition := true, employeeRefusedOrLeft := false, reasonableBeliefUnsafe := true, employerAdverseAction := true } : Case) == false
#guard adverseActionViolation ({ emergencyCondition := true, employeeRefusedOrLeft := true, reasonableBeliefUnsafe := true, employerAdverseAction := true, exemptEmployee := true } : Case) == false
#guard deviceAccessViolation ({} : Case) == false
#guard deviceAccessViolation ({ emergencyCondition := true, employerPreventedDeviceAccess := true } : Case) == true
#guard deviceAccessViolation ({ emergencyCondition := true, employerPreventedDeviceAccess := true, deviceRuleExemptEmployee := true } : Case) == false
#guard deviceAccessViolation ({ emergencyCondition := true, employerPreventedDeviceAccess := true, exemptEmployee := true } : Case) == true
#guard deviceAccessViolation ({ emergencyCondition := true, isHealthPandemic := true, employerPreventedDeviceAccess := true } : Case) == false
#guard deviceAccessViolation ({ emergencyCondition := true, emergencyCeased := true, employerPreventedDeviceAccess := true } : Case) == false
#guard deviceAccessViolation ({ employerPreventedDeviceAccess := true } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- adverse action, all elements (P08 P09): (b)(1) violated
#guard (adverseActionViolation {emergencyCondition := true, employeeRefusedOrLeft := true, reasonableBeliefUnsafe := true, employerAdverseAction := true} == true)

-- adverse action, health pandemic (P05 P09): pandemic is not an emergency condition
#guard (adverseActionViolation {emergencyCondition := true, isHealthPandemic := true, employeeRefusedOrLeft := true, reasonableBeliefUnsafe := true, employerAdverseAction := true} == false)

-- adverse action, no emergency (P08): only in event of emergency condition
#guard (adverseActionViolation {emergencyCondition := false, employeeRefusedOrLeft := true, reasonableBeliefUnsafe := true, employerAdverseAction := true} == false)

-- adverse action, emergency ceased (P32): section does not apply once risk ceased
#guard (adverseActionViolation {emergencyCondition := true, emergencyCeased := true, employeeRefusedOrLeft := true, reasonableBeliefUnsafe := true, employerAdverseAction := true} == false)

-- adverse action, no reasonable belief (P06 P09): must be because of reasonable belief
#guard (adverseActionViolation {emergencyCondition := true, employeeRefusedOrLeft := true, reasonableBeliefUnsafe := false, employerAdverseAction := true} == false)

-- adverse action, exempt employee (P10 P11): (b)(1) does not apply to listed categories
#guard (adverseActionViolation {emergencyCondition := true, employeeRefusedOrLeft := true, reasonableBeliefUnsafe := true, employerAdverseAction := true, exemptEmployee := true} == false)

-- no adverse action (P09): no action taken or threatened
#guard (adverseActionViolation {emergencyCondition := true, employeeRefusedOrLeft := true, reasonableBeliefUnsafe := true, employerAdverseAction := false} == false)

-- did not refuse or leave (P09): must be for refusing or leaving
#guard (adverseActionViolation {emergencyCondition := true, employeeRefusedOrLeft := false, reasonableBeliefUnsafe := true, employerAdverseAction := true} == false)

-- adverse action, device-rule exemption irrelevant (P09 P26): P27-P29 only limit (b)(2)
#guard (adverseActionViolation {emergencyCondition := true, employeeRefusedOrLeft := true, reasonableBeliefUnsafe := true, employerAdverseAction := true, deviceRuleExemptEmployee := true} == true)

-- device access prevented (P24): (b)(2) violated
#guard (deviceAccessViolation {emergencyCondition := true, employerPreventedDeviceAccess := true} == true)

-- device, device-rule exempt (P26 P27): (b)(2) does not apply
#guard (deviceAccessViolation {emergencyCondition := true, employerPreventedDeviceAccess := true, deviceRuleExemptEmployee := true} == false)

-- device, (b)(1)-exempt employee still protected (P10 P24): P11-P23 exemptions only for (b)(1)
#guard (deviceAccessViolation {emergencyCondition := true, employerPreventedDeviceAccess := true, exemptEmployee := true} == true)

-- device, no emergency (P08 P24): only in event of emergency condition
#guard (deviceAccessViolation {emergencyCondition := false, employerPreventedDeviceAccess := true} == false)

-- device, pandemic (P05 P24): pandemic excluded
#guard (deviceAccessViolation {emergencyCondition := true, isHealthPandemic := true, employerPreventedDeviceAccess := true} == false)

-- device, emergency ceased (P32): section does not apply once ceased
#guard (deviceAccessViolation {emergencyCondition := true, emergencyCeased := true, employerPreventedDeviceAccess := true} == false)

-- device, not prevented (P24): no prevention
#guard (deviceAccessViolation {emergencyCondition := true, employerPreventedDeviceAccess := false} == false)

-- device, no refusal needed (P24): (b)(2) does not require leaving or belief
#guard (deviceAccessViolation {emergencyCondition := true, employerPreventedDeviceAccess := true, employeeRefusedOrLeft := false, reasonableBeliefUnsafe := false} == true)

end CaliforniaLaw.LAB.S1139
