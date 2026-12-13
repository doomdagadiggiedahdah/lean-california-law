/-!
# Commercial Code § 8403

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) A person who is an appropriate person to make an endorsement or originate an instruction may demand that the issuer not register transfer of a security by communicating to the issuer a notification that identifies the registered owner and the issue of which the security is a part and provides an address for communications directed to the person making the demand.

**P02** The demand is effective only if it is received by the issuer at a time and in a manner affording the issuer reasonable opportunity to act on it.

**P03** (b) If a certificated security in registered form is presented to an issuer with a request to register transfer or an instruction is presented to an issuer with a request to register transfer of an uncertificated security after a demand that the issuer not register transfer has become effective, the issuer shall promptly communicate to (A) the person who initiated the demand at the address provided in the demand and (B) the person who
presented the security for registration of transfer or initiated the instruction requesting registration of transfer a notification stating all of the following:

**P04** (1) The certificated security has been presented for registration of transfer or the instruction for registration of transfer of the uncertificated security has been received.

**P05** (2) A demand that the issuer not register transfer had previously been received.

**P06** (3) The issuer will withhold registration of transfer for a period of time stated in the notification in order to provide the person who initiated the demand an opportunity to obtain legal process or an indemnity bond.

**P07** (c) The period described in paragraph (3) of subdivision (b) may not exceed 30 days after the date of communication of the notification.

**P08** A shorter period may be specified by the issuer if it is not manifestly unreasonable.

**P09** (d) An issuer is
not liable to a person who initiated a demand that the issuer not register transfer for any loss the person suffers as a result of registration of a transfer pursuant to an effective endorsement or instruction if the person who initiated the demand does not, within the time stated in the issuer’s communication, either:

**P10** (1) Obtain an appropriate restraining order, injunction, or other process from a court of competent jurisdiction enjoining the issuer from registering the transfer.

**P11** (2) File with the issuer an indemnity bond, sufficient in the issuer’s judgment to protect the issuer and any transfer agent, registrar, or other agent of the issuer involved from any loss it or they may suffer by refusing to register the transfer.

**P12** (e) This section does not relieve an issuer from liability for registering transfer pursuant to an endorsement or instruction that was not effective.
-/

/-!
## Choices made where the text is open

- In (d), "does not ... either: (1) obtain ... or (2) file ..." could mean the demander did neither, or failed at least one. The rule reads it as neither: any court process or any bond within the time removes the issuer's protection.
- Does the issuer's non-liability also depend on having sent a proper (b) notification? (d) does not say so itself, but the header requires it and the rule follows the header.
- What counts as "manifestly unreasonable" and "sufficient in the issuer's judgment" is for a court or the issuer; taken from the header facts.
- Is a stated period of 0 days or a period shorter than 30 days allowed without the not-manifestly-unreasonable finding? The rule requires the finding for any period under 30.
- issuerNotLiable when the demand was never effective: P09 does not say the issuer is liable in that case.
- issuerNotLiable when notice went to the demander but not to the presenter: P09 refers only to the time stated in the communication.
- issuerNotLiable when no transfer was registered.
- A stated period of 0 days.
-/

/-!
## Points a checker marked as unclear or missing

- issuerNotLiable requires the notice to have been sent to the presenter (P03(B)). The wording of P09 only depends on the demander not acting within the time stated in the issuer's communication. Still, reading the safe harbor as assuming the issuer complied fully with (b) is a fair reading.
- issuerNotLiable requires periodAllowed. An issuer that stated a period over 30 days, or a shorter period that is manifestly unreasonable, loses the safe harbor. P09 refers only to 'the time stated'. Tying the safe harbor to compliance with (c) is a fair reading.
- the safe harbor requires demandEffective. P09 speaks of 'a person who initiated a demand', without saying the demand must be effective. Without an effective demand, though, P03 never comes into play, so no stated time exists. The code's choice is fair.
- 'Not liable' is false means only that the safe harbor does not apply. The section does not say the issuer IS liable in those cases, and the model cannot express that difference.
-/

namespace CaliforniaLaw.COM.S8403

