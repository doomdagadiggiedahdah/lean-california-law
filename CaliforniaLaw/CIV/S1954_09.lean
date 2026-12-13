/-!
# Civil Code § 1954.09

Status: **passed**

## The law

Stats. 2025, Ch. 67, Sec. 30 (AB 1170, 2025-26 session). In force from 2026-01-01.

**P01** (a) Notwithstanding paragraph (1) of subdivision (b) of Section 1954.091, shelter program participants shall not have their continued occupancy in a motel, hotel, or shelter program constitute a new tenancy and shall not be considered persons who hire pursuant to Section 1940 for the purposes of Section 1161 of the Code of Civil Procedure, if the shelter program meets all of the following requirements:

**P02** (1) The shelter program adheres to the core components of Housing First, pursuant to subdivision (b) of Section 8255 of the Welfare and Institutions Code.

**P03** (2) The shelter program establishes, adopts, and clearly documents rules governing how and for what reasons a shelter program participant’s
enrollment may be terminated and the shelter program operator discloses the termination policy to program participants in writing, in plain language, at the commencement of their occupancy.

**P04** (A) Permissible reasons for termination shall include sexual assault, verbally or physically threatening behaviors that rise to the level of a “direct threat” to persons or property as defined in paragraph (3) of subdivision (b) of Section 12179 of Title 2 of the California Code of Regulations, physical violence to staff, hotel guests, or other program participants, direct observation of participant engaging in illegal activity onsite, or time limits established by the shelter program.

**P05** (B) Terminations for reasons not stated in subparagraph (A) and any operational policies negotiated prior to the commencement of the shelter program shall be approved by the shelter program administrator and
shared with their shelter program participants in a clearly labeled document.

**P06** (C) The shelter program administrator shall endeavor to ensure terminations are performed by the shelter program operator in a trauma-informed manner utilizing a harm-reduction approach, and shall ensure that the termination policies and procedures of the hotel, motel, and shelter program, including the required grievance procedure, comply with all applicable disability laws, including requirements for reasonable accommodation.

**P07** (D) The shelter program operator is exempt from providing a 30-day notice pursuant to subparagraph (A) of paragraph (3) if the shelter program participant has self-exited from the program.

**P08** (E) If a shelter program participant will exit from the program due to time limits and the participant’s stay is extended for a
period of less than 30 days beyond the original termination date, the shelter program administrator or shelter program operator may issue an amended termination notice with an additional period of time equal to the number of days of the program extension.

**P09** (3) The shelter program administrator establishes procedures regarding how a shelter program participant will be provided a written termination notice if a termination occurs and the shelter program operator discloses those procedures to shelter program participants in writing at the commencement of their occupancy.

**P10** (A) The shelter program operator shall provide the termination notice to the participant at least 30 days prior to the proposed termination or, if the underlying cause for a proposed termination constitutes a “direct threat,” as defined in paragraph (3) of subdivision (b) of Section 12179 of Title 2 of the Code of
California Regulations, the shelter program operator may remove the participant from the premises immediately, provided that the operator advises the participant of their right to utilize the grievance process described in paragraph (5).

**P11** (B) The termination notice shall contain a clear, plain-language statement of the reason for the termination, shall notify the participant of their right to request a reasonable accommodation if they are a qualified person with a disability, and shall notify the participant of their right to utilize the grievance process described in paragraph (5).

**P12** (C) The established procedures developed regarding participant guideline violations shall include an escalation continuum that incorporates documented warnings and documented shelter program operator staff and participant problem solving methods prior to instituting terminations from the shelter
program.

**P13** (4) The shelter program operator shall provide an exit plan upon termination of a shelter program participant that includes referrals to any available local shelter service for which the participant is eligible and the shelter program operator shall make a good faith, reasonable effort to facilitate an intake for that participant in an available bed or unit.

**P14** (A) The shelter program operator shall document good faith, reasonable efforts and shall make that documentation available upon request.

