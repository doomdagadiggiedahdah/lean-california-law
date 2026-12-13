/-!
# Business and Professions Code § 17538.43

Status: **passed**

## The law

Stats. 2005, Ch. 667, Sec. 1 (SB 833, 2005-06 session). In force from 2006-01-01.

**P01** (a) As used in this section, the following terms have the following meanings:

**P02** (1) “Telephone facsimile machine” means equipment that has the capacity to do either or both of the following:

**P03** (A) Transcribe text or images, or both, from paper into an electronic signal and to transmit that signal over a regular telephone line.

**P04** (B) Transcribe text or
images, or both, from an electronic signal received over a regular telephone line onto paper.

**P05** (2) “Unsolicited advertisement” means any material advertising the commercial availability or quality of any property, goods, or services that is transmitted to any person or entity without that person’s or entity’s prior express invitation or permission.

**P06** Prior express invitation or permission may be obtained for a specific or unlimited number of advertisements and may be obtained for a specific or unlimited period of time.

**P07** (b) (1) It is unlawful for a person or entity, if either the person or entity or the recipient is located within California, to use any telephone facsimile machine, computer, or other device to send, or cause another person or entity to use such a device to send, an unsolicited advertisement to a telephone facsimile machine.

**P08** (2) In addition to any other remedy provided by law, including a remedy provided by the Telephone Consumer Act (47 U.S.C.

**P09** Sec. 227 and following), a person or entity may bring an action for a violation of this subdivision seeking the following relief:

**P10** (A) Injunctive relief against further violations.

**P11** (B) Actual damages or statutory damages of five hundred dollars ($500) per violation, whichever amount is greater.

**P12** (C) Both injunctive relief and damages as set forth in subparagraphs (A) and (B).

**P13** If the court finds that the defendant willfully or knowingly violated this subdivision, the court may, in its discretion, increase the amount of the award to an amount equal to not more than three times the amount otherwise
available under subparagraph (B).

**P14** (c) It is unlawful for a person or entity, if either the person or entity or the recipient is located in California, to do either of the following:

**P15** (1) Initiate any communication using a telephone facsimile machine that does not clearly mark, in a margin at the top or bottom of each transmitted page or on the first page of each transmission, the date and time sent, an identification of the business, other entity, or individual sending the message, and the telephone number of the sending machine or of the business, other entity, or individual.

**P16** (2) Use a computer or other electronic device to send any message via a telephone facsimile machine unless it is clearly marked, in a margin at the top or bottom of each transmitted page of the message or on the first page of the transmission,
the date and time it is sent and the identification of the business, other entity, or individual sending the message and the telephone number of the sending machine or of the business, other entity, or individual.

**P17** (d) This section shall not apply to a facsimile sent by or on behalf of a professional or trade association that is a tax-exempt nonprofit organization and in furtherance of the association’s tax-exempt purpose to a member of the association, provided that all of the following conditions are met:

**P18** (1) The member voluntarily provided the association the facsimile number to which the facsimile was sent.

**P19** (2) The facsimile is not primarily for the purpose of advertising the commercial availability or quality of any property, goods, or services of one or more third parties.

**P20** (3) The member who is sent the facsimile has not requested that the association stop sending facsimiles for the purpose of advertising the commercial availability or quality of any property, goods, or services of one or more third parties.
-/

/-!
## Choices made where the text is open

- "per violation" in the $500 statutory amount: the section does not say what one violation is (each fax, each page, each recipient). I use the header's violationCount.
- P11 compares actual damages with $500 times the number of violations, using the total of actual damages. Alternatively it could compare per violation. I used the total.
- (c) marking: "date and time", "identification" and "telephone number" are joined by "and". I treat a missing mark of any one kind as a violation.
- (c)(1) says "on the first page of each transmission" or "each transmitted page"; the header has a single marked yes/no for each mark, so page-by-page checks are not modelled.
- (d) exemption: I read "This section shall not apply" as covering both (b) and (c). Condition (2) and (3) are negative conditions (not primarily third-party advertising; no stop request). I also required "to a member", "tax-exempt association" and "in furtherance of purpose" as the lead-in states.
- Whether a prior permission that covers a specific number or period applies to this fax is a single header fact (priorPermissionCoversThis).
- P13: the increase is discretionary, so maxDamagesCents is only a ceiling.
- (b)(1) covers sending by "computer or other device"; the header has no separate field, so the sentToFaxMachine fact is used for "to a telephone facsimile machine".
- Whether the (d) association exemption from the marking rule depends on the fax's advertising content conditions (P19, P20) when the fax is not an advertisement at all.
- Damages when violationCount is 0 but a violation exists.
-/

/-!
## Points a checker marked as unclear or missing