/-- Facts about a demand that an issuer not register transfer of a security. -/
structure Case where
  /-- P01: the demander is an appropriate person to make an endorsement or originate an instruction. -/
  demanderAppropriate : Bool := true
  /-- P01: the notification identifies the registered owner and the issue of which the security is a part. -/
  identifiesOwnerAndIssue : Bool := true
  /-- P01: the notification gives an address for communications to the demander. -/
  givesAddress : Bool := true
  /-- P02: the issuer received it at a time and in a manner giving reasonable opportunity to act. -/
  receivedWithReasonableOpportunity : Bool := true
  /-- P03: after the demand became effective, the issuer was asked to register a transfer (security presented, or instruction presented) and promptly communicated a notification to the demander at the address given in the demand. -/
  noticeSentToDemander : Bool := false
  /-- P03: the issuer also promptly communicated the notification to the person who presented the security or initiated the instruction. -/
  noticeSentToPresenter : Bool := false
  /-- P04-P06: the notification stated all three items: the security or instruction was presented, a demand was previously received, and the issuer will withhold registration for a stated period. -/
  noticeStatedAllThreeItems : Bool := false
  /-- P06, P07-P08: the withholding period stated in that notification, in days after the date of communication of the notification; none if no period was stated. -/
  statedPeriodDays : Option Nat := none
  /-- P08: a stated period shorter than 30 days is not manifestly unreasonable. -/
  shorterPeriodNotManifestlyUnreasonable : Bool := true
  /-- P09: the issuer registered the transfer despite the demand. -/
  transferRegistered : Bool := false
  /-- P09, P12: the registered endorsement or instruction was effective. -/
  endorsementEffective : Bool := true
  /-- P10: within the time stated in the issuer's notification the demander obtained a restraining order, injunction or other court process. -/
  obtainedCourtProcess : Bool := false
  /-- P11: within the time stated in the issuer's notification the demander filed an indemnity bond sufficient in the issuer's judgment. -/
  filedBond : Bool := false
  deriving DecidableEq, Repr

/-- Whether the demand is effective (P01-P02): appropriate person, identifies owner and issue, gives address, received with reasonable opportunity. -/
/- (a) "A person who is an appropriate person ... may demand that the issuer not register transfer ... by
   communicating to the issuer a notification that identifies the registered owner and the issue ... and provides
   an address for communications ... The demand is effective only if it is received by the issuer at a time and in
   a manner affording the issuer reasonable opportunity to act on it." All four are required. -/
def demandEffective (c : Case) : Bool :=
  c.demanderAppropriate && c.identifiesOwnerAndIssue && c.givesAddress && c.receivedWithReasonableOpportunity

/-- Whether the issuer's stated withholding period is allowed (P07-P08): at most 30 days (a shorter one only if not manifestly unreasonable).
False if no period is stated. -/
/- (c) "The period ... may not exceed 30 days after the date of communication of the notification. A shorter period
   may be specified by the issuer if it is not manifestly unreasonable." Exactly 30 is allowed; under 30 needs
   the not-manifestly-unreasonable fact; over 30 is not allowed. -/
def periodAllowed (c : Case) : Bool :=
  match c.statedPeriodDays with
  | none => false
  | some d => decide (d = 30) || (decide (d < 30) && c.shorterPeriodNotManifestlyUnreasonable)

/-- Whether the issuer is not liable to the demander for loss from registering the transfer (P09-P12). True only when: the demand was effective; the issuer sent a proper notification (to the demander and the presenter, with all three statements); the stated period is allowed; the transfer was registered on an effective endorsement/instruction; and the demander neither obtained court process nor filed a bond within the stated time.
Does NOT cover liability for registering on an ineffective endorsement. -/
/- (b) the issuer "shall promptly communicate to (A) the person who initiated the demand ... and (B) the person who
   presented the security ... a notification stating all of the following" three items.
   (d) "An issuer is not liable ... for any loss ... as a result of registration of a transfer pursuant to an
   effective endorsement or instruction if the person who initiated the demand does not, within the time stated in
   the issuer's communication, either: (1) Obtain an appropriate restraining order ... (2) File with the issuer an
   indemnity bond". Reading: "does not ... either" means does neither. The bond is taken as sufficient in the
   issuer's judgment as the header states. (e) liability for ineffective endorsements is not relieved. -/
def issuerNotLiable (c : Case) : Bool :=
  demandEffective c
    && c.noticeSentToDemander && c.noticeSentToPresenter && c.noticeStatedAllThreeItems
    && periodAllowed c
    && c.transferRegistered && c.endorsementEffective
    && !c.obtainedCourtProcess && !c.filedBond

def goodCase : Case :=
  { noticeSentToDemander := true, noticeSentToPresenter := true, noticeStatedAllThreeItems := true,
    statedPeriodDays := some 30, transferRegistered := true }