**P15** (B) The shelter program administrator, in cases where the grievance process is utilized, shall determine whether the shelter program operator’s efforts constitute a good faith effort to facilitate a participant into an alternative available shelter site or program.

**P16** (C) (i) The shelter program administrator shall make good faith efforts to provide reasonable transportation accommodations upon termination of a shelter program participant from a program or upon transfer of a shelter program participant to an alternative available bed or unit.

**P17** (ii) In exigent circumstances that necessitate the presence of first responders, police, or fire department and render it infeasible to provide a termination letter at that time or coordinate a postexit plan, the shelter program operator shall create a termination letter that satisfies the above-described requirements and make that documentation available to participants within 24 hours of their request.

**P18** (5) The shelter program administrator shall establish a grievance process that complies with due process and the shelter program operator shall disclose the grievance
process to occupants in writing, in plain language, at the commencement of their occupancy.

**P19** (A) The grievance process shall give shelter program participants a right to due process appeal through the shelter program administrator if the shelter program participant believes they were or are being wrongfully terminated from the program, and shall inform shelter program participants on how to access and initiate the grievance process.

**P20** (B) (i) Program participants shall be provided the opportunity to initiate the grievance process 30 days prior to their proposed termination date or at any point thereafter.

**P21** (ii) In cases where participants are subject to immediate removal based on circumstances that present a “direct threat,” as defined in paragraph (3) of subdivision (b) of Section 12179 of Title 2
of the California Code of Regulations, participants shall be provided the opportunity to initiate the grievance process at the time of removal or at any point thereafter.

**P22** (C) If, following the grievance process, the proposed termination is not carried out, any participant already removed shall be granted the right to resume their participation in the program.

**P23** If the shelter program operator is unable to place the individual in the original site, the shelter program operator shall facilitate a placement for the individual in an alternative available motel, hotel, or shelter site.

**P24** (b) Where a shelter program administrator is also the shelter program operator, the shelter program administrator is responsible for all of the duties described in subdivision (a).

**P25** (c) For properties that are being converted from use as a
motel or hotel, or from use as a shelter, interim housing, emergency shelter, or other interim facility to a permanent housing site, paragraph (2) shall not apply to occupants of the site from the date that the site receives a certificate of occupancy as a permanent housing site.
-/

/-!
## Choices made where the text is open

- P10: immediate removal for a direct threat is read as allowed only if the operator advised the participant of the grievance right. If not advised, 30 days apply. The header comment says 0 for any direct threat. Which is meant?
- P11: are the notice contents (noticeContentComplete) a condition of the program meeting (a), or only of each termination? I left them out of notNewTenancy.
- P10 and P07: directThreat, advisedOfGrievanceRight and selfExited describe one termination, not the program. They affect requiredNoticeDays only.
- P25: only paragraph (2) is waived for converted sites. Housing First, notice procedures, escalation, exit plan and grievance still apply. Is that right?
- P06 "shall endeavor ... trauma-informed manner" is treated as satisfied by the single disabilityLawCompliant flag. The trauma-informed duty is only an endeavor and is not modelled.
- Header may be missing facts for P16 (transportation efforts) and P17 (exigent circumstances letter within 24 hours), and for P04 (whether termination reasons used are permitted).
- P02(A): "shall include" the listed reasons is not modelled as a check.
- Direct-threat removal where the operator did not advise the participant of the grievance right: P10 allows immediate removal only "provided that" advice is given, so whether 30 days applies then is unclear.
- Whether `noticeContentComplete` (P11) or `advisedOfGrievanceRight` are requirements of the program for `notNewTenancy`, or only conditions on a particular termination.
- Whether `disabilityLawCompliant` (P06, an administrator duty placed under paragraph (2)) is waived for converted sites under P25.
-/

/-!
## Points a checker marked as unclear or missing

