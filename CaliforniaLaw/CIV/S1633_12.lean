/-!
# Civil Code § 1633.12

Status: **passed**

## The law

Stats. 1999, Ch. 428, Sec. 1 (SB 820, 1999-00 session). In force from 2000-01-01.

**P01** (a) If a law requires that a record be retained, the requirement is satisfied by retaining an electronic record of the information in the record, if the electronic record reflects accurately the information set forth in the record at the time it was first generated in its final form as an electronic record or otherwise, and the electronic record remains accessible for later reference.

**P02** (b) A requirement to retain a record in accordance with subdivision (a) does not apply to
any information the sole purpose of which is to enable the record to be sent, communicated, or received.

**P03** (c) A person may satisfy subdivision (a) by using the services of another person if the requirements of subdivision (a) are satisfied.

**P04** (d) If a law requires a record to be retained in its original form, or provides consequences if the record is not retained in its original form, that law is satisfied by an electronic record retained in accordance with subdivision (a).

**P05** (e) If a law requires retention of a check, that requirement is satisfied by retention of an electronic record of the information on the front and back of the check in accordance with subdivision (a).

**P06** (f) A record retained as an electronic record in accordance with subdivision (a)
satisfies a law requiring a person to retain a record for evidentiary, audit, or like purposes, unless a law enacted after the effective date of this title specifically prohibits the use of an electronic record for a specified purpose.

**P07** (g) This section does not preclude a governmental agency from specifying additional requirements for the retention of a record subject to the agency’s jurisdiction.
-/

/-!
## Choices made where the text is open

- If no law requires retention, is the requirement "satisfied"? The rule says true (nothing to satisfy).
- Does a later law's prohibition (P06) matter only when retention is for evidentiary/audit purposes? The rule says yes; the header text for the function could be read as making any prohibition fatal.
- Does "accurate" already exclude the transmission-only information (P02)? The rule assumes it does, and treats other dropped information as a failure.
- "A law enacted after the effective date of this title" — the header gives only a Bool, so the date check is left to whoever sets laterLawProhibits.
- Does the agency's power to add requirements (P07) make unmet requirements defeat satisfaction? The rule says yes.
- Does a check also need the (a) conditions (accurate, accessible) in addition to front and back capture? The rule says yes.
- A later law prohibiting electronic records when the retention is not for evidentiary/audit or like purposes: P06's "unless" clause is tied to that subdivision, so its effect elsewhere is not fixed.
- No law requires retention (`retentionRequired := false`): the section speaks only to laws that require retention, so what "satisfied" means then is not fixed.
-/

/-!
## Points a checker marked as unclear or missing

- P07 says only that the section 'does not preclude' an agency from adding requirements. The code makes unmet agency requirements defeat satisfaction. That is a fair reading of the combined legal position, though this section does not itself say so.
- the code applies the later-law prohibition only when the retention is for evidentiary/audit purposes, which follows the placement of the 'unless' in (f).
- a prohibition from a law enacted before the title's effective date cannot be expressed. The flag only captures later laws, which is the only kind the text gives effect to.
-/

namespace CaliforniaLaw.CIV.S1633_12

/-- Facts about a legal record-retention requirement and an electronic record kept to meet it. -/
structure Case where
  /-- True if a law requires the record be retained (P01). -/
  retentionRequired : Bool := true
  /-- True if the electronic record accurately reflects the information in the record at the time it was first generated in its final form (as an electronic record or otherwise) (P01). -/
  accurate : Bool := false
  /-- True if the electronic record remains accessible for later reference (P01). -/
  accessible : Bool := false
  /-- True if some information is not retained, and its sole purpose is to enable the record to be sent, communicated or received (P02). -/
  droppedInfoOnlyForTransmission : Bool := false
  /-- True if some information is not retained that has any other purpose (P02). -/
  droppedOtherInfo : Bool := false
  /-- True if the electronic record is kept by using another person's services (P03). -/
  keptByThirdParty : Bool := false
  /-- True if the law requires the record in its original form or attaches consequences to not keeping the original (P04). -/
  originalFormRequired : Bool := false
  /-- True if the record required is a check (P05). -/
  recordIsCheck : Bool := false
  /-- True if the electronic record captures the information on both the front and back of the check (P05). -/
  checkFrontAndBackCaptured : Bool := false
  /-- True if the retention is required for evidentiary, audit, or like purposes (P06). -/
  evidentiaryOrAuditPurpose : Bool := false
  /-- True if a law enacted after the effective date of this title specifically prohibits electronic records for that specified purpose (P06). -/
  laterLawProhibits : Bool := false
  /-- True if a governmental agency with jurisdiction over the record specifies additional retention requirements (P07). -/
  agencyAdditionalRequirements : Bool := false
  /-- True if those additional agency requirements are met (P07). -/
  agencyRequirementsMet : Bool := false
  deriving DecidableEq, Repr

/-- Whether the retention requirement (including original-form, check, and evidentiary/audit variants) is satisfied by the electronic record (P01-P07).
    False if the electronic record fails subdivision (a), a later law prohibits it for the purpose, or agency additional requirements are unmet. -/
