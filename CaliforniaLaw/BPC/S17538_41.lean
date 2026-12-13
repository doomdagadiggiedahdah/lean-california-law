/-!
# Business and Professions Code § 17538.41

Status: **passed**

## The law

Stats. 2005, Ch. 711, Sec. 1 (AB 582, 2005-06 session). In force from 2006-01-01.

**P01** (a) (1) Except as provided in subdivision (b), (c), (d), or (e), no person, entity conducting business, candidate, or political committee in this state shall transmit, or cause to be transmitted, a text message advertisement to a mobile telephony services handset, pager, or two-way messaging device that is equipped with short message capability or any similar capability allowing the transmission of text messages.

**P02** A text message advertisement is a message, the principal purpose of which is to promote the sale of goods
or services, or to promote a political purpose or objective, to the recipient, and consisting of advertising material for the lease, sale, rental, gift offer, or other disposition of any realty, goods, services, or extension of credit, or advertising material for political purposes.

**P03** (2) This section shall apply when a text message advertisement is transmitted to a number assigned for mobile telephony service, pager service, or two-way messaging service to a California resident.

**P04** (b) This section shall not apply to text messages transmitted at the direction of a person or entity offering mobile telephony service, pager service, or two-way messaging service if the subscriber is offered an option to not receive those text messages.

**P05** (c) This section shall not apply to text messages transmitted by a business, candidate, or
political committee that has an existing relationship with the subscriber if the subscriber is offered an option not to receive text messages from that business, candidate, or political committee.

**P06** (d) This section shall not apply to text messages transmitted by an affiliate of a business that has an existing relationship with the subscriber, but only if the subscriber has provided consent to the business with which he or she has that relationship to receive text messages from affiliates of that business. “Affiliate” means any company that controls, is controlled by, or is under common control with, another company.

**P07** (e) This section shall not apply to electronic mail messages that are forwarded, without the knowledge of the sender, to a mobile telephony services handset, pager, or two-way messaging device.

**P08** (f) Subdivision (a) shall not impose an obligation on a person or entity offering mobile telephony service, pager service, or two-way messaging service to control the transmission of a text message unless the message is transmitted at the direction of that person or entity.

**P09** (g) For purposes of this section, “mobile telephony service” means commercially available interconnected mobile phone services that provide access to the public switched telephone network (PSTN) via mobile communication devices employing radiowave technology to transmit calls, including cellular radiotelephone, broadband Personal Communications Services (PCS), and digital Specialized Mobile Radio (SMR).
-/

/-!
## Choices made where the text is open

- "Existing relationship" is not defined in the section; it is taken as one yes/no fact.
- Exceptions (b) and (c) share one field subscriberOfferedOptOut, although the option is offered by different parties (provider in (b), sender in (c)). Confirm one field is enough.
- Exception (d) needs only the subscriber's consent, not an opt-out offer (plain reading of "but only if").
- Exception (e) speaks of "electronic mail messages", not text message advertisements; I applied it to any covered message that fits the fact.
- The definition of "mobile telephony service" (P09) is folded into the single field numberIsMobilePagerOrTwoWay.
- "Principal purpose ... and consisting of advertising material" is read as both being required.
- The header has no fact that distinguishes the sender being a business, candidate, or committee for (c) beyond senderHasExistingRelationship.
- P03 says the section "shall apply when" the message goes to a mobile/pager/two-way number of a California resident; whether that is the only case it applies (so a message to a non-resident, or to a number not assigned for those services, is not prohibited) or just one case is not stated outright.
-/

/-!
## Points a checker marked as unclear or missing

- P08 (f) only removes a provider's duty to control messages it did not direct. The code turns this into an affirmative duty when the message is directed by the provider and prohibited. That is a fair reading.
- One field, subscriberOfferedOptOut, is used for both (b) and (c). (b) needs an opt-out of the provider's messages. (c) needs an opt-out of messages from that specific business, candidate or committee. The facts can't express a subscriber offered only the provider's opt-out when the sender relies on (c). The code would wrongly apply exception (c) in that case.
-/

namespace CaliforniaLaw.BPC.S17538_41

