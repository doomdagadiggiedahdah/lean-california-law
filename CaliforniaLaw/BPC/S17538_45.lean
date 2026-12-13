/-!
# Business and Professions Code § 17538.45

Status: **passed**

## The law

Stats. 2004, Ch. 183, Sec. 15 (AB 3082, 2003-04 session). In force from 2005-01-01.

**P01** (a) For purposes of this section, the following words have the following meanings:

**P02** (1) “Electronic mail advertisement” means any electronic mail message, the principal purpose of which is to promote, directly or indirectly, the sale or other distribution of goods or services to the recipient.

**P03** (2) “Unsolicited electronic mail advertisement” means any electronic mail advertisement that meets both of the following
requirements:

**P04** (A) It is addressed to a recipient with whom the initiator does not have an existing business or personal relationship.

**P05** (B) It is not sent at the request of or with the express consent of the recipient.

**P06** (3) “Electronic mail service provider” means any business or organization qualified to do business in California that provides registered users the ability to send or receive electronic mail through equipment located in this state and that is an intermediary in sending or receiving electronic mail.

**P07** (4) “Initiation” of an unsolicited electronic mail advertisement refers to the action by the initial sender of the electronic mail advertisement.

**P08** It does not refer to the actions of any intervening electronic mail service provider that may handle
or retransmit the electronic message.

**P09** (5) “Registered user” means any individual, corporation, or other entity that maintains an electronic mail address with an electronic mail service provider.

**P10** (b) No registered user of an electronic mail service provider shall use or cause to be used that electronic mail service provider’s equipment located in this state in violation of that electronic mail service provider’s policy prohibiting or restricting the use of its service or equipment for the initiation of unsolicited electronic mail advertisements.

**P11** (c) No individual, corporation, or other entity shall use or cause to be used, by initiating an unsolicited electronic mail advertisement, an electronic mail service provider’s equipment located in this state in violation of that electronic mail service provider’s policy
prohibiting or restricting the use of its equipment to deliver unsolicited electronic mail advertisements to its registered users.

**P12** (d) An electronic mail service provider shall not be required to create a policy prohibiting or restricting the use of its equipment for the initiation or delivery of unsolicited electronic mail advertisements.

**P13** (e) Nothing in this section shall be construed to limit or restrict the rights of an electronic mail service provider under Section 230(c)(1) of Title 47 of the United States Code, any decision of an electronic mail service provider to permit or to restrict access to or use of its system, or any exercise of its editorial function.

**P14** (f) (1) In addition to any other action available under law, any electronic mail service provider whose policy on unsolicited
electronic mail advertisements is violated as provided in this section may bring a civil action to recover the actual monetary loss suffered by that provider by reason of that violation, or liquidated damages of fifty dollars ($50) for each electronic mail message initiated or delivered in violation of this section, up to a maximum of twenty-five thousand dollars ($25,000) per day, whichever amount is greater.

**P15** (2) In any action brought pursuant to paragraph (1), the court may award reasonable attorney’s fees to a prevailing party.

**P16** (3) (A) In any action brought pursuant to paragraph (1), the electronic mail service provider shall be required to establish as an element of its cause of action that prior to the alleged violation, the defendant had actual notice of both of the following:

**P17** (i) The
electronic mail service provider’s policy on unsolicited electronic mail advertising.

**P18** (ii) The fact that the defendant’s unsolicited electronic mail advertisements would use or cause to be used the electronic mail service provider’s equipment located in this state.

**P19** (B) In this regard, the Legislature finds that with rapid advances in Internet technology, and electronic mail technology in particular, Internet service providers are already experimenting with embedding policy statements directly into the software running on the computers used to provide electronic mail services in a manner that displays the policy statements every time an electronic mail delivery is requested.

**P20** While the state of the technology does not support this finding at present, the Legislature believes that, in a given case at some future date, a showing that notice was supplied via electronic means between
the sending and receiving computers could be held to constitute actual notice to the sender for purposes of this paragraph.

**P21** (4) (A) An electronic mail service provider who has brought an action against a party for a violation under Section 17529.8 shall not bring an action against that party under this section for the same unsolicited commercial electronic mail advertisement.

**P22** (B) An electronic mail service provider who has brought an action against a party for a violation of this section shall not bring an action against that party under Section 17529.8 for the same unsolicited commercial electronic mail advertisement.
-/