- if violationCount is 0 for an existing violation, statutory damages become 0. That is an input oddity, not a misreading.
-/

namespace CaliforniaLaw.BPC.S17538_43

/-- Facts about a facsimile transmission (BPC 17538.43). -/
structure Case where
  /-- The sender (person or entity) is located in California (P07, P14). -/
  senderInCalifornia : Bool := false
  /-- The recipient is located in California (P07, P14). -/
  recipientInCalifornia : Bool := false
  /-- The message was sent to a telephone facsimile machine, i.e. equipment able to transcribe text or images between paper and an electronic signal over a regular telephone line (P02-P04, P07). -/
  sentToFaxMachine : Bool := true
  /-- The material advertises the commercial availability or quality of property, goods, or services (P05). -/
  isAdvertisement : Bool := false
  /-- The recipient gave prior express invitation or permission that covers this transmission (including its number and period) (P05, P06). -/
  priorPermissionCoversThis : Bool := false
  /-- Initiated a communication using a fax machine, or used a computer or other device to send a message via a fax machine (P15, P16). -/
  isFaxCommunication : Bool := true
  /-- Marked in a margin at top or bottom of each page, or on first page, with the date and time sent (P15, P16). -/
  markedDateTime : Bool := true
  /-- Marked likewise with the identification of the business, entity, or individual sending (P15, P16). -/
  markedSenderId : Bool := true
  /-- Marked likewise with the telephone number of the sending machine or of the sender (P15, P16). -/
  markedPhoneNumber : Bool := true
  /-- Sent by or on behalf of a professional or trade association that is a tax-exempt nonprofit (P17). -/
  fromTaxExemptAssociation : Bool := false
  /-- Sent in furtherance of the association's tax-exempt purpose (P17). -/
  inFurtheranceOfExemptPurpose : Bool := false
  /-- Sent to a member of the association (P17). -/
  toMember : Bool := false
  /-- The member voluntarily provided the fax number (P18). -/
  memberProvidedNumber : Bool := false
  /-- The fax is primarily for advertising the commercial availability or quality of goods or services of one or more third parties (P19). -/
  primarilyAdvertisesThirdParties : Bool := false
  /-- The member requested the association stop sending third-party advertising faxes (P20). -/
  memberRequestedStop : Bool := false
  /-- Number of violations of subdivision (b) for the damages claim (P11). -/
  violationCount : Nat := 1
  /-- Total actual damages of the plaintiff, in cents (P11). -/
  actualDamagesCents : Nat := 0
  /-- The court found the defendant willfully or knowingly violated subdivision (b) (P13). -/
  willfulOrKnowing : Bool := false
  deriving DecidableEq, Repr

-- Helper: California connection. "if either the person or entity or the recipient is located within California"
def californiaConnection (c : Case) : Bool :=
  c.senderInCalifornia || c.recipientInCalifornia

-- Helper: subdivision (d) exemption. "This section shall not apply to a facsimile sent by or on behalf of a professional or trade association that is a tax-exempt nonprofit organization and in furtherance of the association's tax-exempt purpose to a member of the association, provided that all of the following conditions are met"
-- (1) member voluntarily provided the number; (2) NOT primarily advertising third parties; (3) member has NOT requested a stop.
def associationExempt (c : Case) : Bool :=
  c.fromTaxExemptAssociation && c.inFurtheranceOfExemptPurpose && c.toMember &&
  c.memberProvidedNumber && !c.primarilyAdvertisesThirdParties && !c.memberRequestedStop

/-- Whether the sender is unlawfully sending an unsolicited advertisement by fax under subdivision (b)(1) (P07): a California connection, an advertisement to a fax machine without permission, and the subdivision (d) association exemption not met (P17-P20). -/
-- "It is unlawful for a person or entity, if either the person or entity or the recipient is located within California, to use any telephone facsimile machine, computer, or other device to send, or cause another person or entity to use such a device to send, an unsolicited advertisement to a telephone facsimile machine."
-- "Unsolicited" = transmitted without prior express invitation or permission.
def unlawfulUnsolicitedFax (c : Case) : Bool :=
  californiaConnection c && c.sentToFaxMachine && c.isAdvertisement &&
  !c.priorPermissionCoversThis && !associationExempt c

/-- Whether the fax violates the marking rule in subdivision (c) (P14-P16): California connection, a fax communication lacking the date/time, sender identification, or phone number marking, and not exempt under (d). -/
-- "(1) Initiate any communication using a telephone facsimile machine that does not clearly mark ... the date and time sent, an identification of the business, other entity, or individual sending the message, and the telephone number ..."
-- Missing any one of the three marks is a violation.
def unlawfulMarking (c : Case) : Bool :=
  californiaConnection c && c.isFaxCommunication &&
  (!c.markedDateTime || !c.markedSenderId || !c.markedPhoneNumber) &&
  !associationExempt c