- P11 (what the termination notice must contain) is part of paragraph (3)'s requirements, but the code treats noticeContentComplete as a per-termination fact and leaves it out of notNewTenancy. Reading paragraph (3) as requiring only established, disclosed procedures (P09) plus the escalation continuum (P12) is a fair reading.
- P06, P15, P16 and P17 are folded into disabilityLawCompliant and exitPlanAndEfforts, or left out. P06's trauma-informed duty and P16's transportation duty are 'endeavor' / 'good faith efforts' duties of the administrator. Not treating them as separate gating requirements is a fair reading.
- P25 is modelled as waiving all of paragraph (2) once the converted site has its certificate of occupancy, while (1) and (3)-(5) still apply. This matches the text. Before the certificate, paragraph (2) applies in full, and the code does the same because the flag requires the certificate.
- P08's optional amended notice for extensions of less than 30 days, and P17's 24-hour letter in exigent circumstances, have no outputs.
-/

namespace CaliforniaLaw.CIV.S1954_09

/-- Facts about a shelter program and one participant's occupancy in a motel, hotel or shelter (P01-P25). -/
structure Case where
  /-- Program adheres to the core components of Housing First (WIC 8255(b)) (P02). -/
  housingFirst : Bool := false
  /-- Program has established, adopted and clearly documented termination rules (P03). -/
  terminationRulesDocumented : Bool := false
  /-- Operator disclosed the termination policy to participants in writing, in plain language, at the start of occupancy (P03). -/
  terminationPolicyDisclosed : Bool := false
  /-- Terminations for reasons other than those listed in (a)(2)(A), and any operational policies negotiated before the program began, are approved by the administrator and shared in a clearly labeled document (P05). -/
  otherReasonsApprovedAndShared : Bool := false
  /-- Termination policies and procedures, including grievance procedure, comply with disability laws incl. reasonable accommodation (P06). -/
  disabilityLawCompliant : Bool := false
  /-- Administrator established procedures for giving written termination notice and the operator disclosed them in writing at start of occupancy (P09). -/
  noticeProceduresEstablishedAndDisclosed : Bool := false
  /-- Procedures include an escalation continuum with documented warnings and documented problem solving before terminations (P12). -/
  escalationContinuum : Bool := false
  /-- Operator provides an exit plan with referrals and makes good faith, reasonable effort to facilitate intake in an available bed or unit, and documents it (P13, P14). -/
  exitPlanAndEfforts : Bool := false
  /-- Administrator established a due-process grievance process, disclosed in writing in plain language at start of occupancy, with right to appeal and info on how to initiate (P18, P19). -/
  grievanceProcessEstablishedAndDisclosed : Bool := false
  /-- Grievance process lets participants start it 30 days before proposed termination date or later, and in direct-threat removals at removal or later (P20, P21). -/
  grievanceTimingCompliant : Bool := false
  /-- Program restores participation for a participant already removed if termination is not carried out after grievance, and places them elsewhere if the original site is unavailable (P22, P23). -/
  reinstatementRightProvided : Bool := false
  /-- Property is being converted from motel/hotel or shelter/interim housing to permanent housing and has received a certificate of occupancy as a permanent housing site; then paragraph (2) does not apply (P25). -/
  convertedPermanentHousingWithCertificate : Bool := false
  /-- The termination in question is for an underlying cause that is a "direct threat" (2 CCR 12179(b)(3)) (P10). -/
  directThreat : Bool := false
  /-- Operator advised the participant of the right to use the grievance process on immediate removal (P10). -/
  advisedOfGrievanceRight : Bool := false
  /-- Participant has self-exited from the program (P07). -/
  selfExited : Bool := false
  /-- Notice contains plain-language statement of reason, right to request reasonable accommodation, and right to use the grievance process (P11). -/
  noticeContentComplete : Bool := false
  deriving DecidableEq, Repr