/-!
## Choices made where the text is open

- P14: I read the $25,000 per day cap as limiting only the liquidated damages, so actual loss above $25,000 is recoverable in full. Is the cap meant to apply to the "whichever is greater" result instead?
- P10 (registered user) and P11 (initiator) are merged into one set of facts (equipment used in California and policy violated). Confirm the case should not distinguish them.
- P20: whether electronic notice counts as actual notice is left to a court. The model takes the two notice facts as given.
- P21 only bars a suit under this section after a 17529.8 suit; I treat the header field alreadySuedUnder17529_8 as the only bar.
- The header has no field for whether the provider has a policy separate from whether it was violated; both are folded into violatedProviderPolicy.
-/

/-!
## Points a checker marked as unclear or missing

- The model covers one day per case. Multi-day actions are outside it, as are P19-P20 (electronic notice could be actual notice), which is only a legislative statement.
- P22 (a suit under this section bars a later 17529.8 suit) concerns the other statute and is not modeled. P15 discretionary attorney's fees are not modeled.
- P10 (registered user, policy on initiation) and P11 (any initiator, policy on delivery) are collapsed into one 'violatedProviderPolicy' flag. The difference in who is covered by which policy cannot be expressed.
-/

namespace CaliforniaLaw.BPC.S17538_45

/-- Facts about one day of unsolicited e-mail advertising by one defendant against one provider (BPC 17538.45). -/
structure Case where
  /-- P02: principal purpose of each message was to promote sale or distribution of goods or services to the recipient. -/
  isAdvertisement : Bool := true
  /-- P04: messages addressed to recipients with whom the initiator has no existing business or personal relationship. -/
  noExistingRelationship : Bool := true
  /-- P05: messages sent without request or express consent of the recipient. -/
  noConsent : Bool := true
  /-- P06: the plaintiff is a business qualified in California providing registered users mail service through equipment in this state, as an intermediary. -/
  plaintiffIsProvider : Bool := true
  /-- P10-P11: the defendant used the provider's equipment located in this state. -/
  usedProviderEquipmentInCA : Bool := true
  /-- P10-P11: the provider has a policy prohibiting or restricting such use, and the use violated it. -/
  violatedProviderPolicy : Bool := true
  /-- P17: before the violation the defendant had actual notice of the provider's policy. -/
  noticeOfPolicy : Bool := true
  /-- P18: before the violation the defendant had actual notice that the messages would use the provider's equipment in this state. -/
  noticeOfEquipmentUse : Bool := true
  /-- P21-P22: the provider already sued this party under Section 17529.8 for the same advertisement. -/
  alreadySuedUnder17529_8 : Bool := false
  /-- P14: number of messages initiated or delivered in violation on the day in question. -/
  messagesPerDay : Nat := 0
  /-- P14: the provider's actual monetary loss for that day, in cents. -/
  actualLossCents : Nat := 0
  deriving DecidableEq, Repr

/- P03: "'Unsolicited electronic mail advertisement' means any electronic mail advertisement that
   meets both of the following requirements: (A) addressed to a recipient with whom the initiator
   does not have an existing business or personal relationship. (B) not sent at the request of or
   with the express consent of the recipient." Both are required. -/
def isUnsolicitedAd (c : Case) : Bool :=
  c.isAdvertisement && c.noExistingRelationship && c.noConsent

/- P16: "the electronic mail service provider shall be required to establish ... that prior to the
   alleged violation, the defendant had actual notice of both of the following" - both notices needed.
   P21: "shall not bring an action against that party under this section for the same ... advertisement"
   after suing under 17529.8. -/
def hasCauseOfAction (c : Case) : Bool :=
  isUnsolicitedAd c && c.plaintiffIsProvider && c.usedProviderEquipmentInCA &&
  c.violatedProviderPolicy && c.noticeOfPolicy && c.noticeOfEquipmentUse &&
  !c.alreadySuedUnder17529_8

/- P14: "liquidated damages of fifty dollars ($50) for each electronic mail message ..., up to a
   maximum of twenty-five thousand dollars ($25,000) per day". Plain reading: the cap limits only
   the liquidated figure; actual loss is uncapped (flagged in the open points above). -/
def liquidatedCents (c : Case) : Nat :=
  min (c.messagesPerDay * 5000) 2500000

