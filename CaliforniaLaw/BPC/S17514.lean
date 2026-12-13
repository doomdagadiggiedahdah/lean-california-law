/-!
# Business and Professions Code § 17514

Status: **passed**

## The law

Stats. 2008, Ch. 738, Sec. 1 (AB 2059, 2007-08 session). In force from 2009-01-01.

**P01** (a) A person who sends a solicitation by mail that solicits a recipient to consent to receive information via telephone, where that recipient’s telephone number is not listed on the national “do not call” registry established and maintained by the Federal Trade Commission, as described in Section 310.4(b)(1)(iii)(B) of Title 16 of the Code of Federal Regulations, shall include in the solicitation a clear and conspicuous disclosure of the following information:

**P02** (1) Identification of
the name of the sender of the mailing and of the entity that is requesting permission to call.

**P03** (2) The telephone number to which calls are to be placed.

**P04** (3) Notice that the recipient may be contacted by a telephone solicitor.

**P05** (b) A violation of this section shall not be a crime, notwithstanding Section 17534.

**P06** However, all available civil remedies that are applicable to a violation of this section may be employed.
-/

/-!
## Choices made where the text is open

- Does "clear and conspicuous" apply to every item or only to the disclosure as a whole? I used one flag for the whole disclosure.
- Must the named entity in item (1) be separate from the sender? I treated sender and calling entity as two required items, as the header does.
- What civil remedies apply under P06 and who may bring them? Not modelled; the header has no field for it.
- Section 17534 is referred to in P05 but is not in the text provided, so it was not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P02 is counted as two required items (sender name and calling-entity name), giving 4 items in total. That is a fair reading of 'the name of the sender ... and of the entity'.
- 'clear and conspicuous' is one flag for the whole disclosure, not one per item. That is a fair reading.
-/

namespace CaliforniaLaw.BPC.S17514

/-- Facts about a mailed solicitation for consent to telephone contact. -/
structure Case where
  /-- The solicitation was sent by mail (P01). -/
  sentByMail : Bool := false
  /-- It solicits the recipient to consent to receive information via telephone (P01). -/
  solicitsPhoneConsent : Bool := false
  /-- The recipient's telephone number is listed on the FTC national do-not-call registry (P01). -/
  numberOnDoNotCallRegistry : Bool := false
  /-- The solicitation includes a clear and conspicuous disclosure (P01). -/
  disclosureClearAndConspicuous : Bool := false
  /-- It identifies the name of the sender of the mailing (P02). -/
  namesSender : Bool := false
  /-- It identifies the entity requesting permission to call (P02). -/
  namesCallingEntity : Bool := false
  /-- It gives the telephone number to which calls are to be placed (P03). -/
  givesPhoneNumber : Bool := false
  /-- It gives notice that the recipient may be contacted by a telephone solicitor (P04). -/
  givesSolicitorNotice : Bool := false
  deriving DecidableEq, Repr

-- "(a) A person who sends a solicitation by mail that solicits a recipient to consent to
-- receive information via telephone, where that recipient's telephone number is not listed
-- on the national "do not call" registry ..."
def sectionApplies (c : Case) : Bool :=
  c.sentByMail && c.solicitsPhoneConsent && !c.numberOnDoNotCallRegistry

/-- Number of disclosure items the mailing must contain: 0 if the section does not apply, otherwise 4 (sender name, calling entity, phone number, solicitor notice; P02-P04). Does not say whether they were included. -/
-- "(1) Identification of the name of the sender of the mailing and of the entity that is
-- requesting permission to call. (2) The telephone number to which calls are to be placed.
-- (3) Notice that the recipient may be contacted by a telephone solicitor."
-- Reading: item (1) counts as two items (sender and calling entity), so 4 in total.
def requiredDisclosureCount (c : Case) : Nat :=
  if sectionApplies c then 4 else 0

/-- 1 if the sender violated this section (section applies and any required item or the clear-and-conspicuous presentation is missing), else 0. A violation is never a crime (P05); civil remedies remain (P06). -/
-- "shall include in the solicitation a clear and conspicuous disclosure of the following
-- information" -- "(b) A violation of this section shall not be a crime".
-- Reading: clear-and-conspicuous is one flag covering the whole disclosure.
def isViolation (c : Case) : Nat :=
  if sectionApplies c &&
     !(c.disclosureClearAndConspicuous && c.namesSender && c.namesCallingEntity
       && c.givesPhoneNumber && c.givesSolicitorNotice) then 1 else 0

