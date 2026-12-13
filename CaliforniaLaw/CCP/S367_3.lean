/-!
# Code of Civil Procedure § 367.3

Status: **passed**

## The law

Stats. 2019, Ch. 439, Sec. 1 (AB 800, 2019-20 session). In force from 2020-01-01.

**P01** (a) For purposes of this section, the following definitions apply:

**P02** (1) “Identifying characteristics” means the name or any part thereof, address or any part thereof, city or unincorporated area of residence, age, marital status, relationship to other parties, and race or ethnic background, telephone number, email address, social media profiles, online identifiers, contact information, or any other information, including images of the protected person, from which the protected person’s identity can be discerned.

**P03** (2) “Online identifiers” means any personally identifying information or signifiers that would tie an individual to a particular electronic service, device, or internet
application, website, or platform account, including, access names, access codes, account names, aliases, avatars, credentials, gamer tags, display names, handles, login names, member names, online identities, pseudonyms, screen names, user accounts, user identifications, usernames, Uniform Resource Locators (URLs), domain names, Internet Protocol (IP) addresses, and media access control (MAC) addresses.

**P04** (3) “Protected person” means a person who is an active participant in the address confidentiality program created pursuant to Chapter 3.1 (commencing with Section 6205) of Division 7 of Title 1 of the Government Code.

**P05** (b) (1) A protected person who is a party in a civil proceeding may proceed using a pseudonym, either John Doe, Jane Doe, or Doe, for the true name of the protected person and may exclude or redact from all pleadings and
documents filed in the action other identifying characteristics of the protected person.

**P06** A protected person who proceeds using a pseudonym as provided in this section shall file with the court and serve upon all other parties to the proceeding a confidential information form for this purpose that includes the protected person’s name and other identifying characteristics being excluded or redacted.

**P07** The court shall keep the confidential information form confidential.

**P08** (2) In cases where a protected person proceeds using a pseudonym under this section, the following provisions shall apply, subject to sanction for an intentional violation:

**P09** (A) Except as provided in subparagraph (B), all parties and their agents and attorneys shall use the pseudonym in all pleadings, discovery requests or discovery motion documents, and other documents filed or served in the action, and at hearings,
trial, and other court proceedings that are open to the public.

**P10** (B) A party seeking discovery in which the true name of the protected person and identifying information must be divulged for the purposes of fair and reasonable discovery, may use the true name of the protected person and identifying information for purposes of that discovery.

**P11** The discovery request and all information collected through the discovery process shall not be made public and, if filed in court, shall be subject to subparagraph (C).

**P12** (C) (i) A party filing a pleading, discovery document, or other document in the action shall exclude or redact any identifying characteristics of the protected person from the pleading, discovery document, or other document, except for a confidential information form filed pursuant to this subdivision.

**P13** (ii) A party excluding or redacting identifying characteristics shall file with the court and serve upon all other parties a confidential information form that includes the protected person’s name and other identifying characteristics being excluded or redacted.

**P14** The court shall keep the confidential information form confidential.

**P15** (D) Following final disposition of the proceedings a party in possession of any pleading, discovery document, or other document containing confidential information of the protected person obtained in the course of the action shall treat the documents as a nonpublic consumer record in accordance with Section 1798.81 of the Civil Code, subject to penalty for violations of that section.

**P16** (E) If the protected person is a minor dependent or minor ward of the state, the minor’s parent, guardian, or attorney shall inform the minor’s social worker or probation officer of the minor’s participation in the action.

**P17** The social worker or probation officer shall keep this information confidential.

**P18** (3) The responsibility to exclude or redact identifying characteristics of the protected person from documents filed with the court rests solely with the parties and their attorneys.

**P19** This section does not require the court to review pleadings or other papers for compliance.

**P20** (4) The court, on motion of the protected person, may order a record or part of a record to be filed under seal in accordance with Rules 2.550 and 2.551 of the California Rules of Court, as those rules may be amended.

**P21** (c) In an action filed under this section, the plaintiff shall state in the caption of the complaint “ACTION BASED ON CODE OF CIVIL PROCEDURE SECTION 367.3.”

**P22** (d) This section does not alter or negate any rights, obligations, or immunities of an interactive service provider under Section 230 of Title 47 of the United States Code.