/-- True if the participant's continued occupancy is NOT a new tenancy and the participant is not a person who hires under Civil Code 1940 for CCP 1161 (P01), because the program meets all of the (a) requirements (paragraph (2)'s requirements are waived for converted permanent-housing sites with a certificate of occupancy, P25). Does NOT cover whether any particular termination is lawful. -/
-- "... if the shelter program meets all of the following requirements:" (P01)
-- (1) adheres to the core components of Housing First (P02)
-- (2) rules documented and disclosed (P03); other reasons approved and shared (P05); disability law compliance (P06)
-- (3) notice procedures established and disclosed (P09); escalation continuum (P12)
-- (4) exit plan and good faith efforts (P13, P14)
-- (5) grievance process, timing, and reinstatement (P18-P23)
-- "paragraph (2) shall not apply to occupants of the site from the date that the site receives a certificate of occupancy" (P25)
-- Reading: paragraphs (1), (3), (4), (5) still apply to converted sites. The per-termination facts
-- (directThreat, advisedOfGrievanceRight, selfExited, noticeContentComplete) are not program requirements here.
def notNewTenancy (c : Case) : Bool :=
  let para2 :=
    c.convertedPermanentHousingWithCertificate ||
    (c.terminationRulesDocumented && c.terminationPolicyDisclosed &&
     c.otherReasonsApprovedAndShared && c.disabilityLawCompliant)
  c.housingFirst && para2 &&
  c.noticeProceduresEstablishedAndDisclosed && c.escalationContinuum &&
  c.exitPlanAndEfforts &&
  c.grievanceProcessEstablishedAndDisclosed && c.grievanceTimingCompliant &&
  c.reinstatementRightProvided

/-- Minimum days of written termination notice the operator must give before termination (P10): 30, or 0 if the cause is a direct threat (immediate removal permitted) or the participant self-exited (P07). Does NOT cover optional amended notices for extensions (P08). -/
-- "The shelter program operator shall provide the termination notice to the participant at least 30 days prior to the
--   proposed termination or, if the underlying cause ... constitutes a 'direct threat', ... may remove the participant
--   from the premises immediately, provided that the operator advises the participant of their right to utilize the grievance process" (P10)
-- "exempt from providing a 30-day notice ... if the shelter program participant has self-exited" (P07)
-- Reading: immediate removal (0 days) needs the grievance advice; without it the 30 days stays.
def requiredNoticeDays (c : Case) : Nat :=
  if c.selfExited then 0
  else if c.directThreat && c.advisedOfGrievanceRight then 0
  else 30

/-- Helper for tests: a program meeting every requirement. -/
def fullCompliant : Case :=
  { housingFirst := true, terminationRulesDocumented := true, terminationPolicyDisclosed := true,
    otherReasonsApprovedAndShared := true, disabilityLawCompliant := true,
    noticeProceduresEstablishedAndDisclosed := true, escalationContinuum := true,
    exitPlanAndEfforts := true, grievanceProcessEstablishedAndDisclosed := true,
    grievanceTimingCompliant := true, reinstatementRightProvided := true }

-- Tests
#guard notNewTenancy {} = false
#guard notNewTenancy fullCompliant = true
#guard notNewTenancy { fullCompliant with housingFirst := false } = false
#guard notNewTenancy { fullCompliant with terminationRulesDocumented := false } = false
#guard notNewTenancy { fullCompliant with terminationPolicyDisclosed := false } = false
#guard notNewTenancy { fullCompliant with reinstatementRightProvided := false } = false
#guard notNewTenancy { fullCompliant with exitPlanAndEfforts := false } = false
#guard notNewTenancy { fullCompliant with escalationContinuum := false } = false
#guard notNewTenancy { fullCompliant with terminationRulesDocumented := false, convertedPermanentHousingWithCertificate := true } = true
#guard notNewTenancy { fullCompliant with housingFirst := false, convertedPermanentHousingWithCertificate := true } = false
#guard notNewTenancy { fullCompliant with escalationContinuum := false, convertedPermanentHousingWithCertificate := true } = false
#guard requiredNoticeDays {} = 30
#guard requiredNoticeDays { directThreat := true, advisedOfGrievanceRight := true } = 0
#guard requiredNoticeDays { directThreat := true, advisedOfGrievanceRight := false } = 30
#guard requiredNoticeDays { selfExited := true } = 0
#guard requiredNoticeDays { advisedOfGrievanceRight := true } = 30

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all requirements met (P01-P23): meets all requirements
#guard (notNewTenancy { housingFirst := true, terminationRulesDocumented := true, terminationPolicyDisclosed := true, otherReasonsApprovedAndShared := true, disabilityLawCompliant := true, noticeProceduresEstablishedAndDisclosed := true, escalationContinuum := true, exitPlanAndEfforts := true, grievanceProcessEstablishedAndDisclosed := true, grievanceTimingCompliant := true, reinstatementRightProvided := true, noticeContentComplete := true, advisedOfGrievanceRight := true } == true)