/-- Minimum damages in cents the court awards for a (b) violation (P11): the greater of actual damages and $500 (50000 cents) per violation; 0 if there is no violation of (b). Does NOT cover injunctive relief or other remedies. -/
-- "Actual damages or statutory damages of five hundred dollars ($500) per violation, whichever amount is greater."
def baseDamagesCents (c : Case) : Nat :=
  if unlawfulUnsolicitedFax c then
    (if c.actualDamagesCents >= 50000 * c.violationCount
     then c.actualDamagesCents else 50000 * c.violationCount)
  else 0

/-- Maximum damages in cents the court may award (P11, P13): the base amount, or up to three times it if willfulOrKnowing; 0 if there is no violation of (b). The increase is discretionary. -/
-- "the court may, in its discretion, increase the amount of the award to an amount equal to not more than three times the amount otherwise available under subparagraph (B)."
def maxDamagesCents (c : Case) : Nat :=
  if c.willfulOrKnowing then 3 * baseDamagesCents c else baseDamagesCents c

#guard unlawfulUnsolicitedFax { senderInCalifornia := true, isAdvertisement := true } = true
#guard unlawfulUnsolicitedFax { recipientInCalifornia := true, isAdvertisement := true } = true
#guard unlawfulUnsolicitedFax { isAdvertisement := true } = false
#guard unlawfulUnsolicitedFax { senderInCalifornia := true, isAdvertisement := false } = false
#guard unlawfulUnsolicitedFax { senderInCalifornia := true, isAdvertisement := true, priorPermissionCoversThis := true } = false
#guard unlawfulUnsolicitedFax { senderInCalifornia := true, isAdvertisement := true, sentToFaxMachine := false } = false
#guard unlawfulUnsolicitedFax { senderInCalifornia := true, isAdvertisement := true, fromTaxExemptAssociation := true, inFurtheranceOfExemptPurpose := true, toMember := true, memberProvidedNumber := true } = false
#guard unlawfulUnsolicitedFax { senderInCalifornia := true, isAdvertisement := true, fromTaxExemptAssociation := true, inFurtheranceOfExemptPurpose := true, toMember := true, memberProvidedNumber := true, memberRequestedStop := true } = true
#guard unlawfulUnsolicitedFax { senderInCalifornia := true, isAdvertisement := true, fromTaxExemptAssociation := true, inFurtheranceOfExemptPurpose := true, toMember := true, memberProvidedNumber := true, primarilyAdvertisesThirdParties := true } = true
#guard unlawfulUnsolicitedFax { senderInCalifornia := true, isAdvertisement := true, fromTaxExemptAssociation := true, inFurtheranceOfExemptPurpose := true, toMember := true, memberProvidedNumber := false } = true
#guard unlawfulMarking { senderInCalifornia := true } = false
#guard unlawfulMarking { senderInCalifornia := true, markedDateTime := false } = true
#guard unlawfulMarking { senderInCalifornia := true, markedSenderId := false } = true
#guard unlawfulMarking { senderInCalifornia := true, markedPhoneNumber := false } = true
#guard unlawfulMarking { markedPhoneNumber := false } = false
#guard unlawfulMarking { senderInCalifornia := true, markedPhoneNumber := false, isFaxCommunication := false } = false
#guard baseDamagesCents { senderInCalifornia := true, isAdvertisement := true, violationCount := 2 } = 100000
#guard baseDamagesCents { senderInCalifornia := true, isAdvertisement := true, violationCount := 2, actualDamagesCents := 100000 } = 100000
#guard baseDamagesCents { senderInCalifornia := true, isAdvertisement := true, violationCount := 2, actualDamagesCents := 100001 } = 100001
#guard baseDamagesCents { senderInCalifornia := true, isAdvertisement := true, violationCount := 2, actualDamagesCents := 99999 } = 100000
#guard baseDamagesCents { isAdvertisement := true, actualDamagesCents := 999999 } = 0
#guard maxDamagesCents { senderInCalifornia := true, isAdvertisement := true, willfulOrKnowing := true } = 150000
#guard maxDamagesCents { senderInCalifornia := true, isAdvertisement := true, willfulOrKnowing := false } = 50000
#guard maxDamagesCents { isAdvertisement := true, willfulOrKnowing := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- CA sender, unsolicited ad fax (P05 P07): California sender, ad without permission
#guard (unlawfulUnsolicitedFax {senderInCalifornia := true, isAdvertisement := true} == true)