-- (a) "the requirement is satisfied by retaining an electronic record ... if the electronic record
--  reflects accurately the information ... and the electronic record remains accessible"
-- (b) "does not apply to any information the sole purpose of which is to enable the record to be
--  sent, communicated, or received." (so droppedInfoOnlyForTransmission does not matter;
--  `accurate` is read as covering the rest of the information; other dropped information fails)
-- (c) using another person's services is fine if (a) is met (keptByThirdParty has no effect).
-- (d) original form requirement "is satisfied by an electronic record retained in accordance with (a)".
-- (e) check: "an electronic record of the information on the front and back of the check".
-- (f) satisfies evidentiary/audit laws "unless a law enacted after the effective date of this title
--  specifically prohibits the use of an electronic record for a specified purpose." The
--  prohibition is read as mattering only when the retention is for that evidentiary/audit purpose.
-- (g) "does not preclude a governmental agency from specifying additional requirements".
-- If no law requires retention, there is nothing to satisfy: read as true.
def retentionSatisfied (c : Case) : Bool :=
  if !c.retentionRequired then true
  else
    c.accurate && c.accessible && !c.droppedOtherInfo
      && (!c.recordIsCheck || c.checkFrontAndBackCaptured)
      && !(c.evidentiaryOrAuditPurpose && c.laterLawProhibits)
      && (!c.agencyAdditionalRequirements || c.agencyRequirementsMet)

def goodCase : Case := { accurate := true, accessible := true }

#guard retentionSatisfied goodCase == true
#guard retentionSatisfied {} == false
#guard retentionSatisfied { goodCase with accurate := false } == false
#guard retentionSatisfied { goodCase with accessible := false } == false
#guard retentionSatisfied { goodCase with droppedInfoOnlyForTransmission := true } == true
#guard retentionSatisfied { goodCase with droppedOtherInfo := true } == false
#guard retentionSatisfied { goodCase with keptByThirdParty := true } == true
#guard retentionSatisfied { goodCase with originalFormRequired := true } == true
#guard retentionSatisfied { goodCase with recordIsCheck := true } == false
#guard retentionSatisfied { goodCase with recordIsCheck := true, checkFrontAndBackCaptured := true } == true
#guard retentionSatisfied { goodCase with evidentiaryOrAuditPurpose := true } == true
#guard retentionSatisfied { goodCase with evidentiaryOrAuditPurpose := true, laterLawProhibits := true } == false
#guard retentionSatisfied { goodCase with laterLawProhibits := true } == true
#guard retentionSatisfied { goodCase with agencyAdditionalRequirements := true } == false
#guard retentionSatisfied { goodCase with agencyAdditionalRequirements := true, agencyRequirementsMet := true } == true
#guard retentionSatisfied { retentionRequired := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- accurate and accessible (P01): subdivision (a) met
#guard (retentionSatisfied {accurate := true, accessible := true} == true)

-- not accurate (P01): must reflect information accurately
#guard (retentionSatisfied {accessible := true} == false)

-- not accessible (P01): must remain accessible
#guard (retentionSatisfied {accurate := true} == false)

-- dropped transmission-only info (P01 P02): need not retain information solely for sending
#guard (retentionSatisfied {accurate := true, accessible := true, droppedInfoOnlyForTransmission := true} == true)

-- dropped other info (P01 P02): information in the record must be retained
#guard (retentionSatisfied {accurate := true, accessible := true, droppedOtherInfo := true} == false)

-- third party keeps it, (a) met (P03): may use another person's services
#guard (retentionSatisfied {accurate := true, accessible := true, keptByThirdParty := true} == true)

-- third party, not accessible (P03): (a) requirements still must be met
#guard (retentionSatisfied {accurate := true, keptByThirdParty := true} == false)

-- original form required, (a) met (P04): original-form law satisfied by electronic record
#guard (retentionSatisfied {accurate := true, accessible := true, originalFormRequired := true} == true)

-- original form required, inaccurate (P04): must be retained in accordance with (a)
#guard (retentionSatisfied {accessible := true, originalFormRequired := true} == false)

-- check front and back (P05): front and back captured
#guard (retentionSatisfied {accurate := true, accessible := true, recordIsCheck := true, checkFrontAndBackCaptured := true} == true)

-- check without both sides (P05): requires front and back
#guard (retentionSatisfied {accurate := true, accessible := true, recordIsCheck := true} == false)

-- check both sides, not accessible (P05): must still meet (a)
#guard (retentionSatisfied {accurate := true, recordIsCheck := true, checkFrontAndBackCaptured := true} == false)

-- evidentiary purpose (P06): satisfies evidentiary/audit law
#guard (retentionSatisfied {accurate := true, accessible := true, evidentiaryOrAuditPurpose := true} == true)

-- evidentiary, later law prohibits (P06): unless later law specifically prohibits
#guard (retentionSatisfied {accurate := true, accessible := true, evidentiaryOrAuditPurpose := true, laterLawProhibits := true} == false)

-- agency extra requirements unmet (P07): agency may specify additional requirements
#guard (retentionSatisfied {accurate := true, accessible := true, agencyAdditionalRequirements := true} == false)

-- agency extra requirements met (P07): all requirements met
#guard (retentionSatisfied {accurate := true, accessible := true, agencyAdditionalRequirements := true, agencyRequirementsMet := true} == true)

-- third party check original form (P03 P04 P05): all combined conditions met
#guard (retentionSatisfied {accurate := true, accessible := true, keptByThirdParty := true, originalFormRequired := true, recordIsCheck := true, checkFrontAndBackCaptured := true} == true)

end CaliforniaLaw.CIV.S1633_12