-- nothing met (P01): requirements not met
#guard (notNewTenancy {} == false)

-- no Housing First (P02): must adhere to Housing First
#guard (notNewTenancy { housingFirst := false, terminationRulesDocumented := true, terminationPolicyDisclosed := true, otherReasonsApprovedAndShared := true, disabilityLawCompliant := true, noticeProceduresEstablishedAndDisclosed := true, escalationContinuum := true, exitPlanAndEfforts := true, grievanceProcessEstablishedAndDisclosed := true, grievanceTimingCompliant := true, reinstatementRightProvided := true, noticeContentComplete := true, advisedOfGrievanceRight := true } == false)

-- termination rules not documented (P03): paragraph (2) requires documented rules
#guard (notNewTenancy { housingFirst := true, terminationRulesDocumented := false, terminationPolicyDisclosed := true, otherReasonsApprovedAndShared := true, disabilityLawCompliant := true, noticeProceduresEstablishedAndDisclosed := true, escalationContinuum := true, exitPlanAndEfforts := true, grievanceProcessEstablishedAndDisclosed := true, grievanceTimingCompliant := true, reinstatementRightProvided := true, noticeContentComplete := true, advisedOfGrievanceRight := true } == false)

-- policy not disclosed (P03): paragraph (2) requires written disclosure
#guard (notNewTenancy { housingFirst := true, terminationRulesDocumented := true, terminationPolicyDisclosed := false, otherReasonsApprovedAndShared := true, disabilityLawCompliant := true, noticeProceduresEstablishedAndDisclosed := true, escalationContinuum := true, exitPlanAndEfforts := true, grievanceProcessEstablishedAndDisclosed := true, grievanceTimingCompliant := true, reinstatementRightProvided := true, noticeContentComplete := true, advisedOfGrievanceRight := true } == false)

-- converted site, paragraph (2) missing (P25): paragraph (2) does not apply after certificate of occupancy
#guard (notNewTenancy { housingFirst := true, terminationRulesDocumented := false, terminationPolicyDisclosed := false, otherReasonsApprovedAndShared := false, disabilityLawCompliant := false, noticeProceduresEstablishedAndDisclosed := true, escalationContinuum := true, exitPlanAndEfforts := true, grievanceProcessEstablishedAndDisclosed := true, grievanceTimingCompliant := true, reinstatementRightProvided := true, convertedPermanentHousingWithCertificate := true, noticeContentComplete := true, advisedOfGrievanceRight := true } == true)

-- converted site, no Housing First (P02 P25): only paragraph (2) is waived
#guard (notNewTenancy { housingFirst := false, terminationRulesDocumented := true, terminationPolicyDisclosed := true, otherReasonsApprovedAndShared := true, disabilityLawCompliant := true, noticeProceduresEstablishedAndDisclosed := true, escalationContinuum := true, exitPlanAndEfforts := true, grievanceProcessEstablishedAndDisclosed := true, grievanceTimingCompliant := true, reinstatementRightProvided := true, convertedPermanentHousingWithCertificate := true, noticeContentComplete := true, advisedOfGrievanceRight := true } == false)