def testFull : Case :=
  { sentByMail := true, solicitsPhoneConsent := true, disclosureClearAndConspicuous := true,
    namesSender := true, namesCallingEntity := true, givesPhoneNumber := true,
    givesSolicitorNotice := true }

#guard requiredDisclosureCount testFull = 4
#guard requiredDisclosureCount { testFull with numberOnDoNotCallRegistry := true } = 0
#guard requiredDisclosureCount { testFull with sentByMail := false } = 0
#guard requiredDisclosureCount { testFull with solicitsPhoneConsent := false } = 0
#guard isViolation testFull = 0
#guard isViolation { testFull with namesSender := false } = 1
#guard isViolation { testFull with namesCallingEntity := false } = 1
#guard isViolation { testFull with givesPhoneNumber := false } = 1
#guard isViolation { testFull with givesSolicitorNotice := false } = 1
#guard isViolation { testFull with disclosureClearAndConspicuous := false } = 1
#guard isViolation { testFull with numberOnDoNotCallRegistry := true, namesSender := false } = 0
#guard isViolation { testFull with sentByMail := false, namesSender := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- applies: count 4 (P01 P02 P03 P04): mailed solicitation, number not on registry
#guard (requiredDisclosureCount {sentByMail := true, solicitsPhoneConsent := true, numberOnDoNotCallRegistry := false} == 4)

-- on DNC registry: count 0 (P01): applies only where number not listed
#guard (requiredDisclosureCount {sentByMail := true, solicitsPhoneConsent := true, numberOnDoNotCallRegistry := true} == 0)

-- not by mail: count 0 (P01): must be sent by mail
#guard (requiredDisclosureCount {sentByMail := false, solicitsPhoneConsent := true} == 0)

-- not soliciting phone consent: count 0 (P01): must solicit phone consent
#guard (requiredDisclosureCount {sentByMail := true, solicitsPhoneConsent := false} == 0)

-- complete disclosure, no violation (P01 P02 P03 P04): all items, clear and conspicuous
#guard (isViolation {sentByMail := true, solicitsPhoneConsent := true, disclosureClearAndConspicuous := true, namesSender := true, namesCallingEntity := true, givesPhoneNumber := true, givesSolicitorNotice := true} == 0)

-- not clear and conspicuous (P01): must be clear and conspicuous
#guard (isViolation {sentByMail := true, solicitsPhoneConsent := true, disclosureClearAndConspicuous := false, namesSender := true, namesCallingEntity := true, givesPhoneNumber := true, givesSolicitorNotice := true} == 1)

-- missing sender name (P01 P02): (1) sender name
#guard (isViolation {sentByMail := true, solicitsPhoneConsent := true, disclosureClearAndConspicuous := true, namesSender := false, namesCallingEntity := true, givesPhoneNumber := true, givesSolicitorNotice := true} == 1)

-- missing calling entity (P01 P02): (1) requesting entity
#guard (isViolation {sentByMail := true, solicitsPhoneConsent := true, disclosureClearAndConspicuous := true, namesSender := true, namesCallingEntity := false, givesPhoneNumber := true, givesSolicitorNotice := true} == 1)

-- missing phone number (P01 P03): (2)
#guard (isViolation {sentByMail := true, solicitsPhoneConsent := true, disclosureClearAndConspicuous := true, namesSender := true, namesCallingEntity := true, givesPhoneNumber := false, givesSolicitorNotice := true} == 1)

-- missing solicitor notice (P01 P04): (3)
#guard (isViolation {sentByMail := true, solicitsPhoneConsent := true, disclosureClearAndConspicuous := true, namesSender := true, namesCallingEntity := true, givesPhoneNumber := true, givesSolicitorNotice := false} == 1)

-- nothing disclosed, number on registry (P01): section does not apply
#guard (isViolation {sentByMail := true, solicitsPhoneConsent := true, numberOnDoNotCallRegistry := true} == 0)

-- nothing disclosed, not by mail (P01): section does not apply
#guard (isViolation {sentByMail := false, solicitsPhoneConsent := true} == 0)

-- nothing disclosed, no phone consent solicited (P01): section does not apply
#guard (isViolation {sentByMail := true, solicitsPhoneConsent := false} == 0)

-- nothing disclosed, applies (P01 P02 P03 P04): all missing
#guard (isViolation {sentByMail := true, solicitsPhoneConsent := true} == 1)

end CaliforniaLaw.BPC.S17514