**P23** This section does not limit or preclude a plaintiff from securing or recovering any other available remedy.

**P24** (e) The Judicial Council shall coordinate with the Secretary of State to adopt or revise as appropriate rules and forms to implement this section, on or before January 1, 2021.

**P25** (f) The provisions of this section are severable.

**P26** If any provision of this section or its application is held invalid, that invalidity shall not
affect other provisions or applications that can be given effect without the invalid provision or application.
-/

/-!
## Choices made where the text is open

- Is an action "filed under this section" (P21) only when the protected plaintiff actually proceeds under a pseudonym? I read it that way.
- Whether the pseudonym rule (P08-P09) or the caption rule (P21) applies when proceedsUnderPseudonym is true but the person is not an active ACP participant or not a party.
-/

/-!
## Points a checker marked as unclear or missing

- P21 says 'action filed under this section' without defining it. The code reads it as a protected plaintiff proceeding under a pseudonym. That is a fair reading.
- The duties to redact identifying characteristics and file confidential forms (P06, P12-P13), post-disposition handling (P15), minor notification (P16-P17), sealing (P20) and the sanction standard (P08) are not modelled. They do not affect the three functions that are modelled.
-/

namespace CaliforniaLaw.CCP.S367_3

/-- Where a document or statement is used, for the pseudonym rule (P09, P10). -/
inductive Setting where
  /-- A pleading, discovery request or discovery motion document, or other document filed or served in the action, or a hearing, trial or other court proceeding open to the public (P09). -/
  | publicFilingOrProceeding
  /-- Discovery by a party who seeks discovery in which the protected person's true name and identifying information must be divulged for fair and reasonable discovery (P10). -/
  | discoveryNeedingTrueName
  /-- Any other setting. -/
  | other
  deriving DecidableEq, Repr

/-- One civil proceeding involving a possible protected person (CCP 367.3). -/
structure Case where
  /-- The person is an active participant in the address confidentiality program under Gov. Code Chapter 3.1 (commencing Section 6205) of Division 7 of Title 1, i.e. a "protected person" (P04). -/
  activeAcpParticipant : Bool := false
  /-- The person is a party (plaintiff or defendant) in a civil proceeding (P05). -/
  isPartyToCivilProceeding : Bool := false
  /-- The protected person has chosen to proceed under a pseudonym (John Doe, Jane Doe, or Doe) (P05). -/
  proceedsUnderPseudonym : Bool := false
  /-- The protected person (or the person filing) is the plaintiff who filed the complaint (P21). -/
  isPlaintiff : Bool := false
  /-- Where the use of the name occurs (P09, P10). -/
  setting : Setting := Setting.other
  deriving DecidableEq, Repr

/-- True if the person may proceed under a pseudonym and may exclude or redact other identifying characteristics from filed documents: an active address confidentiality program participant who is a party in a civil proceeding (P04, P05). Does NOT cover sealing orders, which need a court order on motion (P20). -/
/-
"'Protected person' means a person who is an active participant in the address confidentiality
program ..." and "A protected person who is a party in a civil proceeding may proceed using a
pseudonym ..."
-/
def mayUsePseudonym (c : Case) : Bool :=
  c.activeAcpParticipant && c.isPartyToCivilProceeding

/-- True if, in the given setting, all parties, agents and attorneys must use the pseudonym instead of the true name: the protected person proceeds under a pseudonym and the setting is a public filing or proceeding (P09). False for discovery needing the true name (P10) and for other settings. Does NOT cover sanctions or redaction duties. -/
/-
"(A) Except as provided in subparagraph (B), all parties and their agents and attorneys shall use the
pseudonym in all pleadings, discovery requests or discovery motion documents, and other documents
filed or served in the action, and at hearings, trial, and other court proceedings that are open to
the public. (B) A party seeking discovery in which the true name ... must be divulged ... may use the
true name ..."
-/
def mustUsePseudonymInSetting (c : Case) : Bool :=
  mayUsePseudonym c && c.proceedsUnderPseudonym &&
  decide (c.setting = Setting.publicFilingOrProceeding)