-- converted site, no escalation continuum (P12 P25): paragraph (3) still applies
#guard (notNewTenancy { housingFirst := true, terminationRulesDocumented := true, terminationPolicyDisclosed := true, otherReasonsApprovedAndShared := true, disabilityLawCompliant := true, noticeProceduresEstablishedAndDisclosed := true, escalationContinuum := false, exitPlanAndEfforts := true, grievanceProcessEstablishedAndDisclosed := true, grievanceTimingCompliant := true, reinstatementRightProvided := true, convertedPermanentHousingWithCertificate := true, noticeContentComplete := true, advisedOfGrievanceRight := true } == false)

-- no notice procedures (P09): paragraph (3) requirement
#guard (notNewTenancy { housingFirst := true, terminationRulesDocumented := true, terminationPolicyDisclosed := true, otherReasonsApprovedAndShared := true, disabilityLawCompliant := true, noticeProceduresEstablishedAndDisclosed := false, escalationContinuum := true, exitPlanAndEfforts := true, grievanceProcessEstablishedAndDisclosed := true, grievanceTimingCompliant := true, reinstatementRightProvided := true, noticeContentComplete := true, advisedOfGrievanceRight := true } == false)

-- no exit plan (P13): paragraph (4) requirement
#guard (notNewTenancy { housingFirst := true, terminationRulesDocumented := true, terminationPolicyDisclosed := true, otherReasonsApprovedAndShared := true, disabilityLawCompliant := true, noticeProceduresEstablishedAndDisclosed := true, escalationContinuum := true, exitPlanAndEfforts := false, grievanceProcessEstablishedAndDisclosed := true, grievanceTimingCompliant := true, reinstatementRightProvided := true, noticeContentComplete := true, advisedOfGrievanceRight := true } == false)

-- no grievance process (P18): paragraph (5) requirement
#guard (notNewTenancy { housingFirst := true, terminationRulesDocumented := true, terminationPolicyDisclosed := true, otherReasonsApprovedAndShared := true, disabilityLawCompliant := true, noticeProceduresEstablishedAndDisclosed := true, escalationContinuum := true, exitPlanAndEfforts := true, grievanceProcessEstablishedAndDisclosed := false, grievanceTimingCompliant := true, reinstatementRightProvided := true, noticeContentComplete := true, advisedOfGrievanceRight := true } == false)

-- grievance timing not compliant (P20 P21): paragraph (5)(B) requirement
#guard (notNewTenancy { housingFirst := true, terminationRulesDocumented := true, terminationPolicyDisclosed := true, otherReasonsApprovedAndShared := true, disabilityLawCompliant := true, noticeProceduresEstablishedAndDisclosed := true, escalationContinuum := true, exitPlanAndEfforts := true, grievanceProcessEstablishedAndDisclosed := true, grievanceTimingCompliant := false, reinstatementRightProvided := true, noticeContentComplete := true, advisedOfGrievanceRight := true } == false)

-- no reinstatement right (P22 P23): paragraph (5)(C) requirement
#guard (notNewTenancy { housingFirst := true, terminationRulesDocumented := true, terminationPolicyDisclosed := true, otherReasonsApprovedAndShared := true, disabilityLawCompliant := true, noticeProceduresEstablishedAndDisclosed := true, escalationContinuum := true, exitPlanAndEfforts := true, grievanceProcessEstablishedAndDisclosed := true, grievanceTimingCompliant := true, reinstatementRightProvided := false, noticeContentComplete := true, advisedOfGrievanceRight := true } == false)

-- ordinary termination notice (P10): at least 30 days
#guard (requiredNoticeDays {} == 30)

-- direct threat, advised of grievance (P10): immediate removal permitted
#guard (requiredNoticeDays { directThreat := true, advisedOfGrievanceRight := true } == 0)

-- self-exited (P07): exempt from 30-day notice
#guard (requiredNoticeDays { selfExited := true } == 0)

-- self-exited and direct threat (P07 P10): either exception gives 0
#guard (requiredNoticeDays { selfExited := true, directThreat := true, advisedOfGrievanceRight := true } == 0)

end CaliforniaLaw.CIV.S1954_09
