/-!
# Business and Professions Code § 17533.8

Status: **passed**

## The law

Stats. 1998, Ch. 599, Sec. 11 (SB 597, 1997-98 session). In force from 1999-01-01.

**P01** (a) It is unlawful for any person to offer, by mail, by telephone, in person, or by any other means or in any other form, including over the Internet, a prize or gift, with the intent to offer a sales presentation, without disclosing at the time of the offer of the prize or gift, in a clear and unequivocal manner, the intent to offer that sales presentation.

**P02** (b) This section shall not apply to the publisher of any newspaper, periodical, or other publication, or any radio or
television broadcaster, or the owner or operator of any cable, satellite, or other medium of communications who broadcasts or publishes, including over the Internet, an advertisement or offer in good faith, without knowledge of its violation of subdivision (a).
-/

/-!
## Choices made where the text is open

- (b) says "in good faith, without knowledge of its violation". I require both: good faith and no knowledge. It could be read as one idea, where lack of knowledge is just what good faith means.
- (b) lists the publisher, broadcaster, or medium owner "who broadcasts or publishes ... an advertisement or offer". The header has no flag for whether the person actually broadcast or published. I take isPublisherOrBroadcaster to mean that.
- Whether the (b) exemption covers a publisher or broadcaster who is itself the person making the prize offer, not just one carrying someone else's ad. The header does not separate these, so no answer depends on it beyond the plain reading.
-/

namespace CaliforniaLaw.BPC.S17533_8

/-- Facts about an offer of a prize or gift (P01-P02). -/
structure Case where
  /-- The person offers a prize or gift by any means, including mail, phone, in person or Internet (P01). -/
  offersPrizeOrGift : Bool := false
  /-- The offer is made with the intent to offer a sales presentation (P01). -/
  intentToOfferSalesPresentation : Bool := false
  /-- At the time of the offer, that intent was disclosed in a clear and unequivocal manner (P01). -/
  disclosedClearlyAtTimeOfOffer : Bool := false
  /-- The person is a publisher of a newspaper, periodical or other publication, a radio or television broadcaster, or owner or operator of a cable, satellite or other communications medium (P02). -/
  isPublisherOrBroadcaster : Bool := false
  /-- That person broadcast or published the advertisement or offer in good faith (P02). -/
  publishedInGoodFaith : Bool := false
  /-- That person had knowledge of the violation of subdivision (a) (P02). -/
  knewOfViolation : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person's offer violates the section (true = unlawful). Does NOT cover penalties. -/
-- (a) "unlawful ... to offer ... a prize or gift, with the intent to offer a sales presentation,
-- without disclosing at the time of the offer ..., in a clear and unequivocal manner, the intent to
-- offer that sales presentation."
-- (b) "shall not apply to the publisher ... or any ... broadcaster, or the owner or operator of any
-- cable, satellite, or other medium ... who broadcasts or publishes ... an advertisement or offer in
-- good faith, without knowledge of its violation of subdivision (a)." Both good faith and lack of
-- knowledge are required.
def isUnlawful (c : Case) : Bool :=
  c.offersPrizeOrGift && c.intentToOfferSalesPresentation && !c.disclosedClearlyAtTimeOfOffer &&
    !(c.isPublisherOrBroadcaster && c.publishedInGoodFaith && !c.knewOfViolation)

#guard isUnlawful {} == false
#guard isUnlawful { offersPrizeOrGift := true, intentToOfferSalesPresentation := true } == true
#guard isUnlawful { offersPrizeOrGift := true, intentToOfferSalesPresentation := true, disclosedClearlyAtTimeOfOffer := true } == false
#guard isUnlawful { offersPrizeOrGift := true, intentToOfferSalesPresentation := false } == false
#guard isUnlawful { offersPrizeOrGift := false, intentToOfferSalesPresentation := true } == false
#guard isUnlawful { offersPrizeOrGift := true, intentToOfferSalesPresentation := true, isPublisherOrBroadcaster := true, publishedInGoodFaith := true } == false
#guard isUnlawful { offersPrizeOrGift := true, intentToOfferSalesPresentation := true, isPublisherOrBroadcaster := true, publishedInGoodFaith := true, knewOfViolation := true } == true
#guard isUnlawful { offersPrizeOrGift := true, intentToOfferSalesPresentation := true, isPublisherOrBroadcaster := true, publishedInGoodFaith := false } == true
#guard isUnlawful { offersPrizeOrGift := true, intentToOfferSalesPresentation := true, isPublisherOrBroadcaster := false, publishedInGoodFaith := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- offer with intent, not disclosed (P01): all elements of (a) met, no exemption
#guard (isUnlawful {offersPrizeOrGift := true, intentToOfferSalesPresentation := true} == true)

-- offer with intent, disclosed clearly (P01): intent was disclosed at time of offer
#guard (isUnlawful {offersPrizeOrGift := true, intentToOfferSalesPresentation := true, disclosedClearlyAtTimeOfOffer := true} == false)

-- offer without sales intent (P01): no intent to offer sales presentation
#guard (isUnlawful {offersPrizeOrGift := true} == false)

-- offer without sales intent, disclosed flag set (P01): no intent to offer sales presentation
#guard (isUnlawful {offersPrizeOrGift := true, disclosedClearlyAtTimeOfOffer := true} == false)

-- no prize offered (P01): no offer of a prize or gift
#guard (isUnlawful {intentToOfferSalesPresentation := true} == false)

-- nothing at all (P01): no offer
#guard (isUnlawful {} == false)

-- publisher good faith no knowledge (P01 P02): exemption in (b) applies
#guard (isUnlawful {offersPrizeOrGift := true, intentToOfferSalesPresentation := true, isPublisherOrBroadcaster := true, publishedInGoodFaith := true} == false)

-- publisher good faith but knew (P01 P02): exemption requires no knowledge of the violation
#guard (isUnlawful {offersPrizeOrGift := true, intentToOfferSalesPresentation := true, isPublisherOrBroadcaster := true, publishedInGoodFaith := true, knewOfViolation := true} == true)

-- publisher not in good faith, no knowledge (P01 P02): exemption requires good faith
#guard (isUnlawful {offersPrizeOrGift := true, intentToOfferSalesPresentation := true, isPublisherOrBroadcaster := true} == true)

-- publisher not good faith and knew (P01 P02): neither good faith nor lack of knowledge
#guard (isUnlawful {offersPrizeOrGift := true, intentToOfferSalesPresentation := true, isPublisherOrBroadcaster := true, knewOfViolation := true} == true)

-- non-publisher good faith no knowledge (P01 P02): exemption only for publishers/broadcasters
#guard (isUnlawful {offersPrizeOrGift := true, intentToOfferSalesPresentation := true, publishedInGoodFaith := true} == true)

-- publisher exempt facts, disclosed anyway (P01 P02): no violation and exempt
#guard (isUnlawful {offersPrizeOrGift := true, intentToOfferSalesPresentation := true, disclosedClearlyAtTimeOfOffer := true, isPublisherOrBroadcaster := true, publishedInGoodFaith := true} == false)

-- publisher knew but offer disclosed (P01 P02): disclosure made, so (a) not violated
#guard (isUnlawful {offersPrizeOrGift := true, intentToOfferSalesPresentation := true, disclosedClearlyAtTimeOfOffer := true, isPublisherOrBroadcaster := true, knewOfViolation := true} == false)

-- publisher, no sales intent (P01 P02): (a) not met without sales intent
#guard (isUnlawful {offersPrizeOrGift := true, isPublisherOrBroadcaster := true, knewOfViolation := true} == false)

end CaliforniaLaw.BPC.S17533_8