/-- Facts about one text message (BPC 17538.41). -/
structure Case where
  /-- The sender is a person, entity conducting business, candidate, or political committee in California (P01). -/
  senderIsCoveredInState : Bool := false
  /-- The message is a text message sent to a mobile telephony handset, pager, or two-way messaging device with short message capability or similar (P01). -/
  isTextMessageToDevice : Bool := false
  /-- The message's principal purpose is to promote the sale of goods or services, or a political purpose or objective (P02). -/
  principalPurposeIsPromotion : Bool := false
  /-- The message consists of advertising material for lease, sale, rental, gift offer, or other disposition of realty, goods, services, or extension of credit, or advertising material for political purposes (P02). -/
  consistsOfAdvertisingMaterial : Bool := false
  /-- The number is assigned for mobile telephony service (commercially available interconnected mobile phone services accessing the PSTN by radiowave, per P09), pager service, or two-way messaging service (P03, P09). -/
  numberIsMobilePagerOrTwoWay : Bool := false
  /-- The recipient is a California resident (P03). -/
  recipientIsCaliforniaResident : Bool := false
  /-- The message was sent at the direction of a person or entity offering mobile telephony, pager, or two-way messaging service (P04, P08). -/
  sentAtDirectionOfServiceProvider : Bool := false
  /-- The subscriber was offered an option not to receive such messages (from the provider under P04, or from the sender under P05). -/
  subscriberOfferedOptOut : Bool := false
  /-- The sender is a business, candidate, or political committee with an existing relationship with the subscriber (P05). -/
  senderHasExistingRelationship : Bool := false
  /-- The sender is an affiliate (a company that controls, is controlled by, or is under common control with another company) of a business that has an existing relationship with the subscriber (P06). -/
  senderIsAffiliateOfRelatedBusiness : Bool := false
  /-- The subscriber consented to the related business to receive text messages from that business's affiliates (P06). -/
  subscriberConsentedToAffiliateMessages : Bool := false
  /-- The message is an electronic mail message forwarded to the device without the knowledge of the sender (P07). -/
  isEmailForwardedWithoutSenderKnowledge : Bool := false
  deriving DecidableEq, Repr

/- P02: "A text message advertisement is a message, the principal purpose of which is to promote
   the sale of goods or services, or to promote a political purpose or objective, to the
   recipient, and consisting of advertising material for the lease, sale, rental, gift offer, or
   other disposition of any realty, goods, services, or extension of credit, or advertising
   material for political purposes." Both limbs (purpose "and" consisting of) are required. -/
def isAdvertisement (c : Case) : Bool :=
  c.principalPurposeIsPromotion && c.consistsOfAdvertisingMaterial

/- P01, P03, P09: "(a)(1) ... no person, entity conducting business, candidate, or political
   committee in this state shall transmit ... a text message advertisement to a mobile telephony
   services handset, pager, or two-way messaging device ..." "(2) This section shall apply when a
   text message advertisement is transmitted to a number assigned for mobile telephony service,
   pager service, or two-way messaging service to a California resident." -/
def isCoveredMessage (c : Case) : Bool :=
  c.senderIsCoveredInState && c.isTextMessageToDevice && isAdvertisement c
    && c.numberIsMobilePagerOrTwoWay && c.recipientIsCaliforniaResident

/- (b) "This section shall not apply to text messages transmitted at the direction of a person or
   entity offering mobile telephony service, pager service, or two-way messaging service if the
   subscriber is offered an option to not receive those text messages." -/
def exceptionB (c : Case) : Bool :=
  c.sentAtDirectionOfServiceProvider && c.subscriberOfferedOptOut

/- (c) "... transmitted by a business, candidate, or political committee that has an existing
   relationship with the subscriber if the subscriber is offered an option not to receive text
   messages from that business, candidate, or political committee." -/
def exceptionC (c : Case) : Bool :=
  c.senderHasExistingRelationship && c.subscriberOfferedOptOut

/- (d) "... transmitted by an affiliate of a business that has an existing relationship with the
   subscriber, but only if the subscriber has provided consent to the business ... to receive
   text messages from affiliates of that business." No opt-out option is required here. -/
def exceptionD (c : Case) : Bool :=
  c.senderIsAffiliateOfRelatedBusiness && c.subscriberConsentedToAffiliateMessages

/- (e) "This section shall not apply to electronic mail messages that are forwarded, without the
   knowledge of the sender, to a mobile telephony services handset, pager, or two-way messaging
   device." -/
def exceptionE (c : Case) : Bool := c.isEmailForwardedWithoutSenderKnowledge

/-- True if sending this message is prohibited by subdivision (a), after the exceptions in (b) to (e) (P01 to P07). Does NOT cover penalties or remedies. -/
/- "Except as provided in subdivision (b), (c), (d), or (e), no person ... shall transmit ..."
   Prohibited when covered and none of the four exceptions applies. -/
def isProhibited (c : Case) : Bool :=
  isCoveredMessage c && !(exceptionB c || exceptionC c || exceptionD c || exceptionE c)