/-- True if the plaintiff must state in the caption of the complaint "ACTION BASED ON CODE OF CIVIL PROCEDURE SECTION 367.3": an action filed under this section by a plaintiff who proceeds under a pseudonym (P21). -/
/-
"In an action filed under this section, the plaintiff shall state in the caption of the complaint
'ACTION BASED ON CODE OF CIVIL PROCEDURE SECTION 367.3.'"
Plainest reading: an action is "filed under this section" when a protected plaintiff proceeds under a
pseudonym.
-/
def captionStatementRequired (c : Case) : Bool :=
  c.isPlaintiff && mayUsePseudonym c && c.proceedsUnderPseudonym

def base : Case :=
  { activeAcpParticipant := true, isPartyToCivilProceeding := true,
    proceedsUnderPseudonym := true, isPlaintiff := true,
    setting := Setting.publicFilingOrProceeding }

#guard mayUsePseudonym base = true
#guard mayUsePseudonym { base with activeAcpParticipant := false } = false
#guard mayUsePseudonym { base with isPartyToCivilProceeding := false } = false
#guard mayUsePseudonym {} = false
#guard mustUsePseudonymInSetting base = true
#guard mustUsePseudonymInSetting { base with setting := Setting.discoveryNeedingTrueName } = false
#guard mustUsePseudonymInSetting { base with setting := Setting.other } = false
#guard mustUsePseudonymInSetting { base with proceedsUnderPseudonym := false } = false
#guard mustUsePseudonymInSetting { base with activeAcpParticipant := false } = false
#guard captionStatementRequired base = true
#guard captionStatementRequired { base with isPlaintiff := false } = false
#guard captionStatementRequired { base with proceedsUnderPseudonym := false } = false
#guard captionStatementRequired { base with activeAcpParticipant := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ACP party may use pseudonym (P04 P05): protected person who is party
#guard (mayUsePseudonym {activeAcpParticipant := true, isPartyToCivilProceeding := true} == true)

-- ACP but not a party (P05): must be a party
#guard (mayUsePseudonym {activeAcpParticipant := true, isPartyToCivilProceeding := false} == false)

-- party but not ACP (P04 P05): not protected person
#guard (mayUsePseudonym {activeAcpParticipant := false, isPartyToCivilProceeding := true} == false)

-- neither (P05): not protected, not party
#guard (mayUsePseudonym {} == false)

-- may use even before choosing (P05): permission independent of choice
#guard (mayUsePseudonym {activeAcpParticipant := true, isPartyToCivilProceeding := true, proceedsUnderPseudonym := false} == true)

-- public filing must use pseudonym (P08 P09): P09
#guard (mustUsePseudonymInSetting {activeAcpParticipant := true, isPartyToCivilProceeding := true, proceedsUnderPseudonym := true, setting := Setting.publicFilingOrProceeding} == true)

-- discovery needing true name (P10): exception (B)
#guard (mustUsePseudonymInSetting {activeAcpParticipant := true, isPartyToCivilProceeding := true, proceedsUnderPseudonym := true, setting := Setting.discoveryNeedingTrueName} == false)

-- other setting (P09): not a listed setting
#guard (mustUsePseudonymInSetting {activeAcpParticipant := true, isPartyToCivilProceeding := true, proceedsUnderPseudonym := true, setting := Setting.other} == false)

-- public filing but no pseudonym chosen (P08): applies only where protected person proceeds by pseudonym
#guard (mustUsePseudonymInSetting {activeAcpParticipant := true, isPartyToCivilProceeding := true, proceedsUnderPseudonym := false, setting := Setting.publicFilingOrProceeding} == false)

-- caption required (P21): plaintiff action under section
#guard (captionStatementRequired {activeAcpParticipant := true, isPartyToCivilProceeding := true, proceedsUnderPseudonym := true, isPlaintiff := true} == true)

-- caption: pseudonym defendant (P21): duty is on plaintiff filing
#guard (captionStatementRequired {activeAcpParticipant := true, isPartyToCivilProceeding := true, proceedsUnderPseudonym := true, isPlaintiff := false} == false)

-- caption: plaintiff not using pseudonym (P21): not filed under this section
#guard (captionStatementRequired {activeAcpParticipant := true, isPartyToCivilProceeding := true, proceedsUnderPseudonym := false, isPlaintiff := true} == false)

-- caption: nothing (P21): no action under section
#guard (captionStatementRequired {} == false)

end CaliforniaLaw.CCP.S367_3