#guard demandEffective {} = true
#guard demandEffective { demanderAppropriate := false } = false
#guard demandEffective { identifiesOwnerAndIssue := false } = false
#guard demandEffective { givesAddress := false } = false
#guard demandEffective { receivedWithReasonableOpportunity := false } = false
#guard periodAllowed { statedPeriodDays := some 30 } = true
#guard periodAllowed { statedPeriodDays := some 31 } = false
#guard periodAllowed { statedPeriodDays := some 29 } = true
#guard periodAllowed { statedPeriodDays := some 29, shorterPeriodNotManifestlyUnreasonable := false } = false
#guard periodAllowed { statedPeriodDays := some 30, shorterPeriodNotManifestlyUnreasonable := false } = true
#guard periodAllowed { statedPeriodDays := none } = false
#guard issuerNotLiable goodCase = true
#guard issuerNotLiable { goodCase with statedPeriodDays := some 31 } = false
#guard issuerNotLiable { goodCase with obtainedCourtProcess := true } = false
#guard issuerNotLiable { goodCase with filedBond := true } = false
#guard issuerNotLiable { goodCase with endorsementEffective := false } = false
#guard issuerNotLiable { goodCase with transferRegistered := false } = false
#guard issuerNotLiable { goodCase with noticeSentToPresenter := false } = false
#guard issuerNotLiable { goodCase with noticeSentToDemander := false } = false
#guard issuerNotLiable { goodCase with noticeStatedAllThreeItems := false } = false
#guard issuerNotLiable { goodCase with demanderAppropriate := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- demand with all elements (P01 P02): appropriate person, identifies, address, timely receipt
#guard (demandEffective {} == true)

-- demander not appropriate person (P01): must be appropriate person
#guard (demandEffective {demanderAppropriate := false} == false)

-- no owner/issue identification (P01): notification must identify owner and issue
#guard (demandEffective {identifiesOwnerAndIssue := false} == false)

-- no address (P01): must provide address
#guard (demandEffective {givesAddress := false} == false)

-- received too late (P02): effective only with reasonable opportunity to act
#guard (demandEffective {receivedWithReasonableOpportunity := false} == false)

-- period exactly 30 days (P07): may not exceed 30
#guard (periodAllowed {statedPeriodDays := some 30} == true)

-- period 31 days (P07): exceeds 30
#guard (periodAllowed {statedPeriodDays := some 31} == false)

-- period 29 days, reasonable (P08): shorter not manifestly unreasonable
#guard (periodAllowed {statedPeriodDays := some 29} == true)

-- period 29 days, manifestly unreasonable (P08): shorter period only if not manifestly unreasonable
#guard (periodAllowed {statedPeriodDays := some 29, shorterPeriodNotManifestlyUnreasonable := false} == false)

-- period 30 days, flag false (P07 P08): 30 is not a shorter period
#guard (periodAllowed {statedPeriodDays := some 30, shorterPeriodNotManifestlyUnreasonable := false} == true)

-- no period stated (P06 P07): notification must state a period
#guard (periodAllowed {statedPeriodDays := (none : Option Nat)} == false)

-- full safe harbor (P03 P09): demander did neither act within stated time
#guard (issuerNotLiable {noticeSentToDemander := true, noticeSentToPresenter := true, noticeStatedAllThreeItems := true, statedPeriodDays := some 30, transferRegistered := true} == true)

-- demander obtained court process (P09 P10): demander obtained injunction
#guard (issuerNotLiable {noticeSentToDemander := true, noticeSentToPresenter := true, noticeStatedAllThreeItems := true, statedPeriodDays := some 30, transferRegistered := true, obtainedCourtProcess := true} == false)

-- demander filed bond (P09 P11): demander filed indemnity bond
#guard (issuerNotLiable {noticeSentToDemander := true, noticeSentToPresenter := true, noticeStatedAllThreeItems := true, statedPeriodDays := some 30, transferRegistered := true, filedBond := true} == false)

-- ineffective endorsement (P09 P12): safe harbor only for effective endorsement; not relieved otherwise
#guard (issuerNotLiable {noticeSentToDemander := true, noticeSentToPresenter := true, noticeStatedAllThreeItems := true, statedPeriodDays := some 30, transferRegistered := true, endorsementEffective := false} == false)

-- period 31 days stated (P07 P09): period may not exceed 30 days
#guard (issuerNotLiable {noticeSentToDemander := true, noticeSentToPresenter := true, noticeStatedAllThreeItems := true, statedPeriodDays := some 31, transferRegistered := true} == false)

-- no notice to demander (P03 P09): no time stated in communication to demander
#guard (issuerNotLiable {noticeSentToDemander := false, noticeSentToPresenter := true, noticeStatedAllThreeItems := true, statedPeriodDays := some 30, transferRegistered := true} == false)

-- notice missing items (P04 P05 P06 P09): notification must state all three items
#guard (issuerNotLiable {noticeSentToDemander := true, noticeSentToPresenter := true, noticeStatedAllThreeItems := false, statedPeriodDays := some 30, transferRegistered := true} == false)

end CaliforniaLaw.COM.S8403