/-- True if a provider of mobile telephony, pager, or two-way messaging service has an obligation under (a) to control the transmission of this message (P08): only when the message is sent at the provider's direction and is otherwise prohibited. -/
/- (f) "Subdivision (a) shall not impose an obligation on a person or entity offering mobile
   telephony service, pager service, or two-way messaging service to control the transmission of
   a text message unless the message is transmitted at the direction of that person or entity." -/
def providerMustControl (c : Case) : Bool :=
  c.sentAtDirectionOfServiceProvider && isProhibited c

def coveredBase : Case :=
  { senderIsCoveredInState := true, isTextMessageToDevice := true,
    principalPurposeIsPromotion := true, consistsOfAdvertisingMaterial := true,
    numberIsMobilePagerOrTwoWay := true, recipientIsCaliforniaResident := true }

#guard isProhibited coveredBase == true
#guard isProhibited {} == false
#guard isProhibited { coveredBase with recipientIsCaliforniaResident := false } == false
#guard isProhibited { coveredBase with principalPurposeIsPromotion := false } == false
#guard isProhibited { coveredBase with consistsOfAdvertisingMaterial := false } == false
#guard isProhibited { coveredBase with sentAtDirectionOfServiceProvider := true, subscriberOfferedOptOut := true } == false
#guard isProhibited { coveredBase with sentAtDirectionOfServiceProvider := true } == true
#guard isProhibited { coveredBase with senderHasExistingRelationship := true, subscriberOfferedOptOut := true } == false
#guard isProhibited { coveredBase with senderHasExistingRelationship := true } == true
#guard isProhibited { coveredBase with senderIsAffiliateOfRelatedBusiness := true, subscriberConsentedToAffiliateMessages := true } == false
#guard isProhibited { coveredBase with senderIsAffiliateOfRelatedBusiness := true } == true
#guard isProhibited { coveredBase with isEmailForwardedWithoutSenderKnowledge := true } == false
#guard providerMustControl { coveredBase with sentAtDirectionOfServiceProvider := true } == true
#guard providerMustControl coveredBase == false
#guard providerMustControl { coveredBase with sentAtDirectionOfServiceProvider := true, subscriberOfferedOptOut := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain ad text to CA mobile (P01 P02 P03): text message advertisement, no exception applies
#guard (isProhibited { senderIsCoveredInState := true, isTextMessageToDevice := true, principalPurposeIsPromotion := true, consistsOfAdvertisingMaterial := true, numberIsMobilePagerOrTwoWay := true, recipientIsCaliforniaResident := true } == true)

-- not principally promotional (P02): not a text message advertisement: principal purpose must be promotion
#guard (isProhibited { senderIsCoveredInState := true, isTextMessageToDevice := true, principalPurposeIsPromotion := false, consistsOfAdvertisingMaterial := true, numberIsMobilePagerOrTwoWay := true, recipientIsCaliforniaResident := true } == false)

-- not advertising material (P02): definition requires both promotional purpose and consisting of advertising material
#guard (isProhibited { senderIsCoveredInState := true, isTextMessageToDevice := true, principalPurposeIsPromotion := true, consistsOfAdvertisingMaterial := false, numberIsMobilePagerOrTwoWay := true, recipientIsCaliforniaResident := true } == false)

-- sender not covered (P01): prohibition addresses persons, businesses, candidates, committees in this state
#guard (isProhibited { senderIsCoveredInState := false, isTextMessageToDevice := true, principalPurposeIsPromotion := true, consistsOfAdvertisingMaterial := true, numberIsMobilePagerOrTwoWay := true, recipientIsCaliforniaResident := true } == false)

-- not a text message to device (P01): prohibition is on text messages to such devices
#guard (isProhibited { senderIsCoveredInState := true, isTextMessageToDevice := false, principalPurposeIsPromotion := true, consistsOfAdvertisingMaterial := true, numberIsMobilePagerOrTwoWay := true, recipientIsCaliforniaResident := true } == false)

-- provider-directed with opt-out (P04): exception (b)
#guard (isProhibited { senderIsCoveredInState := true, isTextMessageToDevice := true, principalPurposeIsPromotion := true, consistsOfAdvertisingMaterial := true, numberIsMobilePagerOrTwoWay := true, recipientIsCaliforniaResident := true, sentAtDirectionOfServiceProvider := true, subscriberOfferedOptOut := true } == false)

-- provider-directed without opt-out (P04): exception (b) needs an opt-out option
#guard (isProhibited { senderIsCoveredInState := true, isTextMessageToDevice := true, principalPurposeIsPromotion := true, consistsOfAdvertisingMaterial := true, numberIsMobilePagerOrTwoWay := true, recipientIsCaliforniaResident := true, sentAtDirectionOfServiceProvider := true } == true)