/- P14: "actual monetary loss ... or liquidated damages ..., whichever amount is greater." -/
/-- Amount in cents the provider may recover for the day under P14: the greater of actual loss or $50 per message capped at $25,000 per day; 0 if no cause of action exists (all elements and notice required, no prior 17529.8 suit). Does not cover attorney's fees or other remedies. -/
def recoveryCents (c : Case) : Nat :=
  if hasCauseOfAction c then max c.actualLossCents (liquidatedCents c) else 0

#guard recoveryCents ({} : Case) = 0
#guard recoveryCents { messagesPerDay := 1 } = 5000
#guard recoveryCents { messagesPerDay := 499 } = 2495000
#guard recoveryCents { messagesPerDay := 500 } = 2500000
#guard recoveryCents { messagesPerDay := 501 } = 2500000
#guard recoveryCents { messagesPerDay := 1, actualLossCents := 5001 } = 5001
#guard recoveryCents { messagesPerDay := 1, actualLossCents := 5000 } = 5000
#guard recoveryCents { messagesPerDay := 501, actualLossCents := 3000000 } = 3000000
#guard recoveryCents { messagesPerDay := 10, noticeOfPolicy := false } = 0
#guard recoveryCents { messagesPerDay := 10, noticeOfEquipmentUse := false } = 0
#guard recoveryCents { messagesPerDay := 10, alreadySuedUnder17529_8 := true } = 0
#guard recoveryCents { messagesPerDay := 10, noConsent := false } = 0
#guard recoveryCents { messagesPerDay := 10, noExistingRelationship := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 499 messages (P14): 499 x $50 = $24,950, under cap
#guard (recoveryCents { messagesPerDay := 499 } == 2495000)

-- 500 messages exactly at cap (P14): 500 x $50 = $25,000
#guard (recoveryCents { messagesPerDay := 500 } == 2500000)

-- 501 messages capped (P14): capped at $25,000 per day
#guard (recoveryCents { messagesPerDay := 501 } == 2500000)

-- actual loss above cap (P14): greater of actual loss or capped liquidated damages
#guard (recoveryCents { messagesPerDay := 1000, actualLossCents := 3000000 } == 3000000)

-- liquidated greater than loss (P14): 10 x $50 = $500 > $400
#guard (recoveryCents { messagesPerDay := 10, actualLossCents := 40000 } == 50000)

-- loss greater than liquidated (P14): $600 > $500
#guard (recoveryCents { messagesPerDay := 10, actualLossCents := 60000 } == 60000)

-- no notice of policy (P16 P17): actual notice of policy is an element
#guard (recoveryCents { messagesPerDay := 100, actualLossCents := 10000, noticeOfPolicy := false } == 0)

-- no notice of equipment use (P16 P18): actual notice of equipment use is an element
#guard (recoveryCents { messagesPerDay := 100, noticeOfEquipmentUse := false } == 0)

-- already sued under 17529.8 (P21): may not bring action for same advertisement
#guard (recoveryCents { messagesPerDay := 100, alreadySuedUnder17529_8 := true } == 0)

-- recipient consented (P03 P05): not unsolicited
#guard (recoveryCents { messagesPerDay := 100, noConsent := false } == 0)

-- existing relationship (P03 P04): not unsolicited
#guard (recoveryCents { messagesPerDay := 100, noExistingRelationship := false } == 0)

-- not an advertisement (P02): not an electronic mail advertisement
#guard (recoveryCents { messagesPerDay := 100, isAdvertisement := false } == 0)

-- no policy violated (P10 P11 P12 P14): action only when provider's policy is violated
#guard (recoveryCents { messagesPerDay := 100, violatedProviderPolicy := false } == 0)

-- equipment not in California (P10 P11): only use of equipment located in this state is prohibited
#guard (recoveryCents { messagesPerDay := 100, usedProviderEquipmentInCA := false } == 0)

-- plaintiff not a provider (P06 P14): only an electronic mail service provider may sue
#guard (recoveryCents { messagesPerDay := 100, plaintiffIsProvider := false } == 0)

-- one message (P14): $50
#guard (recoveryCents { messagesPerDay := 1 } == 5000)

-- 100 messages with small loss (P14): 100 x $50 = $5,000
#guard (recoveryCents { messagesPerDay := 100, actualLossCents := 100 } == 500000)

end CaliforniaLaw.BPC.S17538_45