-- CA recipient only (P07): either sender or recipient in California
#guard (unlawfulUnsolicitedFax {recipientInCalifornia := true, isAdvertisement := true} == true)

-- no California connection (P07): neither in California
#guard (unlawfulUnsolicitedFax {isAdvertisement := true} == false)

-- prior permission (P05 P06): not unsolicited
#guard (unlawfulUnsolicitedFax {senderInCalifornia := true, isAdvertisement := true, priorPermissionCoversThis := true} == false)

-- not an ad (P05): not advertising material
#guard (unlawfulUnsolicitedFax {senderInCalifornia := true} == false)

-- not to fax machine (P07): must be sent to telephone facsimile machine
#guard (unlawfulUnsolicitedFax {senderInCalifornia := true, isAdvertisement := true, sentToFaxMachine := false} == false)

-- association exemption met (P17 P18 P19 P20): (d) all conditions met
#guard (unlawfulUnsolicitedFax {senderInCalifornia := true, isAdvertisement := true, fromTaxExemptAssociation := true, inFurtheranceOfExemptPurpose := true, toMember := true, memberProvidedNumber := true} == false)

-- association, member asked to stop (P17 P20): (d)(3) not met
#guard (unlawfulUnsolicitedFax {senderInCalifornia := true, isAdvertisement := true, fromTaxExemptAssociation := true, inFurtheranceOfExemptPurpose := true, toMember := true, memberProvidedNumber := true, memberRequestedStop := true} == true)

-- association, primarily third-party ads (P17 P19): (d)(2) not met
#guard (unlawfulUnsolicitedFax {senderInCalifornia := true, isAdvertisement := true, fromTaxExemptAssociation := true, inFurtheranceOfExemptPurpose := true, toMember := true, memberProvidedNumber := true, primarilyAdvertisesThirdParties := true} == true)

-- association, number not provided (P17 P18): (d)(1) not met
#guard (unlawfulUnsolicitedFax {senderInCalifornia := true, isAdvertisement := true, fromTaxExemptAssociation := true, inFurtheranceOfExemptPurpose := true, toMember := true} == true)

-- missing date/time (P14 P15): must mark date and time
#guard (unlawfulMarking {senderInCalifornia := true, markedDateTime := false} == true)

-- fully marked (P15): all markings present
#guard (unlawfulMarking {senderInCalifornia := true} == false)

-- missing phone, CA recipient (P14 P16): must mark phone number
#guard (unlawfulMarking {recipientInCalifornia := true, markedPhoneNumber := false} == true)

-- missing ID, no CA connection (P14): no California connection
#guard (unlawfulMarking {markedSenderId := false} == false)

-- missing ID, CA sender (P14 P15): must identify sender
#guard (unlawfulMarking {senderInCalifornia := true, markedSenderId := false} == true)

-- missing date, association exempt (P17): section does not apply under (d)
#guard (unlawfulMarking {senderInCalifornia := true, markedDateTime := false, fromTaxExemptAssociation := true, inFurtheranceOfExemptPurpose := true, toMember := true, memberProvidedNumber := true} == false)

-- one violation, no actual damages (P11): $500 statutory
#guard (baseDamagesCents {senderInCalifornia := true, isAdvertisement := true} == 50000)

-- 3 violations, actual $1000 (P11): 3 x $500 = $1500 > $1000
#guard (baseDamagesCents {senderInCalifornia := true, isAdvertisement := true, violationCount := 3, actualDamagesCents := 100000} == 150000)

-- 2 violations, actual just over (P11): actual exceeds $1000 statutory
#guard (baseDamagesCents {senderInCalifornia := true, isAdvertisement := true, violationCount := 2, actualDamagesCents := 100001} == 100001)

-- 2 violations, actual equal (P11): equal amounts
#guard (baseDamagesCents {senderInCalifornia := true, isAdvertisement := true, violationCount := 2, actualDamagesCents := 100000} == 100000)

-- no violation, actual damages (P11): no (b) violation
#guard (baseDamagesCents {senderInCalifornia := true, isAdvertisement := true, priorPermissionCoversThis := true, actualDamagesCents := 900000} == 0)

-- willful, 2 violations (P13): 3 x $1000
#guard (maxDamagesCents {senderInCalifornia := true, isAdvertisement := true, violationCount := 2, willfulOrKnowing := true} == 300000)

-- willful, actual $2000 (P13): 3 x greater amount $2000
#guard (maxDamagesCents {senderInCalifornia := true, isAdvertisement := true, actualDamagesCents := 200000, willfulOrKnowing := true} == 600000)

-- not willful (P11 P13): no trebling
#guard (maxDamagesCents {senderInCalifornia := true, isAdvertisement := true} == 50000)

end CaliforniaLaw.BPC.S17538_43