-- existing relationship with opt-out (P05): exception (c)
#guard (isProhibited { senderIsCoveredInState := true, isTextMessageToDevice := true, principalPurposeIsPromotion := true, consistsOfAdvertisingMaterial := true, numberIsMobilePagerOrTwoWay := true, recipientIsCaliforniaResident := true, senderHasExistingRelationship := true, subscriberOfferedOptOut := true } == false)

-- existing relationship without opt-out (P05): exception (c) needs an opt-out option
#guard (isProhibited { senderIsCoveredInState := true, isTextMessageToDevice := true, principalPurposeIsPromotion := true, consistsOfAdvertisingMaterial := true, numberIsMobilePagerOrTwoWay := true, recipientIsCaliforniaResident := true, senderHasExistingRelationship := true } == true)

-- opt-out offered but no relationship or provider (P04 P05): opt-out alone is no exception
#guard (isProhibited { senderIsCoveredInState := true, isTextMessageToDevice := true, principalPurposeIsPromotion := true, consistsOfAdvertisingMaterial := true, numberIsMobilePagerOrTwoWay := true, recipientIsCaliforniaResident := true, subscriberOfferedOptOut := true } == true)

-- affiliate with consent (P06): exception (d)
#guard (isProhibited { senderIsCoveredInState := true, isTextMessageToDevice := true, principalPurposeIsPromotion := true, consistsOfAdvertisingMaterial := true, numberIsMobilePagerOrTwoWay := true, recipientIsCaliforniaResident := true, senderIsAffiliateOfRelatedBusiness := true, subscriberConsentedToAffiliateMessages := true } == false)

-- affiliate without consent (P06): exception (d) only if subscriber consented
#guard (isProhibited { senderIsCoveredInState := true, isTextMessageToDevice := true, principalPurposeIsPromotion := true, consistsOfAdvertisingMaterial := true, numberIsMobilePagerOrTwoWay := true, recipientIsCaliforniaResident := true, senderIsAffiliateOfRelatedBusiness := true } == true)

-- affiliate with opt-out but no consent (P05 P06): affiliate has no own relationship, so (c) does not apply; (d) needs consent
#guard (isProhibited { senderIsCoveredInState := true, isTextMessageToDevice := true, principalPurposeIsPromotion := true, consistsOfAdvertisingMaterial := true, numberIsMobilePagerOrTwoWay := true, recipientIsCaliforniaResident := true, senderIsAffiliateOfRelatedBusiness := true, subscriberOfferedOptOut := true } == true)

-- consent but sender not affiliate (P06): exception (d) applies only to affiliates
#guard (isProhibited { senderIsCoveredInState := true, isTextMessageToDevice := true, principalPurposeIsPromotion := true, consistsOfAdvertisingMaterial := true, numberIsMobilePagerOrTwoWay := true, recipientIsCaliforniaResident := true, subscriberConsentedToAffiliateMessages := true } == true)

-- forwarded email (P07): exception (e)
#guard (isProhibited { senderIsCoveredInState := true, isTextMessageToDevice := true, principalPurposeIsPromotion := true, consistsOfAdvertisingMaterial := true, numberIsMobilePagerOrTwoWay := true, recipientIsCaliforniaResident := true, isEmailForwardedWithoutSenderKnowledge := true } == false)

-- defaults (P01): not a covered text message advertisement
#guard (isProhibited {} == false)

-- provider must control own prohibited message (P08): sent at provider's direction and prohibited
#guard (providerMustControl { senderIsCoveredInState := true, isTextMessageToDevice := true, principalPurposeIsPromotion := true, consistsOfAdvertisingMaterial := true, numberIsMobilePagerOrTwoWay := true, recipientIsCaliforniaResident := true, sentAtDirectionOfServiceProvider := true } == true)

-- provider need not control others' messages (P08): no obligation unless sent at provider's direction
#guard (providerMustControl { senderIsCoveredInState := true, isTextMessageToDevice := true, principalPurposeIsPromotion := true, consistsOfAdvertisingMaterial := true, numberIsMobilePagerOrTwoWay := true, recipientIsCaliforniaResident := true } == false)

-- provider-directed with opt-out: no control duty (P04 P08): exempt under (b), so not prohibited
#guard (providerMustControl { senderIsCoveredInState := true, isTextMessageToDevice := true, principalPurposeIsPromotion := true, consistsOfAdvertisingMaterial := true, numberIsMobilePagerOrTwoWay := true, recipientIsCaliforniaResident := true, sentAtDirectionOfServiceProvider := true, subscriberOfferedOptOut := true } == false)

-- provider control: defaults (P08): nothing prohibited, not at provider's direction
#guard (providerMustControl {} == false)

end CaliforniaLaw.BPC.S17538_41
